# 重跑第二章的路線與交接檢查

[正式紀錄](../../V0.28.md)　·　[遊戲實跑摘要](routes.json)　·　[網頁檢查數字](guide-checks.json)　·　[壓縮包內逐檔校驗](windows.json)　·　[關鍵輸出](checks.txt)

在專案根目錄另開一個 PowerShell 7 視窗，依順序執行。例子採用 Godot 4.6.1 的 console 執行檔和 Python 3.11 以上。請依本機安裝位置調整兩個遊戲資料夾和 Godot 路徑。下列指令只在該視窗改變環境變數，關掉視窗即復原。遊戲聲音全部交給 Dummy，使用全新的暫存目錄，不會讀寫玩家的存檔、進度或音量設定。

## 1　從新遊戲到第三章

[56 個操作序列](plans.json)交給[遊戲內測試腳本](replay.gd.txt)，在 Windows 交付的 PCK 上跑。腳本使用與專案一致的 [test_playthrough.gd](../../../tests/test_playthrough.gd)，加速對話，透過遊戲函式操作移動、互動、選項、存讀與章節切換。第一章如要先消耗額度，會實際選讀已收集的卡片。鏡片以滑鼠移動事件驗證。這不是 56 位玩家的操作錄影。

```powershell
$ErrorActionPreference = 'Stop'
$godot = 'C:/Users/gary1/OneDrive/桌面/Godot_v4.6.1-stable_win64.exe/Godot_v4.6.1-stable_win64_console.exe'
$game = 'C:/GameBuilds/NEON-MEMORIES-Windows-V0.28'
$folder = 'docs/verification/V0.28'
$work = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
$env:GODOT_BIN = $godot
$env:APPDATA = Join-Path $work 'profile'
New-Item -ItemType Directory -Path $env:APPDATA -Force | Out-Null
$env:PYTHONUTF8 = '1'
$env:AUD_CH2 = $work
$env:AUD_ID = 'run'
$env:AUD_SHOTS = '0'
Copy-Item -LiteralPath 'tests/test_playthrough.gd' -Destination $work
Copy-Item -LiteralPath "$folder/replay.gd.txt" -Destination "$work/replay.gd"
Copy-Item -LiteralPath "$folder/plans.json" -Destination "$work/run-plans.json"
& $godot --headless --audio-driver Dummy --main-pack "$game/NEON-MEMORIES.pck" --script "$work/replay.gd" --quit-after 240000
if ($LASTEXITCODE -ne 0) { throw 'Replay failed' }
python -B "$folder/summarize.py" "$work/run-results.json" "$game/NEON-MEMORIES.pck" --output "$work/routes.json"
if ($LASTEXITCODE -ne 0) { throw 'Verification failed' }
if ((Get-FileHash "$work/routes.json").Hash -ne (Get-FileHash "$folder/routes.json").Hash) {
    throw 'Review route differences before refreshing the guide'
}
"REPLAY_PASS $work"
```

[摘要程式](summarize.py)逐筆核對答題時畫面上的提問、按鈕文字、選項指向、物證首筆來源、鏡片貼圖、換章前後額度和尾聲。這裡的 138 個選項是不同的提問、按鈕和目的地組合。某個選項出現過不代表它與每個其他選項都組合過。29 局停在總部入口，另 27 局走到尾聲。完整歷程在 `$work/run-results.json`，可比對換章前後的旗標與人物關係，網頁只嵌入核對過的摘要。若校驗碼不合，先檢查檔案是否同版及換行格式，再比較實際步驟。

## 2　檢查原始碼、網頁與音檔

先匯入專案素材。網頁檢查使用已安裝的 Chrome、Python 套件 Playwright 和 PyMuPDF，瀏覽器靜音。音訊檢查使用 NumPy 和 imageio-ffmpeg，直接在記憶體解碼。網頁檢查會在本資料夾重建截圖、離線版本與第一章 PDF。若只想比對遊戲與網頁內容，使用第一行。

```powershell
python -B tools/sync_chapter_two_guide.py --check
python -B tools/audit_assets.py
python -B "$folder/check_audio.py"
python -B tests/test_story_progression.py --score
python -B tests/test_data_integrity.py
python -B tools/verify_route_guide.py "$folder" --matrix
python -B tools/verify_chapter_two_guide.py "$folder"
```

修改劇情後若需要更新網頁，先修改操作序列和摘要斷言，重新匯出並執行第 1 節。在確認變更符合預期後，將新摘要複製至 `$folder/routes.json`，執行 `python -B tools/sync_chapter_two_guide.py`，再執行本節驗證。第一章網頁的角色台詞如有更動，使用 `tools/verify_route_guide.py` 的 `--refresh-lines`。若同步工具指出舊選項與新資料不一致，先找出目的地或文案改了哪一筆。

## 3　核對畫面與確認前的按鈕

先完成第 1 節的準備。下列測試會開啟已靜音的遊戲視窗。第一組擷取六種章末、鏡片、證據庫、地圖和案件摘要。第二組等到確認按鈕出現，擷取兩站在零次和八次時的畫面。原尺寸檔案寫到 `$work`，交付的[畫面摘錄](game/)另含整理用拼圖。

```powershell
$env:AUD_SHOTS = '1'
$env:AUD_ID = 'screens'
Copy-Item -LiteralPath "$folder/screens.json" -Destination "$work/screens-plans.json"
& $godot --windowed --audio-driver Dummy --resolution 1600x900 --rendering-method gl_compatibility --disable-vsync --main-pack "$game/NEON-MEMORIES.pck" --script "$work/replay.gd" --quit-after 240000
if ($LASTEXITCODE -ne 0) { throw 'Windowed replay failed' }
$env:AUD_ID = 'decision'
Copy-Item -LiteralPath "$folder/decision.gd.txt" -Destination "$work/decision.gd"
Copy-Item -LiteralPath "$folder/decision-plans.json" -Destination "$work/decision-plans.json"
& $godot --windowed --audio-driver Dummy --resolution 1600x900 --rendering-method gl_compatibility --disable-vsync --main-pack "$game/NEON-MEMORIES.pck" --script "$work/decision.gd" --quit-after 240000
if ($LASTEXITCODE -ne 0) { throw 'Handoff replay failed' }
$env:AUD_SHOTS = '0'
```

## 4　舊檔接續與 Windows 視窗

使用相同的獨立測試目錄，由 V0.27 產生五份存檔，再讓 V0.28 讀回。不要把這兩次測試指向玩家的資料夾。讀回時會先比對章節、位置、能量、侵蝕、持有物證、來源及重要決定，才執行後續操作。

```powershell
$older = 'docs/verification/V0.27/chapter-two'
$oldGame = 'C:/GameBuilds/NEON-MEMORIES-Windows-V0.27'
Copy-Item -LiteralPath "$older/replay.gd.txt" -Destination "$work/review_base.gd"
Copy-Item -LiteralPath "$older/routes.json" -Destination "$work/v27-routes.json"
Copy-Item -LiteralPath "$folder/upgrade.gd.txt" -Destination "$work/upgrade.gd"
$env:AUD_SHOTS = '0'
$env:BUILD_SAVES = '1'
& $godot --headless --audio-driver Dummy --main-pack "$oldGame/NEON-MEMORIES.pck" --script "$work/upgrade.gd" --quit-after 48000
if ($LASTEXITCODE -ne 0) { throw 'Saving failed' }
$env:BUILD_SAVES = '0'
& $godot --headless --audio-driver Dummy --main-pack "$game/NEON-MEMORIES.pck" --script "$work/upgrade.gd" --quit-after 48000
if ($LASTEXITCODE -ne 0) { throw 'Loading failed' }
& "$folder/check-window.ps1" -GameDirectory $game -Profile "$work/menu"
```

五份舊檔涵蓋轉介及交割的最後一次、卡片已讀但未追問、紙本對話中途、已完成章末。核對的是這五個切點。視窗檢查另外啟動解壓的執行檔，只向該測試程序送出正常關閉訊息，檢查選單、音樂資源載入、退出碼及警告。

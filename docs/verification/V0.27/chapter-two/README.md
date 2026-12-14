# 第二章〈記憶黑市〉全程檢查

[互動分析頁](chapter-two-review.html) · [六頁版 PDF](chapter-two-review.pdf) · [38 條測試路徑](routes.json) · [事件與選項明細](verification.json) · [執行結果](godot.log.txt)

本資料夾是 V0.27 的分析與驗證附件。建議和台詞試稿未套用至遊戲。互動頁可直接從專案目錄開啟，實物圖和背景沿用本專案 assets。單獨閱讀請使用 PDF。

## 核對基準

- 2026-12-14，Windows 試玩版 V0.27，Godot 4.6.1 stable。每局由新遊戲開始，使用實際 PCK、獨立測試資料及 Dummy 音訊，沒有更動玩家的存檔和音量。
- PCK 的 SHA-256 為 `35F2A13A5F7C7998348944283B1347638BB28DB6FEC51238E244DB893986AB1D`。測試基底 [test_playthrough.gd](../../../../tests/test_playthrough.gd) 的 SHA-256 為 `8F7651BE88B85567AC91DCD82B10D672DE0803F363F18C88407A9F1EB9A4A5D6`。
- 38 條路徑都到第三章前室。23 條繼續到結局與事務所的聯絡人尾聲，A 12 條、B 7 條、C 4 條。這是刻意挑選的案例分布，不能解讀成玩家比例。
- 觸發 8 處場景的 35 個調查入口、41 組第二章對話及 107 個選項。7 處入場對話加 34 組不同調查對話，下水道無入場對話，網咖兩種蛇女回應共用一組。每個選項按提示句、選項文字和跳轉目標比對，包括答錯、暫緩、重試。沒有窮舉所有順序。
- 12 個圖檔都能載入，各自為不同的透明 512 × 512 PNG。11 件有發放事件，出現 19 種「物證與首次來源」組合。重複取得同件物證只保留第一筆。另有七筆現場掃描定義，與證物數分開計算。
- 可選讀六張的費用共 120 能量，增加 18 侵蝕。對照組與實驗組都未跨過 30 侵蝕門檻。不能由此排除其他周目的狀態差異。
- 靜音視窗另執行兩條取圖路線，使用 1152 × 648。截圖只佐證畫面與實際曲目指派，沒有量測滑入滑出的幀時間或評估聽感。瀏覽器版面測試指分析頁，沒有在手機或網頁上跑遊戲，沒有進行真人盲測。
- [分析頁版面驗證](pagecheck.txt)涵蓋桌機及窄螢幕寬度、餘額模擬、物證搜尋和放大、八處場景、八項修改及每條實測紀錄。

[網咖初始地圖](screens/first-map.png) · [交接前調查](screens/last-choice.png) · [章末摘要](screens/case-summary.png) · [章末地圖](screens/case-map.png)

## 快速對照

| 想查的問題 | 直接開啟 |
|---|---|
| 沒進市場也被要求交代交易 | [轉介紙本到 A](chapter-two-review.html#run/A_paper) |
| 幽靈先答應接應，後來才初遇 | [保護後進市場](chapter-two-review.html#run/ghost_first)和[出賣後進市場](chapter-two-review.html#run/sold_early) |
| 最後一次讀取後仍能深入交接 | [轉介](chapter-two-review.html#run/clinic_last)和[交割](chapter-two-review.html#run/market_last) |
| 只改具名查表是否會改變 A | [公開欄位](chapter-two-review.html#run/no_badge)和[具名查表](chapter-two-review.html#run/named_only) |
| 同一批 11 件物證 | [對照](chapter-two-review.html#run/card_control)、[只配四組](chapter-two-review.html#run/pairs_only)、[只讀六張](chapter-two-review.html#run/reads_only)、[兩者都做](chapter-two-review.html#run/card_reads) |

只配對組只配本章四組。兩者都做的案例另配齊手上可配的第一章關係，因此要隔離配對的效果請用只配對組。從存讀之後到尾聲比較 26 個步驟，依序核對可用調查、實際選項、已得物證、行動紀錄、結局要求和角色台詞。只有屋頂顯示的侵蝕數值隨讀取改變。證據庫本身會多出相應的已讀內容和配對結論。

## 在 PowerShell 重跑

從專案根目錄用 PowerShell 7 執行以下指令。測試程式以文字附件保存，複製到獨立暫存資料夾後才交給 Godot。UI 選項透過原有按鈕與對話處理函式執行，掃描使用實際鏡片對準、選單及確認操作。基礎案例不直接寫入遊戲旗標。38 條皆檢查換章與持有證物，37 條另做章末存讀。visual_clinic 這條取圖路徑直接換章。

```powershell
$review = (Resolve-Path 'docs/verification/V0.27/chapter-two').Path
$engine = 'C:/Users/gary1/OneDrive/桌面/Godot_v4.6.1-stable_win64.exe/Godot_v4.6.1-stable_win64_console.exe'
$pack = 'C:/GameBuilds/NEON-MEMORIES-Windows-V0.27/NEON-MEMORIES.pck'
$old = @($env:APPDATA, $env:AUD_CH2, $env:AUD_ID, $env:AUD_SHOTS)
$work = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
try {
    $env:APPDATA = Join-Path $work 'profile'
    $env:AUD_CH2 = $work
    $env:AUD_ID = 'verified'
    $env:AUD_SHOTS = '0'
    New-Item -ItemType Directory $env:APPDATA -Force | Out-Null
    Copy-Item 'tests/test_playthrough.gd' $work
    Copy-Item "$review/replay.gd.txt" "$work/verified.gd"
    Copy-Item "$review/routes.json" "$work/verified-plans.json"
    & $engine --headless --audio-driver Dummy --main-pack $pack --script "$work/verified.gd" --quit-after 240000 *> "$work/verified.log"
    $status = $LASTEXITCODE
    Get-Content "$work/verified.log" -Encoding utf8
    if ($status -ne 0 -or (Select-String -LiteralPath "$work/verified.log" -Pattern 'ERROR|WARNING')) { throw '請檢查上方記錄' }
    $data = Get-Content "$work/verified-results.json" -Raw -Encoding utf8 | ConvertFrom-Json -AsHashtable
    if ($data.Count -ne 38 -or ($data.Values | Where-Object { -not $_.complete })) { throw '路徑沒有全部完成' }
    "完整逐步資料位於 $work"
} finally {
    $env:APPDATA, $env:AUD_CH2, $env:AUD_ID, $env:AUD_SHOTS = $old
}
```

逐步資料的 `steps` 記錄當下出現的文字與可用調查。選項的原始文字、跳轉目標與入口 ID 位於 `history`。重跑產生逐步資料，不會覆寫這份檢查頁。

## 主要程式位置

| 檢查內容 | 位置 |
|---|---|
| 地圖、事件、先決條件 | [case_data.gd](../../../../scripts/data/case_data.gd) 第 291–472 行 |
| 轉介、交割與選項 | [dialogue_data.gd](../../../../scripts/data/dialogue_data.gd) 第 457–928 行 |
| 開場、趙明、交易、網咖收束 | 同檔第 1963–2486 行 |
| 實際署名、核驗、幽靈和尾聲 | 同檔第 2843–2899、2993–3340、3374–3469 行 |
| 換章與結局 | [game_manager.gd](../../../../scripts/core/game_manager.gd) 第 244–256、309–345、565–639、796–802 行 |
| 證物來源、額度與已讀 | 同檔第 174–190、437–470 行及 [evidence_archive.gd](../../../../scripts/ui/evidence_archive.gd) 第 50–92 行 |
| 十二件物證及配對 | [evidence_data.gd](../../../../scripts/data/evidence_data.gd) 第 21–22、212–278 行及 [evidence_board.gd](../../../../scripts/gameplay/evidence_board.gd) 第 42–69、375–384、439–447 行 |
| 鏡片內文字和地圖 | [location_base.gd](../../../../scripts/ui/location_base.gd) 第 83–108、164–205、1083–1174 行及 [clue_marker.gd](../../../../scripts/ui/clue_marker.gd) 第 4–8 行 |
| 場景和對話配樂 | [audio_manager.gd](../../../../scripts/core/audio_manager.gd) 第 93–144 行及 [dialogue_system.gd](../../../../scripts/gameplay/dialogue_system.gd) 第 209–214 行 |

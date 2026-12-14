# NEON MEMORIES

目前開發版本為 **V0.28**。完整解壓 [Windows 試玩包](file:///C:/GameBuilds/NEON-MEMORIES-Windows-V0.28.zip) 後執行 `NEON-MEMORIES.exe`。

**第二章攻略含劇透**　[記憶黑市路線圖](docs/chapter-two-routes.html) · [試排交接與剩餘能量](docs/chapter-two-routes.html#plan) · [兩局對照](docs/chapter-two-routes.html#runs) · [物證和追問](docs/chapter-two-routes.html#evidence) · [單檔離線網頁](docs/verification/V0.28/chapter-two-offline.html) · [改動與驗證](docs/V0.28.md)

第二章從網咖出發，沿下水道到倉庫也能取得必要物證。交接前可在網咖換路，紙本交接不用鷹眼。轉介與交割只會完成一邊，送出前會提示代價。按 I 可看物證的第一筆與補充來源。按 Tab 配對或選讀後，回地圖查看還能去找誰。從第一章試排頁可帶著副本選擇和剩餘次數前往第二章試排，兩頁都不會變更遊戲存檔。

**第一章攻略含劇透**　[互動路線圖](docs/chapter-one-routes.html) · [試排本局的 8 次鷹眼](docs/chapter-one-routes.html#plan) · [三條實走路線](docs/chapter-one-routes.html#runs) · [單檔離線網頁](docs/verification/V0.28/chapter-one-offline.html) · [九頁 PDF](docs/verification/V0.28/chapter-one-routes.pdf)

[物證與結局](docs/chapter-one-routes.html#traces) · [23 件圖文核對表](docs/verification/V0.27/chapter-one-evidence-audit.html) · [四條追查的玩法與驗證](docs/V0.27.md)。第一章有 23 張獨立物證圖、16 組配對。按 Tab 配對後回現場追問，案件摘要會提示還缺的步驟。窗口存根、工號代辦、回放停鍵和第三席都能延續至第二章。

[人物選擇、跨章回應與測試紀錄](docs/V0.26.md)整理了蛇女的作保、阿傑的副本、浩然的答覆，以及不同周目對三個結局的影響。

第一章可保留全部 8 次鷹眼額度通關。開啟鷹眼，用中央小圈找床邊的播放器，對準後免費檢查。按 `Tab` 開啟證據板，想找方向可按「配對提示」。只會排列已持有的兩張卡，選取配對與回看免費。第一次付費讀取會先顯示用途和代價。

到工作室整理線索時，可以寫下想問浩然的一句話，換章前還能改寫。選讀晶片後，記得回酒吧問簽章。按 `I` 查證據來源與配對結論，打開案件摘要查看尚可追問的事。

按 `E` 開啟鷹眼，用滑鼠或拖曳鏡片搜索場景。全案共用 8 次首次讀取，剩餘能量隨存檔保存。按 `I` 可跨章查閱證物與掃描紀錄，按 `C` 可查看凱的義眼能量與侵蝕程度。

第三章可先救人或先保存證據。可以主動對質蕭博士、從設備核對隔離報告、安排幽靈的一次協助，或停用企業資格後自行查證。

賽博龐克黑色偵探冒險遊戲 / Cyberpunk Noir Detective Adventure

## 遊戲簡介

2087年，九龍延伸區。你是凱·川崎，前正和科技安全調查員，現為落魄私家偵探。一樁失蹤案將你捲入記憶交易、企業陰謀與身份危機的漩渦中。

## 特色

- **指向點擊冒險 + 視覺小說混合玩法**
- **鷹眼義體掃描系統** — 四色能量條、12 處耗能掃描與 29 項證據補充讀取
- **證據板推理系統** — 查看來源、手動配對、回顧推論與待查部分
- **選擇與後果** — 黑市交易、幽靈身分與家人照護影響後續
- **三章劇情 + 三個結局分支**
- **跨三章的案件證據與私人記憶** — 保留來源，交叉核對
- **22 個章節地點**
- **桌面執行與手機版面** — 實體手機與網頁正式匯出仍待驗證

## 技術

- **引擎**: Godot 4 (GDScript)
- **基準解析度**: 1280x720 (自適應縮放)
- **平台**: Windows / macOS / Linux / Android / iOS / HTML5

## 啟動方法

### 使用 Godot Editor

1. 安裝 Godot 4.6+。
2. 開啟 Godot，選擇 Import / 匯入專案。
3. 選取本專案的 `project.godot`。
4. 進入 Editor 後按 `F5` 執行遊戲。

### Windows PowerShell

使用本機指定的 Godot 4.6.1 console 版本啟動專案：

```powershell
cd C:\Projects\cyberpunk-gaming
& 'C:\Users\gary1\OneDrive\桌面\Godot_v4.6.1-stable_win64.exe\Godot_v4.6.1-stable_win64_console.exe' --path .
```

以下指令會靜音載入專案，隨即退出。

```powershell
cd C:\Projects\cyberpunk-gaming
& 'C:\Users\gary1\OneDrive\桌面\Godot_v4.6.1-stable_win64.exe\Godot_v4.6.1-stable_win64_console.exe' --headless --audio-driver Dummy --path . --quit
```

下列指令可單獨檢查偵探辦公室場景能否載入。

```powershell
cd C:\Projects\cyberpunk-gaming
& 'C:\Users\gary1\OneDrive\桌面\Godot_v4.6.1-stable_win64.exe\Godot_v4.6.1-stable_win64_console.exe' --headless --audio-driver Dummy --path . --scene res://scenes/locations/chapter1/detective_office.tscn --quit-after 2
```

## 測試

在專案根目錄執行資料、專案結構與遊戲測試。GitHub Actions 的 `bash tests/run_tests.sh` 也會執行這套檢查。

```powershell
python -B tests\test_data_integrity.py
```

可用 `$env:GODOT_BIN` 指定 Godot console 執行檔。找不到引擎時，本機會顯示略過哪些項目，GitHub Actions 則會判定失敗。測試產生的本機截圖和報告放在 `docs/verification/local/`，Git 會忽略這個目錄。要留下交付紀錄時，再把需要的結果放進對應的版本目錄。

自由調查測試從新遊戲執行三入口 × 兩種目標順序 × 三結局的 18 組通關，保留原有七條支線路徑與舊存檔檢查。真人遊玩時間與實體手機不在自動通關驗證範圍。

## 章節推進

- 行動點不足時，打開地圖選「休整」恢復行動點，調查進度會保留。
- 完成第一章推理後回到收束對話；第二章新遊戲須完成一條路線交接、倉庫調查與證據核對，地圖才會出現下一章按鈕。舊存檔不強制補做新增事件。
- 第三章屋頂會列出三個結局尚缺的調查。先救出浩然並取得核心證據，再選擇公開、交易或記憶恢復；結局播放完才會解鎖辦公室尾聲。
- 第三章完成走廊核對後，可自由安排搜尋、隔離報告、撤離出口、原件保管鏈與主動對質。核對錯誤可重試；停用資格不抹除使用紀錄，幽靈協助一經確認不能重新分派。
- 對話中可從暫停選單存檔。讀檔會接續當前內容。轉場完成後再操作選單。

[三章流程與結局的早期驗證](docs/story_completion_2026_09_08.md)保留原先的測試範圍。

## 其他檢查

資料完整性測試會比對網頁與遊戲裡的證物、付費讀取及配對。若要驗證實際網頁操作，需在本機安裝 Python Playwright、PyMuPDF 和 Chrome。以下指令會另存內嵌圖片的單檔網頁、PDF 與檢查畫面。

```powershell
python -B tools\verify_route_guide.py --matrix docs\verification\local\guide
python -B tools\sync_chapter_two_guide.py --check
python -B tools\verify_chapter_two_guide.py docs\verification\local\guide
```

第一章對照頁要重新擷取倉庫日記、辦公室或結局台詞時，在第一行指令加上 `--refresh-lines`。第二章物證與選項由同步程式讀取遊戲資料。若變更選項、順序或目的地，先依[重跑說明](docs/verification/V0.28/README.md)更新實走資料，再執行不帶 `--check` 的同步指令。

以下指令會顯示劇情進度檢查分數。

```powershell
python tests\test_story_progression.py --score
```

## 專案結構

```
project.godot          # Godot 專案設定
scripts/core/          # 核心系統（遊戲管理、場景切換、存檔、輸入）
scripts/gameplay/      # 遊戲機制（對話、證據板、鷹眼）
scripts/data/          # 遊戲數據（對話、證據、角色、案件）
scripts/ui/            # UI 腳本（主選單、場景基礎）
scenes/                # 場景文件
assets/shaders/        # 鷹眼鏡片與掃描線效果
```

## 素材保存與重構驗證

- 現行檔案清單：[`assets/asset_manifest.json`](assets/asset_manifest.json)。圖片原始生成與處理後來源放在 `assets/generated/`，遊戲圖片放在 `assets/sprites/`；配樂原始 OGG 與授權放在 `assets/audio/bgm/`。
- 執行 `python tools/audit_assets.py` 核對來源指紋與路徑。短音效的來源與授權見 [CC0 授權說明](assets/audio/sfx/LICENSE.md)。
- [素材索引](docs/generated_asset_prompt_status.md)列出保留的圖片來源、提示詞和處理工具。只想試聽環境音時，執行 `python -B tools/prepare_audio.py --preview`。省略 `--preview` 會重製八個正式音檔及清單，詳見[音訊製作說明](docs/V0.8.md)。
- 共用圖片載入器支援匯入資源及尚未匯入的 PNG；PCK 回歸包含沒有原始 PNG／OGG 的封裝情況。
- [素材保存與重構](docs/asset_storage_refactor_2026_09_08.md) · [舊檔清理紀錄](docs/cleanup_completed_2026_09_08.md)

## 版本紀錄

- 跨章追查與角色選擇　[V0.28](docs/V0.28.md) · [V0.27](docs/V0.27.md) · [V0.26](docs/V0.26.md) · [V0.25](docs/V0.25.md) · [V0.24](docs/V0.24.md) · [V0.23](docs/V0.23.md)
- 鷹眼鏡片與搜索提示　[V0.22](docs/V0.22.md) · [V0.21](docs/V0.21.md) · [V0.20](docs/V0.20.md) · [V0.19](docs/V0.19.md) · [V0.18](docs/V0.18.md)
- 證據庫、調查額度與配樂　[V0.17](docs/V0.17.md) · [V0.16](docs/V0.16.md) · [V0.15](docs/V0.15.md) · [V0.14](docs/V0.14.md) · [V0.13](docs/V0.13.md) · [V0.12](docs/V0.12.md)
- 操作、狀態與教學　[V0.11](docs/V0.11.md) · [V0.10](docs/V0.10.md) · [V0.9](docs/V0.9.md) · [V0.8](docs/V0.8.md) · [V0.7](docs/V0.7.md) · [V0.6](docs/V0.6.md)
- 存讀檔、對質與結局　[V0.5](docs/V0.5.md) · [V0.4](docs/V0.4.md) · [V0.3](docs/V0.3.md) · [V0.2](docs/V0.2.md) · [第二章交接紀錄](docs/chapter_branches_completed_2026_09_09.md)

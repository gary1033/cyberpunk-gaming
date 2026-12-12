# NEON MEMORIES

目前開發版本為 **V0.23**。[第一章證物追問與章末推理](docs/V0.23.md)。[第一章路線圖與證物索引（含劇透）](docs/chapter-one-routes.html)。[鷹眼小圈與外框提示](docs/V0.22.md)。[證物沿鏡片邊緣顯現](docs/V0.21.md)。[鷹眼搜索與對焦動畫](docs/V0.20.md)。[鷹眼鏡片減淡](docs/V0.19.md)。按 E 開啟鷹眼，移動滑鼠或拖曳鏡片搜索場景；鏡片掃到的證物才會顯現。[局部鷹眼](docs/V0.18.md)。[蛇女初見、章末推理與證物來源](docs/V0.17.md)。探索按 I 或在證據板開啟證據庫，可搜尋持有物與已保存的掃描，換章後繼續查閱。[跨章證據庫](docs/V0.16.md)。全案共 8 次鷹眼查證機會，剩餘能量隨存檔保存。[V0.15 周目調查與紙本路線](docs/V0.15.md)。第一章採用偵探辦公室、公寓生日回憶與酒吧後室的初版配樂。[V0.14 配樂與播放時機](docs/V0.14.md)。公寓播放器、東區配電箱、酒吧查證與快捷鍵詳見 [V0.13 紀錄](docs/V0.13.md)。第一章深淵酒吧可以在吧台找到收據、掃出交易時間，再向阿傑核對。詳見 [V0.12 紀錄](docs/V0.12.md)。Esc 暫停與對話中存讀檔、對話留白、平滑音量、新版狀態卡片見 [V0.11 紀錄](docs/V0.11.md)。凱的狀態頁、來源與異常紀錄、美玲與阿傑的侵蝕反應見 [V0.10 紀錄](docs/V0.10.md)。探索可按 C／凱的狀態，對話可按「狀態／紀錄」；只顯示義眼能量與侵蝕兩條量表。開場整理、情境式教學、首次掃描確認、操作說明排版與桌面退出按鈕見 [V0.9 紀錄](docs/V0.9.md)。證據配對維持不限次數；Windows V0.10 試玩包已匯出並驗證啟動。環境聲、侵蝕提示與結局音樂見 [V0.8 紀錄](docs/V0.8.md)，[音訊試聽](docs/audio/V0.8/index.html)。加入證據查法、侵蝕對話與結局差異，見 [V0.7 紀錄](docs/V0.7.md)。新增可跳過、重看的五頁新手教學，見 [V0.6 紀錄](docs/V0.6.md)。三格手動存檔、調查前自動檔、跨章委託與正常關閉修正見 [V0.5 紀錄](docs/V0.5.md)。V0.4 已加入凱的維護責任追問、選擇即時回應、對話回看與閱讀設定、B／C 結局 CG，以及音效與休整改善。[V0.4 製作與驗證紀錄](docs/V0.4.md)。

Windows 試玩包為 [NEON-MEMORIES-Windows-V0.23.zip](file:///C:/GameBuilds/NEON-MEMORIES-Windows-V0.23.zip)，解壓後執行 `NEON-MEMORIES.exe`。

第三章可先救人或先保存證據：主動對質蕭博士、從設備核對隔離報告、安排幽靈的一次協助，或停用企業資格後自行查證。原件、救援與三結局條件保留。[V0.2 製作與驗證紀錄](docs/V0.2.md)。

第二章已加入醫療／市場兩條調查線、六個事件與換路機制，並保留舊存檔進度。[最新製作紀錄](docs/chapter_branches_completed_2026_09_09.md)。

賽博龐克黑色偵探冒險遊戲 / Cyberpunk Noir Detective Adventure

## 遊戲簡介

2087年，九龍延伸區。你是凱·川崎，前正和科技安全調查員，現為落魄私家偵探。一樁失蹤案將你捲入記憶交易、企業陰謀與身份危機的漩渦中。

## 特色

- **指向點擊冒險 + 視覺小說混合玩法**
- **鷹眼義體掃描系統** — 四色能量條、12 處耗能掃描與 29 項證據補充讀取
- **證據板推理系統** — 連接證據推導真相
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

只檢查專案能否載入並立刻退出：

```powershell
cd C:\Projects\cyberpunk-gaming
& 'C:\Users\gary1\OneDrive\桌面\Godot_v4.6.1-stable_win64.exe\Godot_v4.6.1-stable_win64_console.exe' --headless --path . --quit
```

直接載入單一地點場景做 smoke test：

```powershell
cd C:\Projects\cyberpunk-gaming
& 'C:\Users\gary1\OneDrive\桌面\Godot_v4.6.1-stable_win64.exe\Godot_v4.6.1-stable_win64_console.exe' --headless --path . --scene res://scenes/locations/chapter1/detective_office.tscn --quit-after 2
```

## 測試

資料完整性檢查：

```powershell
python tests\test_data_integrity.py
```

找到 Godot 時，這個指令也會從新遊戲各走完三個結局，檢查章節轉場、結局先決條件及存讀檔。可用 `$env:GODOT_BIN` 指定 Godot console 執行檔；沒有找到引擎時會明確顯示通關測試被略過。

自由調查測試從新遊戲執行三入口 × 兩種目標順序 × 三結局的 18 組通關，保留原有七條支線路徑與舊存檔檢查。真人遊玩時間與實體手機不在自動通關驗證範圍。

## 章節推進

- 行動點不足時，打開地圖選「休整」恢復行動點，調查進度會保留。
- 完成第一章推理後回到收束對話；第二章新遊戲須完成一條路線交接、倉庫調查與證據核對，地圖才會出現下一章按鈕。舊存檔不強制補做新增事件。
- 第三章屋頂會列出三個結局尚缺的調查。先救出浩然並取得核心證據，再選擇公開、交易或記憶恢復；結局播放完才會解鎖辦公室尾聲。
- 第三章完成走廊核對後，可自由安排搜尋、隔離報告、撤離出口、原件保管鏈與主動對質。核對錯誤可重試；停用資格不抹除使用紀錄，幽靈協助一經確認不能重新分派。
- 請在對話與轉場結束後存檔。

本輪改動與驗證：[三章流程與結局完成紀錄](docs/story_completion_2026_09_08.md)。

## 其他檢查

劇情進度覆蓋分：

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
assets/shaders/        # Shader 效果（雨、霓虹、掃描線）
```

## 素材保存與重構驗證

- 現行檔案清單：[`assets/asset_manifest.json`](assets/asset_manifest.json)。圖片原始生成與處理後來源放在 `assets/generated/`，遊戲圖片放在 `assets/sprites/`；配樂原始 OGG 與授權放在 `assets/audio/bgm/`。
- 核對所有來源指紋與路徑：`python tools/audit_assets.py`。V0.4 已補齊四個短音效缺口，另加入證據、掃描與交接提示；來源與 CC0 授權見 `assets/audio/sfx/LICENSE.md`。
- 共用圖片載入器支援匯入資源及尚未匯入的 PNG；PCK 回歸包含沒有原始 PNG／OGG 的封裝情況。
- [保存與重構紀錄](docs/asset_storage_refactor_2026_09_08.md)；[清理完成紀錄](docs/cleanup_completed_2026_09_08.md)。426 個舊檔已移至 Windows 資源回收筒，可還原。

V0.5 新增三格存檔、覆寫確認、獨立調查前自動檔，以及第二章委託影響第三章原件查法；修正正常關閉的音訊釋放，詳見 [V0.5 紀錄](docs/V0.5.md)。

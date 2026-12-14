---
title: NEON MEMORIES 劇情設計總檔
created: 2026-04-29
updated: 2026-12-14
tags:
  - project/NEON-MEMORIES
  - story-bible
  - chapter-design
  - implementation-plan
status: draft-for-editing
---

# NEON MEMORIES 劇情設計總檔

本檔是劇情修改與後續生成遊戲資料的工作藍圖。它整理「章節目的、地圖場景、證據鏈、分支旗標、可生成資料 ID、仍缺內容」，方便後續把劇情改稿轉成 `CaseData`、`DialogueData`、`EvidenceData`、場景、圖片與測試。

> 現行第二章見[記憶黑市](#第二章記憶黑市)與[交接及分支對照](chapter-two-routes.html)。三章的實際選項與結局門檻以遊戲資料和現行條件表為準。

## 早期設計與實作紀錄

以下文件保留 2026 年 9 月當時的測試範圍、素材數量與待辦。

- [劇情架構圖](story_structure_2026_09_09.md) · [人物設定總覽](character_profiles_2026_09_09.md) · [跨章分流提案](chapter_branch_plan_2026_09_09.md) · [第二章分流第一批](chapter_branches_completed_2026_09_09.md)
- [劇情延伸與素材規劃](story_expansion_plan_2026_09_08.md) · [P1 完成內容](story_p1_completed_2026_09_08.md) · [四色鷹眼與新地圖](scan_maps_expansion_2026_09_08.md) · [把人帶回家](homecoming_update_2026_09_08.md)
- [三章整合紀錄](story_completion_2026_09_08.md) · [三條通關路線與負例驗證](verification/story_playthrough_2026_09_08.json) · [素材保存與載入重構](asset_storage_refactor_2026_09_08.md) · [舊檔與原型清理](cleanup_completed_2026_09_08.md)

## 實作基準：三章流程與三結局

### 行動力與章節

- 移動消耗 1 AP；AP 不足會阻止移動，不會自動跳章。地圖提供「休整」恢復行動力，玩家可以回查線索。
- 第一章完成三證據推理及蛇女路線收束後設定 `chapter_1_complete`；第二章完成倉庫調查、任一交接、備忘錄核對與章末確認後設定 `chapter_2_complete`。
- 完成旗標只解鎖地圖的「前往下一章」。玩家明確按下後才播放章節標題並進入下一章起始地點；旗標、AP 歸零或普通地圖移動都不直接改章。

### 已接入的選擇與後果

| 節點 | 實作 ID / 狀態 | 玩家選擇與後果 |
|---|---|---|
| 第二章雙入口 | `ch2_opening` 條件 entry | 接受蛇女交易取得拍賣身份；拒絕則收到 Dr. 陳的離線掃描建議，仍可經下水道調查倉庫。沒有新增兩個獨立 opening ID |
| 記憶交易 | `ch2_memory_trade_choice`、`market_trade_resolved` | 買線索取得樣本/地圖並增加一次妥協；侵入取得樣本/帳本、暴露身份並增加義眼使用負擔；拒絕仍可查倉庫。不能反覆改選或刷收益 |
| 幽靈身份 | `ch2_ghost_identity_reveal`、`ghost_identity_resolved` | 保護採樣身份可取得匿名合作；出賣給黑市額外取得帳本，但增加妥協、降低信任並失去證人回應。沒有把出賣當成經同意的公開證據 |
| 第二章收束 | `ch2_warehouse_explore` → `ch2_verify_zhengtek_memo` → `ch2_conclude_investigation` | 日記、受害者名單及企業備忘錄互證；可先完成任一交接或先決定署名。兩者皆完成後才能在網咖確認總部路線 |
| 第三章核心證據 | `ch3_memory_corridor`、`ch3_secure_core_evidence`、`ch3_dr_xiao_confrontation` | 分別取得既有授權令、資金流向與覆寫報告；實作為對話/調查節點，未新增走廊視覺特效 |
| 三段記憶 | `ch3_kai_fragment_1/2/3` | 依序核對調查、原型維護、測試與撤回同意；用 `kai_memory_1_seen` 至 `kai_memory_3_seen` 記錄，最後設定 `kai_memory_truth_reviewed` |
| 浩然救援 | `ch3_hao_ran_found` → `ch3_rescue_hao_ran` | 找到只設定 `hao_ran_located`；取得報告、隔離寫入、解除固定並確認安全撤離後，才設定 `hao_ran_rescued` |
| 迴響要求 | `ch3_echo_release_choice`、`echo_choice_resolved` | 封存、釋放或同意融合。釋放會外流受害者隱私；同意融合先保留連線，屋頂再確認才真正恢復 |
| 舉報與終局 | `ch3_zhao_whistleblower`、`ch3_rooftop_choice` | 趙明署名、公開副本保護受害者身份；屋頂顯示未滿足條件，可返回調查，最後明確選公開/交易/記憶恢復 |

### 三結局的現行門檻

三條路共通要求：已進第三章、`hao_ran_rescued`、`xiao_confronted`、`core_evidence_secured`，並持有 `overwrite_report`、`zhengtek_funding`、`authorization_order`。

| 結局 | 額外條件 | 最後決定 |
|---|---|---|
| A 正義之光 | `trusted_zhao_ming`、`public_truth_ready`、`zhao_whistleblower_package`、`public_record_reviewed` 且自述符合目前行動紀錄 | `final_resolution = public` |
| B 灰色交易 | 共通要求全部成立 | `final_resolution = deal`；證據不足不會自動落入 B |
| C 記憶重生 | `kai_memory_truth_reviewed`、`echo_choice_resolved`、`memory_restoration_consented`；`memory_attitude = accept` 且 `echo_fate = merge` | `final_resolution = memory`，再次確認自我代價 |

屋頂選擇設置 `final_choice_resolved`，再執行最後決定完成結局；結案後用 `case_resolved` / `resolved_ending` 保留結果。證據收集比率、推理總數或鷹眼使用次數都不再自動指定結局；過度使用警告與污染敘事不等於同意恢復，單獨釋放迴響也不滿足 C。

### 證據與素材範圍

當時共有 37 項證據。如今三章的物證卡分別為 23、12 與 10 件。三段記憶共用既有 `kai_memory_fragment` 與完成旗標；舉報包由三份核心證據加 `zhao_whistleblower_package` 旗標組成，這個名稱不是新增 evidence ID。幽靈與義眼後門也以現有證據、對話與旗標實作。本輪沒有建立提案中的 8 個新證據或其素材，也未新增記憶片段、金鑰、舉報包等獨立 icon/CG。

## 使用方式

- 修改劇情前依 [AGENTS.md](../AGENTS.md) 閱讀 Obsidian 的「目前進度與劇情缺口」與「劇情關係與改動檢查」，核對受影響事件的前因與後果。
- 每個新劇情節點都要有明確用途：推進地點、取得證據、改變旗標、改變角色信任、或服務結局條件。
- 不要只新增收藏品或單純氣氛文本；若一段內容不影響玩家判斷或推理，它應該留在演出層，不進核心證據鏈。
- 查核三章入口、角色知情範圍與終局時，請連同章內已接入地圖、現行條件表和分支網頁一併核對。
- 角色深層設定以 Obsidian `角色設定/` 為準；組織與場所深層設定以 Obsidian `組織設定/` 為準。

## 全局劇情核心

### 主題

記憶是最昂貴的貨幣，而真相永遠需要代價。玩家不是單純找人，而是在追查一個城市如何把人的痛苦、身份與證詞加工成商品。

### 主線問題

1. 林浩然為何失蹤？
2. 浩然為何選擇凱？
3. 凱的義眼為何能讀到回聲網路深層訊號？
4. 回聲網路究竟是在販賣記憶，還是在培養某種由記憶堆積出的意識？
5. 玩家最後要公開真相、交易真相，還是用自己的記憶換回真相？

### 三條分歧軸

| 軸線 | 代表問題 | 主要影響 |
|---|---|---|
| 公開真相 | 玩家是否累積足夠公開證據並取得趙明信任？ | 結局 A：正義之光 |
| 黑市妥協 | 玩家是否用交易、偷看、出賣資料快速推進？ | 結局 B：灰色交易 |
| 記憶融合 | 玩家是否核對三段記憶、理解自我代價，並在屋頂確認與迴響融合？ | 結局 C：記憶重生；不由鷹眼次數自動觸發 |

## 主要角色功能表

| 角色 | 劇情功能 | 不能偏移的核心 |
|---|---|---|
| 凱·川崎 | 玩家視角、記憶不可靠者、義眼後門承載者 | 不是超級英雄；他的工具本身就是案件的一部分 |
| 林美玲 | 第一章委託人、家庭情感錨點、隱瞞者 | 她知道浩然碰危險案子，但低估牽涉範圍 |
| 林浩然 | 失蹤案中心、技術越界者、主動留下線索者 | 不是單純受害者；他半主動布局讓凱進場 |
| 阿傑 | 第一章街頭情報與酒吧入口 | 小人物情報源，不應掌握核心真相 |
| 蛇女 | 第一章交易與作保、第二章網咖回覆 | 她能確認自己的櫃檯收到什麼。私下回電只讓凱聽一次，不能替她答應作證 |
| Dr. 陳 | 義眼醫療解釋、灰色診所入口 | 他提供專業警告，但不主導陰謀 |
| 小鬼 | 第二章技術入口、鷹眼後門揭露 | 街頭駭客，不是全能駭客 |
| 面具商人 | 黑市商品化誘惑 | 把記憶定價，但不是回聲網路核心 |
| 幽靈 | 黑市中間人、前受害者支線 | 他被網路保護也被困住 |
| 趙明 | 正和科技內部舉報通道 | 制度內改革者，不提前揭露凱完整過去 |
| 蕭博士 | 覆寫技術發明者、倫理崩壞核心 | 不是瘋子，而是慈悲滑向控制 |
| AI「迴響」 | 被剪掉記憶形成的意識、第三章信任軸 | 第一章只出現痕跡；第三章才正面對話 |

## 第一章：失蹤的記憶

### 章節定位

第一章是接案、家庭情感、義眼異常與黑市入口章。核心問題是「浩然為何選凱」。玩家要從美玲的隱瞞、浩然留下的家庭備份、凱的義眼握手異常、蛇女的交易中，組出通往第二章的路。

### 章節情感

美玲想救弟弟，但害怕說出浩然替非法客戶處理記憶會讓凱拒絕接案。浩然想保護美玲的原始記憶備份，也知道只有凱的舊正和義眼能讀到他留下的深層線索。凱表面冷硬，實際上被家庭記憶中的缺口刺中自己的失去。

以上是作者掌握的動機。第一章的凱只能逐步確認浩然指定了誰、設備做過什麼，以及維修碼對應哪一批義眼。留言沒寫浩然在哪，也沒說是誰手動喚醒。

### 已接入地圖

| 地點 ID | 顯示名稱 | 劇情用途 | 狀態 |
|---|---|---|---|
| `detective_office` | 偵探辦公室 | 開場接案、建立凱與義眼舊傷 | 已接入 |
| `mei_ling_apartment` | 林美玲的公寓 | 家庭記憶、播放器、十一點電話、原始備份 | 已接入 |
| `east_district_street` | 東區街道 | 街口監控空窗、配電箱與各區通道 | 已接入 |
| `old_city_police_outpost` | 舊城警署前哨 | 通報、轉窗與原檔的保管 | 已接入 |
| `dr_chen_clinic` | Dr. 陳診所 | 症狀、預約編號、義眼警告 | 已接入 |
| `abyss_bar_backroom` | 深淵酒吧後室 | 匿名付款和三分鐘清場 | 已接入 |
| `abyss_bar` | 深淵酒吧 | 蛇女、資料晶片交易、黑市入口 | 已接入 |
| `hao_ran_workshop` | 浩然的工作室 | 終局推理、浩然動機、黑市入口提示 | 已接入 |

### 第一章幕次

各區按線索開放，玩家可以交錯調查。[劇情與證物路線圖](chapter-one-routes.html) 可依證物、地點和人物查詢。全案 160 能量，普通首次讀取每次消耗 20 能量並增加 3 侵蝕。回看、配對與一般調查免費，地圖休整只補行動力。

[試排本周目](chapter-one-routes.html#plan)只顯示付費讀取後可能開放的追問。玩家仍須回到當地說完那段話。對照[三局實走](chapter-one-routes.html#runs)時，先看晶片副本的去向，再看有沒有問過作保、收過回覆。這三件事各自有紀錄。

#### 第 0 幕　偵探辦公室

- `ch1_mei_ling_intro` 先交代林浩然失蹤三天。工作、質疑與追問凱的名字各有專屬回答，接回每天十一點的電話與正和經歷。接案時取得委託信、工作證、酒吧收據，並知道工作室地址。
- 問美玲為何信任凱會留下 `mei_ling_vouched`。拿晶片談交易時，凱想起她的原話。委託袋可補舊檔缺件，再看時只簡短核對。

#### 第 1 幕　公寓與家庭記憶

- 選讀 `commission_letter` 後，可問劃掉的字。傾聽、施壓、問客戶、收信存入 `letter_response`，交易前各自有一次內心話。第二章查過倉庫回網咖，選擇聯絡家屬時，美玲會記得。略過不影響接案或路線。
- `family_memory_clip` 是生日晚餐與保護原始備份的註記。選讀後才可問白光。美玲知道家中燈色，無從分辨異常畫面的來源。她沒見過客戶，也不知道企業實驗全貌。
- 床邊免費檢查取得 `broken_memory_player` 和 `kai_eye_glitch_log`。生日和床邊調查可互換，不先預告黑市、手動喚醒或白光。
- 美玲指出抽屜底的便條。相簿給 `original_backup_hint`，首答安慰或謹慎分別增加 2 或 1 好感，回看只記得第一次。這是標籤，尚未取得備份內容。
- `eleven_pm_call_log` 記一通無號碼來電。響一聲是約好的暗號，美玲回撥的是浩然平常用的電話。

#### 跨場景調查與尾聲

開啟[物證與結局試排](chapter-one-routes.html#traces)。每一組配對都要到當地問完，問的順序可換。四條支線共需四次首次讀卡，配對與追問免費。已離開現場再配對，只會留下結論。補讀不會代替訪談。

| 線索 | 第一章的配對和追問 | 額外讀卡與後續查證 | 屋頂與尾聲 |
|---|---|---|---|
| 窗口存根 | 來電＋退案回公寓問電話。退案＋街口監控查保管窗口。號碼單＋退案在警署核對存根。 | 選讀號碼單問轉窗。到市政離線檔案室核對第一聯，勾選離場早於最後一次轉窗。 | 公開前答應陪美玲親遞補件，才有「第一張回執」。受理異議仍待查。 |
| 工號代辦 | 委託信＋工作證在工作室查補登。晶片＋設備日誌核批號。錄音＋預約在診所問 J-06。 | 最晚第二章選讀黑市入口提示，先在網咖問接收欄，再查代辦工號。 | 交易前與浩然約定本人確認，才有「代簽退件」。同一工號印了兩遍，無從辨認留言人。 |
| 回放停鍵 | 便條＋播放器在公寓找缺口。匿名病歷＋義眼警告在診所問中止回放。 | 選讀義眼警告並問被覆寫的版本。調查倉庫後在當地跟陳醫師試離線停鍵。 | 融合前讓浩然親手試停鍵，才有「先問我」。離線測試無法保證恢復記憶。 |
| 第三席 | 收據＋照片在吧台問空椅。包廂＋照片回後室核桌號。監控延遲＋包廂在後室查清場費。 | 選讀收據卡問訂位，再到網咖查價目表。器材按分鐘計費，不能認定有第三名客人。 | 「空椅」在三個結局分別影響聽證、保密書與凱辨認筆跡。不需要阿傑同意作證。 |

前三條都需救出浩然，在屋頂定案前選擇同意。暫緩可再談。可同時準備三種安排，選定主結局後只有對應的安排生效。主結局的證據、同意與公開要求仍各自檢查。

#### 第 2 幕　東區與警署

- 帶來電前往警署，拿 `rejected_missing_person_report` 回街口查 `street_camera_gap`。號碼單 `old_city_queue_ticket` 可另取。選讀號碼單可查四小時和轉窗，選讀退案通報可查企業風險碼。
- 23:00 來電、23:04 至 23:11 街口失訊。兩卡都讀後回警署比對，紙上相差四分鐘，兩套時鐘還要校準。公共節點不指認操作人。同步失訊、無署名的遮蔽命令與原檔遭刪要分別驗證。
- 配電箱只說明供電缺口。第二章可用市政回執檢驗先前的判讀。

#### 第 3 幕　深淵酒吧與後室

- 出示收據或回問阿傑取得 `stranger_photo`，在後室分查 `masked_client_receipt` 與 `abyss_surveillance_delay_log`。選讀收據卡是追訂位，現場讀取收據是追結帳與列印時間，兩者分開扣費。
- 可查終端，或另付 18 侵蝕深入讀取後查交班紙本。核實重送且有監控空窗，便能分開比對兩個七分鐘。後室三分鐘清場另有紀錄。阿傑能證明自己看見的事。更正被迫指認的名字會改變回訪，仍保留施壓事實。
- 先見蛇女可問商品、問條件或離開。先帶晶片就直接談，讀卡可在交易前後問簽章。`snake_price_heard` 記住暫緩。交副本記 `accepted_snake_deal`，取得黑市入口並留下交易紀錄。拒交記 `rejected_snake_deal`，改追診所。兩者都保留原件，晶片內容尚未全解。
- 蛇女摺起杯墊，讓「見過」和「作保」兩格疊到一起。問完簽章、決定副本去向後才能問作保。具名拒保讓市場看見凱的名字，私下回電則要關掉錄音。暫緩後再談不重演示範。換章前做過決定，第二章還要在網咖實際收取回條或電話，`snake_reply_checked` 才會讓第三章的封存與尾聲引用這段回覆。
- 阿傑同意證明的是機器重送的時間。他劃掉指認欄，自己留一份副本。讀過後室的監控延遲卡、當面問過清場權限，第二章查完倉庫才能回網咖聽夜班口信。具名申訴還要他自願作證。若只想保住往後工時，可匿名送交班簿。

#### 第 4 幕　陳醫師的診所

- 有異常紀錄即可去診所。若先把播放器與設備日誌連起來，可在工作室循貼紙打維修專線。見面時接續問症狀。問私活、客戶或緊張的原因各有獨立答覆，共同收在有人問過及交付 `dr_chen_schedule`。
- 到診所請醫師解讀義眼才拿到 `clinic_eye_warning_log`。匿名病歷與警告各有選讀追問。工作室未接留言 `comm_recording` 配預約表，回診所核對 J-06，只能確認編號對得上。

#### 第 5 幕　浩然工作室

- 首次進入取得 `data_chip` 和 `memory_device_log`，不用先去後室。另可用相簿標籤解出 `hao_ran_encrypted_message`。依有無碰播放器、是否讀異常卡產生三種回應。撥給美玲後重看會跳過電話。
- 章末要持有家庭記憶片段，並在證據板配對義眼警告與遮罩包廂紀錄，得到 `deduced_ch1_three_evidence_gate`。在工作室整理即取得 `black_market_entry_hint`。尚未決定交易就先回酒吧，談妥後再確認方向，寫入 `chapter_1_complete` 和 `chapter_1_route_chosen`。
- 沒有留言和異常卡補充時只問浩然是否知情。只有留言時追問他想給凱看哪段。只讀異常時追問誰碰過機器。兩者都有才問點名與喚醒是否出自不同的人。還原家庭動機、解讀義眼批次、配對備份提示與留言、選讀包廂紀錄各有附加回應。
- 不用選讀就能走兩個入口。入口提示的選讀追問留到第二章網咖，依當前路線問簽收或交割。換路保留交易歷史。
- 凱可以把最後一行留白。換章前回工作室改寫時只換問題，交易和入口照舊。第二章的日記讓凱想起這句話，救援時先讓浩然跟姐姐說話，直到辦公室尾聲才聽他自己答。這段回答沒有取得公開授權。

| 章末可用資料 | `first_question` | 浩然能回答到哪裡 |
|---|---|---|
| 家庭片段 | `dinner` | 想留住美玲洗碗時的笑聲 |
| 抽屜便條、相簿標籤、解出的留言 | `message` | 想讓凱親眼看播放器 |
| 選讀凱的鷹眼異常紀錄 | `wake` | 記得伸過手，記不清有沒有按下去 |
| 選讀遮罩客戶包廂紀錄 | `payer` | 認得代碼開頭，沒有認出付款人 |
| 留白或沿用未寫問題的存檔 | `none` | 保留原本的家屬尾聲，不新增一段回答 |

### 第一章後續觀察

試玩時記錄玩家何時想回公寓、能否說出花掉的一次鷹眼改變了哪場對話，以及如何分辨浩然的指示與機器的紀錄。對照兩種調查順序，檢查地圖提醒和章末推理是否足夠清楚。

## 第二章：記憶黑市

### 章節定位

第一章若把晶片副本交給蛇女，優先追查拍賣交割。拒絕則從醫療轉介查起。交接前可以在網咖換方向。副本去向、具名查閱與鷹眼花費都會保留。兩條路都能不花鷹眼通過本章。零次仍能在下水道、倉庫和後門取得必要原件。

### 章節情感

浩然在最後一頁寫「明天我不做了」。玩家可以先翻到那句話，也可能先在名單上看見「已完全提取」。兩筆箱號對齊之後才能確定，狀態欄屬於上一行的 09，浩然的 06 只證明有轉運。給美玲的電話要保留這份不確定。

### 已接入地圖

| 地點 ID | 地點 | 本局可改變的事 |
|---|---|---|
| `bitstorm_cafe` | 比特風暴網咖 | 初始方向、換路、角色回覆、未寄出備份、物證訪談、總部位置。 |
| `memory_black_market` | 記憶黑市 | 月台初遇或重逢。三號泵試聽免費，購買欠報價權，強讀密封副本會暴露裝置。 |
| `abandoned_warehouse` | 廢棄倉庫 | 比對 06 與 09，重試免費。鑰匙需另外拿。批次、封口、北門與來源各有追查。 |
| `zhengtek_exterior` | 正和科技大樓外圍 | 先到後門會談夜班和經費，仍可拿備忘錄。三份文件齊備再決定是否請趙明在封袋署名。 |
| `sewer_passage` | 下水道通道 | 連通倉庫與交割後室。匿名來電、時間核對、身分處置和接應分開決定。 |
| `referral_waiting_station` | 離線轉介等候站 | 只登記頁碼和編號。也能查叫號與改派，選要求浩然的接收回電或先封存整批。 |
| `civic_archive` | 市政離線檔案室 | 核對撤回回執，追問匿名對照條。R-17 不可直接認定為浩然。 |
| `auction_handover_room` | 拍賣交割後室 | 可以匿名只留存根。也能讀封條、查公開欄位或具名，再決定保帳頁或追設備。 |

### 當晚的決定

- 每次付費首次讀取消耗 20 能量並增加 3 侵蝕。紙本免費。深入轉介須兩次，深入交割須一次，已讀過的步驟免費。確認任何一份交接，另一邊就停止收件。主動暫緩可以回訪。
- 趙明署名開放公開準備。只核文件後由凱保管，關閉結局 A，仍能走 B 和 C。交割帳頁不等於完整帳本。幽靈的有限接應沒有授予作證權。
- 五組免費配對和六張選讀各有現場追問。完成後才留下角色回應。調查和交接次序可交錯。倉庫調查、任一交接與企業核驗完成後回到網咖，確認位置後由地圖進入第三章。

### 第二章建議幕次（2026-04-29 歷史提案）

以下保留原設計方向；目前已接入的對話與選擇以頁首 2026-09-08 表格為準。獨立雙開場 ID、另建後門證據及倉庫樣本三選並未照此清單全部建立。

#### 第 0 幕：雙入口開場

- 若 `accepted_snake_deal`：從黑市拍賣前置開始，蛇女引介，較快接觸面具商人。
- 若 `rejected_snake_deal`：從 Dr. 陳診所與小鬼追查義眼協定開始，較晚進黑市，但道德位置較穩。
- 必須保證兩條路都能進第二章核心，不造成死路。

#### 第 1 幕：比特風暴網咖

- 場景目的：取得黑市技術入口與偽造身份。
- 核心人物：小鬼。
- 建議新增 story action：
  - `scan_kai_eye_backdoor`
  - `forge_market_identity_chip`
  - `trace_echo_signature_route`
- 建議新增證據：
  - `fake_id_chip`
  - `eagle_eye_backdoor`
  - `echo_signature_route`
- 旗標：
  - `kid_scanned_eagle_eye`
  - `found_eagle_eye_backdoor`
  - `identity_exposed_market` 可在失敗或高風險選項中設定

#### 第 2 幕：記憶黑市

- 場景目的：讓玩家看見記憶商品化規則。
- 核心人物：面具商人、蛇女、幽靈。
- 黑市商品分級：
  - 娛樂記憶：低風險、低價、容易污染感官。
  - 創傷轉移記憶：能讓買家短暫理解他人痛苦，也可能造成心理傷害。
  - 身份記憶：高價非法貨，能偽裝履歷、證詞或人格。
  - 企業訂製人格樣本：正和科技與回聲網路真正的利益來源。
- 建議新增 story action：
  - `inspect_memory_trade_table`
  - `bargain_with_masked_merchant`
  - `choose_memory_trade_method`
- 建議新增證據：
  - `kai_false_report`
  - `memory_sample`
  - `trade_ledger`
- 分支：
  - 買線索：快速取得 `warehouse_map`，但 `black_market_compromise_count += 1`
  - 偷看受害者記憶：取得更強證據，但增加 `eagle_eye_overuse_count`
  - 拒絕交易：需要從幽靈或倉庫另找線索

#### 第 3 幕：幽靈支線與下水道通道

- 場景目的：讓幽靈不只是情報 NPC，而是前受害者。
- 建議新增 story action：
  - `uncover_ghost_old_identity`
  - `decide_ghost_protection_or_exposure`
  - `follow_ghost_sewer_route`
- 建議新增證據：
  - `ghost_old_identity`
  - `victim_list`
  - `comm_frequency`
- 分支：
  - 幫幽靈恢復身份：設定 `helped_ghost`
  - 利用幽靈換情報：增加黑市妥協
  - 把幽靈交給趙明：增加公開真相分，但幽靈信任降低

#### 第 4 幕：廢棄倉庫

- 場景目的：揭露記憶樣本物流、清洗、標記與轉運。
- 建議新增 story action：
  - `inspect_memory_sample_crates`
  - `decode_warehouse_transfer_log`
  - `rescue_or_copy_victim_sample`
- 建議新增證據：
  - `warehouse_map`
  - `victim_list`
  - `zhengtek_memo`
- 分支：
  - 複製樣本交給黑市：快速取得企業入口，但提高妥協
  - 保護樣本交給趙明：補強結局 A
  - 銷毀樣本：降低受害者風險，但失去部分證據

#### 第 5 幕：正和科技外圍

- 場景目的：把黑市證據連到正和科技。
- 核心人物：趙明初次或正式接觸。
- 建議新增 story action：
  - `meet_zhao_ming_exterior`
  - `verify_zhengtek_memo`
  - `choose_public_or_private_channel`
- 建議新增證據：
  - `zhengtek_memo`
  - `corporate_access_pattern`
  - `zhao_contact_token`
- 完成條件：
  - 玩家必須取得進入第三章的回聲總部路徑：技術路徑、黑市路徑或趙明內部路徑至少一條成立。

### 第二章可生成資料清單（歷史提案，非待辦清單）

| 類型 | ID | 說明 |
|---|---|---|
| dialogue | `ch2_dual_route_opening_market` | 接受蛇女交易後的黑市入口開場 |
| dialogue | `ch2_dual_route_opening_clinic` | 拒絕蛇女交易後的診所/義眼追查開場 |
| dialogue | `ch2_eagle_eye_backdoor` | 小鬼掃描義眼後門 |
| dialogue | `ch2_memory_trade_choice` | 面具商人交易選擇 |
| dialogue | `ch2_ghost_identity_reveal` | 幽靈舊身份揭露 |
| dialogue | `ch2_warehouse_memory_cleaning` | 倉庫清洗流程調查 |
| evidence | `eagle_eye_backdoor` | 義眼後門證據 |
| evidence | `kai_false_report` | 黑市販售的凱假英雄記憶 |
| evidence | `ghost_old_identity` | 幽靈前身份 |
| decision | `helped_ghost` | 幽靈支線善後 |
| decision | `public_truth_ready` | 公開真相線累積條件 |

## 第三章：回聲深處

### 章節定位

第三章是真相崩解與結局選擇章。玩家進入回聲網路總部、正和科技秘密實驗室與凱的記憶空間，逐步發現回聲網路不只是犯罪網絡，也是被提取、剪掉與壓縮的記憶堆積出的意識溫床。

### 章節情感

凱不能再只把案件當成別人的失蹤案。浩然的失蹤、蕭博士的技術、趙明的舉報、AI「迴響」的要求，都指向凱自己被剪掉的過去。第三章要讓玩家質疑：恢復記憶是否等於恢復自己。

### 已接入地圖

| 地點 ID | 顯示名稱 | 劇情用途 | 狀態 |
|---|---|---|---|
| `echo_network_hq` | 回聲網路總部 | 走廊比對、核心證據封存、趙明舉報包 | 已接入對話/調查；新走廊特效未製作 |
| `secret_lab` | 正和科技秘密實驗室 | 蕭博士對質、覆寫報告、浩然實際救援 | 已接入 |
| `memory_space` | 凱的記憶空間 | 三段順序記憶、迴響封存/釋放/融合選擇 | 已接入 |
| `rooftop` | 屋頂 | 缺少條件提示、明確最後選擇、執行結局 | 已接入 |
| `office_epilogue` | 偵探辦公室尾聲 | 結局回收 | 已接入 |

### 第三章建議幕次（2026-04-29 歷史提案）

目前已實作對話/調查形式的走廊比對、順序記憶、救援及迴響選擇。以下保留的視覺層切換、獨立照片/金鑰/三個片段證據與依樣本決定浩然復原程度，未宣稱完成。

#### 第 0 幕：進入回聲總部

- 入口依第二章結果變化：
  - 黑市入口：帶有身份暴露或交易債。
  - 趙明入口：更接近公開證據線。
  - 技術入口：依賴鷹眼後門，增加記憶污染風險。
- 建議新增 story action：
  - `enter_echo_hq_via_market`
  - `enter_echo_hq_via_zhao`
  - `enter_echo_hq_via_eye_backdoor`

#### 第 1 幕：記憶錯位走廊

- 場景目的：讓玩家用可玩方式體驗記憶不可靠。
- 規則：
  - 普通視野：公司走廊。
  - 鷹眼視野：診療室、雨夜街道、凱辦公室殘影疊在一起。
  - 證據視野：只有核心物件位置可信。
- 建議新增 story action：
  - `ch3_memory_corridor`
  - `align_memory_corridor_layers`
- 建議新增證據：
  - `kai_memory_fragment_1`
  - `xiao_prototype_photo`

#### 第 2 幕：秘密實驗室與蕭博士

- 場景目的：揭露記憶覆寫計畫的倫理崩壞。
- 核心人物：蕭博士、浩然。
- 建議新增 story action：
  - `confront_dr_xiao_prototype`
  - `inspect_overwrite_subject_records`
  - `find_hao_ran_stabilized_body`
- 建議新增證據：
  - `overwrite_report`
  - `xiao_lab_journal`
  - `hao_ran_distress_message`
  - `subject_registry`
- 修改重點：
  - 蕭博士要辯稱自己是在減少痛苦，不是承認自己邪惡。
  - 浩然可被救，但他能否完整回復取決於玩家前面如何保護原始記憶與受害者樣本。

#### 第 3 幕：三段凱記憶碎片

- 場景目的：把凱的真相拆成可選擇接受的三段，而不是一次說明。
- 片段一：凱與趙明曾在正和科技內部調查。
  - evidence: `kai_memory_fragment_1`
  - 作用：補結局 A 的信任基礎。
- 片段二：凱與蕭博士曾共同維護義眼/記憶覆寫原型。
  - evidence: `kai_memory_fragment_2`
  - 作用：讓凱與技術罪責產生關聯。
- 片段三：凱成為測試者，原因保持模糊。
  - evidence: `kai_memory_fragment_3`
  - 作用：決定玩家是否接受「完整真相」。
- 旗標：
  - `accepted_kai_memory_truth`
  - `denied_kai_memory_truth`
  - `memory_attitude = accept / deny / neutral`

#### 第 4 幕：AI「迴響」要求出口

- 場景目的：讓迴響不只是 exposition NPC，而是提出代價。
- AI 要求選項：
  - 釋放所有受害者記憶：真相公開，但侵犯大量隱私。
  - 只交出能定罪正和科技的證據：較穩定，但迴響仍被困住。
  - 讓迴響與凱的義眼融合：可恢復凱記憶，但自我連續性受損。
- 建議新增 story action：
  - `ch3_echo_release_choice`
- 建議新增證據：
  - `echo_release_key`
  - `echo_ai_dialogue_log`
- 旗標：
  - `released_echo_ai`
  - `contained_echo_ai`
  - `merged_with_echo`

#### 第 5 幕：屋頂與結局分流

- 場景目的：把玩家累積的證據、妥協與記憶態度轉成結局。
- 結局 A：正義之光
  - 現行條件：共通調查與救援門檻，加 `trusted_zhao_ming`、`public_truth_ready`、`zhao_whistleblower_package`與最新行動自述核對。屋頂選公開。
- 結局 B：灰色交易
  - 現行條件：共通調查與救援門檻，屋頂明確選交易；不因證據不足自動成立。
- 結局 C：記憶重生
  - 現行條件：共通門檻、三片段與迴響同意旗標、`memory_attitude == "accept"` 且 `echo_fate == "merge"`，再於屋頂確認。鷹眼次數不會自動觸發。

### 第三章可生成資料清單（歷史提案，非待辦清單）

| 類型 | ID | 說明 |
|---|---|---|
| dialogue | `ch3_memory_corridor` | 記憶錯位走廊 |
| dialogue | `ch3_kai_fragment_1` | 凱與趙明內部調查 |
| dialogue | `ch3_kai_fragment_2` | 凱與蕭博士原型研究 |
| dialogue | `ch3_kai_fragment_3` | 凱成為測試者 |
| dialogue | `ch3_echo_release_choice` | AI 迴響釋放選擇 |
| dialogue | `ch3_zhao_whistleblower` | 趙明舉報包交付 |
| evidence | `xiao_prototype_photo` | 凱與蕭博士舊照片 |
| evidence | `echo_release_key` | 迴響釋放金鑰 |
| evidence | `zhao_whistleblower_package` | 結局 A 公開證據包 |
| decision | `released_echo_ai` | 釋放迴響 |
| decision | `merged_with_echo` | 與迴響融合 |
| decision | `public_truth_ready` | 公開真相條件成立 |

## 證據鏈總覽

### 第一章證據鏈

```mermaid
flowchart TD
  A["辦公室接案，交付信、工作證、收據"] --> B["生日晚餐，取得家庭片段"]
  A --> C["檢查播放器，取得義眼異常紀錄"]
  C --> E["到診所問義眼，取得警告紀錄"]
  A --> F["十一點來電"]
  F --> G["警署退案"]
  G --> H["監控空窗"]
  A --> J["酒吧出示收據，取得照片"]
  J --> K["後室，取得遮罩包廂紀錄"]
  E --> P["警告＋包廂，證據板配對"]
  K --> P
  B --> M["持家庭片段且配對完成，到工作室整理"]
  P --> M
  A --> L["工作室拾取晶片與設備日誌"]
  L --> S{"與蛇女談副本"}
  S -->|交付或拒絕| N["取得入口提示且已表態，回工作室確認方向"]
  S -->|暫緩| S
  M --> N
  N --> R["第二章網咖，黑市或診所入口"]
  A -.-> T["抽屜便條與相簿標籤"]
  T -.-> U["工作室留言，影響章末推理"]
  L -.-> V["另查未接留言，和預約表核對 J-06"]
  M -.-> W["工作室留一問，或留白"]
  U -.->|點名凱| W
  C -.->|選讀後可問喚醒| W
  K -.->|選讀後可問付款代碼| W
  W -.->|只留最後一問| X["倉庫日記、救援、辦公室私下回答"]
  L -.->|選讀後問簽章| Y["已問簽章且交易已決"]
  S -.->|交付或拒絕| Y
  Y -.->|具名拒保或私下回電| Z["網咖收回覆後，封存和結局才引用"]
```

### 第二章證據鏈建議（2026-04-29 歷史提案，含未建立 ID）

```mermaid
flowchart TD
  A["第二章入口 route flag"] --> B["小鬼掃描 eagle_eye_backdoor"]
  B --> C["偽造身份 fake_id_chip"]
  C --> D["記憶黑市 memory_black_market"]
  D --> E["凱假英雄記憶 kai_false_report"]
  D --> F["交易帳本 trade_ledger"]
  D --> G["幽靈舊身份 ghost_old_identity"]
  G --> H["受害者名單 victim_list"]
  F --> I["廢棄倉庫 warehouse_map"]
  H --> I
  I --> J["正和備忘錄 zhengtek_memo"]
  J --> K["第三章入口"]
```

### 第三章證據鏈建議（2026-04-29 歷史提案，含未建立 ID）

```mermaid
flowchart TD
  A["回聲總部入口"] --> B["記憶錯位走廊"]
  B --> C["凱記憶碎片 1"]
  B --> D["凱記憶碎片 2"]
  B --> E["凱記憶碎片 3"]
  D --> F["蕭博士原型照片 xiao_prototype_photo"]
  F --> G["覆寫技術報告 overwrite_report"]
  G --> H["迴響釋放金鑰 echo_release_key"]
  C --> I["趙明舉報包 zhao_whistleblower_package"]
  H --> J["結局 C 判定"]
  I --> K["結局 A 判定"]
  G --> L["結局 B 交易判定"]
```

## 結局條件（現行）

共通要求與完整旗標見頁首實作基準。以下三條都須先完成救援、對質與三份核心證據，再由玩家明確選擇；不使用證據比率或推理分數自動分流。

| 結局 | 名稱 | 現行額外條件 | 情感代價 |
|---|---|---|---|
| A | 正義之光 | 第二章請趙明署名。完成公開證據鏈、舉報包及最新行動自述，屋頂選公開 | 有須交代的交易或外流紀錄走帶罪揭露，否則共同作證。沒有次數上限 |
| B | 灰色交易 | 共通調查與救援完成，屋頂明確選交易 | 浩然安全與照護換取沉默，技術與利益鏈可能保留 |
| C | 記憶重生 | 三片段核對、迴響選擇與恢復同意成立，accept + merge，屋頂再次確認恢復 | 舊記憶回來，現在自我的連續性受損 |

## 2026-04-29 生成順序提案（歷史，已部分被實作取代）

本節保留當時規劃，不代表本輪尚缺六組主線。2026-09-08 已完成的節點不應重建；新增證據/素材仍需另行設計，目前最終回歸已通過，後續優先真實音效與人工桌面/手機驗收。

1. 第二章雙入口開場
   - 新增 `ch2_dual_route_opening_market`
   - 新增 `ch2_dual_route_opening_clinic`
   - 讓 `CaseData` 依 route flag 呈現不同 story action 或開場對話。
2. 小鬼與鷹眼後門
   - 新增 `ch2_eagle_eye_backdoor`
   - 新增 evidence `eagle_eye_backdoor`
   - 補測試：第二章必須能從義眼線推進。
3. 記憶黑市交易選擇
   - 新增 `ch2_memory_trade_choice`
   - 新增 `kai_false_report`
   - 把 `black_market_compromise_count` 接到結局權重。
4. 幽靈舊身份與廢棄倉庫
   - 新增 `ch2_ghost_identity_reveal`
   - 新增 `ghost_old_identity`
   - 新增 `helped_ghost`
5. 第三章記憶錯位走廊
   - 新增 `ch3_memory_corridor`
   - 新增三段 `kai_memory_fragment_*`
   - 原提案：把鷹眼過度使用轉成畫面失真與 C 風險。2026-09-08 實作保留使用負擔/警告，不用次數替玩家選 C；新失真演出未完成。
6. AI 迴響釋放選擇與結局條件細緻化
   - 新增 `ch3_echo_release_choice`
   - 新增 `echo_release_key`
   - 原提案：改成可解釋分數。2026-09-08 改採可查詢的必要條件與屋頂明確選擇，沒有實作分數自動分流。

## 修改檢查表

- 新增劇情：同步 `CaseData` story action / location connection。
- 新增對話：同步 `DialogueData`，確認 speaker、portrait mood、choice、flag、evidence。
- 新增證據：同步 `EvidenceData`、icon PNG、取得路徑、測試。
- 新增圖片：保存 generated 與 runtime PNG，更新 prompt 記錄與 data reference。
- 新增旗標：同步 `GameManager.decisions`、`DecisionTracker`、結局條件與測試。
- 新增地圖：補 scene、background、location ID、connections、測試。
- 進度或缺口有變動時，就地修訂 Obsidian 的 `NEON MEMORIES 目前進度與劇情缺口.md`。版本與測試紀錄只寫在專案 `docs/`。

extends Resource
## EvidenceData - All evidence item definitions.
class_name EvidenceData

static func get_evidence(evidence_id: String) -> Dictionary:
	var all_evidence := get_all_evidence()
	return all_evidence.get(evidence_id, {})

static func get_icon_texture(evidence: Dictionary, evidence_id: String) -> Texture2D:
	var assets := preload("res://scripts/core/runtime_assets.gd")
	var fallback_icon_id: String = evidence.get("icon", evidence_id)
	for id in [evidence.get("preferred_icon", ""), fallback_icon_id]:
		if not str(id).is_empty():
			var texture := assets.load_texture("res://assets/sprites/items/%s.png" % id)
			if texture:
				return texture
	return null

static func get_all_evidence() -> Dictionary:
	return {
		"ghost_identity_trace": {"name": "身份轉用核對紀錄", "description": "比對採樣時間與兩台終端的簽署摘要，證明同一身份出現在矛盾的位置；不能單憑編號指認使用者。", "chapter": 2, "icon": "ghost_identity_trace"},
		"ghost_relay_token": {"name": "幽靈的離線接應器", "description": "一次性接應的實體信物。三號維修門、排水停機後回送短脈衝。它是通行協助，不是原諒或作證同意。", "chapter": 2, "icon": "ghost_relay_token"},
		# ============================================
		# CHAPTER 1: 失蹤的記憶
		# ============================================
		"commission_letter": {
			"eye_use": "第一章可問美玲",
			"name": "美玲的委託信",
			"description": "林美玲寫的委託書，詳述弟弟林浩然三天前失蹤的情況。",
			"chapter": 1,
			"icon": "commission_letter",
			"eye_reading": "紙上有幾道重疊的筆痕。「浩然在替非法客戶修記憶。」美玲把這行劃掉了。她為什麼沒寫進最後一版？",
			"eye_flags": ["eagle_eye_overuse_count", "echo_trust_axis_seeded"]
		},
		"work_id": {
			"name": "浩然的工作證",
			"description": "林浩然的記憶技師執照，隸屬於「永恆記憶」工作室。背面寫著地址：東區第七街，地下層。",
			"chapter": 1,
			"icon": "work_id"
		},
		"abyss_receipt": {
			"eye_use": "查包廂預約碼",
			"name": "深淵酒吧的收據",
			"description": "三天前在深淵酒吧的消費收據，有一間包廂的預約紀錄。",
			"chapter": 1,
			"icon": "receipt",
			"eye_reading": "熱感墨水下留著半串包廂預約碼，格式與記憶黑市相近。付款人欄被遮住了。預約碼上沒有結帳時間。"
		},
		"data_chip": {
			"eye_use": "第一章問簽章與作保",
			"name": "加密的數據晶片",
			"description": "在浩然工作室中找到的加密晶片，內容無法直接讀取。",
			"chapter": 1,
			"icon": "data_chip",
			"eagle_eye_only": true,
			"eye_reading": "晶片外層不是一般加密，而是回聲網路常用的螺旋簽章。義眼能讀到方向，卻會把簽章短暫投射成凱不認得的白色診療燈。"
		},
		"stranger_photo": {
			"name": "陌生人的全息照片",
			"description": "酒吧監控截圖，一個戴著全息面具的人與浩然會面。",
			"chapter": 1,
			"icon": "photo"
		},
		"memory_device_log": {
			"name": "記憶提取設備使用紀錄",
			"description": "浩然工作室的設備日誌，顯示近期大量非授權的記憶提取操作。",
			"chapter": 1,
			"icon": "log",
			"eagle_eye_only": true
		},
		"comm_recording": {
			"name": "損壞的通訊錄音",
			"description": "從浩然工作室離線終端救回的留言。只聽得見「回聲」與「交貨」，編號 J-06，說話人身分不明。",
			"chapter": 1,
			"icon": "recording"
		},
		"dr_chen_schedule": {
			"name": "Dr. 陳的預約紀錄",
			"description": "陳醫師交出的預約表節錄。浩然失聯當天有一格寫著「特殊客戶」，編號 J-06，旁邊沒有姓名。",
			"chapter": 1,
			"icon": "schedule"
		},
		"family_memory_clip": {
			"eye_use": "第一章可問美玲",
			"name": "家庭記憶片段",
			"description": "美玲生日那晚的餐桌。浩然把蠟燭移到姐姐面前。畫面邊緣留著一句警告，別讓她交出原始備份。",
			"chapter": 1,
			"icon": "memory_capsule",
			"preferred_icon": "family_memory_clip",
			"eye_reading": "晚餐記憶中閃過一幀白色燈光，和公寓裡的燈不同。義眼同時出現視角錯位；這幀畫面來自備份還是凱的記憶，尚無法確認。"
		},
		"hao_ran_drawer_note": {
			"name": "浩然抽屜裡的維修便條",
			"description": "貼在上鎖抽屜底面的維修便條。播放器校正失敗，別重啟、別連網。原始備份的標籤放回相簿。",
			"chapter": 1,
			"icon": "memo",
			"preferred_icon": "hao_ran_drawer_note"
		},
		"original_backup_hint": {
			"name": "原始記憶備份提示",
			"description": "家庭相簿封底的薄標籤。抄下來的數字像座標，沒有美玲的記憶內容。",
			"chapter": 1,
			"icon": "memory_capsule",
			"preferred_icon": "original_backup_hint"
		},
		"hao_ran_encrypted_message": {
			"name": "浩然留給美玲的加密留言",
			"description": "在浩然工作室中解出的短留言。浩然叮囑美玲保管原始備份，並在他無法回來時讓凱查看播放器；沒有留下自己的去向。",
			"chapter": 1,
			"icon": "log",
			"preferred_icon": "hao_ran_encrypted_message"
		},
		"broken_memory_player": {
			"eye_use": "第一章回工作室核對",
			"name": "損壞的記憶播放器",
			"description": "美玲公寓床邊的家用播放器。外殼已經拆開，裡面多了一組記憶編碼讀取裝置。",
			"chapter": 1,
			"icon": "memory_capsule",
			"preferred_icon": "broken_memory_player",
			"eye_reading": "正和舊款義眼維修協定藏在播放器裡。接線朝外，機器能主動發出維修請求。"
		},
		"kai_eye_glitch_log": {
			"eye_use": "章末可留下義眼問題",
			"name": "凱的鷹眼異常紀錄",
			"description": "掃描損壞播放器時自動生成的鷹眼錯誤紀錄，顯示義眼與播放器短暫交換了同源加密握手。",
			"chapter": 1,
			"icon": "log",
			"preferred_icon": "kai_eye_glitch_log",
			"eagle_eye_only": true,
			"eye_reading": "握手紀錄裡有一筆手動喚醒。操作者欄位是空的，無法從紀錄判斷是誰按下去的。"
		},
		"eleven_pm_call_log": {
			"eye_use": "第一章與監控卡合查",
			"name": "十一點未接來電紀錄",
			"description": "失蹤那晚十一點整，一通來電只響了一聲。美玲說，那是弟弟不方便說話時的暗號。",
			"chapter": 1,
			"icon": "eleven_pm_call_log",
			"eye_reading": "來電經過舊城警署附近的公共節點，隨後被強制中斷。沒有分機號碼，無法確定誰使用了節點。",
			"eye_reveals": ["rejected_missing_person_report"],
			"eye_flags": ["echo_trust_axis_seeded"]
		},
		"rejected_missing_person_report": {
			"eye_use": "第一章可回警署核對",
			"name": "被退回的失蹤通報",
			"description": "舊城警署前哨退回美玲通報的文件，上面蓋著「成年人自願離開，暫不受理」的章。",
			"chapter": 1,
			"icon": "rejected_missing_person_report",
			"eye_reading": "印泥下是企業風險分類碼。報案系統做過分類，單子上卻沒有承辦人簽名。",
			"eye_reveals": ["street_camera_gap"]
		},
		"street_camera_gap": {
			"eye_use": "第一章與來電卡合查",
			"name": "東區監控空窗",
			"description": "東區街道監控在 23:04 到 23:11 之間同時失去畫面，留下連續七分鐘的影像空白。",
			"chapter": 1,
			"icon": "street_camera_gap",
			"eye_reading": "好幾支攝影機收到相同的遠端遮蔽指令，封包節奏反覆，沒有署名。還不能判斷原始錄影是否遭到刪除。"
		},
		"masked_client_receipt": {
			"eye_use": "章末可留下付款問題",
			"name": "遮罩客戶包廂紀錄",
			"description": "二號包廂的付款人欄只留下一組臨時代碼，另有一串黑市預約碼。",
			"chapter": 1,
			"icon": "masked_client_receipt",
			"eye_reading": "預約碼前綴指向回聲網路轉介的臨時身分。代碼能追到引介管道，看不出面具下的人是誰。"
		},
		"clinic_eye_warning_log": {
			"eye_use": "第一章可問陳醫師",
			"name": "Dr. 陳的義眼警告紀錄",
			"description": "陳醫師核對過的維修頁。正和早期的維修協定仍留在凱的義眼裡，外部設備可能把它喚醒。",
			"chapter": 1,
			"icon": "clinic_eye_warning_log",
			"eye_reading": "警告欄還壓著上一版的字。「斷開外接播放器後再校正。」誰把這行覆寫掉了？"
		},
		"old_city_queue_ticket": {
			"eye_use": "第一章可回警署核對",
			"name": "舊城警署等候號碼單",
			"description": "在受理機旁找到的濕號碼單。只剩半個號碼，背面抄著浩然工作室的地址。",
			"chapter": 1,
			"icon": "old_city_queue_ticket",
			"eye_reading": "底層有取號與退件兩個時間戳，正好隔了四小時。三次轉窗，沒有一次人工簽收。"
		},
		"clinic_anonymous_case_note": {
			"eye_use": "第一章可問陳醫師",
			"name": "匿名記憶污染病歷",
			"description": "Dr. 陳離線病歷櫃裡的匿名病例摘要，記錄多名患者在記憶回放後出現同源眩暈、白光殘影與義眼握手錯誤。",
			"chapter": 1,
			"icon": "clinic_anonymous_case_note",
			"eye_reading": "幾份病例的時間欄還在。有人先看見白光才接上播放器，也有人在拔線後才開始暈。兩者都出現過握手錯誤。"
		},
		"abyss_surveillance_delay_log": {
			"eye_use": "第一章可問阿傑",
			"name": "深淵酒吧監控延遲紀錄",
			"description": "深淵酒吧後室終端殘留的監控延遲紀錄。二號包廂附近在浩然會面當晚被手動延遲三分鐘，理由欄只寫著「清場」。",
			"chapter": 1,
			"icon": "abyss_surveillance_delay_log",
			"eye_reading": "阿傑的權限碼和一組黑市臨時代碼同時出現在延遲指令上。只有代碼，無法證明當時是誰操作。"
		},
		"black_market_entry_hint": {
			"eye_use": "第二章可在網咖追問",
			"eye_use_until": 2,
			"name": "記憶黑市入口提示",
			"description": "從包廂紀錄抄下的黑市預約碼。接受蛇女交易可取得拍賣引介，拒絕時沿診所轉介紀錄追查。",
			"chapter": 1,
			"icon": "black_market_entry_hint",
			"eye_reading": "同一串代碼裡藏著兩格。引介欄帶有回聲網路的標記，接收欄卻是空白。誰能確認下一手？"
		},

		# ============================================
		# CHAPTER 2: 記憶黑市 (12 items)
		# ============================================
		"echo_symbol": {
			"name": "回聲網路標記符號",
			"description": "小鬼描下的半枚螺旋，缺口朝著牆腳。可以拿倉庫位置圖來對。",
			"chapter": 2,
			"icon": "symbol"
		},
		"memory_sample": {
			"name": "記憶樣本",
			"description": "封口有兩道短線的膠囊。和受害者名單免費配對後，可回倉庫核對批次。私人記憶保持封存。",
			"chapter": 2,
			"icon": "memory_capsule"
		},
		"warehouse_map": {
			"eye_use": "第二章到倉庫沿舊圖找北門",
			"name": "廢棄倉庫位置地圖",
			"description": "標記了回聲網路在東區廢棄倉庫據點位置的地圖。",
			"chapter": 2,
			"icon": "map",
			"eye_reading": "維修動線通往同一組接收設備。位置圖只能引路，設備底座批號才可核對是否同一批器材。"
		},
		"hao_ran_diary": {
			"eye_use": "第二章到網咖請小鬼還原日記的修改順序",
			"name": "浩然的個人日記",
			"description": "部分加密的電子日記，記錄了浩然加入回聲網路的經過和越來越深的不安。",
			"chapter": 2,
			"icon": "diary",
			"eye_reading": "段落的修改時間晚於建立時間。浩然補寫了撤回申請，不能把早期加入計畫的意願當成永久同意。"
		},
		"trade_ledger": {
			"eye_use": "第二章到記憶黑市請商人分開報價和交貨",
			"name": "交易帳本副本",
			"description": "記憶黑市的交易記錄副本，記載了大量記憶買賣的細節和金額。",
			"chapter": 2,
			"icon": "ledger",
			"eye_reading": "報價時間與實際交貨時間分列。先有報價不代表交易完成，也不能由同名帳戶直接推定同一個人。"
		},
		"zhengtek_memo": {
			"eye_use": "第二章到正和後門請趙明翻出停用通知的附件",
			"name": "正和科技內部備忘錄",
			"description": "正和科技關於「回聲計畫」的內部備忘錄，提到了記憶技術的「特殊應用」。",
			"chapter": 2,
			"icon": "memo",
			"eye_reading": "停用欄位只指測試方案，沒有宣告停止出貨。後門滾輪保留的簽收計數可以檢查企業是否仍在移動設備。"
		},
		"victim_list": {
			"eye_use": "第二章到市政檔案室列印不帶人名的接收代碼",
			"name": "受害者名單",
			"description": "被提取記憶的受害者名單，有些人標記為「已完全提取」。",
			"chapter": 2,
			"icon": "list",
			"eye_reading": "接收代碼與姓名是分開儲存的欄位。可先核對照護去向，無須將受害者私人資料一起傳出。"
		},
		"comm_frequency": {
			"eye_use": "第二章到下水道送一段空白測試音",
			"name": "回聲網路通訊頻率",
			"description": "回聲網路內部通訊的加密頻率，可用於追蹤他們的活動。",
			"chapter": 2,
			"icon": "frequency",
			"eye_reading": "這是訊息抵達的通道，不是接收者已閱讀的證明。送達、覆核與實際操作應分別核對。"
		},
		"rusty_key": {
			"name": "生鏽的電子鑰匙",
			"description": "工作檯抽屜裡的舊鑰匙。序號模糊了，邊緣還留著發卡機的缺齒，可以拿身份晶片比對。",
			"chapter": 2,
			"icon": "key"
		},
		"fake_id_chip": {
			"name": "偽造的身份晶片",
			"description": "登記為記憶收藏家的通行晶片，可以進入黑市前台。交割後室另看引介。取得方式記在來源欄。",
			"chapter": 2,
			"icon": "id_chip"
		},

		# ============================================
		# CHAPTER 3: 回聲深處 (10 items)
		# ============================================
		"overwrite_report": {
			"name": "覆寫技術研究報告",
			"description": "蕭博士的記憶覆寫技術完整研究報告，詳述如何覆寫一個人的記憶和人格。",
			"chapter": 3,
			"icon": "report",
			"eye_reading": "維持生命與記憶寫入有獨立控制欄位。停止寫入不等於直接拔除維持設備，救援仍需依照隔離程序。"
		},
		"zhengtek_funding": {
			"name": "正和科技資金流向",
			"description": "正和科技向回聲網路秘密轉移資金的文件，證明了公司的直接參與。",
			"chapter": 3,
			"icon": "funding",
			"eye_reading": "付款方與操作簽章並非同一欄。資金流向證明企業參與，不能替代誰在何時按下繼續的紀錄。"
		},
		"dr_xiao_journal": {
			"name": "蕭博士個人日誌",
			"description": "蕭博士的個人日誌，記錄了他從理想主義神經科學家到瘋狂研究者的心路歷程。",
			"chapter": 3,
			"icon": "journal",
			"eye_reading": "日誌裡的「待覆核」被重複套用。真正的接收與繼續寫入時間，要回到實驗室終端找本地簽章。"
		},
		"hao_ran_sos": {
			"name": "浩然的求救訊息",
			"description": "隱藏在記憶樣本中的求救訊息：「他們要覆寫我的記憶，救救我」。",
			"chapter": 3,
			"icon": "sos"
		},
		"lab_keycard": {
			"name": "實驗室門禁卡",
			"description": "正和科技秘密實驗室的門禁卡，最高安全級別。",
			"chapter": 3,
			"icon": "keycard"
		},
		"overwritten_profiles": {
			"name": "被覆寫者前後對比",
			"description": "數份被覆寫記憶的受害者資料，包含覆寫前後的人格對比。令人不寒而慄。",
			"chapter": 3,
			"icon": "profiles",
			"eye_reading": "比較表略去了測量時間與撤回紀錄。人格分數的變動不等於本人同意，也不是治療成功的完整證明。"
		},
		"echo_ai_log": {
			"name": "AI迴響對話紀錄",
			"description": "實驗室中覺醒的人工智慧「迴響」與研究人員的對話紀錄。它聲稱擁有數千人的記憶碎片。",
			"chapter": 3,
			"icon": "ai_log",
			"eye_reading": "迴響保留匯入順序，未必保留事件發生順序。將某段記憶放在較前的位置，不能自動證明那是較早的自己。"
		},
		"kai_memory_fragment": {
			"name": "凱的記憶碎片",
			"description": "屬於凱·川崎的被篡改記憶碎片。你的過去可能不是你以為的那樣。",
			"chapter": 3,
			"icon": "memory_fragment",
			"eagle_eye_only": true,
			"eye_reading": "匯入標記與工單日期相差一天。可以核對時間來源，不能靠清晰度或熟悉感決定真偽。"
		},
		"authorization_order": {
			"name": "正和科技授權令",
			"description": "正和科技高層簽署的「回聲計畫」正式授權令，蓋有最高執行長印章。",
			"chapter": 3,
			"icon": "authorization",
			"eye_reading": "企業層級授權與個人同意分屬不同簽章。上級允許計畫執行，不代表能覆蓋當事人的撤回。"
		},
		"dr_xiao_comms": {
			"name": "蕭博士與高層通訊",
			"description": "蕭博士與正和科技高層的加密通訊紀錄，討論記憶覆寫技術的「目標名單」。",
			"chapter": 3,
			"icon": "comms",
			"eye_reading": "訊息標為已送達後，仍有一段人工覆核空窗。市政紙本回執、終端接收與本地簽章能拼成三段時間線。"
		},
	}

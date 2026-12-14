extends Resource
## CaseData - Chapter structure, scene locations, and case flow data.
class_name CaseData

static func get_chapter_data(chapter: int) -> Dictionary:
	var chapters := {
		1: {
			"title": "失蹤的記憶",
			"description": "一個神秘女子委託你尋找失蹤的弟弟——記憶技師林浩然。",
			"action_points": 20,
			"starting_location": "detective_office",
			"locations": {
				"detective_office": {
					"name": "偵探辦公室",
					"description": "你的辦公室，位於九龍延伸區的一棟老舊大樓裡。",
					"connections": ["mei_ling_apartment", "abyss_bar", "east_district_street"],
					"initial_dialogue": "ch1_mei_ling_intro",
					"story_actions": [{"id": "review_case_materials", "title": "整理美玲留下的委託資料", "dialogue": "ch1_case_materials_review"}]
				},
				"mei_ling_apartment": {
					"name": "林美玲的公寓",
					"search_hint": "用鷹眼搜查浩然的房間",
					"description": "美玲和浩然合住的公寓。浩然的房間裡可能有線索。",
					"connections": ["detective_office", "east_district_street"],
					"story_actions": [
						{"id": "return_call", "title": "問美玲等候時接到的電話", "dialogue": "ch1_return_call", "requires_flag": "deduced_police_suppression", "requires_evidences": ["eleven_pm_call_log", "rejected_missing_person_report"], "hide_after_flag": "return_call_done", "follow_up": true},
						{"id": "player_note", "title": "照便條檢查播放器的停鍵", "dialogue": "ch1_player_note", "requires_flag": "deduced_player_note", "requires_evidences": ["hao_ran_drawer_note", "broken_memory_player"], "hide_after_flag": "player_note_done", "follow_up": true},
						{"id": "letter_pressure", "title": "問美玲委託信上劃掉的字", "dialogue": "ch1_letter_pressure", "requires_flag": "card_read_commission_letter", "hide_after_flag": "letter_pressure_done", "follow_up": true},
						{
							"id": "ask_birthday_light", "title": "問美玲生日影像裡的白光", "dialogue": "ch1_birthday_light", "requires_flag": "card_read_family_memory_clip", "hide_after_flag": "birthday_light_discussed", "follow_up": true
						},
						{
							"id": "inspect_hao_ran_drawer",
							"summary_title": "檢查浩然的私人物品",
							"title": "調查浩然上鎖的抽屜",
							"dialogue": "ch1_hao_ran_drawer_search",
							"review_after_evidence": "hao_ran_drawer_note",
							"story_cg": "cg_mei_ling_apartment_memory_trace",
							"requires_evidence": "commission_letter"
						},
						{
							"id": "inspect_original_backup_album",
							"title": "翻看美玲家的相簿",
							"dialogue": "ch1_original_backup_album",
							"review_after_evidence": "original_backup_hint",
							"story_cg": "cg_mei_ling_apartment_memory_trace",
							"requires_evidence": "hao_ran_drawer_note"
						},
						{
							"id": "review_family_memory_clip",
							"summary_title": "和美玲看看家裡的錄影",
							"title": "回放家庭記憶片段",
							"dialogue": "ch1_family_memory_clip",
							"review_after_evidence": "family_memory_clip",
							"story_cg": "cg_family_memory_clip",
							"requires_evidence": "commission_letter"
						},
						{
							"id": "scan_broken_memory_player",
							"title": "檢查損壞的記憶播放器",
							"dialogue": "ch1_kai_eye_glitch_scan",
							"review_after_evidence": "broken_memory_player",
							"scan_position": [0.805, 0.615], "scan_visual": "broken_memory_player",
							"requires_evidence": "commission_letter"
						},
						{
							"id": "inspect_eleven_pm_call_log",
							"summary_title": "查家用通訊終端",
							"title": "查閱十一點的來電紀錄",
							"dialogue": "ch1_eleven_pm_call_log",
							"review_after_evidence": "eleven_pm_call_log",
							"requires_evidence": "commission_letter"
						}
					]
				},
				"abyss_bar": {
					"name": "深淵酒吧",
					"search_hint": "用鷹眼搜索吧台附近",
					"description": "東區地下三層的酒吧，霓虹紫色燈光和合成音樂。",
					"connections": ["detective_office", "east_district_street", "abyss_bar_backroom"],
					"initial_dialogue": "ch1_abyss_bar_enter",
					"story_actions": [
						{"id": "empty_chair", "title": "問阿傑照片裡的空椅", "dialogue": "ch1_empty_chair", "requires_flag": "deduced_empty_chair", "requires_evidences": ["abyss_receipt", "stranger_photo"], "hide_after_flag": "empty_chair_done", "follow_up": true},
						{"id": "compare_seven", "title": "把街口和收據的七分鐘分開核對", "dialogue": "ch1_compare_seven", "requires_evidence": "street_camera_gap", "requires_flag": "ajie_terminal_verified", "hide_after_flag": "two_sevens_compared", "follow_up": true},
						{"id": "bar_booking", "title": "拿預約碼向阿傑查訂位", "dialogue": "ch1_bar_booking", "requires_flag": "card_read_abyss_receipt", "hide_after_flag": "bar_booking_done", "follow_up": true},
						{"id": "bar_access", "title": "問阿傑誰能用清場權限", "dialogue": "ch1_bar_access", "requires_flag": "card_read_abyss_surveillance_delay_log", "hide_after_flag": "bar_access_done", "follow_up": true},
						{"id": "snake_signature", "title": "問蛇女晶片上的螺旋簽章", "dialogue": "ch1_snake_signature", "requires_flags": ["card_read_data_chip", "snake_broker_met"], "hide_after_flag": "snake_signature_done", "follow_up": true},
						{"id": "snake_guarantee", "title": "問蛇女誰替這枚晶片作保", "dialogue": "ch1_snake_guarantee", "requires_evidence": "data_chip", "requires_flags": ["card_read_data_chip", "snake_signature_done", "snake_data_chip_choice_resolved"], "requires_decisions": {"snake_guarantee": "none"}, "follow_up": true},
						{"id": "ask_ajie_again", "title": "拿收據問阿傑那晚的事", "dialogue": "ch1_ajie_followup", "review_after_evidence": "stranger_photo", "requires_evidence": "abyss_receipt"},
						{"id": "deep_receipt", "title": "深入讀取收據底層（可略過；侵蝕 +18）", "dialogue": "ch1_deep_receipt", "requires_missing_flags": ["ajie_terminal_verified"], "requires_flag": "eye_ajie_receipt_scanned", "hide_after_flag": "deep_receipt_read"},
{"id": "receipt_paper", "title": "拿重送序號核對交班紙本", "dialogue": "ch1_receipt_paper", "follow_up": true, "requires_flag": "deep_receipt_read", "hide_after_flag": "ajie_terminal_verified"},
{"id": "scan_ajie_receipt", "title": "讀取收據／核對結帳與列印時間", "dialogue": "ch1_eye_ajie_statement", "requires_evidence": "abyss_receipt", "scan_flag": "eye_ajie_receipt_scanned", "scan_summary": "同筆交易的列印與結帳相差七分鐘。原因仍待終端紀錄核對，不能據此指認人影。", "scan_cost": 20.0, "scan_position": [0.21, 0.527], "scan_visual": "bar_receipt", "record_title": "深淵酒吧收據・結帳與列印", "hide_after_flag": "ajie_terminal_verified"},
						{"id": "verify_ajie_terminal", "title": "核對終端重送紀錄", "dialogue": "ch1_ajie_terminal_check", "follow_up": true, "requires_flag": "eye_ajie_receipt_scanned", "hide_after_flag": "ajie_terminal_verified"},
						{"id": "ask_ajie_statement", "title": "帶核對結果詢問阿傑", "dialogue": "ch1_ajie_statement_check", "requires_flag": "ajie_terminal_verified", "requires_evidence": "stranger_photo", "hide_after_flag": "ajie_statement_resolved", "follow_up": true},
						{"id": "retract_ajie_statement", "title": "向阿傑更正指認", "dialogue": "ch1_ajie_retraction", "follow_up": true, "requires_decisions": {"ajie_statement": "coerced"}, "hide_after_flag": "ajie_statement_retracted"},
						{
							"id": "meet_snake_information_broker",
							"summary_title": "向其他客人打聽",
							"title": "向卡座裡的女人打聽消息",
							"dialogue": "ch1_snake_encounter",
							"requires_evidence": "abyss_receipt",
							"requires_missing_evidence": "data_chip",
							"requires_missing_flags": ["snake_data_chip_choice_resolved"],
							"hide_after_flag": "snake_broker_met"
						},
						{
							"id": "negotiate_snake_data_chip",
							"title": "帶晶片去卡座談條件",
							"summary_title": "向卡座裡的情報販子探聽晶片行情",
							"dialogue": "ch1_snake_data_chip_choice",
							"story_cg": "cg_ch1_snake_trade_choice",
							"requires_evidence": "data_chip",
							"hide_after_flag": "snake_data_chip_choice_resolved"
						}
					]
				},
				"hao_ran_workshop": {
					"name": "浩然的工作室",
					"description": "東區第七街地下的「永恆記憶」工作室。門鎖被破壞。",
					"connections": ["east_district_street"],
					"initial_dialogue": "ch1_workshop_enter",
					"story_actions": [
						{"id": "badge_use", "title": "拿工作證查最後一次打卡", "dialogue": "ch1_badge_use", "requires_flag": "deduced_badge_owner", "requires_evidences": ["commission_letter", "work_id"], "hide_after_flag": "badge_use_done", "follow_up": true},
						{"id": "batch_log", "title": "比對晶片與提取批次", "dialogue": "ch1_batch_log", "requires_flag": "deduced_batch_log", "requires_evidences": ["data_chip", "memory_device_log"], "hide_after_flag": "batch_log_done", "follow_up": true},
						{"id": "player_request", "title": "核對播放器的維修請求", "dialogue": "ch1_player_request", "requires_flag": "card_read_broken_memory_player", "hide_after_flag": "player_request_done", "follow_up": true},
						{"id": "recover_comm_recording", "title": "聽工作室終端的未接留言", "dialogue": "ch1_comm_recording", "requires_evidence": "memory_device_log", "hide_after_flag": "comm_recording_saved"},
						{
							"id": "decode_eye_signature",
							"title": "比對鷹眼異常訊號",
							"dialogue": "ch1_eye_signature_decode",
							"review_after_flag": "eye_signature_decoded",
							"requires_flag": "deduced_eye_echo_signature",
							"requires_evidence": "data_chip"
						},
						{
							"id": "reconstruct_hao_ran_motive",
							"title": "對照生日錄影和播放器的維修註記",
							"dialogue": "ch1_hao_ran_family_motive",
							"review_after_flag": "hao_ran_family_motive_reconstructed",
							"requires_flag": "deduced_hao_ran_family_motive",
							"requires_evidence": "family_memory_clip"
						},
						{
							"id": "decode_hao_ran_last_message",
							"title": "用相簿標籤解開離線終端的留言",
							"dialogue": "ch1_hao_ran_encrypted_message",
							"review_after_evidence": "hao_ran_encrypted_message",
							"story_cg": "cg_hao_ran_encrypted_message",
							"requires_evidence": "original_backup_hint"
						},
						{
							"id": "consult_dr_chen_eye_warning",
							"title": "撥打維修專線，核對播放器協定",
							"dialogue": "ch1_dr_chen_eye_warning",
							"review_after_flag": "dr_chen_warned_eye_backdoor",
							"requires_flag": "deduced_player_echo_codec",
							"requires_evidence": "kai_eye_glitch_log"
						},
						{
							"id": "compile_ch1_three_evidence_inference",
							"title": "整理家庭備份、義眼握手與黑市入口",
							"review_title": "回顧三份紀錄，改寫留給浩然的問題",
							"dialogue": "ch1_three_evidence_inference",
							"review_after_flag": "chapter_1_complete",
							"story_cg": "cg_ch1_three_evidence_inference",
							"requires_flag": "deduced_ch1_three_evidence_gate",
							"requires_evidence": "family_memory_clip"
						}
					],
					"requires_flag": "knows_workshop_location"
				},
				"east_district_street": {
					"name": "東區街道",
					"search_hint": "用鷹眼調查街口",
					"description": "雨中的東區街道。霓虹招牌照亮濕漉漉的路面。",
					"connections": ["detective_office", "mei_ling_apartment", "abyss_bar", "hao_ran_workshop", "old_city_police_outpost", "dr_chen_clinic"],
					"story_actions": [
						{"id": "scan_grid_clock", "title": "比對配電箱與監控時鐘", "dialogue": "ch1_scan_grid", "scan_flag": "eye_grid_scanned", "scan_summary": "市電與備援監控使用不同時鐘，停電沒有覆蓋全部錄影缺口。人為刪片仍是假設，需要獨立回執核對。", "scan_cost": 20.0, "scan_position": [0.2, 0.57], "scan_visual": "east_grid_cabinet", "record_title": "東區配電箱・停電與監控空窗", "hide_after_flag": "grid_review_resolved"},
						{
							"id": "review_east_district_camera_gap",
							"title": "比對東區監控空窗",
							"dialogue": "ch1_street_camera_gap",
							"review_after_evidence": "street_camera_gap",
							"story_cg": "cg_ch1_street_camera_gap",
							"requires_evidence": "rejected_missing_person_report"
						}
					]
				},
				"old_city_police_outpost": {
					"name": "舊城警署前哨",
					"locked_hint": "先去公寓了解那晚的來電",
					"description": "燈光刺眼、流程清楚，卻把美玲恐懼排成號碼的城市執法節點。",
					"connections": ["east_district_street"],
					"initial_dialogue": "ch1_old_city_police_outpost_enter",
					"story_actions": [
						{"id": "custody", "title": "查通報與影像分別交給誰", "dialogue": "ch1_custody", "requires_flag": "deduced_city_system_suppression", "requires_evidences": ["rejected_missing_person_report", "street_camera_gap"], "hide_after_flag": "custody_done", "follow_up": true},
						{"id": "ticket_stub", "title": "對照號碼單與退件存根", "dialogue": "ch1_ticket_stub", "requires_flag": "deduced_old_city_system_delay", "requires_evidences": ["old_city_queue_ticket", "rejected_missing_person_report"], "hide_after_flag": "ticket_stub_done", "follow_up": true},
						{"id": "queue_history", "title": "用取號時間查轉窗紀錄", "dialogue": "ch1_queue_history", "requires_flag": "card_read_old_city_queue_ticket", "hide_after_flag": "queue_history_done", "follow_up": true},
						{"id": "report_code", "title": "追查退案章下的分類碼", "dialogue": "ch1_report_code", "requires_flag": "card_read_rejected_missing_person_report", "hide_after_flag": "report_code_done", "follow_up": true},
						{"id": "compare_call_and_camera", "title": "核對來電和監控的先後", "dialogue": "ch1_compare_call_and_camera", "requires_flags": ["card_read_eleven_pm_call_log", "card_read_street_camera_gap"], "hide_after_flag": "call_nodes_compared", "follow_up": true},
						{
							"id": "inspect_old_city_queue_ticket",
							"title": "檢視濕掉的等候號碼單",
							"dialogue": "ch1_old_city_queue_ticket",
							"requires_evidence": "eleven_pm_call_log",
							"set_flag": "old_city_queue_ticket_collected",
							"hide_after_flag": "old_city_queue_ticket_collected"
						},
						{
							"id": "visit_old_city_police_outpost",
							"title": "查詢美玲被退回的報案",
							"dialogue": "ch1_old_city_police_outpost",
							"story_cg": "cg_ch1_police_report_rejection",
							"requires_evidence": "eleven_pm_call_log",
							"set_flag": "old_city_police_outpost_reviewed",
							"hide_after_flag": "old_city_police_outpost_reviewed"
						}
					],
					"requires_evidence": "eleven_pm_call_log"
				},
				"dr_chen_clinic": {
					"name": "Dr. 陳診所",
					"locked_hint": "先用鷹眼搜查浩然的房間",
					"description": "消毒燈太亮的小型義體診所，承接那些不能進正式病歷的記憶傷口。",
					"connections": ["east_district_street"],
					"initial_dialogue": "ch1_dr_chen_encounter",
					"story_actions": [
						{"id": "stop_test", "title": "問陳醫師怎麼中止回放", "dialogue": "ch1_stop_test", "requires_flag": "deduced_clinic_pattern_warning", "requires_evidences": ["clinic_anonymous_case_note", "clinic_eye_warning_log"], "hide_after_flag": "stop_test_done", "follow_up": true},
						{"id": "patient_symptoms", "title": "問陳醫師白光出現的時間", "dialogue": "ch1_patient_symptoms", "requires_flag": "card_read_clinic_anonymous_case_note", "hide_after_flag": "patient_symptoms_done", "follow_up": true},
						{"id": "warning_revision", "title": "追問被覆寫的維修警告", "dialogue": "ch1_warning_revision", "requires_flag": "card_read_clinic_eye_warning_log", "hide_after_flag": "warning_revision_done", "follow_up": true},
						{"id": "ask_appointment_code", "title": "拿通訊錄音核對預約編號", "dialogue": "ch1_appointment_code", "requires_flag": "deduced_appointment_code", "hide_after_flag": "appointment_code_checked", "follow_up": true},
						{
							"id": "inspect_clinic_anonymous_case_note",
							"title": "翻查匿名記憶污染病歷",
							"dialogue": "ch1_clinic_anonymous_case_note",
							"requires_evidence": "kai_eye_glitch_log",
							"set_flag": "clinic_anonymous_case_note_collected",
							"hide_after_flag": "clinic_anonymous_case_note_collected"
						},
						{
							"id": "visit_dr_chen_clinic",
							"title": "請陳醫師解讀義眼握手",
							"dialogue": "ch1_dr_chen_clinic_followup",
							"story_cg": "cg_ch1_dr_chen_warning",
							"requires_evidence": "kai_eye_glitch_log",
							"set_flag": "dr_chen_clinic_warning_reviewed",
							"hide_after_flag": "dr_chen_clinic_warning_reviewed"
						}
					],
					"requires_evidence": "kai_eye_glitch_log"
				},
				"abyss_bar_backroom": {
					"name": "深淵酒吧後室",
					"locked_hint": "先拿收據問阿傑那晚的事",
					"description": "隔音牆後的包廂走廊，櫃檯旁有台監控終端。",
					"connections": ["abyss_bar"],
					"initial_dialogue": "ch1_abyss_bar_backroom_enter",
					"story_actions": [
						{"id": "booth_table", "title": "比對照片桌號與包廂帳單", "dialogue": "ch1_booth_table", "requires_flag": "deduced_ch1_black_market_route", "requires_evidences": ["masked_client_receipt", "stranger_photo"], "hide_after_flag": "booth_table_done", "follow_up": true},
						{"id": "clearance_fee", "title": "查清場三分鐘的收費明細", "dialogue": "ch1_clearance_fee", "requires_flag": "deduced_abyss_paid_silence", "requires_evidences": ["abyss_surveillance_delay_log", "masked_client_receipt"], "hide_after_flag": "clearance_fee_done", "follow_up": true},
						{
							"id": "inspect_abyss_surveillance_delay",
							"title": "調閱包廂監控延遲紀錄",
							"dialogue": "ch1_abyss_surveillance_delay_log",
							"requires_evidence": "stranger_photo",
							"set_flag": "abyss_surveillance_delay_log_collected",
							"hide_after_flag": "abyss_surveillance_delay_log_collected"
						},
						{
							"id": "investigate_abyss_backroom",
							"title": "調查遮罩客戶包廂紀錄",
							"dialogue": "ch1_abyss_backroom_investigation",
							"story_cg": "cg_ch1_booth_record",
							"requires_evidence": "stranger_photo",
							"set_flag": "abyss_backroom_investigated",
							"hide_after_flag": "abyss_backroom_investigated"
						}
					],
					"requires_evidence": "stranger_photo"
				}
			},
		},

		2: {
			"title": "記憶黑市",
			"description": "追蹤回聲網路的線索，潛入記憶黑市。",
			"action_points": 20,
			"starting_location": "bitstorm_cafe",
			"locations": {
				"bitstorm_cafe": {
					"name": "比特風暴網咖",
					"description": "駭客聚集的地下網咖，三排老舊電腦散發著藍光。",
					"search_hint": "鷹眼觀察・到右側終端找封存匣",
					"connections": ["memory_black_market", "zhengtek_exterior", "sewer_passage", "civic_archive", "referral_waiting_station"],
					"initial_dialogue": "ch2_opening",
					"story_actions": [
						{"id": "ask_kid_echo", "title": "請小鬼畫出回聲標記", "dialogue": "ch2_kid_symbol", "requires_flag": "has_fake_id", "requires_missing_evidence": "echo_symbol"},
						{"id": "diary_margin", "title": "請小鬼還原日記的修改順序", "dialogue": "ch2_diary_margin", "requires_flag": "card_read_hao_ran_diary", "requires_evidences": ["hao_ran_diary"], "hide_after_flag": "diary_margin_done", "follow_up": true, "finding": "浩然當天已提出撤回，回覆欄空白。"},
						{"id": "labor_fee", "title": "比對日記裡的一筆修理費", "dialogue": "ch2_labor_fee", "requires_flag": "deduced_labor_fee", "requires_evidences": ["hao_ran_diary", "trade_ledger"], "hide_after_flag": "labor_fee_done", "follow_up": true, "finding": "帳上的件數包含維修工時，不能照件數計算受害者。"},
						{"id": "locker_tag", "title": "請小鬼比對兩個序號", "dialogue": "ch2_locker_tag", "requires_flag": "deduced_locker_tag", "requires_evidences": ["rusty_key", "fake_id_chip"], "hide_after_flag": "locker_tag_done", "follow_up": true, "finding": "發卡機會重用號碼，舊名字不能指認持卡人。"},
						{"id": "proxy_order", "trail_title": "工號代辦", "title": "追查 J-06 的代辦工號", "dialogue": "ch2_proxy_order", "requires_flags": ["badge_use_done", "batch_log_done", "appointment_code_checked", "missing_recipient_done"], "hide_after_flag": "proxy_order_done", "follow_up": true},
						{"id": "empty_seat", "trail_title": "第三席", "title": "核對二號包廂的空位費", "dialogue": "ch2_empty_seat", "requires_flags": ["empty_chair_done", "booth_table_done", "clearance_fee_done", "bar_booking_done"], "hide_after_flag": "empty_seat_done", "follow_up": true},
						{"id": "missing_recipient", "title": "追問預約碼空白的接收欄", "dialogue": "ch2_missing_recipient", "requires_flag": "card_read_black_market_entry_hint", "hide_after_flag": "missing_recipient_done", "follow_up": true},
						{"id": "check_guarantee", "title": "在網咖核對拒保回條", "dialogue": "ch2_snake_reply", "requires_flags": ["snake_signature_done", "snake_guarantee_resolved"], "requires_decisions": {"snake_guarantee": "named"}, "hide_after_flag": "snake_reply_checked", "follow_up": true},
						{"id": "answer_snake", "title": "接蛇女的私人回電", "dialogue": "ch2_snake_reply", "requires_flags": ["snake_signature_done", "snake_guarantee_resolved"], "requires_decisions": {"snake_guarantee": "private"}, "hide_after_flag": "snake_reply_checked", "follow_up": true},
{"id": "custody_contact", "title": "安排原件核對委託（可略過）", "dialogue": "ch2_custody_contact", "requires_flags": ["warehouse_investigated", "ch2_investigation_complete"], "requires_evidence": "zhengtek_memo", "hide_after_flag": "custody_contact_sent"},
{"id": "branch_direction", "title": "整理第二章方向／換路", "dialogue": "ch2_branch_direction", "requires_missing_flags": ["ch2_branch_complete", "chapter_2_complete"]},
						{"id": "scan_unsent_backup", "title": "核對未寄出備份", "dialogue": "ch2_eye_unsent_backup", "requires_flag": "warehouse_investigated", "requires_evidences": ["original_backup_hint", "hao_ran_diary"], "scan_visual": "unsent_cache_cartridge", "scan_preview": "只讀封包標頭，再決定怎麼處理快取。", "scan_flag": "eye_backup_scanned", "scan_summary": "封包標頭分出家庭修復、實驗摘要與追蹤路由；辨認用途不等於獲准閱讀私人內容。", "scan_cost": 20.0, "scan_position": [0.78, 0.53], "hide_after_flag": "backup_handling_resolved"},
						{"id": "talk_to_kid", "title": "詢問小鬼", "dialogue": "ch2_kid_encounter", "hide_after_flag": "has_fake_id"},
						{"id": "call_mei_ling", "title": "回撥美玲，說明倉庫調查結果", "dialogue": "ch2_family_update", "requires_flag": "warehouse_investigated", "requires_evidence": "victim_list", "hide_after_flag": "family_update_resolved", "follow_up": true},
						{"id": "ajie_shift", "title": "聽阿傑留給夜班的口信", "dialogue": "ch2_ajie_shift", "requires_flags": ["warehouse_investigated", "bar_access_done"], "requires_evidence": "abyss_surveillance_delay_log", "requires_decisions": {"ajie_shift": "none"}, "follow_up": true},
						{"id": "conclude_chapter_2", "requires_branch_complete": true, "title": "確認回聲總部的進入路線", "dialogue": "ch2_conclude_investigation", "requires_flags": ["warehouse_investigated", "ch2_investigation_complete"], "hide_after_flag": "chapter_2_complete"}
					]
				},
				"memory_black_market": {
					"name": "記憶黑市",
					"description": "隱藏在廢棄地鐵站的地下市場。各種非法記憶在這裡交易。",
					"search_hint": "鷹眼觀察・查右側攤位的紙單",
					"connections": ["bitstorm_cafe", "sewer_passage", "auction_handover_room"],
					"requires_flag": "has_fake_id",
					"locked_hint": "網咖找小鬼辦身份晶片。只去交割後室可從下水道進入",
					"initial_dialogue": "ch2_memory_market_enter",
					"story_actions": [
						{"id": "quote_clock", "title": "請商人分開報價和交貨", "dialogue": "ch2_quote_clock", "requires_flag": "card_read_trade_ledger", "requires_evidences": ["trade_ledger"], "hide_after_flag": "quote_clock_done", "follow_up": true, "finding": "同一份報價列了三次，只有一筆留下交貨戳。"},
						{"id": "scan_market_claim", "title": "核對市場追討權", "dialogue": "ch2_eye_market_claim", "requires_flag": "market_trade_resolved", "scan_visual": "market_quote_docket", "scan_preview": "對照簽章後仍可拒絕附約。", "scan_flag": "eye_market_claim_scanned", "scan_summary": "市場報價權與第一章晶片交易分開。買過樣本才有原報價權；沒有簽約者不會憑空產生舊債。", "scan_cost": 20.0, "scan_position": [0.77, 0.57], "hide_after_flag": "market_claim_resolved"},
						{"id": "meet_ghost", "title": "尋找幽靈", "dialogue": "ch2_ghost_encounter", "requires_flag": "entered_market", "hide_after_flag": "ghost_encounter_resolved"},
						{"id": "choose_memory_trade", "title": "決定記憶交易方式與代價", "dialogue": "ch2_memory_trade_choice", "requires_flag": "entered_market", "hide_after_flag": "market_trade_resolved"}
					]
				},
				"abandoned_warehouse": {
					"name": "廢棄倉庫",
					"description": "回聲網路的據點之一。裡面堆滿了記憶提取設備。",
					"search_hint": "鷹眼觀察・沿右側機座找銘牌",
					"connections": ["sewer_passage"],
					"initial_dialogue": "ch2_warehouse_explore",
					"story_actions": [
						{"id": "recover_key", "title": "拉開卡住的工具抽屜", "dialogue": "ch2_recover_key", "requires_flag": "warehouse_investigated", "requires_missing_evidence": "rusty_key"},
						{"id": "hatch_print", "title": "沿舊圖找北門", "dialogue": "ch2_hatch_print", "requires_flag": "card_read_warehouse_map", "requires_evidences": ["warehouse_map"], "hide_after_flag": "hatch_print_done", "follow_up": true, "finding": "北門背面的三枚鉚釘通往三號泵房。"},
						{"id": "wall_stamp", "title": "核對牆上的半枚螺旋", "dialogue": "ch2_wall_stamp", "requires_flag": "deduced_wall_stamp", "requires_evidences": ["echo_symbol", "warehouse_map"], "hide_after_flag": "wall_stamp_done", "follow_up": true, "finding": "半枚螺旋指向地面維修線，沒有指認搬運者。"},
						{"id": "sample_seal", "title": "拿樣本封口比對清單", "dialogue": "ch2_sample_seal", "requires_flag": "deduced_sample_seal", "requires_evidences": ["memory_sample", "victim_list"], "hide_after_flag": "sample_seal_done", "follow_up": true, "finding": "封口對上一整盤，內容未播放，持有人待查。"},
						{"id": "offline_test", "trail_title": "回放停鍵", "title": "致電陳醫師，試離線停鍵", "dialogue": "ch2_offline_test", "requires_flags": ["player_note_done", "stop_test_done", "warning_revision_done", "warehouse_investigated"], "hide_after_flag": "offline_test_done", "follow_up": true},
						{"id": "chen_offer", "title": "照日記上的號碼打給陳醫師", "dialogue": "ch2_chen_offer", "requires_flags": ["warehouse_investigated", "patient_symptoms_done"], "requires_evidences": ["clinic_anonymous_case_note", "hao_ran_diary"], "requires_decisions": {"chen_offer": "none"}, "follow_up": true},
						{"id": "deep_batch", "title": "深入讀取舊維修索引（可略過；侵蝕 +18）", "dialogue": "ch2_deep_batch", "requires_flag": "eye_batch_scanned", "hide_after_flag": "deep_batch_read"},
{"id": "scan_warehouse_batch", "title": "掃描設備底座的維修批號", "dialogue": "ch2_scan_warehouse_batch", "requires_flag": "warehouse_investigated", "scan_visual": "warehouse_service_plate", "scan_preview": "找設備批號，決定先查照護或運送。", "scan_flag": "eye_batch_scanned", "scan_summary": "多台設備底座具有相同維修批號。接收代碼可用於查詢照護去向，運送封條可用於追查設備流轉。", "scan_cost": 20.0, "scan_position": [0.75, 0.6], "hide_after_flag": "warehouse_batch_resolved"}
					]
				},
				"zhengtek_exterior": {
					"name": "正和科技大樓外圍",
					"description": "正和科技總部的後門區域。趙明在這裡等你。",
					"search_hint": "鷹眼觀察・看後門中央的刷卡機",
					"connections": ["bitstorm_cafe", "sewer_passage", "civic_archive"],
					"initial_dialogue": "ch2_zhao_ming_meeting",
					"story_actions": [
						{"id": "stop_notice", "title": "請趙明翻出停用通知的附件", "dialogue": "ch2_stop_notice", "requires_flag": "card_read_zhengtek_memo", "requires_evidences": ["zhengtek_memo"], "hide_after_flag": "stop_notice_done", "follow_up": true, "finding": "停的是測試帳號，同一筆預算另有運費。"},
						{"id": "relay_rent", "title": "對照中繼站的租用欄", "dialogue": "ch2_relay_rent", "requires_flag": "deduced_relay_rent", "requires_evidences": ["zhengtek_memo", "comm_frequency"], "hide_after_flag": "relay_rent_done", "follow_up": true, "finding": "租金與中繼站號吻合，未確認接聽者。"},
						{"id": "scan_dispatch_clock", "title": "掃描後門出貨滾輪", "dialogue": "ch2_scan_dispatch_clock", "requires_evidence": "zhengtek_memo", "scan_visual": "dispatch_time_roller", "scan_preview": "對照停用日和出貨印痕，選擇保全或先示警。", "scan_flag": "eye_dispatch_scanned", "scan_summary": "備忘錄標示停用之後，同批設備仍有出貨。停用方案與停止搬運不是同一件事，簽收者仍須核對。", "scan_cost": 20.0, "scan_position": [0.52, 0.53], "hide_after_flag": "dispatch_record_resolved"},
						{"id": "verify_zhengtek_memo", "title": "核對倉庫紀錄與正和備忘錄", "dialogue": "ch2_verify_zhengtek_memo", "requires_flag": "warehouse_investigated", "requires_evidences": ["zhengtek_memo", "hao_ran_diary", "victim_list"], "hide_after_flag": "ch2_investigation_complete"}
					]
				},
				"referral_waiting_station": {
    "name": "離線轉介等候站",
    "description": "網咖附近的離線接收窗口。先查空白簽收，再到市政檔案室核對改派。",
    "search_hint": "鷹眼觀察・看左側櫃檯的叫號紙",
    "connections": [
      "bitstorm_cafe",
      "civic_archive"
    ],
    "requires_chapter_route": "clinic",
    "initial_dialogue": "ch2_referral_enter",
    "story_actions": [
            {
        "id": "referral_number",
        "title": "掃描叫號紙與接收簿",
        "dialogue": "ch2_referral_number",
        "requires_chapter_route": "clinic",
        "scan_visual": "referral_routing_stub", "scan_preview": "核對叫號與簽收。完整醫療交接還需市政回執。", "scan_flag": "eye_referral_scanned",
        "scan_summary": "R-17 重印退件，簽收欄仍空白；R-71 的簽名屬於別案，不可移用。",
        "scan_cost": 20.0,
        "scan_position": [
          0.3,
          0.48
        ],
        "hide_after_flag": "referral_number_checked",
        "requires_missing_flags": [
          "ch2_branch_complete"
        ]
      },
      {
        "id": "referral_priority",
        "title": "交接接收查詢／整批改派紀錄",
        "dialogue": "ch2_referral_priority",
        "requires_chapter_route": "clinic",
        "requires_flag": "referral_reroute_checked",
        "requires_evidences": [
          "hao_ran_diary",
          "victim_list"
        ],
        "hide_after_flag": "ch2_branch_complete"
      },
      {"id": "manual_referral", "title": "只留日記頁碼和清單編號（紙本交接）", "dialogue": "ch2_manual_referral", "requires_chapter_route": "clinic", "requires_evidences": ["hao_ran_diary", "victim_list"], "requires_missing_flags": ["ch2_branch_complete"]}
    ]
  },
  "auction_handover_room": {
    "name": "拍賣交割後室",
    "description": "黑市前台後方的樣本交割區。只讀封條，不需要打開他人的私人記憶。",
    "search_hint": "鷹眼觀察・沿著交割櫃找銅扣",
    "connections": [
      "memory_black_market",
      "sewer_passage"
    ],
    "requires_chapter_route": "black_market",
    "initial_dialogue": "ch2_auction_enter",
    "story_actions": [
            {
        "id": "auction_batch",
        "title": "掃描交割銅扣與新舊標籤",
        "dialogue": "ch2_auction_batch",
        "requires_chapter_route": "black_market",
        "scan_visual": "auction_dispatch_seal", "scan_preview": "核對新舊封條。簽不簽名可以稍後決定。", "scan_flag": "eye_auction_scanned",
        "scan_summary": "新標籤覆蓋同批舊維修壓痕；商品名與批號不能直接指認受害者身份。",
        "scan_cost": 20.0,
        "scan_position": [
          0.7,
          0.48
        ],
        "hide_after_flag": "auction_batch_checked",
        "requires_missing_flags": [
          "ch2_branch_complete"
        ]
      },
      {
        "id": "auction_access",
        "title": "決定交割表的查閱方式",
        "dialogue": "ch2_auction_access",
        "requires_chapter_route": "black_market",
        "requires_flag": "auction_batch_checked",
        "hide_after_flag": "auction_access_resolved",
        "requires_missing_flags": [
          "ch2_branch_complete"
        ]
      },
      {
        "id": "auction_priority",
        "title": "交接批次帳目／設備去向",
        "dialogue": "ch2_auction_priority",
        "requires_chapter_route": "black_market",
        "requires_flag": "auction_access_resolved",
        "requires_evidences": [
          "hao_ran_diary",
          "victim_list"
        ],
        "hide_after_flag": "ch2_branch_complete"
      },
      {"id": "manual_market", "title": "只留貨單存根號碼（紙本交接）", "dialogue": "ch2_manual_market", "requires_chapter_route": "black_market", "requires_evidences": ["hao_ran_diary", "victim_list"], "requires_missing_flags": ["ch2_branch_complete"]}
    ]
  },
"civic_archive": {
					"name": "市政離線檔案室",
					"description": "仍保留紙本回執與磁帶的市政閱覽室。調查撤回申請被送往何處。",
					"search_hint": "鷹眼觀察・查左側檔案櫃的複寫聯",
					"connections": ["bitstorm_cafe", "zhengtek_exterior", "referral_waiting_station"],
					"initial_dialogue": "ch2_civic_archive_enter",
					"story_actions": [
						{"id": "code_strip", "title": "列印不帶人名的接收代碼", "dialogue": "ch2_code_strip", "requires_flag": "card_read_victim_list", "requires_evidences": ["victim_list"], "hide_after_flag": "code_strip_done", "follow_up": true, "finding": "備妥匿名對照條，接收仍需本人確認。"},
						{"id": "counter_receipt", "trail_title": "窗口存根", "title": "查失蹤通報的第一張回執", "dialogue": "ch2_counter_receipt", "requires_flags": ["return_call_done", "custody_done", "ticket_stub_done", "queue_history_done"], "hide_after_flag": "counter_receipt_done", "follow_up": true},
{"id": "referral_reassigned", "title": "比對轉介站與市政改派回條", "dialogue": "ch2_referral_reassigned", "requires_chapter_route": "clinic", "requires_flags": ["referral_number_checked", "eye_withdrawal_scanned"], "hide_after_flag": "referral_reroute_checked", "requires_missing_flags": ["ch2_branch_complete"]},
						{"id": "check_returned_index", "title": "核對退件推車的公開索引", "dialogue": "ch2_archive_returned_index", "hide_after_flag": "archive_index_checked"},
						{"id": "scan_withdrawal_queue", "title": "讀取撤回申請的壓印回執", "dialogue": "ch2_scan_withdrawal_queue", "scan_visual": "withdrawal_carbon_copy", "scan_preview": "對照撤回時間。醫療交接與實驗室追問能共用這次讀取。", "scan_flag": "eye_withdrawal_scanned", "scan_summary": "R-17 撤回申請於 21:14 受理，21:21 被送入正和的治療佇列。紙本送出不等於實驗室已閱讀，還需接收與操作紀錄。", "scan_cost": 20.0, "scan_position": [0.295, 0.385], "hide_after_flag": "archive_route_resolved"}
					]
				},
				"sewer_passage": {
					"name": "下水道通道",
					"description": "連接各個地下場所的秘密通道。潮濕、黑暗，偶爾有老鼠經過。",
					"connections": ["bitstorm_cafe", "memory_black_market", "abandoned_warehouse", "zhengtek_exterior", "auction_handover_room"],
					"story_actions": [
						{"id": "channel_delay", "title": "送一段空白測試音", "dialogue": "ch2_channel_delay", "requires_flag": "card_read_comm_frequency", "requires_evidences": ["comm_frequency"], "hide_after_flag": "channel_delay_done", "follow_up": true, "finding": "送達先於接聽，綠燈只表示線路收到。"},
						{"id": "compare_ghost_identity_trace", "title": "比對幽靈的採樣時間與身份使用紀錄", "dialogue": "ch2_ghost_trace", "requires_flag": "warehouse_investigated", "requires_evidence": "victim_list", "hide_after_flag": "ghost_trace_verified"},
						{"id": "follow_up_ghost", "title": "回到離線頻道，處理對幽靈的承諾", "dialogue": "ch2_ghost_followup", "requires_flags": ["ghost_identity_resolved", "ghost_trace_verified"], "hide_after_flag": "ghost_followup_resolved"},
						{"id": "uncover_ghost_identity", "title": "核對幽靈的舊身份，決定是否保護他", "dialogue": "ch2_ghost_identity_reveal", "requires_flag": "warehouse_investigated", "requires_evidence": "victim_list", "hide_after_flag": "ghost_identity_resolved"}
					]
				}
			}
		},

		3: {
			"title": "回聲深處",
			"description": "深入回聲網路總部，面對真相。",
			"action_points": 20,
			"starting_location": "echo_network_hq",
			"locations": {
				"echo_network_hq": {
					"name": "回聲網路總部",
					"description": "地下第十層的高科技設施。冰冷的白色走廊和嗡嗡作響的伺服器。",
					"connections": ["secret_lab", "memory_space"],
					"initial_dialogue": "ch3_opening",
					"story_actions": [
						{"id": "ask_kai_zhao", "title": "拿自己的維護簽名問趙明", "dialogue": "ch3_kai_zhao_followup", "requires_flags": ["kai_memory_2_seen", "trusted_zhao_ming"], "requires_evidence": "authorization_order", "hide_after_flag": "kai_zhao_account_checked", "requires_missing_flags": ["final_choice_resolved", "case_resolved"]},
						{"id": "choose_hq_entry", "title": "在前室選擇進入總部的方式", "dialogue": "ch3_hq_entry", "hide_after_flag": "hq_entry_resolved"},
						{"id": "align_memory_corridor", "title": "比對記憶錯位走廊與授權紀錄", "dialogue": "ch3_memory_corridor", "requires_flag": "hq_entry_resolved", "hide_after_flag": "memory_corridor_aligned"},
						{"id": "plan_ghost_support", "title": "安排幽靈的一次協助", "dialogue": "ch3_ghost_support", "requires_flag": "hq_entry_resolved", "requires_decisions": {"hq_entry_route": "ghost", "hq_ghost_support": "none"}, "requires_missing_flags": ["final_choice_resolved", "case_resolved"]},
						{"id": "verify_core_custody", "title": "核對原件保管鏈／改用其他方法", "dialogue": "ch3_core_custody", "requires_flag": "memory_corridor_aligned", "requires_evidence": "authorization_order", "hide_after_flag": "hq_core_verified", "requires_missing_flags": ["core_evidence_secured", "final_choice_resolved", "case_resolved"]},
						{"id": "disable_corporate_access", "title": "停用企業資格，改查離線紀錄", "dialogue": "ch3_disable_corporate", "requires_decisions": {"hq_entry_route": "corporate"}, "hide_after_flag": "hq_corporate_access_disabled", "requires_missing_flags": ["final_choice_resolved", "case_resolved"]},
						{"id": "secure_core_evidence", "title": "封存伺服器的核心證據", "dialogue": "ch3_secure_core_evidence", "requires_flags": ["memory_corridor_aligned", "hq_core_verified"], "hide_after_flag": "core_evidence_secured", "requires_missing_flags": ["final_choice_resolved", "case_resolved"]},
						{"id": "verify_public_sources", "title": "核對三份原件與獨立稽核紀錄", "dialogue": "ch3_verify_public_sources", "requires_flags": ["core_evidence_secured", "xiao_confronted", "trusted_zhao_ming"], "requires_evidences": ["overwrite_report", "zhengtek_funding", "authorization_order"], "hide_after_flag": "public_sources_verified"},
						{"id": "review_public_record", "title": "確認或更新自己的行動紀錄", "dialogue": "ch3_review_public_record", "requires_flags": ["public_sources_verified", "trusted_zhao_ming"], "requires_missing_flags": ["final_choice_resolved", "case_resolved"]},
						{"id": "prepare_whistleblower_package", "title": "與趙明製作保護證人身份的舉報包", "dialogue": "ch3_zhao_whistleblower", "requires_flags": ["trusted_zhao_ming", "core_evidence_secured"], "requires_evidences": ["overwrite_report", "zhengtek_funding", "authorization_order"], "hide_after_flag": "zhao_whistleblower_package"}
					]
				},
				"secret_lab": {
					"name": "正和科技秘密實驗室",
					"description": "記憶覆寫技術的核心實驗室。蕭博士的領地。",
					"connections": ["echo_network_hq", "rooftop", "recovery_annex"],
					"initial_dialogue": "ch3_lab_arrival",
					"requires_flag": "memory_corridor_aligned",
					"story_actions": [
						{"id": "ask_kai_xiao", "title": "追問自己開過的回寫權限", "dialogue": "ch3_kai_xiao_followup", "requires_flags": ["kai_memory_2_seen", "xiao_confronted"], "requires_evidence": "authorization_order", "hide_after_flag": "kai_xiao_account_checked", "requires_missing_flags": ["final_choice_resolved", "case_resolved"]},
						{"id": "confront_dr_xiao", "title": "主動追問蕭博士", "dialogue": "ch3_dr_xiao_confrontation", "requires_flag": "memory_corridor_aligned", "hide_after_flag": "xiao_confronted", "requires_missing_flags": ["final_choice_resolved", "case_resolved"]},
						{"id": "read_isolation_report", "title": "自行核對設備與隔離報告", "dialogue": "ch3_device_report", "requires_flag": "memory_corridor_aligned", "hide_after_flag": "hq_device_report_checked", "requires_missing_flags": ["final_choice_resolved", "case_resolved"]},
						{"id": "prepare_rescue_exit", "title": "準備撤離出口／改用其他方法", "dialogue": "ch3_prepare_exit", "requires_flag": "memory_corridor_aligned", "hide_after_flag": "hq_exit_ready", "requires_missing_flags": ["hao_ran_rescued", "final_choice_resolved", "case_resolved"]},
						{"id": "deep_signature", "title": "深入讀取撤回緩衝（可略過；侵蝕 +18）", "dialogue": "ch3_deep_signature", "requires_flag": "eye_override_scanned", "hide_after_flag": "deep_signature_read", "requires_missing_flags": ["final_choice_resolved", "case_resolved"]},
{"id": "scan_override_console", "title": "掃描覆核站的本地簽章", "dialogue": "ch3_scan_override_console", "requires_flag": "xiao_confronted", "scan_flag": "eye_override_scanned", "scan_summary": "R-17 在本地已接收，之後有人簽章維持寫入排程。維持生命與繼續改寫有獨立控制，須與市政回執核對。", "scan_cost": 20.0, "scan_position": [0.22, 0.49], "hide_after_flag": "override_console_reviewed", "set_flag": "override_console_reviewed"},
						{"id": "challenge_xiao_records", "title": "拿紀錄追問蕭博士", "dialogue": "ch3_xiao_record_challenge", "requires_flag": "eye_override_scanned", "hide_after_flag": "xiao_record_challenge_resolved", "requires_missing_flags": ["final_choice_resolved", "case_resolved"]},
						{"id": "find_hao_ran", "title": "搜尋浩然", "dialogue": "ch3_hao_ran_found", "requires_flag": "memory_corridor_aligned", "hide_after_flag": "hao_ran_located", "requires_missing_flags": ["hao_ran_rescued", "final_choice_resolved", "case_resolved"]},
						{"id": "rescue_hao_ran", "title": "隔離覆寫裝置並救出浩然", "dialogue": "ch3_rescue_hao_ran", "requires_flags": ["hao_ran_located", "hq_exit_ready"], "requires_evidence": "overwrite_report", "hide_after_flag": "hao_ran_rescued", "requires_missing_flags": ["final_choice_resolved", "case_resolved"]},
						{"id": "ask_backup_permission", "title": "讓浩然決定備份用途", "dialogue": "ch3_backup_permission", "requires_flags": ["hao_ran_rescued", "backup_handling_resolved"], "requires_missing_flags": ["final_choice_resolved", "case_resolved"], "hide_after_flag": "backup_custody_resolved"}
					]
				},
				"memory_space": {
					"name": "凱的記憶空間",
					"description": "鷹眼觸發的內心空間。碎片化的記憶在這裡漂浮。",
					"connections": ["echo_network_hq"],
					"initial_dialogue": "ch3_echo_ai",
					"requires_flag": "memory_corridor_aligned",
					"story_actions": [
						{"id": "erosion_contact", "title": "處理迴響的接入要求（臨界侵蝕）", "dialogue": "ch3_erosion_contact", "min_erosion": 85, "requires_flag": "echo_contacted", "hide_after_flag": "erosion_contact_resolved", "requires_missing_flags": ["final_choice_resolved", "case_resolved"]},
{"id": "scan_memory_anchor", "title": "掃描記憶時間標記，留下甦醒紀錄", "dialogue": "ch3_scan_memory_anchor", "requires_flags": ["kai_memory_truth_reviewed", "hao_ran_rescued"], "requires_missing_flags": ["final_choice_resolved", "case_resolved"], "scan_flag": "eye_anchor_scanned", "scan_summary": "片段匯入時間與事件發生日期不同。外部生活紀錄或私信可以提供核對線索，都不能保證恢復後記得今天。", "scan_cost": 20.0, "scan_position": [0.18, 0.54], "hide_after_flag": "memory_anchor_resolved"},
						{"id": "record_kai_account", "title": "整理自己的維護責任與待查事項", "dialogue": "ch3_kai_account_response", "requires_flags": ["kai_zhao_account_checked", "kai_xiao_account_checked"], "hide_after_flag": "kai_account_response_recorded", "requires_missing_flags": ["final_choice_resolved", "case_resolved"]},
						{"id": "review_kai_fragment_1", "title": "記憶一：與趙明的內部調查", "dialogue": "ch3_kai_fragment_1", "hide_after_flag": "kai_memory_1_seen"},
						{"id": "review_kai_fragment_2", "title": "記憶二：與蕭博士的覆寫原型", "dialogue": "ch3_kai_fragment_2", "requires_flag": "kai_memory_1_seen", "hide_after_flag": "kai_memory_2_seen"},
						{"id": "review_kai_fragment_3", "title": "記憶三：核對測試者的同意紀錄", "dialogue": "ch3_kai_fragment_3", "requires_flags": ["kai_memory_2_seen", "xiao_confronted", "core_evidence_secured"], "hide_after_flag": "kai_memory_3_seen"},
						{"id": "decide_echo_fate", "title": "回應迴響的要求與記憶恢復代價", "dialogue": "ch3_echo_release_choice", "requires_flag": "kai_memory_truth_reviewed", "requires_missing_flags": ["final_choice_resolved", "case_resolved"], "hide_after_flag": "echo_choice_resolved"}
					]
				},
				"rooftop": {
					"name": "屋頂",
					"description": "正和科技大樓的屋頂。風雨交加。城市的霓虹燈在遠處閃爍。",
					"connections": ["secret_lab", "office_epilogue", "recovery_annex"],
					"story_actions": [
						{"id": "prepare_counter_receipt", "title": "請美玲決定是否親遞補件（正義之光）", "dialogue": "ch3_counter_receipt", "requires_flags": ["hao_ran_rescued", "counter_receipt_done"], "hide_after_flag": "counter_receipt_ready", "requires_missing_flags": ["final_choice_resolved", "case_resolved"], "follow_up": true},
						{"id": "prepare_proxy_order", "title": "跟浩然商量拒絕工號代簽（灰色交易）", "dialogue": "ch3_proxy_order", "requires_flags": ["hao_ran_rescued", "proxy_order_done"], "hide_after_flag": "proxy_order_ready", "requires_missing_flags": ["final_choice_resolved", "case_resolved"], "follow_up": true},
						{"id": "prepare_offline_test", "title": "把離線停鍵交給浩然試用（記憶重生）", "dialogue": "ch3_offline_test", "requires_flags": ["hao_ran_rescued", "offline_test_done"], "hide_after_flag": "offline_test_ready", "requires_missing_flags": ["final_choice_resolved", "case_resolved"], "follow_up": true},
						{"id": "check_hao_ran_aftercare", "title": "到避難間確認浩然的意願", "dialogue": "ch3_hao_ran_aftercare", "requires_flag": "hao_ran_rescued", "requires_missing_flags": ["final_choice_resolved", "case_resolved"], "hide_after_flag": "hao_ran_aftercare_resolved"},
						{"id": "hao_ran_reply", "title": "把陳醫師的口信帶給浩然", "dialogue": "ch3_hao_ran_reply", "requires_flags": ["hao_ran_rescued", "chen_offer_ready"], "requires_decisions": {"hao_ran_reply": "none"}, "requires_missing_flags": ["final_choice_resolved", "case_resolved"], "follow_up": true},
						{"id": "negotiate_grey_care", "title": "談妥交易的照護條款", "dialogue": "ch3_grey_care_terms", "requires_flags": ["hao_ran_rescued", "market_claim_resolved"], "requires_missing_flags": ["final_choice_resolved", "case_resolved"], "hide_after_flag": "grey_care_terms_resolved"},
						{
							"id": "choose_case_resolution",
							"title": "確認結局條件並作出最後決定",
							"dialogue": "ch3_rooftop_choice",
							"show_ending_requirements": true,
							"hide_after_flag": "final_choice_resolved"
						},
						{
							"id": "resolve_case",
							"title": "執行最後決定，迎向結局",
							"requires_flag": "final_choice_resolved",
							"hide_after_flag": "case_resolved",
							"use_calculated_ending": true,
							"ending_dialogues": ["ending_a_justice", "ending_b_grey_deal", "ending_c_memory_rebirth"]
						}
					]
				},
				"recovery_annex": {
					"name": "復健轉運間",
					"description": "實驗室旁暫時停用的復健空間。浩然救援後，可在此核對接收設備與回診資料。",
					"connections": ["secret_lab", "rooftop"],
					"requires_flag": "hao_ran_rescued",
					"initial_dialogue": "ch3_recovery_annex_enter",
					"story_actions": [
						{"id": "sit_with_hao_ran", "title": "暫停調查，問浩然現在需要什麼", "dialogue": "ch3_recovery_quiet", "requires_missing_flags": ["final_choice_resolved", "case_resolved"], "hide_after_flag": "recovery_quiet_resolved"},
						{"id": "batch_check", "title": "拿舊索引核對轉運設備", "dialogue": "ch3_batch_check", "requires_flag": "deep_batch_read", "hide_after_flag": "batch_device_quarantined", "requires_missing_flags": ["final_choice_resolved", "case_resolved"]},
{"id": "scan_recovery_route", "title": "核對轉運終端的待送收件者", "dialogue": "ch3_scan_recovery_route", "requires_missing_flags": ["final_choice_resolved", "case_resolved"], "scan_flag": "eye_recovery_scanned", "scan_summary": "待送的回診資料預設包含設備承包商收件者。可選離線紙本交接，或由本人確認後僅送指定醫師。", "scan_cost": 20.0, "scan_position": [0.855, 0.32], "hide_after_flag": "recovery_route_resolved"}
					]
				},
				"office_epilogue": {
					"name": "偵探辦公室（尾聲）",
					"description": "一切結束後。你的辦公室，雨還在下。",
					"requires_flag": "case_resolved",
					"initial_dialogue": "ch3_epilogue_family",
					"story_actions": [
						{"id": "read_case_aftermath", "title": "查看案件之後的未讀訊息", "dialogue": "ch3_epilogue_contacts", "requires_flag": "case_resolved", "hide_after_flag": "epilogue_contacts_read"},
						{
							"id": "resolve_case_epilogue",
							"title": "回顧案件",
							"use_calculated_ending": true,
							"ending_dialogues": ["ending_a_justice", "ending_b_grey_deal", "ending_c_memory_rebirth"]
						}
					],
					"connections": []
				}
			}
		},
	}
	return chapters.get(chapter, {})

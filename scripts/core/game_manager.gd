extends Node
## GameManager - Global game state singleton (autoload)
## Manages game state, collected evidence, chapter progression, and decision tracking.

signal evidence_collected(evidence_id: String)
signal chapter_changed(chapter: int)
signal action_points_changed(remaining: int)
signal game_state_changed(state: String)
signal erosion_increased(value: int)
signal kai_status_changed(message: String)

enum GameState { MAIN_MENU, PLAYING, DIALOGUE, EVIDENCE_BOARD, INTERROGATION, MEMORY_PREVIEW, PAUSED }

# Current game state
var current_state: GameState = GameState.MAIN_MENU
var current_chapter: int = 1
var current_location: String = ""

# Evidence system
var collected_evidence: Array[String] = []
var evidence_origins: Dictionary = {}
var evidence_connections: Array[Dictionary] = []  # [{from: id, to: id, correct: bool}]

# Time budget system
var action_points: int = 20
var max_action_points: int = 20

# Decision tracking for endings
const DEFAULT_DECISIONS: Dictionary = {
	"branch_story_version": 0,
	"kai_account_response": "none",
	"custody_contact": "none",
	"eye_erosion": 0,
	"ending_erosion": -1,
	"echo_intrusion": "none",
	"chapter_2_route": "none",
	"ch2_medical_priority": "none",
	"ch2_market_access": "none",
	"ch2_market_priority": "none",
	"grid_interpretation": "none",
	"warehouse_priority": "none",
	"archive_route": "none",
	"dispatch_record": "none",
	"xiao_accountability": "none",
	"recovery_channel": "none",
	"recovery_company": "none",
	"continuity_record": "none",
	"letter_response": "none",
	"family_greeting": "none",
	"chen_offer": "none",
	"hao_ran_reply": "none",
	"ajie_shift": "none",
	"snake_guarantee": "none",
	"first_question": "none",
	"ajie_statement": "none",
	"ajie_hypothesis": "none",
	"ajie_hypothesis_status": "pending",
	"ajie_verification_source": "",
	"market_claim_resolution": "none",
	"backup_handling": "none",
	"backup_custody": "none",
	"grey_care_terms": "none",
	"trusted_zhao_ming": false,
	"interrogation_pressure_ajie": 0,      # 0-100
	"interrogation_pressure_ghost": 0,
	"interrogation_pressure_dr_xiao": 0,
	"identity_exposed_market": false,
	"memory_attitude": "neutral",           # "accept", "deny", "neutral"
	"correct_deductions": 0,
	"total_evidence_collected": 0,
	"accepted_snake_deal": false,
	"rejected_snake_deal": false,
	"black_market_route_opened": false,
	"clinic_route_opened": false,
	"chapter_1_complete": false,
	"chapter_1_route_chosen": "none",
	"echo_trust_axis_seeded": false,
	"black_market_compromise_count": 0,
	"eagle_eye_overuse_count": 0,
	"chapter_2_complete": false,
	"ch2_evidence_channel": "undecided",
	"hao_ran_rescued": false,
	"family_update_choice": "none",
	"hao_ran_aftercare": "none",
	"memory_trade_method": "none",
	"ghost_identity_choice": "none",
	"ghost_followup_choice": "none",
	"hq_entry_route": "none",
	"hq_ghost_support": "none",
	"hq_core_method": "none",
	"hq_exit_method": "none",
	"hq_first_objective": "none",
	"public_record_reviewed": false,
	"public_record_facts": [],
	"public_ending_variant": "",
	"helped_ghost": false,
	"echo_fate": "undecided",
	"merged_with_echo": false,
	"memory_restoration_consented": false,
	"public_truth_ready": false,
	"final_resolution": "undecided",
	"resolved_ending": ""
}
var decisions: Dictionary = DEFAULT_DECISIONS.duplicate(true)

# Character affinity
var character_affinity: Dictionary = {
	"mei_ling": 0,
	"ajie": 0,
	"snake": 0,
	"dr_chen": 0,
	"ghost": 0,
	"zhao_ming": 0,
	"kid": 0,
	"dr_xiao": 0,
	"hao_ran": 0
}

# Dialogue flags - tracks which dialogues have been seen
var dialogue_flags: Dictionary = {}
var dialogue_history: Array[Dictionary] = []
var kai_status_events: Array[Dictionary] = []
var kai_observations: Array[String] = []
const KAI_OBSERVATIONS := {
	"player_feedback": "播放器向義眼回傳資料，視野出現陌生走廊；影像來源尚未確認。",
	"ajie_glare": "在酒吧核對資料時，視野邊緣的亮痕干擾閱讀。",
	"mei_recall": "與美玲談話時，需要重新核對筆記才能接回事情的先後。",
	"mei_name": "與美玲通話時，無法立即把她的聲音與名字接起來。",
	"ajie_recall": "結案後翻閱阿傑的紀錄時，需要筆記才能接回問話經過。"
}

# Eagle eye (augmented vision)
const SCAN_COST := 20.0
const SCAN_EROSION := 3
const eagle_eye_max_energy := 160.0
var eagle_eye_energy := eagle_eye_max_energy
var eagle_eye_active: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func new_game() -> void:
	SaveManager.pending_dialogue.clear()
	current_state = GameState.PLAYING
	current_chapter = 1
	current_location = "detective_office"
	collected_evidence.clear()
	evidence_origins.clear()
	evidence_connections.clear()
	action_points = 20
	max_action_points = 20
	dialogue_flags.clear()
	dialogue_flags["onboarding_v09"] = true
	dialogue_history.clear()
	kai_status_events.clear()
	kai_observations.clear()
	eagle_eye_energy = eagle_eye_max_energy
	eagle_eye_active = false
	_reset_decisions()
	decisions.branch_story_version = 1
	_reset_affinity()
	chapter_changed.emit(1)
	game_state_changed.emit("playing")

func _reset_decisions() -> void:
	decisions = DEFAULT_DECISIONS.duplicate(true)

func _reset_affinity() -> void:
	for key in character_affinity:
		character_affinity[key] = 0

# --- Evidence ---

func collect_evidence(evidence_id: String, source: String = "") -> void:
	var first := evidence_id not in collected_evidence
	if not first and (source.is_empty() or evidence_id not in ["comm_frequency", "warehouse_map", "trade_ledger", "memory_sample"]):
		return
	var locations: Dictionary = CaseData.get_chapter_data(current_chapter).get("locations", {})
	var record := {"chapter": current_chapter, "location": locations.get(current_location, {}).get("name", ""), "source": source}
	if first:
		collected_evidence.append(evidence_id)
		evidence_origins[evidence_id] = record
		decisions["total_evidence_collected"] += 1
		evidence_collected.emit(evidence_id)
		return

	# A second source corroborates the item. Never replace the first handoff or award a second card.
	var origin: Dictionary = evidence_origins.get(evidence_id, {"chapter": 2, "location": "", "source": ""})
	if origin.source == source and origin.location == record.location:
		return
	var others: Array = origin.get("corroboration", [])
	if record not in others:
		others.append(record)
		origin.corroboration = others
		evidence_origins[evidence_id] = origin

func get_chapter_two_findings() -> Dictionary:
	var entries := {}
	if current_chapter < 2:
		return entries
	for place in CaseData.get_chapter_data(2).locations.values():
		for action in place.get("story_actions", []):
			if not action.has("finding") or not meets_story_conditions(action):
				continue
			var status: String = "可追問｜%s・%s" % [place.name, action.title]
			if get_dialogue_flag(action.hide_after_flag):
				status = "已查證｜%s・%s" % [place.name, action.finding]
			elif current_chapter > 2:
				status = "第二章未追問｜" + str(action.title)
			for id in action.requires_evidences:
				if not entries.has(id):
					entries[id] = []
				entries[id].append(status)
	return entries

func get_saved_scene_scans() -> Array[Dictionary]:
	var records: Array[Dictionary] = []
	for chapter in [1, 2, 3]:
		for location in CaseData.get_chapter_data(chapter).locations.values():
			for action in location.get("story_actions", []):
				if action.has("scan_summary") and get_dialogue_flag(action.scan_flag):
					records.append({"chapter": chapter, "location": location.name, "action": action})
	return records

func get_receipt_finding() -> String:
	if get_dialogue_flag("ajie_terminal_verified"):
		var state: String = {"revised": "已修正", "supported": "已支持"}.get(decisions.ajie_hypothesis_status, "已查明")
		var source: String = {"paper": "收據＋交班紙本", "terminal": "收據＋終端佇列"}.get(decisions.ajie_verification_source, "已核對的收銀紀錄")
		var finding := state + "｜" + source + "：斷線重送，收據晚印了七分鐘。紀錄中沒有客人姓名。"
		if has_evidence("abyss_surveillance_delay_log"):
			return finding + "後室監控另有三分鐘清場紀錄，兩者不能混用。"
		if current_chapter == 1:
			return finding + ("監控另查後室原件。" if has_evidence("stranger_photo") else "拿收據問阿傑那晚的事。")
		return finding
	var topics := {"terminal": "終端是否延遲", "witness": "阿傑是否記錯時間", "monitor": "監控是否有異常"}
	var topic: String = topics.get(decisions.ajie_hypothesis, "七分鐘時間差的原因")
	if decisions.ajie_hypothesis == "witness" and not has_evidence("stranger_photo"):
		topic = "七分鐘時間差的原因"
	return "待驗證｜%s。" % topic + ("可回酒吧核對終端紀錄。" if current_chapter == 1 else "離開酒吧前未核對終端紀錄。")

func has_evidence(evidence_id: String) -> bool:
	return evidence_id in collected_evidence

func add_evidence_connection(from_id: String, to_id: String, is_correct: bool) -> bool:
	if from_id == to_id or not has_evidence(from_id) or not has_evidence(to_id):
		return false
	for connection in evidence_connections:
		if (connection.from == from_id and connection.to == to_id) or (connection.from == to_id and connection.to == from_id):
			if is_correct and not connection.get("correct", false):
				connection.correct = true
				decisions["correct_deductions"] += 1
				return true
			return false
	evidence_connections.append({"from": from_id, "to": to_id, "correct": is_correct})
	if is_correct:
		decisions["correct_deductions"] += 1
	return true

# --- Action Points ---

func spend_action_points(amount: int) -> bool:
	if amount < 0 or action_points < amount or SceneManager.is_transitioning():
		return false
	action_points -= amount
	action_points_changed.emit(action_points)
	return true

func rest() -> bool:
	if SceneManager.is_transitioning() or action_points >= max_action_points:
		return false
	action_points = max_action_points
	action_points_changed.emit(action_points)
	return true

# --- Chapter ---

func can_advance_chapter() -> bool:
	return current_chapter in [1, 2] and get_dialogue_flag("chapter_%d_complete" % current_chapter) and (current_chapter != 2 or is_chapter_branch_complete())

func get_chapter_2_route() -> String:
	var route: String = decisions.chapter_2_route
	if route == "none":
		route = str(decisions.chapter_1_route_chosen)
	if route not in ["clinic", "black_market"]:
		route = "black_market" if decisions.accepted_snake_deal else "clinic"
	return route

func is_chapter_branch_complete() -> bool:
	return int(decisions.branch_story_version) == 0 or get_dialogue_flag("ch2_branch_complete")

func _chapter_one_hint() -> String:
	if can_advance_chapter():
		return ""
	if get_dialogue_flag("ch1_return_to_snake") or has_evidence("black_market_entry_hint"):
		if get_dialogue_flag("snake_data_chip_choice_resolved"):
			return "回浩然的工作室整理線索，確認下一步的調查方向。"
		if not get_dialogue_flag("snake_broker_met"):
			return "帶晶片去深淵酒吧，向卡座裡的情報販子打聽拍賣入口。"
		return "蛇女還在深淵酒吧等你。帶晶片回去，決定是否交出副本。"
	if not has_evidence("commission_letter") or not has_evidence("work_id") or not has_evidence("abyss_receipt") or not get_dialogue_flag("knows_workshop_location"):
		return "回偵探辦公室，在「調查」裡整理美玲留下的委託資料。"

	# Suggest work at the current location first. None of these steps costs a reading.
	var need_room := not has_evidence("kai_eye_glitch_log")
	var need_film := not has_evidence("family_memory_clip")
	var need_booth := not has_evidence("masked_client_receipt")
	var need_clinic := not has_evidence("clinic_eye_warning_log")
	if current_location == "mei_ling_apartment":
		if need_room:
			if get_dialogue_flag("located_scan_broken_memory_player"):
				return "已找到播放器。在「調查」裡檢查，或用鷹眼對準後點一下。這次免費。"
			return "開鷹眼，讓中央小圈慢慢掃過浩然的房間。從床邊找起，對準後點一下，這次免費。"
		if need_film:
			return "和美玲一起看完家裡的錄影。「調查」裡可以免費回放。"
	if need_booth and current_location in ["abyss_bar", "abyss_bar_backroom"]:
		if not has_evidence("stranger_photo"):
			return "在「調查」裡拿收據問阿傑那晚的事。給他看紙本就行。"
		if current_location == "abyss_bar":
			return "阿傑給了照片。從地圖進後室，找那晚包廂的付款紀錄。"
		return "在「調查」裡查包廂紀錄，看看那晚誰付了錢。"
	if not need_room and need_clinic:
		if current_location == "dr_chen_clinic":
			return "在「調查」裡請陳醫師解讀義眼握手，留下維修紀錄。"
		if current_location == "east_district_street" or not need_film:
			return "義眼為什麼會回應？從東區街道去 Dr. 陳診所，請他解讀。"
	if need_room or need_film:
		if need_room and need_film and need_booth and not has_evidence("data_chip"):
			return "可先到公寓看錄影、去酒吧問收據，或經東區街道去工作室。三處都能免費調查。"
		if need_room:
			return "去美玲的公寓，用鷹眼搜查浩然的房間。找到的第一件實物可免費檢查。"
		return "還缺家裡的錄影。回公寓，陪美玲看完那一段。"
	if need_booth:
		if has_evidence("stranger_photo"):
			return "從深淵酒吧進後室，查包廂付款紀錄。"
		return "去深淵酒吧，拿收據問吧台的人，先查浩然見過誰。"
	if not get_dialogue_flag("deduced_ch1_three_evidence_gate"):
		return "診所和包廂各留了一筆紀錄。打開證據板，依序選兩張卡配對。配對免費。"
	if current_location == "hao_ran_workshop":
		return "線索已經能串起來了。在「調查」裡整理三份紀錄，決定下一步。"
	return "從東區街道回浩然的工作室，整理家裡的錄影和剛配對的兩份紀錄。"

func get_chapter_branch_hint() -> String:
	if current_chapter == 1:
		return _chapter_one_hint()
	if current_chapter == 3:
		if get_dialogue_flag("case_resolved"):
			return "案件已結束；可在事務所閱讀後續訊息。"
		if not get_dialogue_flag("hq_entry_resolved"):
			return "先在總部前室選擇入口；可以取消，再選另一種方法。"
		if not get_dialogue_flag("memory_corridor_aligned"):
			return "先核對走廊與授權令，再自行安排救援、取證與對質。"
		var remaining: Array[String] = []
		if not get_dialogue_flag("hao_ran_rescued"):
			remaining.append("救援：實驗室搜尋浩然、核對報告並準備出口")
		if not get_dialogue_flag("core_evidence_secured"):
			remaining.append("取證：總部核對保管鏈，再封存原件")
		if not get_dialogue_flag("xiao_confronted"):
			remaining.append("對質：可在實驗室主動追問蕭博士")
		return "可以先救人或先取證；核對錯誤可重試，也可換方法。\n" + "\n".join(remaining) if not remaining.is_empty() else "救援、取證與對質已完成。屋頂可查看各結局尚需的準備。"
	if current_chapter != 2:
		return ""
	if can_advance_chapter():
		return "已記下總部座標。從地圖前往第三章，離開後無法回訪。"
	if is_chapter_branch_complete():
		if not get_dialogue_flag("warehouse_investigated"):
			return "從下水道到廢棄倉庫，核對日記和清單。"
		if not get_dialogue_flag("ch2_investigation_complete"):
			return "到正和科技後門找趙明，用日記和清單核對備忘錄。"
		return "回比特風暴網咖確認總部路線。"
	return _chapter_two_handoff_hint()

# A paid scan can still be awaiting a free check. Switching routes keeps both.
func handoff_readings_needed(route: String) -> int:
	if route == "clinic":
		if get_dialogue_flag("referral_reroute_checked"):
			return 0
		var need_number := not get_dialogue_flag("eye_referral_scanned") and not get_dialogue_flag("referral_number_checked")
		return int(need_number) + int(not get_dialogue_flag("eye_withdrawal_scanned"))
	return int(not get_dialogue_flag("eye_auction_scanned") and not get_dialogue_flag("auction_batch_checked") and not get_dialogue_flag("auction_access_resolved"))

func handoff_cost_text(route: String) -> String:
	var needed := handoff_readings_needed(route)
	var left := remaining_scans()
	if needed == 0:
		return "深入交接已不必再花鷹眼。改交紙本也不會退還已用的次數。"
	if left < needed:
		return "紙本免費。深入交接還需 %d 次，這一局只剩 %d 次，休整不會補充。" % [needed, left]
	return "紙本免費，可省下 %d 次讀取。深入交接還需 %d 次，這一局剩 %d 次。" % [needed, needed, left]

func _chapter_two_handoff_hint() -> String:
	var medical := get_chapter_2_route() == "clinic"
	var desk := "轉介等候站" if medical else "交割後室"
	var have_files := has_evidence("hao_ran_diary") and has_evidence("victim_list")
	var paper := "可在%s只留編號，完成紙本交接。" % desk if have_files else "先從下水道到倉庫取日記和清單，才能交接。"
	var step := ""
	if medical:
		if remaining_scans() == 1 and handoff_readings_needed("clinic") == 2:
			return paper + "深入轉介需 2 次，只剩 1 次。也可回網咖改查交割。"
		if get_dialogue_flag("referral_reroute_checked"):
			step = "回轉介等候站選擇先等浩然的回電或先封存整批。"
		elif not get_dialogue_flag("referral_number_checked"):
			if get_dialogue_flag("eye_referral_scanned"):
				step = "回轉介等候站免費重看叫號紙，核對簽收欄。"
			elif remaining_scans() > 0:
				step = "到轉介等候站查叫號紙。"
		elif get_dialogue_flag("eye_withdrawal_scanned"):
			step = "到市政檔案室免費比對改派回條。"
		elif remaining_scans() > 0:
			step = "到市政檔案室查撤回回執，再比對改派。"
	elif get_dialogue_flag("auction_access_resolved"):
		step = "回交割後室選擇先保帳頁或追查設備。"
	elif get_dialogue_flag("auction_batch_checked"):
		step = "在交割後室選擇具名或公開查表，不耗鷹眼。"
	elif get_dialogue_flag("eye_auction_scanned"):
		step = "回交割後室免費重看封條，核對銅扣和標籤。"
	elif remaining_scans() > 0:
		step = "從下水道到交割後室查封條。"
	if step.is_empty():
		return paper if have_files else "從下水道到倉庫取日記和清單，再到%s辦紙本交接。" % desk
	return step + paper if have_files else paper + step

func advance_chapter() -> bool:
	if not can_advance_chapter() or SceneManager.is_transitioning():
		return false
	var next_chapter: int = current_chapter + 1
	var case_data: GDScript = preload("res://scripts/data/case_data.gd")
	var chapter_data: Dictionary = case_data.get_chapter_data(next_chapter)
	return await SceneManager.change_scene_with_chapter_title(
		str(chapter_data.get("starting_location", "")), next_chapter, str(chapter_data.get("title", ""))
	)

# --- Eagle Eye ---

func activate_eagle_eye() -> bool:
	if not eagle_eye_active:
		eagle_eye_active = true
		return true
	return false

func deactivate_eagle_eye() -> void:
	eagle_eye_active = false

func perform_eagle_eye_scan(cost: float, source: String = "一般掃描") -> bool:
	if current_state != GameState.PLAYING or not is_finite(cost) or cost <= 0.0 or eagle_eye_energy < cost:
		return false
	SaveManager.save_checkpoint(source)
	var was_active := eagle_eye_active
	if not was_active:
		activate_eagle_eye()
	_spend_scan(cost, source)
	if not was_active or eagle_eye_energy <= 0:
		deactivate_eagle_eye()
	return true

func add_eye_erosion(amount: int, source: String = "義眼讀取") -> void:
	if amount <= 0 or get_dialogue_flag("final_choice_resolved") or get_dialogue_flag("case_resolved"):
		return
	var previous := int(decisions.eye_erosion)
	decisions.eye_erosion = clampi(previous + amount, 0, 100)
	if int(decisions.eye_erosion) > previous:
		var message := "%s：侵蝕 +%d → %d/100" % [source, int(decisions.eye_erosion) - previous, int(decisions.eye_erosion)]
		_record_kai_status_event(message)
		erosion_increased.emit(int(decisions.eye_erosion))

func _record_kai_status_event(message: String) -> void:
	var location: Dictionary = preload("res://scripts/data/case_data.gd").get_chapter_data(current_chapter).get("locations", {}).get(current_location, {})
	kai_status_events.append({"chapter": current_chapter, "location": str(location.get("name", "未記錄地點")), "text": message})
	if kai_status_events.size() > 64:
		kai_status_events.pop_front()
	kai_status_changed.emit(message)

func record_kai_observation(observation: String) -> void:
	if observation not in KAI_OBSERVATIONS or observation in kai_observations:
		return
	kai_observations.append(observation)
	_record_kai_status_event(str(KAI_OBSERVATIONS[observation]))

func get_kai_condition_text() -> String:
	var lines: Array[String] = []
	for observation in kai_observations:
		lines.append("• " + str(KAI_OBSERVATIONS[observation]))
	return "\n\n".join(lines) if not lines.is_empty() else "尚無本版記下的異常經過。這不代表沒有症狀；舊存檔的過往細節不會自動補寫。"

func get_kai_connection_text() -> String:
	if decisions.resolved_ending == "ending_c_memory_rebirth":
		return "融合已完成；恢復前的同意紀錄保留。此頁不判定自我是否延續。"
	if decisions.echo_intrusion == "allowed":
		return "已允許迴響接入提示通道。這份授權不等於開始融合。"
	if decisions.echo_intrusion == "refused":
		return "已拒絕提示通道接入，依紙本與他人核對。"
	if get_dialogue_flag("echo_contacted"):
		return "已與迴響接觸；尚未授權提示通道接入。"
	if has_evidence("kai_eye_glitch_log"):
		return "曾收到播放器回傳的異常資料，來源仍待核對。"
	return "尚無已確認的外部接入紀錄。"

func get_eye_erosion() -> int:
	if int(decisions.ending_erosion) >= 0:
		return int(decisions.ending_erosion)
	return int(decisions.eye_erosion)

func get_erosion_stage() -> String:
	var value := get_eye_erosion()
	if value >= 85:
		return "臨界"
	if value >= 60:
		return "關係疏離"
	if value >= 30:
		return "記憶缺漏"
	return "穩定"

func _spend_scan(cost: float, source: String) -> void:
	eagle_eye_energy -= cost
	decisions["eagle_eye_overuse_count"] = decisions.get("eagle_eye_overuse_count", 0) + 1
	if decisions["eagle_eye_overuse_count"] >= 7:
		set_dialogue_flag("kai_eye_overuse_warning")
	add_eye_erosion(SCAN_EROSION, source)

func remaining_scans() -> int:
	return floori(eagle_eye_energy / SCAN_COST)

func card_reading_expired(item: Dictionary) -> bool:
	# Only a documented story opportunity expires. The evidence itself stays available.
	return item.has("eye_use") and current_chapter > int(item.get("eye_use_until", item.chapter))

func card_reading_hint(item: Dictionary) -> String:
	if card_reading_expired(item):
		var chapter := "第二章" if item.get("eye_use_until", item.chapter) == 2 else "第一章"
		return chapter + "調查已結束，僅能補讀內容。"
	return str(item.get("eye_use", ""))

func read_evidence_card(id: String, confirm_late := false) -> bool:
	if current_state != GameState.EVIDENCE_BOARD or not has_evidence(id):
		return false
	if get_dialogue_flag("card_read_" + id):
		return true
	if eagle_eye_energy < SCAN_COST or get_dialogue_flag("final_choice_resolved"):
		return false
	var item: Dictionary = preload("res://scripts/data/evidence_data.gd").get_evidence(id)
	if str(item.get("eye_reading", "")).is_empty() or (card_reading_expired(item) and not confirm_late):
		return false
	SaveManager.save_checkpoint("鷹眼讀取・" + str(item.name))
	set_dialogue_flag("card_read_" + id)
	_spend_scan(SCAN_COST, str(item.name))
	return true

# --- State ---

func set_state(new_state: GameState) -> void:
	current_state = new_state
	game_state_changed.emit(GameState.keys()[new_state].to_lower())

# --- Dialogue Flags ---

func set_dialogue_flag(flag: String, value: bool = true) -> void:
	if flag == "final_choice_resolved" and not value and not get_dialogue_flag("case_resolved"):
		decisions.ending_erosion = -1
	if flag == "final_choice_resolved" and value and not get_dialogue_flag(flag):
		decisions.ending_erosion = int(decisions.eye_erosion)
	dialogue_flags[flag] = value
	if flag == "ajie_terminal_verified" and value:
		_update_ajie_hypothesis_status()
	if flag in decisions and decisions[flag] is bool:
		decisions[flag] = value
	if value and current_chapter == 3 and decisions.hq_first_objective == "none":
		if flag in ["hao_ran_rescued", "core_evidence_secured"]:
			decisions.hq_first_objective = "rescue" if flag == "hao_ran_rescued" else "evidence"

func _update_ajie_hypothesis_status() -> void:
	match decisions.ajie_hypothesis:
		"terminal":
			decisions.ajie_hypothesis_status = "supported"
		"witness", "monitor":
			decisions.ajie_hypothesis_status = "revised"
		_:
			decisions.ajie_hypothesis_status = "confirmed"

func get_dialogue_flag(flag: String) -> bool:
	return dialogue_flags.get(flag, false)

func set_decision(decision_id: String, value: Variant) -> void:
	# Old mid-dialogue saves can still carry an unconditional result on a later line.
	if decision_id == "ajie_hypothesis_status" and get_dialogue_flag("ajie_terminal_verified"):
		_update_ajie_hypothesis_status()
		return
	if decision_id == "chapter_2_route" and (current_chapter != 2 or get_dialogue_flag("ch2_branch_complete") or value not in ["clinic", "black_market"]):
		return
	if decision_id == "hq_ghost_support":
		if current_chapter != 3 or decisions.hq_entry_route != "ghost" or decisions.hq_ghost_support != "none" or value not in ["rescue", "evidence"] or get_dialogue_flag("final_choice_resolved") or get_dialogue_flag("case_resolved"):
			return
		if get_dialogue_flag("hao_ran_rescued" if value == "rescue" else "core_evidence_secured"):
			return
	if decision_id in decisions:
		decisions[decision_id] = value
		if value is bool:
			dialogue_flags[decision_id] = value

func meets_story_conditions(data: Dictionary) -> bool:
	# Saves from before V0.13 can contain the old deep-read choice inside a dialogue.
	if data.get("set_flag") == "deep_receipt_read" and get_dialogue_flag("ajie_terminal_verified"):
		return false
	if get_eye_erosion() < int(data.get("min_erosion", 0)) or get_eye_erosion() > int(data.get("max_erosion", 100)):
		return false
	if data.get("requires_branch_complete", false) and not is_chapter_branch_complete():
		return false
	if data.has("requires_chapter_route") and get_chapter_2_route() != str(data.requires_chapter_route):
		return false
	if data.has("requires_public_liability"):
		var has_liability := not get_public_record_facts().is_empty()
		if get_dialogue_flag("case_resolved") and decisions.get("public_ending_variant", "") != "":
			has_liability = decisions.public_ending_variant == "accountable"
		if bool(data["requires_public_liability"]) != has_liability:
			return false
	var required_decisions: Dictionary = data.get("requires_decisions", {})
	for decision_id in required_decisions:
		if not decisions.has(decision_id) or decisions[decision_id] != required_decisions[decision_id]:
			return false
	var required_flags: Array = data.get("requires_flags", []).duplicate()
	if data.get("requires_flag", "") != "":
		required_flags.append(data["requires_flag"])
	for flag in required_flags:
		if not get_dialogue_flag(str(flag)):
			return false
	for flag in data.get("requires_missing_flags", []):
		if get_dialogue_flag(str(flag)):
			return false
	var required_evidence: Array = data.get("requires_evidences", []).duplicate()
	if data.get("requires_evidence", "") != "":
		required_evidence.append(data["requires_evidence"])
	for evidence_id in required_evidence:
		if not has_evidence(str(evidence_id)):
			return false
	if has_evidence(str(data.get("requires_missing_evidence", ""))):
		return false
	var ending_id: String = data.get("requires_ending", "")
	return ending_id == "" or can_reach_ending(ending_id)

# --- Ending Calculation ---

func get_public_record_facts() -> Array[String]:
	var facts: Array[String] = []
	if get_dialogue_flag("auction_invitation_used"):
		facts.append("使用拍賣交割引介，留下具名查閱紀錄")
	if decisions.get("ajie_statement", "none") == "coerced":
		facts.append("以鷹眼推算向阿傑施壓" + ("（已撤回指認）" if get_dialogue_flag("ajie_statement_retracted") else "（未撤回指認）"))
	if decisions.get("market_claim_resolution", "none") == "pledge":
		facts.append("交給市場的受害者聯絡路由")
	if decisions.get("backup_handling", "none") == "copied":
		facts.append("未經浩然同意複製私人備份" + ("（已交還並刪除私留副本）" if get_dialogue_flag("backup_copy_deleted") else ""))
	if decisions.get("accepted_snake_deal", false):
		facts.append("交給蛇女的晶片副本")
	if decisions.get("memory_trade_method", "none") in ["buy", "intrude"]:
		facts.append("購買市場線索，留下報價權" if decisions.memory_trade_method == "buy" else "侵入市場，留下裝置識別")
	if decisions.get("ghost_identity_choice", "none") == "expose" or get_dialogue_flag("ghost_identity_exposed"):
		facts.append("出賣幽靈身份；補救不撤銷外流")
	if get_dialogue_flag("released_echo_ai") or decisions.get("echo_fate", "undecided") == "release":
		facts.append("釋放受害者私人記憶")
	if decisions.get("hq_entry_route", "none") == "corporate":
		facts.append("使用他人的企業身份通行")
	if get_dialogue_flag("hq_named_lookup_used"):
		facts.append("以企業身份具名調閱或開啟撤離門；停用資格不刪除紀錄")
	# Legacy saves can retain a transaction count without the original branch keys.
	if int(decisions.get("black_market_compromise_count", 0)) > 0:
		facts.append("保留的交易次數：" + str(decisions.black_market_compromise_count))
	return facts

func review_public_record() -> void:
	if get_dialogue_flag("final_choice_resolved") or get_dialogue_flag("case_resolved") or not get_dialogue_flag("public_sources_verified"):
		return
	set_decision("public_record_facts", get_public_record_facts())
	set_decision("public_record_reviewed", true)

func calculate_ending() -> String:
	if get_dialogue_flag("case_resolved"):
		return str(decisions.get("resolved_ending", ""))
	if not get_dialogue_flag("final_choice_resolved"):
		return ""
	var endings := {"public": "ending_a_justice", "deal": "ending_b_grey_deal", "memory": "ending_c_memory_rebirth"}
	var ending_id: String = endings.get(decisions.get("final_resolution", "undecided"), "")
	return ending_id if can_reach_ending(ending_id) else ""

func is_public_ending_closed() -> bool:
	return decisions.ch2_evidence_channel == "independent"

func get_ending_requirements(ending_id: String) -> Array[String]:
	var missing: Array[String] = []
	if ending_id not in ["ending_a_justice", "ending_b_grey_deal", "ending_c_memory_rebirth"]:
		missing.append("尚未選擇結局")
		return missing
	if ending_id == "ending_a_justice" and is_public_ending_closed():
		missing.append("第二章只核對文件，趙明沒有署名。本周目已關閉公開舉報")
		return missing
	if current_chapter != 3:
		missing.append("進入第三章")
	var required_flags := {
		"hao_ran_rescued": "將浩然從提取椅安全救出",
		"xiao_confronted": "完成與蕭博士的對質",
		"core_evidence_secured": "封存伺服器中的核心證據"
	}
	var required_evidence := {
		"overwrite_report": "取得記憶覆寫技術報告",
		"zhengtek_funding": "取得正和科技資金流向",
		"authorization_order": "取得高層授權令"
	}
	if ending_id == "ending_a_justice":
		required_flags.merge({"trusted_zhao_ming": "第二章請趙明署名", "public_truth_ready": "確認公開證據鏈", "zhao_whistleblower_package": "完成保護證人身份的舉報包"})
		required_flags["public_sources_verified"] = "在總部核對獨立稽核紀錄與三份核心證據"
		if not decisions.get("public_record_reviewed", false) or decisions.get("public_record_facts", []) != get_public_record_facts():
			missing.append("在總部確認最新行動紀錄與交接責任")
	elif ending_id == "ending_c_memory_rebirth":
		required_flags.merge({"kai_memory_truth_reviewed": "核對三段真實記憶", "echo_choice_resolved": "回應迴響的要求", "memory_restoration_consented": "同意承擔記憶恢復的代價"})
		if decisions.get("memory_attitude", "neutral") != "accept" or decisions.get("echo_fate", "undecided") != "merge":
			missing.append("選擇與迴響融合並恢復記憶")
	for flag in required_flags:
		if not get_dialogue_flag(flag):
			missing.append(required_flags[flag])
	for evidence_id in required_evidence:
		if not has_evidence(evidence_id):
			missing.append(required_evidence[evidence_id])
	return missing

func can_reach_ending(ending_id: String) -> bool:
	return get_ending_requirements(ending_id).is_empty()

func complete_case(ending_id: String) -> void:
	if ending_id != "" and ending_id == calculate_ending():
		if ending_id == "ending_a_justice" and not get_dialogue_flag("case_resolved"):
			set_decision("public_ending_variant", "joint" if get_public_record_facts().is_empty() else "accountable")
		set_decision("resolved_ending", ending_id)
		set_dialogue_flag("case_resolved")

# --- Save Data ---

func get_save_data() -> Dictionary:
	return {
		"current_chapter": current_chapter,
		"current_location": current_location,
		"collected_evidence": collected_evidence.duplicate(),
		"evidence_origins": evidence_origins.duplicate(true),
		"evidence_connections": evidence_connections.duplicate(true),
		"action_points": action_points,
		"decisions": decisions.duplicate(true),
		"character_affinity": character_affinity.duplicate(),
		"dialogue_flags": dialogue_flags.duplicate(),
		"dialogue_history": dialogue_history.duplicate(true),
		"kai_status_events": kai_status_events.duplicate(true),
		"kai_observations": kai_observations.duplicate(),
		"scan_budget_version": 1,
		"eagle_eye_energy": eagle_eye_energy
	}

func load_save_data(data: Dictionary) -> void:
	SaveManager.pending_dialogue.clear()
	kai_status_events.clear()
	kai_observations.clear()
	var saved_events: Variant = data.get("kai_status_events", [])
	if saved_events is Array:
		for event in saved_events.slice(maxi(0, saved_events.size() - 64)):
			if event is Dictionary and event.get("text") is String and event.get("location") is String and event.get("chapter") in [1, 2, 3]:
				kai_status_events.append(event.duplicate(true))
	var saved_observations: Variant = data.get("kai_observations", [])
	if saved_observations is Array:
		for observation in saved_observations:
			if observation is String and observation in KAI_OBSERVATIONS and observation not in kai_observations:
				kai_observations.append(observation)
	current_chapter = data.get("current_chapter", 1)
	current_location = data.get("current_location", "detective_office")
	collected_evidence.assign(data.get("collected_evidence", []))
	evidence_origins = data.get("evidence_origins", {}).duplicate(true)
	evidence_connections.assign(data.get("evidence_connections", []))
	action_points = data.get("action_points", 20)
	_reset_decisions()
	decisions.merge(data.get("decisions", {}), true)
	decisions.eye_erosion = clampi(int(decisions.eye_erosion), 0, 100)
	decisions.ending_erosion = clampi(int(decisions.ending_erosion), -1, 100)
	# Reuse the same pair guard to repair duplicate/reversed legacy connections.
	var saved_connections := evidence_connections.duplicate(true)
	evidence_connections.clear()
	decisions["correct_deductions"] = 0
	for connection in saved_connections:
		add_evidence_connection(str(connection.get("from", "")), str(connection.get("to", "")), bool(connection.get("correct", false)))
	_reset_affinity()
	character_affinity.merge(data.get("character_affinity", {}), true)
	dialogue_flags = data.get("dialogue_flags", {}).duplicate(true)
	# Earlier saves kept some correct pairs without a deduction flag. Never infer a visit.
	for pair in evidence_connections:
		if pair.get("correct", false):
			var deduction := EvidenceBoard.get_connection_flag(pair.from, pair.to)
			if not deduction.is_empty():
				dialogue_flags[deduction] = true
	if get_dialogue_flag("ajie_terminal_verified"):
		_update_ajie_hypothesis_status()
	dialogue_history.clear()
	var history: Variant = data.get("dialogue_history", [])
	if history is Array:
		for entry in history.slice(maxi(0, history.size() - 300)):
			if entry is Dictionary and entry.get("speaker") is String and entry.get("text") is String:
				record_dialogue(entry.speaker, entry.text)
	# Preserve legacy progress without inventing which objective happened first.
	if not data.get("decisions", {}).has("hq_first_objective") and (get_dialogue_flag("hao_ran_rescued") or get_dialogue_flag("core_evidence_secured")):
		decisions.hq_first_objective = "legacy"
	for decision_id in decisions:
		if decisions[decision_id] is bool:
			if dialogue_flags.has(decision_id):
				decisions[decision_id] = dialogue_flags[decision_id]
			else:
				dialogue_flags[decision_id] = decisions[decision_id]
	decisions["total_evidence_collected"] = collected_evidence.size()
	# Old pending public choices predate source verification and disclosure.
	# Reopen the decision rather than trapping the player behind the new gates.
	if not get_dialogue_flag("case_resolved") and get_dialogue_flag("final_choice_resolved") and decisions.get("final_resolution", "undecided") == "public" and not can_reach_ending("ending_a_justice"):
		set_dialogue_flag("final_choice_resolved", false)
		set_decision("final_resolution", "undecided")
	eagle_eye_active = false
	if data.get("scan_budget_version", 0) == 1:
		eagle_eye_energy = clampf(float(data.get("eagle_eye_energy", eagle_eye_max_energy)), 0.0, eagle_eye_max_energy)
	else:
		# The old rechargeable gauge did not record lifetime spending. Its scan flags did.
		eagle_eye_energy = eagle_eye_max_energy
		var cases = preload("res://scripts/data/case_data.gd")
		for chapter in [1, 2, 3]:
			for location in cases.get_chapter_data(chapter).locations.values():
				for action in location.get("story_actions", []):
					if action.has("scan_flag") and get_dialogue_flag(action.scan_flag):
						eagle_eye_energy = maxf(0.0, eagle_eye_energy - float(action.scan_cost))
	set_state(GameState.PLAYING)

func record_dialogue(speaker: String, text: String) -> void:
	if text.is_empty():
		return
	# ponytail: retain 300 read pages; a searchable archive can replace this if needed.
	dialogue_history.append({"speaker": speaker, "text": text})
	if dialogue_history.size() > 300:
		dialogue_history.pop_front()

func is_story_action_available(action: Dictionary) -> bool:
	var done: String = action.get("hide_after_flag", "")
	if not done.is_empty() and get_dialogue_flag(done):
		return false
	return meets_story_conditions(action) and (not action.get("use_calculated_ending", false) or not calculate_ending().is_empty())

func can_list_investigation(action: Dictionary) -> bool:
	if not action.has("scan_position") or get_dialogue_flag("located_" + str(action.id)):
		return true
	# Older saves recorded completed readings but did not track finding the object.
	if action.has("scan_flag"):
		return get_dialogue_flag(action.scan_flag)
	return action.id == "scan_broken_memory_player" and has_evidence("broken_memory_player")

func is_investigation_review(action: Dictionary) -> bool:
	if action.get("id") == "review_case_materials":
		return has_evidence("commission_letter") and has_evidence("work_id") and has_evidence("abyss_receipt") and get_dialogue_flag("knows_workshop_location")
	if action.has("scan_flag"):
		return get_dialogue_flag(action.scan_flag)
	if action.has("review_after_flag"):
		return get_dialogue_flag(action.review_after_flag)
	return action.has("review_after_evidence") and has_evidence(action.review_after_evidence)

func get_case_times() -> Array[String]:
	var times: Array[String] = []
	if has_evidence("eleven_pm_call_log"):
		times.append("23:00　家用終端｜來電響了一聲，沒有號碼。")
	if has_evidence("street_camera_gap"):
		times.append("23:04–23:11　街口監控｜七分鐘沒有畫面。")
	if get_dialogue_flag("call_nodes_compared"):
		times.append("按兩邊的鐘，來電早四分鐘。公共節點沒有留下分機。")
	if get_dialogue_flag("ajie_terminal_verified"):
		times.append("晚七分鐘　吧台收據｜斷線後重送，紙本晚印。")
	elif get_dialogue_flag("eye_ajie_receipt_scanned"):
		times.append("晚七分鐘　吧台收據｜結帳和列印有落差，原因待查。")
	if has_evidence("abyss_surveillance_delay_log"):
		times.append("延遲三分鐘　二號包廂｜三支鏡頭的清場紀錄。")
	if get_dialogue_flag("two_sevens_compared"):
		times.append("阿傑指給我看的交易編號，只能對上收銀機。兩筆七分鐘還連不起來。")
	return times

func get_case_summary() -> String:
	var lines: Array[String] = ["鷹眼剩 %d 次・侵蝕 %d/100・%s（休整不降低）" % [remaining_scans(), get_eye_erosion(), get_erosion_stage()]]
	var hint := get_chapter_branch_hint()
	if not hint.is_empty():
		lines.append("下一步｜" + hint)
	elif can_advance_chapter():
		lines.append("本章已完成。從地圖前往下一章，離開後就無法回訪。")
	if not get_first_question().is_empty():
		lines.append("\n留給浩然的問題｜" + get_first_question())
		if get_dialogue_flag("first_question_answered"):
			lines.append("浩然在辦公室看過這一頁。他的話留在我們之間。")
		elif current_chapter == 1:
			lines.append("換章前可回工作室重新整理，改寫最後一行。")
	var chip := get_chip_history()
	if has_evidence("data_chip") and not chip.is_empty():
		lines.append("\n晶片去向｜深淵酒吧")
		lines.append_array(chip)
	var trails := _evidence_trails()
	if not trails.is_empty():
		lines.append("\n追查中的物證｜配對後記得回現場")
		lines.append_array(trails)
	var results: PackedStringArray = []
	for entries in get_chapter_two_findings().values():
		for result: String in entries:
			if result.begins_with("已查證") and result not in results:
				results.append(result)
	if not results.is_empty():
		lines.append("\n第二章｜現場查證")
		lines.append_array(results)
	var promises := _get_case_promises()
	if not promises.is_empty():
		lines.append("\n記在案外｜答應過他們的事")
		lines.append_array(promises)
	var times := get_case_times()
	if not times.is_empty():
		lines.append("\n那一晚｜時刻和延遲分開記")
		lines.append_array(times)
	var pending := _available_investigations()
	if not pending.is_empty():
		lines.append("\n可去哪裡查｜尚未完成的調查")
		lines.append_array(pending)
	var notes: Array[String] = []
	if get_dialogue_flag("deep_receipt_read") and not get_dialogue_flag("ajie_terminal_verified"):
		notes.append("已取得重送序號。" + ("可回酒吧找交班紙本。" if current_chapter == 1 else "第一章未核對交班紙本。"))
	if get_dialogue_flag("deep_batch_read"):
		notes.append("維修索引：" + ("已核對並隔離轉運設備。" if get_dialogue_flag("batch_device_quarantined") else "待核對；救援後到轉運間比對底座。"))
	if get_dialogue_flag("deep_signature_read"):
		notes.append("緩衝序號：可向蕭博士追問本地接收。完整撤回時序仍需其他來源。")
	if get_dialogue_flag("eye_ajie_receipt_scanned") or get_dialogue_flag("ajie_terminal_verified"):
		notes.append(get_receipt_finding())
	elif has_evidence("abyss_receipt"):
		notes.append("收據能證明誰到過酒吧嗎？" if not has_evidence("stranger_photo") else "收據和照片指向同一間包廂。面具底下的人是誰？")
	if get_dialogue_flag("kai_memory_2_seen"):
		notes.append("維護簽名與記憶需要互證。回憶不能補出未查到的經過。")
	if current_chapter == 3 and not get_dialogue_flag("kai_zhao_account_checked"):
		notes.append("趙明的見聞尚待核對。建立信任後可在總部詢問。")
	if current_chapter == 3 and not get_dialogue_flag("kai_xiao_account_checked"):
		notes.append("蕭博士如何使用那次權限？可在實驗室對質後追問。")
	if get_dialogue_flag("kai_zhao_account_checked"):
		notes.append("已問趙明：他見過清單與簽名，沒有目擊實驗室操作。")
	if get_dialogue_flag("kai_xiao_account_checked"):
		notes.append("已問蕭博士：授權時間可核對。他的動機仍屬口述。")
	if not notes.is_empty():
		lines.append("\n調查筆記")
		lines.append_array(notes)
	lines.append("\n已確認｜目前持有的來源（%d 件）" % collected_evidence.size())
	if collected_evidence.is_empty():
		lines.append("尚未接到委託或取得證據。")
	var evidence := preload("res://scripts/data/evidence_data.gd").get_all_evidence()
	for evidence_id in collected_evidence:
		lines.append("• " + str(evidence.get(evidence_id, {}).get("name", evidence_id)))
	return "\n".join(lines)

# Use the investigation's own gates. A late card reading never counts as an interview.
func _evidence_trails() -> Array[String]:
	var lines: Array[String] = []
	var hints := {
		"return_call_done": "用來電和退案單問美玲",
		"custody_done": "帶退案單與街口影像到警署",
		"ticket_stub_done": "在警署對號碼單和退案單",
		"queue_history_done": "選讀號碼單，到警署查轉窗",
		"badge_use_done": "帶委託信和工作證查出勤",
		"batch_log_done": "在工作室對晶片和設備日誌",
		"appointment_code_checked": "拿通訊錄音和預約表回診所",
		"player_note_done": "在公寓對維修便條和播放器",
		"stop_test_done": "在診所比對匿名病歷和義眼警告",
		"warning_revision_done": "選讀義眼警告，回診所問舊版",
		"empty_chair_done": "帶收據和照片去吧台",
		"booth_table_done": "在後室比對包廂付款單和照片",
		"clearance_fee_done": "在後室對照監控延遲和付款單",
		"bar_booking_done": "選讀收據，向阿傑查訂位",
	}
	var later := {
		"missing_recipient_done": "選讀黑市入口提示，到網咖問接收欄",
		"warehouse_investigated": "先去廢棄倉庫調查"
	}
	for place in CaseData.get_chapter_data(2).locations.values():
		for action in place.get("story_actions", []):
			if not action.has("trail_title"):
				continue
			var missing: PackedStringArray = []
			var started := false
			var next_step := ""
			for flag in action.requires_flags:
				if later.has(flag):
					if not get_dialogue_flag(flag):
						next_step = later[flag]
				elif get_dialogue_flag(flag):
					started = true
				else:
					missing.append(hints[flag])
			if not started:
				continue
			var status := ""
			if not missing.is_empty():
				status = "、".join(missing) if current_chapter == 1 else "第一章未查完，現場已關閉。"
			elif get_dialogue_flag(action.hide_after_flag):
				status = "已在%s查證。" % place.name
				if action.id != "empty_seat":
					if get_dialogue_flag(action.id + "_ready"):
						status += "屋頂已談妥。"
					elif not get_dialogue_flag("final_choice_resolved"):
						status += "救出浩然後，在屋頂定案前談。"
			elif current_chapter > 2:
				status = "第二章未查證，已離開現場。"
			elif not next_step.is_empty():
				status = "第二章・" + next_step
			else:
				status = "第二章・%s，%s" % [place.name, action.title]
			lines.append("• %s｜%s" % [action.trail_title, status])
	return lines

func _available_investigations() -> Array[String]:
	var lines: Array[String] = []
	var chapter: Dictionary = load("res://scripts/data/case_data.gd").get_chapter_data(current_chapter)
	for location_id in chapter.get("locations", {}):
		var location: Dictionary = chapter.locations[location_id]
		if not meets_story_conditions(location):
			continue
		var titles: Array[String] = []
		for action in location.get("story_actions", []):
			if not is_story_action_available(action) or is_investigation_review(action):
				continue
			if not can_list_investigation(action):
				var hint_text: String = location.get("search_hint", "")
				if not hint_text.is_empty() and hint_text not in titles:
					titles.append(hint_text)
				continue
			var title := str(action.get("summary_title", action.title))
			if location_id == "abyss_bar" and not get_dialogue_flag("visited_abyss_bar"):
				title = title.replace("阿傑", "吧台的人")
			if action.has("scan_flag"):
				title += "（選讀，剩 %d 次）" % remaining_scans() if remaining_scans() else "（額度已用完）"
			titles.append(title)
		if not titles.is_empty():
			lines.append(str(location.name) + "：" + "、".join(titles))
	return lines

func get_chip_history() -> Array[String]:
	var history: Array[String] = []
	if decisions.accepted_snake_deal:
		history.append("原件在我手上。蛇女已取走一份副本，往後的流向不明。")
	elif decisions.rejected_snake_deal:
		history.append("拒絕交易。原件留在身邊，沒交副本給蛇女。")
	if not get_dialogue_flag("snake_signature_done"):
		return history
	match decisions.snake_guarantee:
		"named":
			history.append("我具名登記拒保，市場能查到我的名字。")
			if get_dialogue_flag("snake_reply_checked"):
				history.append("拒保回條記下了一次退件，副本仍在外面。" if decisions.accepted_snake_deal else "回條上只有拒保登記，這個櫃檯沒有貨號。")
			elif current_chapter <= 2:
				history.append("到第二章比特風暴網咖核對回條。")
			else:
				history.append("離開網咖前，沒核對到回條。")
		"private":
			if get_dialogue_flag("snake_reply_checked"):
				history.append("蛇女私下回過電話。我沒錄音，不能把她列作證人。")
			elif current_chapter <= 2:
				history.append("到第二章比特風暴網咖接私人回電，記得杯墊要攤平。")
			else:
				history.append("留了私下聯絡的約定，沒接到回電。")
		"none":
			history.append("簽章能問價，還不知道誰願意作保。")
	return history

func get_first_question() -> String:
	match decisions.first_question:
		"dinner": return "為什麼特地留下那頓生日晚餐？"
		"message": return "你為什麼點名要我看播放器？"
		"wake": return "手動喚醒我義眼的人，是你嗎？"
		"payer": return "那個臨時付款代碼，你認得嗎？"
	return ""

func _get_case_promises() -> Array[String]:
	var notes: Array[String] = []
	match decisions.family_greeting:
		"taps": notes.append("美玲會先敲兩下，等浩然接下一句。")
		"kitchen": notes.append("美玲會把電話挪到廚房，讓浩然聽聽家裡。")
	match decisions.ajie_shift:
		"appeal": notes.append("已陪阿傑具名申訴代班扣薪，沒有指認監控操作人。")
		"log": notes.append("已匿名送出雙聯交班簿，沒有替夜班具名。")
	match decisions.hao_ran_reply:
		"paper": notes.append("浩然把紙留給自己，想借一塊能親手翻面的休息牌。")
		"phone": notes.append("浩然自己撥了分機，約好明天再打。")
		"wait": notes.append("浩然請我轉告陳醫師，今晚不用等。")
		"none":
			if not get_dialogue_flag("final_choice_resolved"):
				match decisions.chen_offer:
					"paper": notes.append("等浩然脫險，去屋頂問他想不想收下白紙。")
					"phone": notes.append("等浩然脫險，去屋頂問他要不要診所的分機號碼。")
	return notes

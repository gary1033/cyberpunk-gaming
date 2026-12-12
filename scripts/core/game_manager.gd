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
	if evidence_id not in collected_evidence:
		collected_evidence.append(evidence_id)
		var locations: Dictionary = CaseData.get_chapter_data(current_chapter).get("locations", {})
		evidence_origins[evidence_id] = {"chapter": current_chapter,
			"location": locations.get(current_location, {}).get("name", ""), "source": source}
		decisions["total_evidence_collected"] += 1
		evidence_collected.emit(evidence_id)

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
		return state + "｜" + source + "：七分鐘是交易重送，不能指認人影。" + ("後室監控另有三分鐘清場紀錄，兩者不能混用。" if has_evidence("abyss_surveillance_delay_log") else "監控是否被處理，仍需查後室原件。")
	var topics := {"terminal": "終端是否延遲", "witness": "阿傑是否記錯時間", "monitor": "是否與監控清場有關", "none": "七分鐘時間差的原因"}
	return "待驗證｜%s。收據只有時間差，可回酒吧核對終端重送紀錄。" % topics.get(decisions.get("ajie_hypothesis", "none"), "七分鐘時間差的原因")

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

func get_chapter_branch_hint() -> String:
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
	if current_chapter == 1 and (get_dialogue_flag("ch1_return_to_snake") or has_evidence("black_market_entry_hint")) and not get_dialogue_flag("snake_data_chip_choice_resolved"):
		if not get_dialogue_flag("snake_broker_met"):
			return "帶晶片去深淵酒吧，向卡座裡的情報販子打聽拍賣入口。"
		return "蛇女還在深淵酒吧等你。帶晶片回去，決定是否交出副本。"
	if current_chapter != 2 or int(decisions.branch_story_version) == 0:
		return ""
	if get_dialogue_flag("ch2_branch_complete"):
		return "路線交接已完成；核對倉庫與正和備忘錄後，回網咖確認總部路線。"
	if get_chapter_2_route() == "clinic":
		if remaining_scans() == 0 and not get_dialogue_flag("ch2_branch_complete"):
			return "帶倉庫日記與受害者清單到轉介等候站，紙本也能交接。"
		if not get_dialogue_flag("referral_number_checked"):
			return "被退回的求救：到離線轉介等候站，掃描叫號紙與接收簿。"
		if not get_dialogue_flag("referral_reroute_checked"):
			return "被退回的求救：到市政檔案室掃描撤回回執，再比對改派回條。"
		return "被退回的求救：取得倉庫日記與受害者清單後，回等候站決定交接。"
	if remaining_scans() == 0 and not get_dialogue_flag("ch2_branch_complete"):
		return "帶倉庫日記與受害者清單到交割後室，紙本貨單也能交接。"
	if not get_dialogue_flag("auction_batch_checked"):
		return "被標價的人：到拍賣交割後室，掃描銅扣與新舊標籤。"
	if not get_dialogue_flag("auction_access_resolved"):
		return "被標價的人：在交割後室決定如何查閱交割表。"
	return "被標價的人：取得倉庫日記與受害者清單後，回後室決定保帳或追運輸。"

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
	add_eye_erosion(3, source)

func remaining_scans() -> int:
	return floori(eagle_eye_energy / SCAN_COST)

func read_evidence_card(id: String) -> bool:
	if current_state != GameState.EVIDENCE_BOARD or not has_evidence(id):
		return false
	if get_dialogue_flag("card_read_" + id):
		return true
	if eagle_eye_energy < SCAN_COST or get_dialogue_flag("final_choice_resolved"):
		return false
	var item: Dictionary = preload("res://scripts/data/evidence_data.gd").get_evidence(id)
	if str(item.get("eye_reading", "")).is_empty():
		return false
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

func get_ending_requirements(ending_id: String) -> Array[String]:
	var missing: Array[String] = []
	if ending_id not in ["ending_a_justice", "ending_b_grey_deal", "ending_c_memory_rebirth"]:
		missing.append("尚未選擇結局")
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
		required_flags.merge({"trusted_zhao_ming": "取得趙明信任", "public_truth_ready": "確認公開證據鏈", "zhao_whistleblower_package": "完成保護證人身份的舉報包"})
		required_flags["public_sources_verified"] = "在總部核對獨立稽核紀錄與三份核心證據"
		if not decisions.get("public_record_reviewed", false) or decisions.get("public_record_facts", []) != get_public_record_facts():
			missing.append("在總部確認最新行動紀錄，交代自己的交易與資料外流")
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

func get_case_summary() -> String:
	var lines: Array[String] = ["侵蝕 %d/100・%s（休整不降低）" % [get_eye_erosion(), get_erosion_stage()], "已確認｜目前持有的來源"]
	if get_dialogue_flag("deep_receipt_read"):
		lines.append("重送序號：" + ("已與紀錄核對，仍不能認人。" if get_dialogue_flag("ajie_terminal_verified") else "待核對；回酒吧找交班紙本。"))
	if get_dialogue_flag("deep_batch_read"):
		lines.append("維修索引：" + ("已核對並隔離轉運設備。" if get_dialogue_flag("batch_device_quarantined") else "待核對；救援後到轉運間比對底座。"))
	if get_dialogue_flag("deep_signature_read"):
		lines.append("緩衝序號：可向蕭博士追問本地接收；完整撤回時序仍需其他來源。")
	if collected_evidence.is_empty():
		lines.append("尚未接到委託或取得證據。")
	for evidence_id in collected_evidence:
		var evidence: Dictionary = load("res://scripts/data/evidence_data.gd").get_evidence(evidence_id)
		lines.append("• " + str(evidence.get("name", evidence_id)))
	lines.append("\n仍有疑問｜不把推測當成結論")
	if has_evidence("abyss_receipt") and not get_dialogue_flag("ajie_terminal_verified"):
		lines.append("收據時間是否等於人在場的時間？可在酒吧核對結帳與列印時間。")
	if get_dialogue_flag("ajie_terminal_verified"):
		lines.append("收銀重送已核對；不能單靠時間推定客人身份。")
	if get_dialogue_flag("kai_memory_2_seen"):
		lines.append("維護簽名與記憶需要互證；回憶不能補出未查到的經過。")
		if not get_dialogue_flag("kai_zhao_account_checked"):
			lines.append("趙明的見聞尚待核對；建立信任後可在總部詢問。")
		if not get_dialogue_flag("kai_xiao_account_checked"):
			lines.append("蕭博士如何使用那次權限？可在實驗室對質後追問。")
	if get_dialogue_flag("kai_zhao_account_checked"):
		lines.append("已問趙明：他見過清單與簽名，沒有目擊實驗室操作。")
	if get_dialogue_flag("kai_xiao_account_checked"):
		lines.append("已問蕭博士：授權時間可核對；他的動機仍屬口述。")
	lines.append("\n可去哪裡查｜目前已開放的地點")
	var hint := get_chapter_branch_hint()
	if not hint.is_empty():
		lines.append(hint)
	var chapter: Dictionary = load("res://scripts/data/case_data.gd").get_chapter_data(current_chapter)
	for location_id in chapter.get("locations", {}):
		var location: Dictionary = chapter.locations[location_id]
		if not meets_story_conditions(location):
			continue
		var titles: Array[String] = []
		for action in location.get("story_actions", []):
			if action.get("use_calculated_ending", false) and calculate_ending().is_empty():
				continue
			if meets_story_conditions(action) and not get_dialogue_flag(str(action.get("hide_after_flag", ""))):
				titles.append(str(action.title))
		if not titles.is_empty():
			lines.append(str(location.name) + "：" + "、".join(titles))
	return "\n".join(lines)

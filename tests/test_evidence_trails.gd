extends "res://tests/test_playthrough.gd"
## Exercise all sixteen chapter-one links, four investigations and their actual ending text.
## Run with --headless --audio-driver Dummy --script res://tests/test_evidence_trails.gd.

const TRAILS := {
	"counter_receipt": ["return_call_done", "custody_done", "ticket_stub_done", "queue_history_done"],
	"proxy_order": ["badge_use_done", "batch_log_done", "appointment_code_checked", "missing_recipient_done"],
	"offline_test": ["player_note_done", "stop_test_done", "warning_revision_done", "warehouse_investigated"],
	"empty_seat": ["empty_chair_done", "booth_table_done", "clearance_fee_done", "bar_booking_done"]
}
const PAYOFFS := {
	"ending_a_justice": ["counter_receipt", "第一張回執"],
	"ending_b_grey_deal": ["proxy_order", "代簽退件"],
	"ending_c_memory_rebirth": ["offline_test", "先問我"]
}


func _run() -> void:
	gm = root.get_node("GameManager")
	sm = root.get_node("SceneManager")
	saves = root.get_node("SaveManager")
	saves.save_directory = "user://test_evidence_trails/"
	Engine.time_scale = 20.0
	for ending_id in ENDINGS:
		ending_under_test = "trails/" + ending_id
		trace.clear()
		if not await _playthrough(ending_id) or not _save_roundtrip() or failed:
			failed = true
			break
		print("TRAILS_ROUTE ", ending_id, " scans_left=", gm.remaining_scans())
	_restore_test_save()
	Engine.time_scale = 1.0
	root.get_node("AudioManager").release_playback()
	await create_timer(0.6).timeout
	await process_frame
	print("TRAILS_FAIL" if failed else "TRAILS_PASS")
	quit(1 if failed else 0)


func _interview(id: String) -> void:
	var before: int = gm.remaining_scans()
	var pair_flag := ""
	# This script runs as a standalone SceneTree, before autoloads are available at parse time.
	var board = load("res://scripts/gameplay/evidence_board.gd")
	for action in current_scene._get_available_story_actions():
		if action.get("dialogue") == id and str(action.get("requires_flag", "")).begins_with("deduced_"):
			pair_flag = action.requires_flag
			var lead: String = board.get_pair_lead(pair_flag)
			_check(action.title in lead and "可追問" in lead, "Missing lead from pair to " + id)
	if not await _action(id):
		return
	_check(not last_dialogue_text.is_empty() and gm.remaining_scans() == before, "Free interview: " + id)
	if not pair_flag.is_empty():
		_check("已查證" in board.get_pair_lead(pair_flag), "Stale prompt after " + id)
	_locked_action(id)


func _chapter_one(ending_id: String) -> bool:
	await _move("mei_ling_apartment")
	for id in ["ch1_hao_ran_drawer_search", "ch1_original_backup_album", "ch1_family_memory_clip", "ch1_kai_eye_glitch_scan", "ch1_eleven_pm_call_log"]:
		await _action(id)
	_locked_action("ch1_player_note")
	await _move("east_district_street")
	await _move("old_city_police_outpost")
	await _action("ch1_old_city_queue_ticket")
	await _action("ch1_old_city_police_outpost")
	_locked_action("ch1_ticket_stub")
	await _move("east_district_street")
	await _action("ch1_street_camera_gap")
	await _deduce_available()
	await _move("old_city_police_outpost")
	await _interview("ch1_ticket_stub")
	_check("選讀號碼單" in gm.get_case_summary(), "A partial interview should leave a useful note")
	await _interview("ch1_custody")
	await _read_board_cards(["old_city_queue_ticket"])
	await _interview("ch1_queue_history")
	await _move("east_district_street")
	await _move("mei_ling_apartment")
	await _interview("ch1_player_note")
	await _interview("ch1_return_call")
	await _move("east_district_street")
	await _move("hao_ran_workshop")
	await _action("ch1_hao_ran_encrypted_message")
	await _action("ch1_comm_recording")
	_locked_action("ch1_batch_log")
	await _deduce_available()
	await _interview("ch1_badge_use")
	await _interview("ch1_batch_log")
	await _move("east_district_street")
	await _move("dr_chen_clinic", ["chen_details"])
	await _action("ch1_clinic_anonymous_case_note")
	await _action("ch1_dr_chen_clinic_followup")
	_locked_action("ch1_stop_test")
	await _deduce_available()
	await _interview("ch1_appointment_code")
	await _interview("ch1_stop_test")
	await _read_board_cards(["clinic_eye_warning_log"])
	await _interview("ch1_warning_revision")
	await _move("east_district_street")
	await _move("abyss_bar", ["ajie_ask", "ajie_receipt"])
	_locked_action("ch1_empty_chair")
	await _deduce_available()
	await _interview("ch1_empty_chair")
	await _read_board_cards(["abyss_receipt"])
	await _interview("ch1_bar_booking")
	var market := ending_id == "ending_b_grey_deal"
	await _action("ch1_snake_data_chip_choice", ["snake_trade_accept" if market else "snake_trade_reject"])
	await _move("abyss_bar_backroom")
	await _action("ch1_abyss_surveillance_delay_log")
	await _action("ch1_abyss_backroom_investigation")
	_locked_action("ch1_clearance_fee")
	_locked_action("ch1_booth_table")
	await _deduce_available()
	await _interview("ch1_booth_table")
	await _interview("ch1_clearance_fee")
	await _move("abyss_bar")
	await _move("east_district_street")
	await _move("hao_ran_workshop")
	await _action("ch1_three_evidence_inference", ["route_black_market" if market else "route_clinic"])
	_check(gm.collected_evidence.size() == 23 and gm.evidence_connections.size() == 16 and gm.decisions.correct_deductions == 16, "Missing chapter-one evidence or pair")
	_check(gm.remaining_scans() == 5, "Only the three chosen cards should cost energy")
	if not failed:
		await _check_legacy_pairs()
	return not failed and _save_roundtrip()


func _check_legacy_pairs() -> void:
	var original: Dictionary = gm.get_save_data().duplicate(true)
	var legacy := original.duplicate(true)
	for key in ["badge_use", "batch_log", "empty_chair", "player_note"]:
		legacy.dialogue_flags.erase(key + "_done")
	for key in ["badge_owner", "batch_log", "empty_chair", "player_note"]:
		legacy.dialogue_flags.erase("deduced_" + key)
	for pair in legacy.evidence_connections:
		if "hao_ran_drawer_note" in [pair.from, pair.to]:
			pair.correct = false
		var first: String = pair.from
		pair.from = pair.to
		pair.to = first
	gm.load_save_data(legacy)
	for key in ["badge_owner", "batch_log", "empty_chair"]:
		_check(gm.get_dialogue_flag("deduced_" + key), "Legacy reversed pair not recovered: " + key)
	for key in ["badge_use", "batch_log", "empty_chair", "player_note"]:
		_check(not gm.get_dialogue_flag(key + "_done"), "Load invented an interview: " + key)
	_check(not gm.get_dialogue_flag("deduced_player_note") and gm.decisions.correct_deductions == 15, "A legacy wrong guess cannot become a free deduction")
	current_scene._open_evidence_board()
	var board = current_scene.get_node("EvidenceBoardLayer").get_child(0)
	board._handle_connection("broken_memory_player")
	board._handle_connection("hao_ran_drawer_note")
	_check(gm.get_dialogue_flag("deduced_player_note") and gm.decisions.correct_deductions == 16 and gm.evidence_connections.size() == 16, "Recheck should repair a legacy guess in place")
	board.close()
	await process_frame
	gm.load_save_data(original)


func _investigate(trail: String) -> void:
	var id := "ch2_" + trail
	# One missing visit, reading or prerequisite must be enough to block the action.
	for flag in TRAILS[trail]:
		if not _check(gm.get_dialogue_flag(flag), "Missing actual investigation: " + flag):
			return
		gm.set_dialogue_flag(flag, false)
		_locked_action(id)
		gm.set_dialogue_flag(flag)
	await _interview(id)
	_check(gm.get_dialogue_flag(trail + "_done"), "Incomplete investigation: " + id)


func _check_archive_art() -> void:
	var before: Dictionary = gm.get_save_data()
	current_scene._open_archive()
	await process_frame
	var archive = get_first_node_in_group("reading_panel")._tabs.get_tab_control(4)
	archive._chapter.select(1)
	archive._chapter.item_selected.emit(1)
	var images: Dictionary = {}
	for record in archive._records:
		if record.chapter != 1 or record.kind != "證據":
			continue
		var button := archive._content.get_node_or_null(NodePath(record.id)) as Button
		if not _check(button != null and button.icon != null, "Missing thumbnail " + record.id):
			return
		button.pressed.emit()
		var words: PackedStringArray = []
		var path := ""
		for child in archive._content.get_children():
			if child is Label:
				words.append(child.text)
			if child is TextureRect and child.texture:
				path = child.texture.resource_path
		var shown := "\n".join(words)
		_check(path != "" and path == button.icon.resource_path and not images.has(path), "Shared or missing picture: " + record.id)
		images[path] = record.id
		_check(record.item.description in shown and gm.evidence_origins[record.id].source in shown, "Archive text: " + record.id)
		if record.id == "hao_ran_drawer_note":
			_check("已查證" in shown and "停鍵" in shown, "The new pair must remember the visit")
		archive._back.pressed.emit()
	_check(images.size() == 23 and before == gm.get_save_data(), "All unique records should be free")
	get_first_node_in_group("reading_panel").queue_free()
	await process_frame


func _next_chapter(expected_chapter: int) -> bool:
	if not await super._next_chapter(expected_chapter):
		return false
	await _check_archive_art()
	if expected_chapter == 2:
		_check("第二章・選讀黑市入口提示" in gm.get_case_summary(), "Proxy note did not cross chapters")
		_locked_action("ch2_proxy_order")
		await _read_board_cards(["black_market_entry_hint"])
		_locked_action("ch2_proxy_order")
		await _interview("ch2_missing_recipient")
		await _investigate("proxy_order")
		await _investigate("empty_seat")
		await _move("civic_archive")
		await _investigate("counter_receipt")
		await _move("bitstorm_cafe")
		_check(gm.remaining_scans() == 4, "All four trails share one eight-reading budget")
	return not failed and _save_roundtrip()


func _move(target: String, choices: Array = []) -> bool:
	if not await super._move(target, choices):
		return false
	if target == "abandoned_warehouse":
		await _investigate("offline_test")
	elif target == "rooftop":
		var before: int = gm.remaining_scans()
		for payoff in PAYOFFS.values():
			var trail: String = payoff[0]
			var id := "ch3_" + trail
			gm.set_dialogue_flag(trail + "_done", false)
			_locked_action(id)
			gm.set_dialogue_flag(trail + "_done")
			await _action(id, ["end"])
			_check(not gm.get_dialogue_flag(trail + "_ready"), "Postponing committed " + trail)
			await _action(id, [trail + "_accept"])
			_check(gm.get_dialogue_flag(trail + "_ready"), "Failed to choose " + trail)
			_locked_action(id)
		_check(gm.get_case_summary().count("屋頂已談妥") == 3, "Notebook lost a prepared outcome")
		_check(gm.remaining_scans() == before and gm.decisions.final_resolution == "undecided", "An optional follow-up chose a resolution or spent energy")
		_save_roundtrip()
	return not failed


func _play_ending(ending_id: String) -> bool:
	var original: Dictionary = gm.get_save_data().duplicate(true)
	var markers: Array = PAYOFFS[ending_id]
	# Drop each thread independently. Keep the other preparations so neither can stand in for this choice.
	for missing in [markers[0] + "_ready", "empty_seat_done"]:
		gm.set_dialogue_flag(missing, false)
		_locked_action("ch3_" + markers[0])
		if not await super._play_ending(ending_id):
			return false
		var without_one := "".join(last_dialogue_text)
		_check((markers[1] in without_one) == (missing == "empty_seat_done"), "Ending changed the wrong trail: " + missing)
		_check(("空椅" in without_one) == (missing != "empty_seat_done"), "Bar outcome is not independent")
		gm.load_save_data(original.duplicate(true))
	if not await super._play_ending(ending_id):
		return false
	var special := "".join(last_dialogue_text)
	_check("空椅" in special, "Missing independent bar outcome")
	for route in PAYOFFS:
		_check((PAYOFFS[route][1] in special) == (route == ending_id), "Wrong evidence outcome in " + ending_id)
	return not failed

extends "res://tests/test_playthrough.gd"

var deepen := false
var allow_contact := false

func _run() -> void:
	gm = root.get_node("GameManager")
	sm = root.get_node("SceneManager")
	saves = root.get_node("SaveManager")
	Engine.time_scale = 20.0
	var original_directory: String = saves.save_directory
	var directory := "user://erosion_test_%d/" % Time.get_ticks_usec()
	saves.save_directory = directory
	gm.new_game()
	_check(gm.perform_eagle_eye_scan(20.0) and gm.get_eye_erosion() == 3, "Successful scan costs erosion")
	gm.eagle_eye_energy = 0.0
	_check(not gm.perform_eagle_eye_scan(20.0) and gm.get_eye_erosion() == 3, "Failed scan costs no erosion")
	gm.rest()
	_check(gm.get_eye_erosion() == 3, "Rest cannot erase erosion")
	for threshold in [0, 29, 30, 59, 60, 84, 85, 100]:
		gm.decisions.eye_erosion = threshold
		_check(gm.meets_story_conditions({"min_erosion": threshold, "max_erosion": threshold}), "Inclusive erosion boundaries")
		for ending in ENDINGS:
			var count := 0
			for line in DialogueDataScript.get_dialogue(ending):
				if (line.has("min_erosion") or line.has("max_erosion")) and not line.has("requires_decisions") and gm.meets_story_conditions(line):
					count += 1
			_check(count == 1, "Exactly one memory-cost outcome per ending")
	gm.set_dialogue_flag("final_choice_resolved")
	gm.decisions.eye_erosion = 0
	_check(gm.get_eye_erosion() == 100, "Final choice freezes outcome")
	_check(saves.save_game(1) and saves.load_game(1) and gm.get_eye_erosion() == 100, "Frozen erosion survives disk save/load")
	var legacy: Dictionary = gm.get_save_data()
	legacy.decisions.erase("eye_erosion")
	legacy.decisions.erase("ending_erosion")
	gm.load_save_data(legacy)
	_check(gm.get_eye_erosion() == 0, "Old saves are not retroactively charged")
	gm.new_game()
	gm.current_location = "abyss_bar"
	gm.set_dialogue_flag("visited_abyss_bar")
	gm.collect_evidence("abyss_receipt")
	sm.change_scene("abyss_bar")
	await _settle()
	await _action("ch1_eye_ajie_statement", ["end"])
	var before: int = gm.get_eye_erosion()
	await _action("ch1_eye_ajie_statement", ["end"])
	_check(gm.get_eye_erosion() == before, "Replaying saved scan is free")
	await _action("ch1_deep_receipt", ["end"])
	_check(gm.get_eye_erosion() == before and not gm.get_dialogue_flag("deep_receipt_read"), "Declining deep read preserves state")
	await _action("ch1_deep_receipt", ["read"])
	_check(gm.get_eye_erosion() == before + 18, "Explicit deep read charges once")
	await _locked_action("ch1_deep_receipt")
	await _action("ch1_receipt_paper", ["verified"])
	_check(gm.get_dialogue_flag("ajie_terminal_verified"), "Deep evidence unlocks alternative paper verification")
	deepen = true
	for ending in ["ending_a_justice", "ending_c_memory_rebirth"]:
		allow_contact = ending == "ending_c_memory_rebirth"
		intrusive_trade = true
		p1_accountable = false
		hq_rescue_first = p1_accountable
		scan_expansion = true
		alternate_scans = p1_accountable
		ending_under_test = ending
		await _playthrough(ending)
		_check(gm.get_eye_erosion() >= 85, "Critical erosion earned through real scans: %d" % gm.get_eye_erosion())
		_check(gm.decisions.echo_intrusion == ("allowed" if allow_contact else "refused"), "Contact follows explicit choice")
		_check(gm.decisions.resolved_ending == ending, "Erosion does not replace the chosen case ending")
	saves.save_directory = original_directory
	for file in DirAccess.get_files_at(directory):
		DirAccess.remove_absolute(directory + file)
	DirAccess.remove_absolute(directory)
	print("EROSION_FAIL" if failed else "EROSION_PASS")
	sm.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)

func _action(dialogue_id: String, choices: Array = [], expected_evidence: Array = []) -> bool:
	if not await super._action(dialogue_id, choices, expected_evidence):
		return false
	if not deepen:
		return true
	if dialogue_id == "ch1_snake_data_chip_choice" and not gm.get_dialogue_flag("eye_ajie_receipt_scanned"):
		if not await super._action("ch1_eye_ajie_statement", ["hypothesis_terminal"]):
			return false
		if not await super._action("ch1_deep_receipt", ["read"]):
			return false
	var followups := {"ch1_eye_ajie_statement": "ch1_deep_receipt", "ch2_scan_warehouse_batch": "ch2_deep_batch", "ch3_scan_override_console": "ch3_deep_signature"}
	if dialogue_id in followups:
		if not await super._action(followups[dialogue_id], ["read"]):
			return false
		if dialogue_id == "ch3_scan_override_console":
			if not await super._action("ch3_xiao_record_challenge", ["challenge_buffer"]):
				return false
			_check(gm.decisions.xiao_accountability == "local_only" and not gm.get_dialogue_flag("xiao_record_challenge_resolved"), "Partial evidence permits a limited answer without closing further inquiry")
		return true
	if dialogue_id == "ch3_scan_recovery_route":
		return await super._action("ch3_batch_check", ["checked"])
	if dialogue_id == "ch3_scan_memory_anchor":
		if "--render-check" in OS.get_cmdline_user_args():
			root.size = Vector2i(854, 480)
			current_scene._show_scan_journal()
			await process_frame
			await process_frame
			RenderingServer.force_draw(false)
			var folder := "res://docs/verification/local/erosion"
			DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
			root.get_texture().get_image().save_png(folder.path_join("erosion-journal.png"))
			current_scene.get_node("ScanJournal").queue_free()
			await process_frame
		return await super._action("ch3_erosion_contact", ["allow" if allow_contact else "refuse"])
	return true

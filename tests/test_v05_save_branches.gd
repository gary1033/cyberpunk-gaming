extends "res://tests/test_playthrough.gd"

func _run() -> void:
	gm = root.get_node("GameManager")
	sm = root.get_node("SceneManager")
	saves = root.get_node("SaveManager")
	Engine.time_scale = 20.0
	var original_directory: String = saves.save_directory
	var test_directory := "user://v05_test_%d/" % Time.get_ticks_usec()
	saves.save_directory = test_directory
	saves.autosave_enabled = true
	gm.new_game()
	sm.change_scene("detective_office")
	await _settle()
	_check(saves.has_save(0), "First conversation gets a separate checkpoint")
	await _dialogue()
	for slot in [1, 2, 3]:
		gm.action_points = 10 + slot
		_check(saves.save_game(slot), "Manual slot saved")
		_check(saves.get_save_info(slot).chapter == 1, "Slot metadata is readable")
	var bytes_before := FileAccess.get_file_as_bytes(saves._get_save_path(1))
	var panel = load("res://scripts/ui/save_slots.gd").new()
	panel.saving = true
	current_scene.add_child(panel)
	await process_frame
	_check(gm.current_state == gm.GameState.PAUSED, "Save panel blocks world actions")
	var eye = current_scene._augmented_vision
	eye.toggle()
	_check(not gm.eagle_eye_active, "Eagle eye cannot toggle through modal")
	panel._select_slot(1)
	var confirm = panel.get_child(panel.get_child_count() - 1)
	_check(confirm is ConfirmationDialog and confirm.visible, "Occupied slot requires confirmation")
	confirm.canceled.emit()
	await process_frame
	_check(bytes_before == FileAccess.get_file_as_bytes(saves._get_save_path(1)), "Cancel preserves original save bytes")
	gm.action_points = 7
	panel._select_slot(1)
	confirm = panel.get_child(panel.get_child_count() - 1)
	confirm.confirmed.emit()
	await process_frame
	_check(bytes_before != FileAccess.get_file_as_bytes(saves._get_save_path(1)), "Confirm atomically replaces selected slot")
	if "--render-check" in OS.get_cmdline_user_args():
		root.size = Vector2i(854, 480)
		await process_frame
		await process_frame
		RenderingServer.force_draw(false)
		var folder := "res://docs/verification/local/save_branches"
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
		root.get_texture().get_image().save_png(folder.path_join("save_slots.png"))
	panel.queue_free()
	await process_frame
	_check(gm.current_state == gm.GameState.PLAYING, "Closing panel restores play state")
	_check(saves.load_game(2) and gm.action_points == 12, "Other manual slot remains untouched")
	var before_load: Dictionary = gm.get_save_data()
	var malformed := FileAccess.open(saves._get_save_path(9), FileAccess.WRITE)
	malformed.store_var({"game_data": {"decisions": []}})
	malformed.close()
	_check(not saves.load_game(9) and gm.get_save_data() == before_load, "Malformed save rejected without mutating progress")
	_check(saves.load_game(0) and not gm.get_dialogue_flag("visited_detective_office"), "Initial autosave resumes before first conversation")
	await sm.change_scene("detective_office")
	await _dialogue()
	await sm.change_scene("main_menu")
	current_scene._on_continue()
	current_scene._on_continue()
	_check(get_nodes_in_group("save_slots").size() == 1, "Repeated continue cannot open duplicate selectors")
	var loader = get_first_node_in_group("save_slots")
	var original_path: String = sm.scene_paths.detective_office
	sm.scene_paths.detective_office = "res://missing_scene.tscn"
	loader._select_slot(1)
	await process_frame
	_check(not loader._busy and gm.current_state == gm.GameState.PAUSED and gm.current_location == "main_menu", "Failed restore rolls back and allows retry")
	sm.scene_paths.detective_office = original_path
	loader.queue_free()
	await process_frame
	_check(not current_scene.continue_btn.disabled and gm.current_state == gm.GameState.MAIN_MENU, "Cancel re-enables continue")
	current_scene._on_continue()
	loader = get_first_node_in_group("save_slots")
	loader._select_slot(1)
	await _settle()
	_check(gm.current_location == "detective_office" and gm.action_points == 7 and gm.current_state == gm.GameState.PLAYING, "Real continue selector loads chosen slot and scene")
	for recipient in ["zhao", "kid"]:
		gm.new_game()
		gm.current_chapter = 2
		gm.current_location = "bitstorm_cafe"
		for flag in ["visited_bitstorm_cafe", "warehouse_investigated", "ch2_investigation_complete", "trusted_zhao_ming"]:
			gm.set_dialogue_flag(flag)
		gm.collect_evidence("zhengtek_memo")
		await sm.change_scene("bitstorm_cafe")
		await _action("ch2_custody_contact", ["end"])
		_check(gm.decisions.custody_contact == "none" and not gm.get_dialogue_flag("custody_contact_sent"), "Postponing contact makes no commitment")
		await _action("ch2_custody_contact", ["contact_" + recipient])
		_check(gm.decisions.custody_contact == recipient, "Chapter-two contact retained")
		_check(saves.load_game(0) and gm.decisions.custody_contact == "none", "Autosave restores before irreversible contact choice")
		await sm.change_scene("bitstorm_cafe")
		await _action("ch2_custody_contact", ["contact_" + recipient])
		_check(saves.save_game(3) and saves.load_game(3) and gm.decisions.custody_contact == recipient, "Recipient survives disk roundtrip")
		# Isolated chapter-three fixture; seven complete paths cover real progression separately.
		gm.current_chapter = 3
		gm.current_location = "echo_network_hq"
		for flag in ["visited_echo_network_hq", "hq_entry_resolved", "memory_corridor_aligned"]:
			gm.set_dialogue_flag(flag)
		gm.collect_evidence("authorization_order")
		await sm.change_scene("echo_network_hq")
		await _action("ch3_core_custody", ["core_" + recipient, "end"])
		_check(not gm.get_dialogue_flag("hq_core_verified"), "Reading reply and leaving grants no verification")
		await _action("ch3_core_custody", ["core_" + recipient, "core_contact_wrong"])
		_check(not gm.get_dialogue_flag("hq_core_verified"), "Wrong source cannot substitute for original")
		await _action("ch3_core_custody", ["core_" + recipient, "core_" + recipient + "_verified"])
		_check(gm.get_dialogue_flag("hq_core_verified") and gm.decisions.hq_core_method == recipient, "Earlier contact unlocks its actual verification method")
		_check(not gm.get_dialogue_flag("core_evidence_secured") and not gm.get_dialogue_flag("hao_ran_rescued") and gm.calculate_ending().is_empty(), "Contact method bypasses neither collection nor rescue nor endings")
		var legacy: Dictionary = gm.get_save_data()
		legacy.decisions.erase("custody_contact")
		gm.load_save_data(legacy)
		_check(gm.decisions.custody_contact == "none", "Old saves invent no earlier contact")
	saves.autosave_enabled = false
	saves.save_directory = original_directory
	for name in DirAccess.get_files_at(test_directory):
		DirAccess.remove_absolute(test_directory + name)
	DirAccess.remove_absolute(test_directory)
	Engine.time_scale = 1.0
	print("V05_SAVE_BRANCH_" + ("FAIL" if failed else "PASS"))
	if failed:
		quit(1)
	else:
		sm.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)

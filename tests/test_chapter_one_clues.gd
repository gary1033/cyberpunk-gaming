extends "res://tests/test_playthrough.gd"

func _key(code: Key) -> void:
	for down in [true, false]:
		var key := InputEventKey.new()
		key.keycode = code
		key.physical_keycode = code
		key.pressed = down
		root.push_input(key, true)
		await process_frame

func _capture_stage(stage: String) -> void:
	var folder := OS.get_environment("NEON_CH1_CAPTURES")
	if folder.is_empty() or DisplayServer.get_name() == "headless":
		return
	await process_frame
	RenderingServer.force_draw(false)
	_check(root.get_texture().get_image().save_png(folder.path_join(stage + ".png")) == OK, "Capture " + stage)

func _click(marker: Button) -> void:
	var point := marker.get_global_rect().get_center()
	var move := InputEventMouseMotion.new()
	move.position = point
	root.push_input(move, true)
	for down in [true, false]:
		var mouse := InputEventMouseButton.new()
		mouse.position = point
		mouse.button_index = MOUSE_BUTTON_LEFT
		mouse.pressed = down
		root.push_input(mouse, true)
	await process_frame

func _run() -> void:
	gm = root.get_node("GameManager")
	sm = root.get_node("SceneManager")
	saves = root.get_node("SaveManager")
	saves.autosave_enabled = false
	gm.new_game()
	gm.collect_evidence("commission_letter")
	gm.collect_evidence("abyss_receipt")
	gm.set_dialogue_flag("visited_abyss_bar")
	await sm.change_scene("abyss_bar")
	await _settle()
	await _key(KEY_TAB)
	_check(gm.current_state == gm.GameState.EVIDENCE_BOARD, "Real Tab opens board")
	await _key(KEY_ESCAPE)
	await _key(KEY_I)
	var notebook := get_first_node_in_group("reading_panel")
	if not _check(notebook != null, "I opens the inventory"):
		quit(1)
		return
	_check(notebook._tabs.get_current_tab_control()._content.has_node("abyss_receipt"), "Inventory shows the held receipt")
	await _key(KEY_TAB)
	_check(not current_scene.has_node("EvidenceBoardLayer"), "Tab does not stack board over inventory")
	await _key(KEY_ESCAPE)
	var before_photo: Dictionary = gm.get_save_data().duplicate(true)
	await _action("ch1_eye_ajie_statement", ["hypothesis_terminal"])
	await _action("ch1_deep_receipt", ["read"])
	await _action("ch1_receipt_paper", ["verified"])
	_check(gm.decisions.ajie_verification_source == "paper" and "記不記得浩然" in "".join(last_dialogue_text), "Paper-first verification mentions no unseen photo")
	_locked_action("ch1_ajie_statement_check")
	gm.load_save_data(before_photo)
	await _action("ch1_ajie_followup", [], ["stranger_photo"])
	await _action("ch1_eye_ajie_statement", ["hypothesis_witness"])
	var baseline: Dictionary = gm.get_save_data().duplicate(true)
	for topic in ["witness", "monitor", "terminal", "none"]:
		gm.load_save_data(baseline)
		gm.set_decision("ajie_hypothesis", topic)
		await _action("ch1_deep_receipt", ["read"])
		await _action("ch1_receipt_paper", ["verified"])
		_check(gm.decisions.ajie_verification_source == "paper" and gm.decisions.ajie_hypothesis_status == {"none":"confirmed", "witness":"revised", "monitor":"revised", "terminal":"supported"}[topic], "Paper verdict: " + topic)
	await _key(KEY_TAB)
	var board := current_scene.get_node("EvidenceBoardLayer").get_child(0)
	_check(board._get_ajie_summary().contains("交班紙本"), "Board names paper source")
	await _key(KEY_ESCAPE)
	gm.load_save_data(baseline)
	await _action("ch1_ajie_terminal_check", ["terminal_confirm"])
	_check(gm.decisions.ajie_verification_source == "terminal" and gm.decisions.ajie_hypothesis_status == "revised", "Terminal verdict")
	await _locked_action("ch1_deep_receipt")
	_check(not gm.meets_story_conditions({"set_flag":"deep_receipt_read"}), "Legacy paid choice cannot charge after verification")
	var legacy: Dictionary = gm.get_save_data().duplicate(true)
	legacy.decisions.erase("ajie_verification_source")
	legacy.decisions.ajie_hypothesis_status = "supported"
	gm.load_save_data(legacy)
	_check(gm.decisions.ajie_hypothesis_status == "revised" and gm.decisions.ajie_verification_source == "", "Legacy verdict repaired without guessing source")

	await sm.change_scene("mei_ling_apartment")
	await _settle()
	var scene := current_scene
	await _capture_stage("apartment-off")
	scene._toggle_eagle_eye()
	await create_timer(0.65).timeout
	var marker: Button = scene._scan_markers[0]
	var drag := InputEventScreenDrag.new()
	drag.position = Vector2(55, 250)
	root.push_input(drag, true)
	await _capture_stage("apartment-away")
	_check(not marker.visible, "Unknown bedside evidence is invisible away from the lens")
	var ring: Control = scene._augmented_vision.generated_reticle
	var search_angle := ring.rotation
	await create_timer(0.4).timeout
	_check(not is_equal_approx(search_angle, ring.rotation), "Search ring turns with the pointer at rest")
	scene._show_story_actions()
	var items := scene.get_node("StoryActions")
	for button in items.find_children("*", "Button", true, false):
		_check(not button.text.contains("檢查損壞的記憶播放器"), "Unlocated prop is absent from investigation list")
	items.queue_free()
	await process_frame
	var motion := InputEventMouseMotion.new()
	var marker_bounds := marker.get_global_rect()
	motion.position = marker_bounds.get_center() + Vector2(100, 0)
	root.push_input(motion, true)
	_check(not marker.visible and not scene._augmented_vision._rim.contacting, "Outer rim alone does not reveal the artwork or change color")
	motion.position = marker_bounds.get_center() + Vector2(60, 0)
	root.push_input(motion, true)
	_check(scene._augmented_vision._rim.contacting, "Inner aperture contact changes the outer rim")
	var location_flag := "located_" + str(marker.get_meta("action").id)
	_check(marker.visible and not scene._augmented_vision.is_aiming_at(marker_bounds), "The rim can reveal a slice before the clue is focused")
	_check(marker.mouse_filter == Control.MOUSE_FILTER_IGNORE and marker._caption.modulate.a == 0.0 and not gm.get_dialogue_flag(location_flag), "The first slice has no caption, click target or discovery flag")
	_check("檢查損壞的記憶播放器" not in gm.get_case_summary(), "Partial contact cannot leak a title into the notebook")
	await _capture_stage("apartment-rim")
	if not failed:
		print("CH1_RIM_REVEAL_PASS")
	motion.position = marker.get_global_rect().get_center()
	root.push_input(motion, true)
	await create_timer(0.4).timeout
	_check(marker.visible and marker.text.is_empty() and marker._caption.modulate.a == 1.0 and gm.get_dialogue_flag(location_flag), "Focused player has a caption and a saved location")
	_check("檢查損壞的記憶播放器" in gm.get_case_summary() and not gm.has_evidence("broken_memory_player"), "Full focus reveals only the name")
	var lens: Control = scene._augmented_vision.lens_mask
	_check(lens.clip_children == CanvasItem.CLIP_CHILDREN_ONLY and lens.is_ancestor_of(marker) and lens.is_ancestor_of(scene._augmented_vision.glitch_noise) and scene._background_texture_rect.texture == scene._base_background_texture, "Clue and pulse share the lens stencil while the original scene stays in place")
	var energy_before: float = gm.eagle_eye_energy
	var erosion_before: int = gm.get_eye_erosion()
	await create_timer(0.45).timeout
	var locked_angle := ring.rotation
	await create_timer(0.15).timeout
	_check(ring.scale.x < 0.86 and is_equal_approx(locked_angle, ring.rotation), "Visible clue contracts and steadies the reticle")
	await _capture_stage("apartment")
	drag.position = Vector2(55, 250)
	root.push_input(drag, true)
	var eye = scene._augmented_vision
	eye._advance_reticle(1.0 / 60.0)
	var first_step: float = eye.lens_mask.center.distance_to(marker_bounds.get_center())
	_check(first_step > 0.0 and first_step < 12.0 and marker.visible, "A fast exit preserves intermediate artwork inside the moving aperture")
	motion.position = marker_bounds.get_center()
	root.push_input(motion, true)
	eye._advance_reticle(1.0 / 60.0)
	_check(eye.lens_mask.center.distance_to(motion.position) < first_step and marker.visible, "Reversing halfway follows the new position without a disappearance")
	root.push_input(drag, true)
	await create_timer(0.55).timeout
	_check(not marker.visible and gm.eagle_eye_energy == energy_before and gm.get_eye_erosion() == erosion_before and not gm.has_evidence("broken_memory_player"), "Touch drag away hides the discovered clue without a charge or evidence grant")
	_check(not scene._augmented_vision._rim.contacting, "Dragging off restores the search color")
	_check(eye._rim.warmth == 0.0, "The warm rim finishes fading after a fast exit")
	if not failed:
		print("CH1_INNER_APERTURE_PASS")
	await create_timer(0.4).timeout
	_check(ring.scale.x > 0.94 and not is_equal_approx(locked_angle, ring.rotation), "Drag away releases focus and resumes search motion")
	if not failed:
		print("CH1_LENS_DISCOVERY_PASS")
	await _click(marker)
	var ds := get_first_node_in_group("dialogue_system")
	_check(ds.visible and ds._story_cg_overlay.texture != null, "Physical click shows player closeup")
	ds._finish_typing()
	await create_timer(0.5).timeout
	await _capture_stage("player")
	await _dialogue()
	_check(gm.has_evidence("kai_eye_glitch_log") and gm.eagle_eye_energy == energy_before and gm.get_eye_erosion() == erosion_before, "Special event keeps cost and delivers the returned signal")
	await sm.change_scene("east_district_street")
	await _settle()
	scene = current_scene
	if not gm.eagle_eye_active:
		scene._toggle_eagle_eye()
	await create_timer(0.65).timeout
	marker = scene._scan_markers[0]
	scene._augmented_vision._set_reticle_target(marker.get_global_rect().get_center())
	await _capture_stage("street")
	await _click(marker)
	var consent := get_first_node_in_group("scan_confirmation")
	if not _check(consent != null, "Cabinet shows scan cost"):
		quit(1)
		return
	_button(consent, "開始掃描").pressed.emit()
	await _settle()
	ds = get_first_node_in_group("dialogue_system")
	_check(ds._grid_comparison != null and ds._grid_comparison.visible and gm.get_eye_erosion() == erosion_before + 3, "Compared intervals visible after one charge")
	ds._finish_typing()
	await create_timer(0.5).timeout
	await _capture_stage("intervals")
	var snap: Dictionary = ds.get_snapshot()
	ds.end_dialogue()
	ds.restore_snapshot(snap)
	_check(ds._grid_comparison.visible and gm.get_eye_erosion() == erosion_before + 3, "Restored diagram has no additional charge")
	await _dialogue(["grid_infrastructure"])
	_check(gm.decisions.grid_interpretation == "infrastructure", "Original inference remains available")
	ds.start_dialogue(DialogueDataScript.get_dialogue("ch1_three_evidence_inference"))
	await _dialogue(["route_unresolved"])
	_check(gm.get_case_summary().contains("向卡座裡的情報販子打聽"), "Deferred trade listed in case summary")
	gm.set_dialogue_flag("snake_data_chip_choice_resolved")
	_check(not gm.get_case_summary().contains("向卡座裡的情報販子打聽"), "Resolved trade clears reminder")
	for variant in ["basic", "eye", "message", "both"]:
		gm.new_game()
		for item_id in ["family_memory_clip", "clinic_eye_warning_log", "masked_client_receipt", "kai_eye_glitch_log"]:
			gm.collect_evidence(item_id)
		if variant in ["message", "both"]:
			gm.collect_evidence("hao_ran_encrypted_message")
		if variant in ["eye", "both"]:
			gm.set_dialogue_flag("card_read_kai_eye_glitch_log")
			gm.set_dialogue_flag("card_read_masked_client_receipt")
		ds.start_dialogue(DialogueDataScript.get_dialogue("ch1_three_evidence_inference"))
		await _dialogue(["route_unresolved"])
		var spoken := "\n".join(last_dialogue_text)
		_check(spoken.contains("浩然知道這件事嗎") == (variant == "basic") and spoken.contains("手動喚醒") == (variant in ["eye", "both"]), "Inference respects unconfirmed and decoded handshake: " + variant)
		_check(spoken.contains("連我的名字") == (variant in ["message", "both"]) and spoken.contains("臨時身分") == (variant in ["eye", "both"]), "Inference uses only earned message and receipt reading: " + variant)
		_check(spoken.contains("另有其人") == (variant == "both"), "Both clues introduce a question neither clue alone can answer")
	await _check_archive_handoff()
	root.get_node("AudioManager").release_playback()
	await create_timer(0.5).timeout
	print("CH1_CLUES_FAIL" if failed else "CH1_CLUES_PASS")
	quit(1 if failed else 0)

func _check_archive_handoff() -> void:
	gm.new_game()
	var ds := get_first_node_in_group("dialogue_system")
	ds.start_dialogue(DialogueDataScript.get_dialogue("ch1_case_materials_review"))
	await _dialogue()
	gm.collect_evidence("abyss_receipt", "重複取得")
	gm.collect_evidence("stranger_photo")
	var old: Dictionary = gm.get_save_data()
	old.erase("evidence_origins")
	var saved: Dictionary = gm.get_save_data()
	gm.load_save_data(old)
	_check(gm.has_evidence("abyss_receipt") and gm.evidence_origins.is_empty(), "Legacy saves preserve items without inventing acquisition history")
	gm.load_save_data(saved)
	gm.add_evidence_connection("abyss_receipt", "stranger_photo", true)
	gm.set_state(gm.GameState.EVIDENCE_BOARD)
	gm.read_evidence_card("abyss_receipt")
	gm.set_state(gm.GameState.PLAYING)
	gm.set_dialogue_flag("eye_ajie_receipt_scanned")
	gm.set_dialogue_flag("eye_grid_scanned")
	gm.set_dialogue_flag("ajie_terminal_verified")
	gm.set_decision("ajie_verification_source", "paper")
	gm.eagle_eye_energy = 0
	gm.set_dialogue_flag("chapter_1_complete")
	gm.set_dialogue_flag("card_read_family_memory_clip")
	current_scene._show_map()
	var handoff_text := ""
	for label in current_scene.get_node("LocationMap").find_children("*", "Label", true, false):
		handoff_text += label.text
	_check(handoff_text.contains("4 件證據、2 筆現場掃描") and handoff_text.contains("生日影像裡的白光") and not handoff_text.contains("核對來電和監控的先後"), "Handoff counts owned records and only suggests earned follow-ups")
	_check(handoff_text.count("生日影像裡的白光") == 1 and "換章後不會補充" in handoff_text and "可花費能量補讀" not in handoff_text, "Zero-energy handoff shows each open lead once and promises no refill")
	current_scene.get_node("LocationMap").queue_free()
	await process_frame
	gm.set_dialogue_flag("card_read_family_memory_clip", false)
	gm.set_dialogue_flag("visited_" + str(CaseDataScript.get_chapter_data(2).starting_location))
	if not _check(await gm.advance_chapter(), "Enter chapter two through real chapter transition"):
		return
	await _settle()
	await _dialogue()
	_check(EvidenceData.get_icon_texture({"preferred_icon": "absent_archive_icon"}, "receipt") != null, "Missing preferred artwork falls back to the original icon ID")
	var previous_directory: String = saves.save_directory
	saves.save_directory = "user://archive_check_%d/" % Time.get_ticks_usec()
	_check(saves.save_game(1), "Save carried evidence to disk in chapter two")
	gm.new_game()
	_check(saves.load_game(1) and gm.current_chapter == 2, "Reload the second chapter")
	for file in DirAccess.get_files_at(saves.save_directory):
		DirAccess.remove_absolute(saves.save_directory + file)
	DirAccess.remove_absolute(saves.save_directory)
	saves.save_directory = previous_directory
	await _key(KEY_TAB)
	var before: Dictionary = gm.get_save_data()
	var board = current_scene.get_node("EvidenceBoardLayer").get_child(0)
	_button(board, "證據庫").pressed.emit()
	await process_frame
	var notebook = get_first_node_in_group("reading_panel")
	var archive = notebook._tabs.get_current_tab_control()
	_check(archive._content.get_child_count() == 6, "Four held items and two earned scans appear")
	archive._content.get_node("commission_letter").pressed.emit()
	var letter_text: String = archive._content.get_child(-1).text
	_check("第一章調查已結束" in letter_text and "非法客戶" not in letter_text, "An unread carried card shows its deadline, not its hidden information")
	archive._back.pressed.emit()
	archive._chapter.select(2)
	archive._chapter.item_selected.emit(2)
	_check(not archive._content.has_node("abyss_receipt"), "Chapter filter excludes earlier records")
	archive._chapter.select(1)
	archive._chapter.item_selected.emit(1)
	archive._search.text = "美玲留下的委託袋"
	archive._search.text_changed.emit(archive._search.text)
	_check(archive._content.get_child_count() == 3 and archive._content.has_node("abyss_receipt"), "First acquisition source is searchable after chapter transition and disk reload")
	archive._search.text = "交班紙本"
	archive._search.text_changed.emit(archive._search.text)
	_check(archive._content.get_child_count() == 2 and archive._content.has_node("abyss_receipt"), "Search finds the earned paper verdict on the item and scan")
	archive._content.get_node("abyss_receipt").pressed.emit()
	var body = archive._content.get_child(-1).text
	_check(archive._content.get_child(1).text.contains("美玲留下的委託袋") and archive._content.get_child(1).text.contains("偵探辦公室"), "Archive displays original location and provider")
	_check(body.contains(EvidenceData.get_evidence("abyss_receipt").eye_reading) and body.contains("交班紙本") and body.contains(EvidenceData.get_evidence("stranger_photo").name) and body.contains(EvidenceData.get_evidence("abyss_receipt").description), "Detail retains description, paid card reading, verified source and linked evidence")
	archive._back.pressed.emit()
	archive._search.clear()
	archive._search.text_changed.emit("")
	await _capture_stage("archive")
	archive._content.get_node("eye_grid_scanned").pressed.emit()
	var has_chart := false
	for child in archive._content.get_children():
		if child.get_script() == preload("res://scripts/ui/grid_comparison.gd"):
			has_chart = true
	_check(has_chart, "Saved electrical cabinet opens the original comparison chart")
	await _capture_stage("archive-grid")
	archive._back.pressed.emit()
	archive._content.get_node("stranger_photo").pressed.emit()
	_check(not archive._content.get_child(-1).text.contains("已解讀的鷹眼紀錄"), "Unread interpretations are hidden")
	await _key(KEY_ESCAPE)
	_check(gm.current_state == gm.GameState.EVIDENCE_BOARD, "Closing archive returns to board")
	await _key(KEY_ESCAPE)
	_check(gm.get_save_data() == before, "Archive remains read-only at zero energy")

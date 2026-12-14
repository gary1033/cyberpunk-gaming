extends "res://tests/test_playthrough.gd"
## UI regression: use --render-check with a real renderer for screenshots.

var assertions := 0
const OUTPUT := "res://docs/verification/local/onboarding"

func _initialize() -> void:
	if DisplayServer.get_name() != "headless":
		root.hide()
	call_deferred("_run")

func _check(condition: bool, message: String) -> bool:
	assertions += 1
	return super._check(condition, message)

func _frames() -> void:
	for index in range(5):
		await process_frame

func _capture(view: Viewport, caption: String) -> void:
	if "--render-check" not in OS.get_cmdline_user_args():
		return
	await _frames()
	RenderingServer.force_draw(false)
	view.get_texture().get_image().save_png(OUTPUT + "/" + caption + ".png")

func _run() -> void:
	gm = root.get_node("GameManager")
	sm = root.get_node("SceneManager")
	saves = root.get_node("SaveManager")
	Engine.time_scale = 20.0
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	for attitude in ["mei_ling_case_intro", "mei_ling_prove_case", "mei_ling_found_kai"]:
		for question in ["mei_ling_abnormal", "mei_ling_workshop", "mei_ling_trust_test"]:
			gm.new_game()
			sm.change_scene("detective_office")
			await _settle()
			var ds = get_first_node_in_group("dialogue_system")
			var opening: Dictionary = ds._current_dialogue[0]
			_check(opening.get("show_cg") == "cg_kai_office_prologue" and opening.text.contains("靠接委託維生") and opening.text.contains("正和科技擔任安全調查員"), "Opening retains the CG and explains current and former identity")
			_check(ds.continue_indicator.visible and ds.continue_indicator.text.contains("點一下"), "Reading help appears before first click")
			for step in range(25):
				ds._finish_typing()
				if ds.choices_container.visible:
					break
				ds._advance()
			_check(ds._current_dialogue[ds._current_index].choices[0].next == "mei_ling_case_intro", "First choice concerns Mei Ling, not a fake scan")
			_check(gm.eagle_eye_energy == gm.eagle_eye_max_energy and gm.get_eye_erosion() == 0, "Prologue does not charge scan costs")
			await _dialogue([attitude, question])
			for clue in ["commission_letter", "work_id", "abyss_receipt"]:
				_check(gm.has_evidence(clue), "Opening handoff on every branch: " + clue)
	await _frames()
	await _capture(root, "opening_invitation")
	var guide = get_first_node_in_group("tutorial")
	_button(guide, "整理委託資料").pressed.emit()
	await _frames()
	_check(current_scene.get_node_or_null("StoryActions") != null, "Invitation opens investigation without selecting an action")
	current_scene.get_node("StoryActions").queue_free()
	await _frames()
	current_scene._show_map()
	_check(current_scene.find_child("Guide_map", true, false) != null, "First map shows contextual help")
	current_scene.get_node("LocationMap").queue_free()
	await _frames()
	current_scene._show_map()
	_check(current_scene.find_child("Guide_map", true, false) == null, "Map help does not repeat")
	current_scene.get_node("LocationMap").queue_free()
	await _frames()
	current_scene._open_evidence_board()
	var board = current_scene.get_node("EvidenceBoardLayer").get_child(0)
	var before_points: int = gm.action_points
	for attempt in range(15):
		board._handle_connection("work_id")
		board._handle_connection("abyss_receipt")
	board._handle_connection("commission_letter")
	board._handle_connection("work_id")
	_check(gm.decisions.correct_deductions == 1 and gm.action_points == before_points and gm.get_eye_erosion() == 0, "Repeated unsupported pairs never exhaust attempts or charge; a valid pair still succeeds")
	board.close()
	await _frames()
	current_scene._show_pause_menu()
	_check(current_scene.find_child("Guide_save", true, false) != null, "First menu explains manual and automatic saves")
	current_scene.get_node("PauseMenu").queue_free()
	await _frames()
	var snapshot: Dictionary = gm.get_save_data().duplicate(true)
	gm.new_game()
	gm.load_save_data(snapshot)
	_check(gm.get_dialogue_flag("guide_seen_map") and gm.get_dialogue_flag("guide_seen_evidence") and gm.get_dialogue_flag("guide_seen_save"), "Context hint completion survives save serialization")
	var guide_slot := 8675310
	var guide_path: String = saves._get_save_path(guide_slot)
	var existed := FileAccess.file_exists(guide_path)
	var old_bytes := FileAccess.get_file_as_bytes(guide_path) if existed else PackedByteArray()
	_check(saves.save_game(guide_slot), "Context hints can be saved to an isolated disk slot")
	gm.new_game()
	_check(saves.load_game(guide_slot) and gm.get_dialogue_flag("guide_seen_map") and gm.get_dialogue_flag("guide_seen_evidence") and gm.get_dialogue_flag("guide_seen_save"), "Disk save/load preserves completed hints")
	if existed:
		var file := FileAccess.open(guide_path, FileAccess.WRITE)
		file.store_buffer(old_bytes)
		file.close()
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(guide_path))
	await _move("mei_ling_apartment")
	current_scene._augmented_vision.set_process(false)
	var energy_before: float = gm.eagle_eye_energy
	await _action("ch1_kai_eye_glitch_scan", [], ["broken_memory_player", "kai_eye_glitch_log"])
	_check(gm.eagle_eye_energy == energy_before and gm.get_eye_erosion() == 0 and not gm.get_dialogue_flag("guide_seen_scan_cost"), "Apartment anomaly remains a free special investigation")
	current_scene._augmented_vision.toggle()
	current_scene._process(0.0)
	current_scene._augmented_vision._set_reticle_target(Vector2(40, 40))
	_check(current_scene._scan_status.text.contains("鏡片") and not current_scene._scan_markers[0].visible, "Away from the player the lens still teaches search")
	current_scene._augmented_vision._set_reticle_target(current_scene._scan_markers[0].get_global_rect().get_center())
	_check(current_scene._scan_status.text.contains("已對準") and current_scene._scan_status.text.contains("免費") and current_scene._scan_markers[0].visible, "Focus offers the free physical entry")
	current_scene._augmented_vision.toggle()
	await _move("east_district_street")
	current_scene._augmented_vision.set_process(false)
	current_scene._process(0.0)
	_check(current_scene._scan_status.visible and current_scene._scan_status.text.contains("按 E"), "First eligible location explains scan controls")
	current_scene._augmented_vision.toggle()
	current_scene._process(0.0)
	current_scene._augmented_vision._set_reticle_target(current_scene._scan_markers[0].get_global_rect().get_center())
	await _capture(root, "scan_markers")
	var marker: Button = current_scene._scan_markers[0]
	var action: Dictionary = marker.get_meta("action")
	var before: Dictionary = gm.get_save_data().duplicate(true)
	marker.pressed.emit()
	var confirmation = get_first_node_in_group("scan_confirmation")
	_check(confirmation != null and gm.current_state == gm.GameState.PAUSED, "Marker opens first-scan confirmation")
	current_scene._augmented_vision._process(2.0)
	_check(gm.eagle_eye_energy == before.eagle_eye_energy and gm.get_eye_erosion() == 0, "Reading scan consent changes no energy or erosion")
	await _capture(root, "scan_confirmation")
	_button(confirmation, "稍後再查").pressed.emit()
	await _frames()
	_check(not gm.get_dialogue_flag(action.scan_flag) and gm.collected_evidence == before.collected_evidence and gm.eagle_eye_energy == before.eagle_eye_energy, "Cancellation changes neither evidence nor scan costs")
	# A fresh first-use state exercises the investigation-list entrance too.
	gm.set_dialogue_flag("guide_seen_scan_cost", false)
	current_scene._show_story_actions()
	_button(current_scene.get_node("StoryActions"), action.title, true).pressed.emit()
	confirmation = get_first_node_in_group("scan_confirmation")
	_check(confirmation != null, "Investigation menu shares the same first-scan confirmation")
	_button(confirmation, "開始掃描").pressed.emit()
	_button(confirmation, "開始掃描").pressed.emit()
	await process_frame
	_check(gm.get_dialogue_flag(action.scan_flag) and gm.get_eye_erosion() == 3 and is_equal_approx(gm.eagle_eye_energy, float(before.eagle_eye_energy) - 20.0), "Consent charges exactly one scan")
	await _dialogue(["end"])
	energy_before = gm.eagle_eye_energy
	current_scene._request_story_action(action)
	_check(get_first_node_in_group("scan_confirmation") == null and gm.get_eye_erosion() == 3 and gm.eagle_eye_energy == energy_before, "Saved scan replay is free and does not repeat first-use help")
	await _dialogue(["end"])
	current_scene._augmented_vision._deactivate()
	var legacy: Dictionary = gm.get_save_data().duplicate(true)
	legacy.dialogue_flags.erase("onboarding_v09")
	for flag in ["tutorial_dismissed", "guide_seen_map", "guide_seen_evidence", "guide_seen_save"]:
		legacy.dialogue_flags.erase(flag)
	gm.load_save_data(legacy)
	sm.change_scene("detective_office")
	await _settle()
	_check(get_first_node_in_group("tutorial") == null, "Legacy saves are not forced into new onboarding")
	current_scene._show_map()
	_check(current_scene.find_child("Guide_map", true, false) == null, "Legacy map has no automatic tutorial")
	current_scene.get_node("LocationMap").queue_free()
	await _frames()
	await _check_small_guides()
	await _check_layouts()
	Engine.time_scale = 1.0
	if failed:
		root.get_node("AudioManager").release_playback()
		print("ONBOARDING_FAIL assertions=", assertions)
		quit(1)
		return
	await sm.change_scene("main_menu")
	await _frames()
	if DisplayServer.get_name() != "headless":
		root.mode = Window.MODE_FULLSCREEN
		await _frames()
		_check(root.mode == Window.MODE_FULLSCREEN, "Native fullscreen can use the quit button")
		_check(root.get_visible_rect().encloses(current_scene.quit_btn.get_global_rect()), "Quit remains visible after fullscreen resize")
	if failed:
		root.get_node("AudioManager").release_playback()
		quit(1)
		return
	print("ONBOARDING_PASS assertions=", assertions)
	_button(current_scene, "退出遊戲").pressed.emit()

func _check_small_guides() -> void:
	gm.new_game()
	saves.reading_settings.font_step = 2
	var view := SubViewport.new()
	view.size = Vector2i(854, 480)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var scene = load("res://scenes/locations/chapter1/east_district_street.tscn").instantiate()
	view.add_child(scene)
	await _frames()
	scene._augmented_vision.toggle()
	scene._augmented_vision.set_process(false)
	await _frames()
	scene._augmented_vision._set_reticle_target(scene._scan_markers[0].get_global_rect().get_center())
	_check(view.get_visible_rect().encloses(scene._scan_markers[0].get_global_rect()), "Small-screen scan marker stays visible")
	await _capture(view, "scan_small")
	scene._scan_markers[0].pressed.emit()
	var guide = get_first_node_in_group("scan_confirmation")
	await _frames()
	var cancel := _button(guide, "稍後再查")
	_check(view.get_visible_rect().encloses(cancel.get_global_rect()), "Small-screen large-font scan cancellation remains visible")
	await _capture(view, "scan_confirmation_small")
	cancel.pressed.emit()
	await _frames()
	view.queue_free()
	await _frames()
	gm.eagle_eye_active = false
	saves.reading_settings.font_step = 0

func _check_layouts() -> void:
	for dimensions in [Vector2i(1280, 720), Vector2i(854, 480), Vector2i(390, 844)]:
		for font_step in [0, 2]:
			saves.reading_settings.font_step = font_step
			var view := SubViewport.new()
			view.size = dimensions
			view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
			root.add_child(view)
			var menu = load("res://scenes/main_menu.tscn").instantiate()
			view.add_child(menu)
			await _frames()
			var screen := Rect2(Vector2.ZERO, Vector2(dimensions)).grow(1.0)
			_check(screen.encloses(menu.quit_btn.get_global_rect()), "Quit button fits " + str(dimensions))
			await _capture(view, "menu_%dx%d_font%d" % [dimensions.x, dimensions.y, font_step])
			menu._on_controls()
			await _frames()
			var panel: Control = menu.find_child("ControlsPanel", true, false)
			var scroll: ScrollContainer = menu.find_child("ControlsScroll", true, false)
			var back: Button = menu.find_child("ControlsBack", true, false)
			var title: Label = menu.find_child("ControlsTitle", true, false)
			_check(screen.encloses(panel.get_global_rect()), "Controls panel fits " + str(dimensions))
			_check(screen.encloses(back.get_global_rect()) and screen.encloses(title.get_global_rect()), "Header and back button are visible")
			var back_rect := back.get_global_rect()
			var body: Control = menu.find_child("ControlsBody", true, false)
			for label in body.find_children("*", "Label", true, false):
				_check(label.get_global_rect().end.x <= scroll.get_global_rect().end.x - scroll.get_v_scroll_bar().size.x + 1.0, "Text leaves room for the scrollbar")
				_check(label.get_line_count() <= label.get_visible_line_count(), "Wrapped label has no hidden lines")
			await _capture(view, "controls_%dx%d_font%d_top" % [dimensions.x, dimensions.y, font_step])
			scroll.scroll_vertical = 10000
			await _frames()
			_check(back.get_global_rect() == back_rect, "Return button stays fixed while scrolling")
			await _capture(view, "controls_%dx%d_font%d_bottom" % [dimensions.x, dimensions.y, font_step])
			# The same open panel must also reflow when the window changes size.
			view.size = Vector2i(854, 480) if dimensions.x == 1280 else Vector2i(1280, 720)
			await _frames()
			_check(Rect2(Vector2.ZERO, Vector2(view.size)).grow(1).encloses(panel.get_global_rect()), "Live resize keeps the panel on screen")
			back.pressed.emit()
			await _frames()
			_check(menu.get_node_or_null("ControlsPopup") == null, "Fixed return button closes controls")
			view.queue_free()
			await _frames()
	saves.reading_settings.font_step = 0

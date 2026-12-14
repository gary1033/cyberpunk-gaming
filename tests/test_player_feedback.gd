extends "res://tests/test_playthrough.gd"

const OUTPUT := "res://docs/verification/local/player_feedback"
var assertions := 0

func _initialize() -> void:
	root.gui_embed_subwindows = true
	if DisplayServer.get_name() != "headless":
		root.hide()
	call_deferred("_run")

func _check(valid: bool, message: String) -> bool:
	assertions += 1
	return super._check(valid, message)

func _frames() -> void:
	for i in range(5):
		await process_frame

func _escape() -> void:
	var event := InputEventKey.new()
	event.keycode = KEY_ESCAPE
	event.pressed = true
	Input.parse_input_event(event)
	await _frames()
	event.pressed = false
	Input.parse_input_event(event)
	await _frames()

func _run() -> void:
	gm = root.get_node("GameManager")
	sm = root.get_node("SceneManager")
	saves = root.get_node("SaveManager")
	var original_directory: String = saves.save_directory
	saves.save_directory = "user://feedback-v011-regression/"
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	gm.new_game()
	gm.set_dialogue_flag("visited_detective_office")
	gm.set_dialogue_flag("tutorial_dismissed")
	await sm.change_scene("detective_office")
	await _settle()
	await _escape()
	_check(current_scene.get_node_or_null("PauseMenu") != null and gm.current_state == gm.GameState.PAUSED, "Real Esc opens exploration pause menu")
	await _escape()
	_check(current_scene.get_node_or_null("PauseMenu") == null and gm.current_state == gm.GameState.PLAYING, "Second Esc resumes exploration")
	var ds = get_first_node_in_group("dialogue_system")
	var entries: Array = [{"speaker":"kai", "text":"先確認這份證據，再決定要怎麼問。", "add_erosion":3, "give_evidence":"stranger_photo", "choices":[{"text":"繼續核對", "next":"answer", "affinity":{"ajie":1}}]}, {"label":"answer", "speaker":"ajie", "text":"我把交班紀錄拿來，你慢慢看。", "next":"end"}]
	ds.start_dialogue(entries)
	var index: int = ds._current_index
	var chars: int = ds.dialogue_text.visible_characters
	await _escape()
	var menu := current_scene.get_node_or_null("PauseMenu")
	_check(menu != null and gm.current_state == gm.GameState.PAUSED, "Esc also opens during typing")
	var energy: float = gm.eagle_eye_energy
	ds._process(5)
	current_scene._augmented_vision._process(5)
	_check(ds._current_index == index and ds.dialogue_text.visible_characters == chars and gm.eagle_eye_energy == energy, "Pause freezes typing and energy")
	_button(menu, "存檔").pressed.emit()
	await _frames()
	var slots = get_first_node_in_group("save_slots")
	_check(slots != null and slots.saving, "Save accessible in dialogue pause menu")
	slots._write_slot(1)
	_check(saves.has_save(1) and saves.get_save_info(1).context.contains("對話中"), "Dialogue snapshot saved to isolated disk slot")
	await _escape()
	_check(gm.current_state == gm.GameState.DIALOGUE, "Leaving save screen resumes original dialogue")
	var affinity: int = gm.character_affinity.ajie
	ds.end_dialogue()
	await saves.restore_game(1)
	await _settle()
	ds = get_first_node_in_group("dialogue_system")
	_check(ds.visible and ds._current_index == index and ds._full_text == entries[0].text, "Disk load returns to same dialogue page")
	_check(gm.get_eye_erosion() == 3 and gm.kai_status_events.size() == 1, "Loading does not reapply entry erosion")
	_check(gm.collected_evidence.count("stranger_photo") == 1, "Loading does not duplicate evidence")
	ds._on_choice_pressed(0)
	_check(gm.character_affinity.ajie == affinity + 1, "Restored choice applies affinity exactly once")
	_check(saves.save_game(2), "Can save after choosing")
	await saves.restore_game(2)
	await _settle()
	ds = get_first_node_in_group("dialogue_system")
	_check(ds._current_index == 1 and gm.character_affinity.ajie == affinity + 1, "Load does not replay earlier choice")
	await _dialogue()
	_check(gm.current_state == gm.GameState.PLAYING, "Restored dialogue can finish")
	await _escape()
	menu = current_scene.get_node("PauseMenu")
	_button(menu, "回到主選單").pressed.emit()
	var confirm: ConfirmationDialog = menu.find_children("*", "ConfirmationDialog", true, false)[0]
	confirm.canceled.emit()
	await _frames()
	_check(gm.current_state == gm.GameState.PAUSED and current_scene.get_node_or_null("PauseMenu") != null, "Cancel main-menu return keeps pause and progress")
	_button(menu, "回到主選單").pressed.emit()
	confirm = menu.find_children("*", "ConfirmationDialog", true, false)[0]
	confirm.confirmed.emit()
	await _settle()
	_check(gm.current_state == gm.GameState.MAIN_MENU, "Confirmed return reaches main menu")
	await saves.restore_game(2)
	await _settle()
	ds = get_first_node_in_group("dialogue_system")
	_check(ds.visible and ds._current_index == 1, "Saved dialogue can continue from main menu")
	await _dialogue()
	var bad: Dictionary = saves._read_save(1).duplicate(true)
	bad.dialogue.index = 999
	_check(not saves._valid_dialogue_snapshot(bad.dialogue), "Malformed snapshot rejected")
	var old: Dictionary = gm.get_save_data()
	gm.load_save_data(old)
	_check(saves.pending_dialogue.is_empty(), "Legacy game data has no invented dialogue resume")
	# Save and restore an ending continuation without losing case completion.
	gm.current_chapter = 3
	for flag in ["hao_ran_rescued", "xiao_confronted", "core_evidence_secured"]:
		gm.set_dialogue_flag(flag)
	for evidence in ["overwrite_report", "zhengtek_funding", "authorization_order"]:
		gm.collect_evidence(evidence)
	gm.set_dialogue_flag("final_choice_resolved")
	gm.decisions.final_resolution = "deal"
	ds.start_dialogue([{"speaker":"kai", "text":"測試結局接續。", "next":"end"}], "ending_b_grey_deal")
	_check(saves.save_game(3), "Ending can be saved")
	await saves.restore_game(3)
	await _settle()
	await _dialogue()
	_check(gm.get_dialogue_flag("case_resolved") and gm.decisions.resolved_ending == "ending_b_grey_deal", "Restored ending completes case")
	gm.new_game()
	gm.set_dialogue_flag("visited_detective_office")
	gm.set_dialogue_flag("tutorial_dismissed")
	await sm.change_scene("detective_office")
	await _settle()
	var audio = root.get_node("AudioManager")
	audio.set_bgm_volume(0.25)
	var bus := AudioServer.get_bus_index("Music")
	var start_db := AudioServer.get_bus_volume_db(bus)
	audio.set_bgm_volume(0.8, true)
	_check(is_equal_approx(AudioServer.get_bus_volume_db(bus), start_db), "Volume ramp does not jump immediately")
	await create_timer(0.04).timeout
	_check(AudioServer.get_bus_volume_db(bus) > start_db and AudioServer.get_bus_volume_db(bus) < linear_to_db(0.8), "Volume has intermediate values")
	audio.set_bgm_volume(0.1, true)
	await create_timer(0.2).timeout
	_check(is_equal_approx(AudioServer.get_bus_volume_db(bus), linear_to_db(0.1)), "Rapid drag reaches latest target")
	audio.set_bgm_volume(0, true)
	_check(AudioServer.is_bus_mute(bus), "Zero volume mutes immediately")
	await _layouts()
	for slot in [1, 2, 3]:
		saves.delete_save(slot)
	saves.save_directory = original_directory
	saves.reading_settings.font_step = 0
	audio.release_playback()
	await create_timer(0.3).timeout
	var report := FileAccess.open(OUTPUT + "/feedback-result.json", FileAccess.WRITE)
	report.store_string(JSON.stringify({"passed":not failed,"assertions":assertions}, "\t"))
	report.close()
	print("FEEDBACK_V011_PASS assertions=", assertions) if not failed else print("FEEDBACK_V011_FAIL")
	quit(1 if failed else 0)

func _layouts() -> void:
	for dimensions in [Vector2i(1280,720), Vector2i(854,480)]:
		for font_step in [0, 2]:
			var view := SubViewport.new()
			view.size = dimensions
			view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
			root.add_child(view)
			saves.reading_settings.font_step = font_step
			var location = load("res://scenes/locations/chapter1/detective_office.tscn").instantiate()
			view.add_child(location)
			await _frames()
			var ds = location.find_child("DialogueSystem", true, false)
			ds.start_dialogue([{"speaker":"mei_ling", "text":"請先把紙上的紀錄看清楚，再問我不確定的地方。這一段有比較多文字，用來確認對話留白與分頁。", "choices":[{"text":"先核對紀錄","next":"end"},{"text":"再問一次","next":"end"},{"text":"稍後再談","next":"end"}]}])
			ds._finish_typing()
			await _frames()
			_check(ds.dialogue_text.get_global_rect().position.x >= ds.dialogue_panel.get_global_rect().position.x + 23, "Text has left inset")
			_check(ds.dialogue_text.get_global_rect().end.x <= ds.dialogue_panel.get_global_rect().end.x - 23, "Text has right inset")
			_check(ds.dialogue_text.get_content_height() <= ds.dialogue_text.size.y + 1, "Dialogue text fits padded box")
			_check(ds.dialogue_panel.get_global_rect().encloses(ds.choices_scroll.get_global_rect()), "Choices remain inside padded panel")
			await _capture(view, "dialogue_%dx%d_font%d" % [dimensions.x, dimensions.y, font_step])
			ds.end_dialogue()
			location._show_pause_menu()
			await _frames()
			var menu: CanvasLayer = location.get_node("PauseMenu")
			var sliders: Array = menu.find_children("*", "HSlider", true, false)
			_check(sliders.size() == 2, "Both volume sliders available in-game")
			for slider in sliders:
				_check(slider.size.x >= 450 and slider.step <= 0.001, "Long precise volume slider")
			await _capture(view, "pause_%dx%d_font%d" % [dimensions.x, dimensions.y, font_step])
			menu.find_children("*", "ScrollContainer", true, false)[0].scroll_vertical = 100000
			await _frames()
			await _capture(view, "audio_%dx%d_font%d" % [dimensions.x, dimensions.y, font_step])
			location._close_pause_menu(menu)
			view.queue_free()
			await _frames()

func _capture(view: Viewport, caption: String) -> void:
	if "--render-check" in OS.get_cmdline_user_args():
		RenderingServer.force_draw(false)
		view.get_texture().get_image().save_png(OUTPUT + "/" + caption + ".png")

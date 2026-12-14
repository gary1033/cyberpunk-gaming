extends "res://tests/test_playthrough.gd"
## Isolated saves; runtime branches, pause semantics and rendered status layouts.

const OUTPUT := "res://docs/verification/local/kai_status"
var assertions := 0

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
	if "--render-check" in OS.get_cmdline_user_args():
		await _frames()
		RenderingServer.force_draw(false)
		_check(view.get_texture().get_image().save_png(OUTPUT + "/" + caption + ".png") == OK, "Saved " + caption)

func _run() -> void:
	gm = root.get_node("GameManager")
	sm = root.get_node("SceneManager")
	saves = root.get_node("SaveManager")
	var original_directory: String = saves.save_directory
	saves.save_directory = "user://kai-status-regression-v010/"
	Engine.time_scale = 20.0
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	gm.new_game()
	gm.set_dialogue_flag("tutorial_dismissed")
	sm.change_scene("detective_office")
	await _settle()
	await _dialogue()
	await _move("abyss_bar", ["ajie_ask", "ajie_receipt"])
	current_scene._augmented_vision.set_process(false)
	await _action("ch1_eye_ajie_statement", ["end"])
	_check(gm.get_eye_erosion() == 3 and gm.kai_status_events.size() == 1, "Real first scan records exactly one attributed cost")
	await _action("ch1_deep_receipt", ["read"])
	_check(gm.get_eye_erosion() == 21, "Early Ajie reaction is reachable through normal scans")
	await _action("ch1_ajie_followup", ["ajie_status_repeat"])
	_check("ajie_glare" in gm.kai_observations and gm.has_evidence("stranger_photo"), "Normal route reaches eye-strain reaction and preserves the photograph")
	var event_count: int = gm.kai_status_events.size()
	await _action("ch1_ajie_followup", ["ajie_status_paper"])
	_check(gm.kai_status_events.size() == event_count, "Repeat observations do not farm logs or effects")
	var erosion: int = gm.get_eye_erosion()
	var remaining: float = gm.eagle_eye_energy
	gm.rest()
	_check(gm.get_eye_erosion() == erosion and gm.eagle_eye_energy == remaining and gm.kai_status_events.size() == event_count, "Rest preserves energy without erasing erosion or observations")
	var saved: Dictionary = gm.get_save_data().duplicate(true)
	_check(saves.save_game(1), "Status is written to an isolated disk save")
	gm.new_game()
	_check(gm.kai_status_events.is_empty() and gm.kai_observations.is_empty(), "New game clears status history")
	_check(saves.load_game(1) and gm.kai_status_events == saved.kai_status_events and gm.kai_observations == saved.kai_observations, "Disk load restores sources and symptoms without replaying effects")
	var legacy := saved.duplicate(true)
	legacy.erase("kai_status_events")
	legacy.erase("kai_observations")
	gm.load_save_data(legacy)
	_check(gm.get_eye_erosion() == erosion and gm.kai_status_events.is_empty() and gm.kai_observations.is_empty(), "Legacy save preserves erosion without invented history")
	gm.load_save_data(saved)
	await _pause_checks()
	await _branch_checks()
	await _layouts()
	for slot in [0, 1]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(saves._get_save_path(slot)))
	saves.save_directory = original_directory
	saves.reading_settings.font_step = 0
	Engine.time_scale = 1.0
	root.get_node("AudioManager").release_playback()
	await create_timer(0.5).timeout
	await process_frame
	var report := FileAccess.open(OUTPUT + "/status-result.json", FileAccess.WRITE)
	report.store_string(JSON.stringify({"passed": not failed, "assertions": assertions, "rendered": "--render-check" in OS.get_cmdline_user_args()}, "\t"))
	report.close()
	print("KAI_STATUS_PASS assertions=", assertions) if not failed else print("KAI_STATUS_FAIL")
	quit(1 if failed else 0)

func _pause_checks() -> void:
	var ds = get_first_node_in_group("dialogue_system")
	var dialogue: Array = [{"speaker": "kai", "text": "先核對這份紙本，再決定下一個問題。", "choices": [{"text": "繼續", "next": "end", "affinity": {"ajie": 1}}]}]
	for typing in [true, false]:
		ds.start_dialogue(dialogue.duplicate(true))
		if not typing:
			ds._finish_typing()
		var characters: int = ds.dialogue_text.visible_characters
		var index: int = ds._current_index
		var before: Dictionary = gm.get_save_data().duplicate(true)
		ds._notebook_button.pressed.emit()
		var notebook = get_first_node_in_group("reading_panel")
		_check(notebook != null and notebook._tabs.current_tab == 3, "Dialogue button opens Kai status directly")
		ds._open_notebook()
		_check(get_nodes_in_group("reading_panel").size() == 1, "Repeated opening cannot stack reading panels")
		ds._process(2.0)
		current_scene._augmented_vision._process(2.0)
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = true
		ds._input(click)
		_check(ds._current_index == index and ds.dialogue_text.visible_characters == characters and gm.get_save_data() == before, "Reading freezes typewriter, input, energy and gameplay state")
		var escape := InputEventKey.new()
		escape.keycode = KEY_ESCAPE
		escape.pressed = true
		notebook._unhandled_input(escape)
		await process_frame
		_check(gm.current_state == gm.GameState.DIALOGUE and ds._current_index == index, "Esc returns to the original dialogue line")
		await _dialogue()
		_check(gm.character_affinity.ajie == int(before.character_affinity.ajie) + 1, "Choice effects occur once after returning")
	gm.activate_eagle_eye()
	gm.eagle_eye_energy = 48
	var before: Dictionary = gm.get_save_data().duplicate(true)
	var key := InputEventKey.new()
	key.keycode = KEY_C
	key.pressed = true
	current_scene._unhandled_key_input(key)
	var notebook = get_first_node_in_group("reading_panel")
	_check(notebook != null, "C opens status during exploration")
	current_scene._augmented_vision._process(3.0)
	_check(gm.get_save_data() == before and gm.eagle_eye_active, "Reading preserves active eye without energy drain")
	notebook.queue_free()
	await process_frame
	_check(gm.current_state == gm.GameState.PLAYING and gm.eagle_eye_active, "Closing restores exploration and active-eye state")
	gm.deactivate_eagle_eye()
	gm.eagle_eye_energy = 48
	current_scene._show_kai_status()
	current_scene._augmented_vision._process(3.0)
	_check(gm.eagle_eye_energy == 48, "Reading does not recharge an inactive eye")
	get_first_node_in_group("reading_panel").queue_free()
	await process_frame

func _branch_checks() -> void:
	var ds = get_first_node_in_group("dialogue_system")
	for value in [0, 3, 17, 18, 29, 30, 59, 60, 84, 85, 100]:
		for method in ["family_status_notes", "family_status_repeat"]:
			gm.new_game()
			gm.current_chapter = 2
			gm.current_location = "cyber_cafe"
			gm.decisions.eye_erosion = value
			gm.set_dialogue_flag("warehouse_investigated")
			gm.collect_evidence("victim_list")
			ds.start_dialogue(DialogueDataScript.get_dialogue("ch2_family_update"))
			await _dialogue([method, "family_update_candid"])
			var spoken := "\n".join(last_dialogue_text)
			_check(gm.decisions.family_update_choice == "candid" and gm.character_affinity.mei_ling == 1, "Status detour preserves report choice exactly once at " + str(value))
			_check(("mei_recall" in gm.kai_observations) == (value >= 30 and value < 60) and ("mei_name" in gm.kai_observations) == (value >= 60), "Only the experienced erosion band records a symptom")
			_check(spoken.find("你撥出委託書") < spoken.find("我把飯收進冰箱"), "Phone connects before Mei speaks")
			_check(gm.get_eye_erosion() == value and gm.collected_evidence == ["victim_list"], "Dialogue does not charge erosion or invent clues")
		for statement in ["voluntary", "coerced", "withheld", "none"]:
			gm.new_game()
			gm.decisions.eye_erosion = value
			gm.set_decision("ajie_statement", statement)
			gm.set_dialogue_flag("ajie_told_about_meeting")
			ds.start_dialogue(DialogueDataScript.get_dialogue("ch1_ajie_followup"))
			await _dialogue(["ajie_status_paper"])
			var spoken := "\n".join(last_dialogue_text)
			_check(spoken.contains("上回那個名字是你逼我說的") == (statement == "coerced"), "Erosion preserves Ajie's coercion memory")
			_check(gm.has_evidence("stranger_photo") and gm.decisions.ajie_statement == statement and gm.character_affinity.ajie == 0, "Ajie detour preserves evidence and testimony policy")
	for value in [30, 60]:
		for disclosure in ["candid", "guarded", "none"]:
			gm.new_game()
			gm.decisions.eye_erosion = value
			gm.set_decision("family_update_choice", disclosure)
			gm.set_dialogue_flag("hao_ran_rescued")
			ds.start_dialogue(DialogueDataScript.get_dialogue("ch3_hao_ran_aftercare"))
			await _dialogue(["end"])
			var spoken := "\n".join(last_dialogue_text)
			_check(spoken.contains("現在也可以") == (disclosure == "candid") and spoken.contains("之前沒說的那一段") == (disclosure == "guarded") and spoken.contains("之前沒等到回電") == (disclosure == "none"), "Mei's support respects the previous report")
			_check(not gm.get_dialogue_flag("hao_ran_aftercare_resolved"), "Leaving after status reaction does not grant testimony consent")
			_check(not spoken.contains("回電與撤離的時間"), "Aftercare does not invent a previous phone call")
	for statement in ["voluntary", "coerced", "withheld"]:
		for retracted in [false, true]:
			if retracted and statement != "coerced":
				continue
			gm.new_game()
			gm.current_chapter = 3
			gm.decisions.eye_erosion = 60
			gm.set_decision("ajie_statement", statement)
			gm.set_dialogue_flag("ajie_told_about_meeting")
			gm.set_dialogue_flag("ajie_statement_retracted", retracted)
			ds.start_dialogue(DialogueDataScript.get_dialogue("ch3_epilogue_contacts"))
			await _dialogue()
			var spoken := "\n".join(last_dialogue_text)
			_check("ajie_recall" in gm.kai_observations and spoken.contains("慢慢看，別硬猜") == (statement == "voluntary"), "Late Ajie support follows voluntary testimony")
			_check(spoken.contains("作證的事還是免談") == retracted and spoken.contains("阿傑拒接你的來電") == (statement == "coerced" and not retracted), "Late erosion never erases coercion or grants forgiveness")

	gm.new_game()
	gm.decisions.eye_erosion = 100
	gm.add_eye_erosion(18, "上限測試")
	_check(gm.kai_status_events.is_empty(), "Capped erosion does not invent a numeric increase")
	gm.decisions.eye_erosion = 98
	gm.add_eye_erosion(18, "上限測試")
	_check(gm.kai_status_events[0].text.contains("+2"), "History reports the actual capped change")
	gm.set_dialogue_flag("final_choice_resolved")
	gm.add_eye_erosion(18)
	_check(gm.kai_status_events.size() == 1, "Final decision freezes erosion and its history")

func _layouts() -> void:
	gm.new_game()
	gm.eagle_eye_energy = 48
	gm.add_eye_erosion(60, "測試畫面：累積讀取")
	gm.record_kai_observation("player_feedback")
	gm.record_kai_observation("ajie_glare")
	gm.record_kai_observation("mei_name")
	for dimensions in [Vector2i(1280, 720), Vector2i(854, 480), Vector2i(390, 844)]:
		for font_step in [0, 2]:
			saves.reading_settings.font_step = font_step
			var view := SubViewport.new()
			view.size = dimensions
			view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
			root.add_child(view)
			var notebook = load("res://scripts/ui/case_notebook.gd").new()
			notebook.initial_tab = 3
			view.add_child(notebook)
			await _frames()
			var back := _button(notebook, "返回遊戲（Esc）")
			var scroll: ScrollContainer = notebook.find_child("凱的狀態", true, false)
			var screen := Rect2(Vector2.ZERO, Vector2(dimensions)).grow(1)
			_check(screen.encloses(back.get_global_rect()) and screen.encloses(scroll.get_global_rect()), "Status and close button fit " + str(dimensions))
			_check(scroll.find_children("*", "ProgressBar", true, false).size() == 2, "Exactly two meters")
			for label in scroll.find_children("*", "Label", true, false):
				_check(label.get_global_rect().end.x <= scroll.get_global_rect().end.x - scroll.get_v_scroll_bar().size.x + 1, "Status text avoids scrollbar")
				_check(label.get_line_count() <= label.get_visible_line_count(), "Status text wraps without hidden lines")
			await _capture(view, "status_%dx%d_font%d_top" % [dimensions.x, dimensions.y, font_step])
			var rect := back.get_global_rect()
			scroll.scroll_vertical = 100000
			await _frames()
			_check(back.get_global_rect() == rect, "Close stays visible while scrolling")
			await _capture(view, "status_%dx%d_font%d_bottom" % [dimensions.x, dimensions.y, font_step])
			view.size = Vector2i(390, 844)
			await _frames()
			_check(Rect2(Vector2.ZERO, Vector2(view.size)).grow(1).encloses(scroll.get_global_rect()), "Status handles live resize")
			notebook.queue_free()
			await _frames()
			view.queue_free()
			await _frames()

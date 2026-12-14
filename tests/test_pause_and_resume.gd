extends "res://tests/test_playthrough.gd"

func _run() -> void:
	gm = root.get_node("GameManager")
	sm = root.get_node("SceneManager")
	saves = root.get_node("SaveManager")
	saves.save_directory = "user://pause_resume_%d/" % Time.get_ticks_usec()
	gm.new_game()
	gm.set_dialogue_flag("visited_detective_office")
	await sm.change_scene("detective_office")
	await _test_pause_inputs()
	_test_origins()
	await _test_scan_checkpoint()
	await _test_history()
	await _test_ending_audio()
	for filename in DirAccess.get_files_at(saves.save_directory):
		DirAccess.remove_absolute(saves.save_directory + filename)
	DirAccess.remove_absolute(saves.save_directory)
	root.get_node("AudioManager").release_playback()
	await create_timer(0.3).timeout
	print("PAUSE_RESUME_FAIL" if failed else "PAUSE_RESUME_PASS")
	quit(1 if failed else 0)

func _press_key(code: Key, shift := false) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.shift_pressed = shift
		event.pressed = down
		root.push_input(event, true)
		await process_frame

func _test_pause_inputs() -> void:
	var ds = get_first_node_in_group("dialogue_system")
	ds.start_dialogue([{"speaker":"kai", "text":"確認口供？", "choices":[
		{"text":"確認", "set_flag":"review_choice_made", "next":"end"}]}])
	ds._finish_typing()
	await process_frame
	var choice: Button = ds.choices_container.get_child(0)
	choice.grab_focus()
	await _press_key(KEY_ESCAPE)
	var menu := current_scene.get_node("PauseMenu")
	var resume := root.gui_get_focus_owner()
	_check(resume is Button and menu.is_ancestor_of(resume), "Pause moves focus off the story choice")
	var visited: Array[Control] = []
	for reverse in [false, true]:
		for step in 16:
			await _press_key(KEY_TAB, reverse)
			var focused := root.gui_get_focus_owner()
			_check(focused != null and menu.is_ancestor_of(focused), "Tab navigation stays inside pause")
			if focused not in visited:
				visited.append(focused)
	_check(visited.size() > 1, "Keyboard can actually navigate the pause controls")
	ds._on_choice_pressed(0)
	_check(not gm.get_dialogue_flag("review_choice_made"), "A paused choice callback has no effects")
	resume.grab_focus()
	await _press_key(KEY_ENTER)
	_check(ds.visible and gm.current_state == gm.GameState.DIALOGUE and root.gui_get_focus_owner() == choice, "Enter resumes the same dialogue and focus")
	ds.start_dialogue([{"speaker":"kai","text":"等我把這頁讀完。"},{"speaker":"kai","text":"第二句。"}])
	ds._finish_typing()
	var button: Button = current_scene.get_node("UILayer/Toolbar/PauseButton")
	for touch_input in [true, false]:
		for down in [true, false]:
			var event: InputEvent
			if touch_input:
				event = InputEventScreenTouch.new()
			else:
				event = InputEventMouseButton.new()
				event.button_index = MOUSE_BUTTON_LEFT
			event.position = button.get_global_rect().get_center()
			event.pressed = down
			root.push_input(event, true)
		await process_frame
		_check(current_scene.has_node("PauseMenu") and ds._current_index == 0, "Menu tap and click preserve the dialogue page")
		await _press_key(KEY_ESCAPE)
	ds.end_dialogue()

func _test_origins() -> void:
	gm.collect_evidence("abyss_receipt", "委託袋")
	var before: Dictionary = gm.get_save_data()
	saves.save_game(1)
	var path: String = saves._get_save_path(1)
	var saved: Dictionary = saves._read_save(1)
	for origins in ["bad", {"abyss_receipt": false}, {"abyss_receipt":{"chapter":1,"source":42,"location":"酒吧"}}]:
		saved.game_data.evidence_origins = origins
		saved.game_data.current_location = "abyss_bar"
		var file := FileAccess.open(path, FileAccess.WRITE)
		file.store_var(saved)
		file.close()
		_check(saves.get_save_info(1).is_empty() and not saves.load_game(1) and gm.get_save_data() == before, "Invalid origins are rejected before changing progress")
	saved.game_data.erase("evidence_origins")
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_var(saved)
	file.close()
	_check(saves.load_game(1) and gm.has_evidence("abyss_receipt") and gm.evidence_origins.is_empty(), "Old saves keep evidence without inventing a source")

func _test_scan_checkpoint() -> void:
	gm.set_dialogue_flag("visited_abyss_bar")
	await sm.change_scene("abyss_bar")
	saves.autosave_enabled = true
	gm.eagle_eye_energy = 0
	saves.save_checkpoint("先前調查")
	var path: String = saves._get_save_path(0)
	var before := FileAccess.get_file_as_bytes(path)
	var action: Dictionary = current_scene._get_available_story_actions().filter(func(row): return row.id == "scan_ajie_receipt")[0]
	current_scene._request_story_action(action)
	current_scene.get_node("ReceiptInspection/%Inspect").pressed.emit()
	await process_frame
	_check(FileAccess.get_file_as_bytes(path) == before and not gm.get_dialogue_flag(action.scan_flag), "Rejected scan preserves the previous checkpoint byte for byte")
	gm.eagle_eye_energy = 20
	_check(current_scene._begin_story_action(action), "A funded scan succeeds")
	var checkpoint: Dictionary = saves._read_save(0)
	_check(checkpoint.game_data.eagle_eye_energy == 20 and not checkpoint.game_data.dialogue_flags.get(action.scan_flag, false) and gm.eagle_eye_energy == 0, "Successful scan saves before charging and revealing")
	saves.autosave_enabled = false

func _test_history() -> void:
	var words := ""
	# CJK fallback fonts can put both sizes on the same sentence boundary.
	# Start with short numbered tokens in Godot's built-in Latin font.
	for i in 48:
		words += "W%02d. " % i
	for i in 24:
		words += "我核對第%d份紀錄。" % i
	for initial_font in [2, 0]:
		var ds = get_first_node_in_group("dialogue_system")
		gm.dialogue_history.clear()
		saves.reading_settings.font_step = initial_font
		ds.start_dialogue([{"speaker":"kai","text":words}])
		ds._finish_typing()
		var snapshot: Dictionary = ds.get_snapshot()
		snapshot.erase("recorded_chars") # Original V0.11–V0.18 snapshot.
		var previous_length: int = ds._full_text.length()
		saves.reading_settings.font_step = 2 - initial_font
		ds.restore_snapshot(snapshot)
		var restored_length: int = ds._full_text.length()
		var moved := restored_length > previous_length if initial_font == 2 else restored_length < previous_length
		_check(moved, "Font step %d to %d changed first page from %d to %d characters" % [initial_font, 2 - initial_font, previous_length, restored_length])
		_check(saves.save_game(2), "Save again after reflow")
		await saves.restore_game(2)
		ds = get_first_node_in_group("dialogue_system")
		while ds.visible:
			ds._finish_typing()
			ds._advance()
		var history := ""
		for entry in gm.dialogue_history:
			history += entry.text
		_check(history == words, "Resumed history has every character exactly once in either reflow direction")
		print("HISTORY_REFLOW %d->%d chars=%d->%d" % [initial_font, 2 - initial_font, previous_length, restored_length])

func _test_ending_audio() -> void:
	var audio = root.get_node("AudioManager")
	gm.current_chapter = 3
	gm.set_dialogue_flag("visited_rooftop")
	await sm.change_scene("rooftop")
	for ending in ENDINGS:
		var ds = get_first_node_in_group("dialogue_system")
		audio.play_ending_music(ending)
		ds.start_dialogue(DialogueDataScript.get_dialogue(ending), ending)
		var bgm: String = audio._current_bgm
		var ambience: String = audio._current_ambience
		_check(saves.save_game(3), "Save during ending playback")
		var check_loaded_mix := func():
			_check(audio._current_bgm == bgm and audio._current_ambience == ambience, "Use ending audio from the first frame of the loaded scene")
		scene_changed.connect(check_loaded_mix, CONNECT_ONE_SHOT)
		await saves.restore_game(3)
		_check(audio._current_bgm == bgm and audio._current_ambience == ambience, "Restore ending score and ambience on the rooftop: " + ending)

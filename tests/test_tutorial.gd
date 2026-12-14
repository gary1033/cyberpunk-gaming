extends "res://tests/test_playthrough.gd"

func _run() -> void:
	gm = root.get_node("GameManager")
	sm = root.get_node("SceneManager")
	saves = root.get_node("SaveManager")
	Engine.time_scale = 20.0
	gm.new_game()
	sm.change_scene("detective_office")
	await _settle()
	var guide = get_first_node_in_group("tutorial")
	_check(guide != null and not guide._content.visible, "Invitation stays hidden during opening dialogue")
	await _dialogue()
	await process_frame
	_check(guide._content.visible, "Invitation appears after opening")
	var evidence_before: Array = gm.collected_evidence.duplicate()
	var points_before: int = gm.action_points
	guide._open()
	_check(gm.current_state == gm.GameState.PAUSED, "Guide pauses world")
	current_scene._augmented_vision.toggle()
	_check(not gm.eagle_eye_active, "Guide blocks eagle-eye input")
	var folder := "res://docs/verification/local/tutorial"
	var render_check := "--render-check" in OS.get_cmdline_user_args()
	if render_check:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	for index in range(5):
		_check(guide.page == index, "Page navigation")
		if render_check:
			root.size = Vector2i(854, 480)
			await process_frame
			await process_frame
			RenderingServer.force_draw(false)
			root.get_texture().get_image().save_png(folder.path_join("tutorial_%d.png" % index))
		if index < 4:
			guide._choose("下一頁")
	guide._choose("完成教學")
	await process_frame
	_check(gm.current_state == gm.GameState.PLAYING and gm.get_dialogue_flag("tutorial_dismissed"), "Closing restores play and remembers dismissal")
	_check(gm.collected_evidence == evidence_before and gm.action_points == points_before, "Guide changes no evidence or action points")
	var snapshot: Dictionary = gm.get_save_data()
	gm.new_game()
	_check(not gm.get_dialogue_flag("tutorial_dismissed"), "New game resets invitation")
	gm.load_save_data(snapshot)
	_check(gm.get_dialogue_flag("tutorial_dismissed"), "Save roundtrip preserves dismissal")
	var replay = load("res://scripts/ui/tutorial.gd").new()
	replay.expanded = true
	current_scene.add_child(replay)
	replay._choose("開啟調查")
	await process_frame
	_check(gm.current_state == gm.GameState.PLAYING and current_scene.get_node_or_null("StoryActions") != null, "Practice opens actual investigation")
	print("TUTORIAL_PASS" if not failed else "TUTORIAL_FAIL")
	sm.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)

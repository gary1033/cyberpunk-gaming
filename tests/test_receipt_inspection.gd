extends "res://tests/test_playthrough.gd"

func _initialize() -> void:
	call_deferred("_run")

func _frames() -> void:
	for frame in 3:
		await process_frame

func _capture_receipt(stage: String) -> void:
	var folder := OS.get_environment("NEON_RECEIPT_CAPTURES")
	if folder.is_empty() or DisplayServer.get_name() == "headless":
		return
	await _frames()
	RenderingServer.force_draw(false)
	_check(root.get_texture().get_image().save_png(folder.path_join(stage + ".png")) == OK, "Capture " + stage)

func _click_at(point: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = point
	root.push_input(motion, true)
	for down in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = point
		click.pressed = down
		root.push_input(click, true)

func _run() -> void:
	gm = root.get_node("GameManager")
	sm = root.get_node("SceneManager")
	saves = root.get_node("SaveManager")
	saves.autosave_enabled = false
	gm.new_game()
	gm.set_dialogue_flag("visited_abyss_bar")
	await sm.change_scene("abyss_bar")
	await _frames()
	var scene := current_scene
	var marker: Button = scene._scan_markers[0]
	scene._augmented_vision.set_process(false)
	scene._toggle_eagle_eye()
	scene._process(0)
	_check(not marker.visible, "Paper requires the receipt from Mei")
	gm.collect_evidence("abyss_receipt")
	scene._process(0)
	await create_timer(0.8).timeout
	scene._augmented_vision._set_reticle_target(Vector2.ZERO)
	_check(not marker.visible and marker.text.is_empty() and marker._prop.texture != null, "Eagle eye reveals paper artwork")
	var point := marker.get_global_rect().get_center()
	scene._augmented_vision._set_reticle_target(point)
	scene._process(0)
	_check(marker._caption.visible, "Aiming at the slip reveals its caption")
	await _capture_receipt("bar")
	_click_at(point)
	await _frames()
	var panel := scene.get_node_or_null("ReceiptInspection")
	if not _check(panel != null, "Click on physical slip opens inspection"):
		quit(1)
		return
	_check("核對結帳與列印時間" in panel.get_node("Shade/Content/Title").text, "The physical scan names the timing check before payment")
	_check("包廂預約" not in panel.get_node("%Print").text, "The physical scan must not promise the card-only booking code")
	var before: float = gm.eagle_eye_energy
	scene._augmented_vision._process(3)
	_check(gm.eagle_eye_energy == before and not panel.get_node("%Print").text.contains("07"), "No idle drain or early timing reveal")
	_click_at(panel.get_node("%Back").get_global_rect().get_center())
	await _frames()
	_check(not gm.get_dialogue_flag("eye_ajie_receipt_scanned") and gm.get_eye_erosion() == 0, "Putting back the paper is free")
	scene._toggle_eagle_eye()
	scene._show_story_actions()
	var menu := scene.get_node("StoryActions")
	_button(menu, "讀取收據", true).pressed.emit()
	panel = scene.get_node("ReceiptInspection")
	gm.eagle_eye_energy = 19.0
	panel.get_node("%Inspect").pressed.emit()
	await _frames()
	_check(not gm.get_dialogue_flag("eye_ajie_receipt_scanned") and gm.eagle_eye_energy == 19 and gm.current_state == gm.GameState.PLAYING, "Insufficient energy does not commit or trap player")
	# The failure may happen in the frame while the previous menu is closing.
	if scene.has_node("StoryActions"):
		scene.get_node("StoryActions").queue_free()
		await _frames()
	gm.eagle_eye_energy = 20.0
	scene._show_story_actions()
	_button(scene.get_node("StoryActions"), "讀取收據", true).pressed.emit()
	panel = scene.get_node("ReceiptInspection")
	await _frames()
	_click_at(panel.get_node("%Inspect").get_global_rect().get_center())
	await _frames()
	_check(gm.eagle_eye_energy == 0 and gm.get_eye_erosion() == 3 and gm.get_dialogue_flag("eye_ajie_receipt_scanned"), "Exactly one confirmed scan")
	var ink: Label = panel.get_node("%Print")
	_check(ink.text.contains("＋00 分") and ink.text.contains("＋07 分") and not ink.text.contains("重送"), "Both times are visible before the explanation")
	_check(panel.get_node("%Paper").get_global_rect().encloses(ink.get_global_rect()), "Ink fits on the paper")
	await _capture_receipt("timing")
	panel.get_node("%Back").pressed.emit()
	await _frames()
	var saved: Dictionary = gm.get_save_data().duplicate(true)
	# Older saves know the scan flag but have never seen the paper marker.
	saved.dialogue_flags.erase("guide_seen_receipt_focus")
	gm.new_game()
	gm.load_save_data(saved)
	scene._show_story_actions()
	_button(scene.get_node("StoryActions"), "讀取收據", true).pressed.emit()
	panel = scene.get_node("ReceiptInspection")
	_check(panel.get_node("%Inspect").text == "整理假設" and gm.eagle_eye_energy == 0, "Loaded scan reopens free")
	panel.get_node("%Inspect").pressed.emit()
	await _dialogue(["hypothesis_terminal"])
	_check(gm.decisions.get("ajie_hypothesis_status") == "pending" and not gm.get_dialogue_flag("ajie_terminal_verified"), "Hypothesis awaits the terminal")
	await _action("ch1_ajie_terminal_check", ["terminal_confirm"])
	_check(gm.get_dialogue_flag("ajie_terminal_verified"), "Terminal supplies the later verification")
	scene._show_scan_journal()
	_button(scene.get_node("ScanJournal"), "翻看收據").pressed.emit()
	await _frames()
	panel = scene.get_node("ReceiptInspection")
	_check(not panel.get_node("%Inspect").visible and gm.get_eye_erosion() == 3, "Archived paper cannot replay a choice or charge")
	panel.get_node("%Back").pressed.emit()
	await _frames()
	_check(scene.get_node_or_null("ScanJournal") != null, "Archive returns to journal")
	root.get_node("AudioManager").release_playback()
	await create_timer(0.5).timeout
	print("RECEIPT_FAIL" if failed else "RECEIPT_PASS")
	quit(1 if failed else 0)

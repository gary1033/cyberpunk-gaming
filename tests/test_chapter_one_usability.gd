extends SceneTree
## Exercise the actual popup, evidence board, aperture and illustration controls.
## Set NEON_CH1_CAPTURES to a folder and use a rendering driver to keep screenshots.

var _failures := 0
var _capture_dir := OS.get_environment("NEON_CH1_CAPTURES")
var gm: Node
var view: SubViewport
var scene: Node

func _initialize() -> void:
	root.hide()
	call_deferred("_run")

func _check(value: bool, message: String) -> void:
	if not value:
		_failures += 1
		push_error("%s: %s" % [view.size, message])

func _layout() -> void:
	for i in 5:
		await process_frame

func _capture(id: String) -> void:
	if _capture_dir.is_empty():
		return
	RenderingServer.force_draw(false)
	var path := _capture_dir.path_join("%d-%s.png" % [view.size.x, id])
	_check(view.get_texture().get_image().save_png(path) == OK, path)

func _location(id: String) -> void:
	if is_instance_valid(scene):
		scene.queue_free()
		await process_frame
	gm.current_location = id
	gm.set_dialogue_flag("visited_" + id)
	scene = load("res://scenes/locations/chapter1/%s.tscn" % id).instantiate()
	view.add_child(scene)
	await _layout()

func _panel(id: String) -> ScrollContainer:
	await _layout()
	var panel = scene.get_node(id).get_child(1).get_child(0)
	_check(Rect2(Vector2.ZERO, view.size).grow(1).encloses(panel.get_global_rect()), id + " fits")
	var scroll: ScrollContainer = panel.get_child(0).get_child(0)
	var contents: Control = scroll.get_child(0)
	for button: Button in contents.find_children("*", "Button", true, false):
		_check(contents.get_global_rect().grow(1).encloses(button.get_global_rect()), "button fits: " + button.text)
		_check(button.size.y >= 44 and button.autowrap_mode != TextServer.AUTOWRAP_OFF, "wrapping touch target " + button.text)
	return scroll

func _run() -> void:
	gm = root.get_node("GameManager")
	root.get_node("SaveManager").autosave_enabled = false
	for size in [Vector2i(1280,720), Vector2i(854,480), Vector2i(390,844)]:
		view = SubViewport.new()
		view.size = size
		view.gui_embed_subwindows = true
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(view)
		root.get_node("InputManager").is_mobile = size.x < 1000
		gm.new_game()
		for id in ["commission_letter", "work_id", "abyss_receipt"]:
			gm.collect_evidence(id, "美玲交付")
		gm.set_dialogue_flag("accepted_case")
		gm.set_dialogue_flag("knows_workshop_location")
		await _location("mei_ling_apartment")
		await _apartment()
		await _location("abyss_bar_backroom")
		await _booth()
		await _location("abyss_bar")
		for action in scene._get_available_story_actions():
			_check("蛇女" not in action.title, "no broker name before introduction")
		await _board()
		await _location("hao_ran_workshop")
		await _questions()
		await _location("abyss_bar")
		await _handoff()
		view.queue_free()
		await process_frame
	root.get_node("AudioManager").release_playback()
	await create_timer(0.6).timeout
	await process_frame
	if not _failures:
		print("CH1_USABILITY_PASS")
	quit(1 if _failures else 0)

func _apartment() -> void:
	var summary: String = gm.get_case_summary()
	for spoiler in ["趙明", "蕭博士", "阿傑", "蛇女", "損壞的記憶播放器", "包廂付款"]:
		_check(spoiler not in summary, "early spoiler " + spoiler)
	_check("床邊" in summary, "search direction")
	_check(summary.find("可去哪裡查") < summary.find("目前持有的來源"), "open leads before evidence list")
	scene._show_story_actions()
	await _panel("StoryActions")
	_capture("room")
	scene.get_node("StoryActions").queue_free()
	await process_frame
	var vision = scene._augmented_vision
	vision.toggle()
	scene._refresh_scan_markers()
	var marker: Button = scene._scan_markers[0]
	var rect: Rect2 = marker.get_global_rect()
	var background: Rect2 = scene._background_texture_rect.get_global_rect()
	var xy := (rect.get_center() - background.position) / background.size
	_check(Rect2(0.75,0.56,0.12,0.13).has_point(xy), "on the bed, not the coffee table")
	_check(Rect2(Vector2.ZERO,view.size).encloses(rect), "physical prop can be reached")
	_check(scene._lens_background.get_global_rect().is_equal_approx(background), "lens crop matches")
	vision._set_reticle_target(rect.get_center())
	await create_timer(0.42).timeout
	await _layout()
	_check(gm.get_dialogue_flag("located_scan_broken_memory_player") and marker.visible, "focused")
	_check(gm.remaining_scans() == 8 and "免費" in scene._scan_status.text, "free physical interaction")
	_check(not vision.toggle_button.visible, "toolbar already provides an eagle eye button")
	_check(not vision.energy_bar.get_global_rect().intersects(vision.scan_label.get_global_rect()), "scan count fits above or beside gauge")
	_check(Rect2(Vector2.ZERO,view.size).encloses(scene.get_node("UILayer/Toolbar/PauseButton").get_global_rect()), "touch menu fits")
	_capture("lens")
	vision.toggle()

func _booth() -> void:
	gm.collect_evidence("stranger_photo")
	for action in scene._get_available_story_actions():
		if action.id == "investigate_abyss_backroom":
			scene._request_story_action(action)
	await _layout()
	var ds = get_first_node_in_group("dialogue_system")
	ds._finish_typing()
	await _layout()
	var snapshot: Dictionary = ds.get_snapshot()
	_check(snapshot.get("cg", "").ends_with("/cg_ch1_booth_record.png"), "bill CG before meeting Snake")
	_check(not gm.get_dialogue_flag("snake_broker_met"), "no implied trade")
	_check(ds.pause_button.is_visible_in_tree() and not ds._notebook_button.get_global_rect().intersects(ds.pause_button.get_global_rect()), "pause visible beside notebook")
	_capture("booth")
	ds.get_node("InspectArt").pressed.emit()
	await _layout()
	_check(ds.has_node("IllustrationView") and get_first_node_in_group("reading_panel") != null, "pause on full art")
	_capture("full")
	ds.get_node("IllustrationView/ResumeDialogue").pressed.emit()
	await _layout()
	_check(ds.get_snapshot() == snapshot, "viewing the art cannot change the page or choices")
	ds.end_dialogue()
	_check(not ds._story_cg_overlay.visible and ds._story_cg_overlay.texture == null, "fast close")
	ds.restore_snapshot(snapshot)
	_check(ds._story_cg_overlay.visible and ds.get_snapshot().cg == snapshot.cg, "restore bill CG")
	ds.end_dialogue()

func _board() -> void:
	var ds = get_first_node_in_group("dialogue_system")
	var inference: Array = load("res://scripts/data/dialogue_data.gd").get_dialogue("ch1_three_evidence_inference")
	var choices: Array = inference.filter(func(row): return row.get("show_first_question", false))[0].choices
	_check(ds._get_available_choices(choices).size() == 1, "no unearned question")
	var items: Dictionary = load("res://scripts/data/evidence_data.gd").get_all_evidence()
	for id in items:
		if items[id].get("chapter", 0) == 1:
			gm.collect_evidence(id)
	gm.set_dialogue_flag("located_scan_ajie_receipt")
	_check(ds._get_available_choices(choices).size() == 3, "the two paid questions cannot be earned by ownership alone")
	for action in scene._get_available_story_actions():
		_check("蛇女" not in action.title, "chip-first introduction is also anonymous")
	gm.set_dialogue_flag("snake_broker_met")
	scene._show_story_actions()
	await _panel("StoryActions")
	_capture("bar")
	scene.get_node("StoryActions").queue_free()
	await process_frame
	scene._open_evidence_board()
	await _layout()
	var board = scene.get_node("EvidenceBoardLayer").get_child(0)
	for id in board._cards:
		var card: Control = board._cards[id]
		var select: Button = card.find_child("SelectEvidence", true, false)
		_check(card.get_global_rect().encloses(select.get_global_rect()), "select fits " + id)
		for other in board._cards.values():
			if card != other:
				_check(not card.get_rect().intersects(other.get_rect()), "overlap " + id + " and " + other.get_meta("evidence_id"))
	_capture("board")
	var saved: Dictionary = gm.get_save_data().duplicate(true)
	board.get_node("UI/PairHint").pressed.emit()
	await _layout()
	_check(gm.get_save_data() == saved, "hint cannot auto-solve or charge")
	_check(board._suggestion == ["clinic_eye_warning_log", "masked_client_receipt"], "owned case cards first")
	_capture("hint")
	var warning: Button = board._cards.clinic_eye_warning_log.find_child("SelectEvidence", true, false)
	warning.pressed.emit()
	var reading: Button = board._cards.masked_client_receipt.find_child("ReadEvidence", true, false)
	reading.pressed.emit()
	await _layout()
	var prompt: ConfirmationDialog = board.get_node("FirstReading")
	_check(prompt.visible and prompt.get_cancel_button().has_focus() and gm.get_save_data() == saved, "safe first preview")
	_check(prompt.get_ok_button().size.y >= 44 and prompt.get_cancel_button().size.y >= 44, "cost preview supports touch")
	_check(Rect2i(Vector2i.ZERO,view.size).encloses(Rect2i(prompt.position,prompt.size)), "cost prompt fits")
	_capture("preview")
	prompt.get_cancel_button().pressed.emit()
	await process_frame
	_check(gm.get_save_data() == saved and not board.has_node("FirstReading"), "free cancel")
	reading.pressed.emit()
	board.get_node("FirstReading").get_ok_button().pressed.emit()
	await _layout()
	_check(gm.remaining_scans() == 7 and gm.get_eye_erosion() == 3, "single charge")
	_check(ds._get_available_choices(choices).size() == 4, "payer question earned independently")
	_check(board._connecting_from == "clinic_eye_warning_log", "holds selection across reading")
	board._cards.masked_client_receipt.find_child("ReadEvidence", true, false).pressed.emit()
	_check(gm.remaining_scans() == 7 and not board.has_node("FirstReading"), "read again free")
	var original_size := view.size
	view.size = original_size + Vector2i(12,4)
	await _layout()
	_check(board._connecting_from == "clinic_eye_warning_log", "resize cannot clear selection")
	view.size = original_size
	await _layout()
	board._cards.masked_client_receipt.find_child("SelectEvidence", true, false).pressed.emit()
	await _layout()
	_check(gm.get_dialogue_flag("deduced_ch1_three_evidence_gate") and gm.decisions.correct_deductions == 1, "manual pair only")
	_capture("paired")
	board.get_node("UI/PairHint").pressed.emit()
	_check(board._suggestion.is_empty() and board._cards.keys()[0] == gm.collected_evidence[0], "undo hint sort")
	board.close()
	await process_frame
	var archive = load("res://scripts/ui/evidence_archive.gd").new()
	view.add_child(archive)
	await _layout()
	var linked_count := 0
	for record in archive._records:
		if "付款人仍然不明" in record.body:
			linked_count += 1
	_check(linked_count == 2, "both archive entries include the conclusion")
	archive.free()

func _questions() -> void:
	gm.set_dialogue_flag("card_read_kai_eye_glitch_log")
	gm.set_decision("first_question", "dinner")
	gm.set_dialogue_flag("first_question_written")
	gm.set_dialogue_flag("chapter_1_complete")
	var ds = get_first_node_in_group("dialogue_system")
	for action in scene._get_available_story_actions():
		if action.dialogue == "ch1_three_evidence_inference":
			_check("改寫" in action.title and gm.is_investigation_review(action), "revisit title")
			scene._request_story_action(action)
			break
	for step in 120:
		if not ds.visible:
			break
		ds._finish_typing()
		if ds.choices_container.visible:
			break
		ds._advance()
	await _layout()
	var buttons: Array = ds.choices_container.get_children()
	_check(buttons.size() == 5, "all earned questions plus keep")
	if buttons.size() != 5:
		ds.end_dialogue()
		return
	_check("生日晚餐" in "".join(ds._current_entry_pages), "current question shown")
	_check(ds._choice_pager.is_visible_in_tree(), "long list has a scroll control")
	_check(Rect2(Vector2.ZERO,view.size).encloses(ds._choice_pager.get_global_rect()), "pager fits")
	_check(not ds.choices_scroll.get_global_rect().intersects(ds._choice_pager.get_global_rect()), "pager clear of buttons")
	for button in buttons:
		_check(button.size.x <= ds.choices_scroll.size.x and button.autowrap_mode != TextServer.AUTOWRAP_OFF, "choice can wrap")
	_capture("questions")
	for page in 8:
		if "回到上方" in ds._choice_pager.text:
			break
		ds._choice_pager.pressed.emit()
		await _layout()
	_check(ds.choices_scroll.get_global_rect().grow(1).encloses(buttons.back().get_global_rect()), "can reach the last option")
	_capture("questions-end")
	buttons.back().pressed.emit()
	_check(gm.decisions.first_question == "payer" and gm.remaining_scans() == 7, "last option works for free")
	ds.end_dialogue()

func _handoff() -> void:
	gm.set_dialogue_flag("chapter_1_complete")
	gm.set_dialogue_flag("eye_ajie_receipt_scanned")
	gm.set_dialogue_flag("ajie_terminal_verified")
	gm.set_dialogue_flag("snake_data_chip_choice_resolved")
	gm.set_dialogue_flag("card_read_data_chip")
	gm.set_dialogue_flag("card_read_family_memory_clip")
	var times: String = "\n".join(gm.get_case_times())
	_check("23:00" in times and "23:04–23:11" in times and "晚七分鐘" in times and "延遲三分鐘" in times, "four records")
	_check("早四分鐘" not in times and "兩筆七分鐘" not in times, "no unearned comparison")
	gm.set_dialogue_flag("call_nodes_compared")
	gm.set_dialogue_flag("two_sevens_compared")
	times = "\n".join(gm.get_case_times())
	_check("早四分鐘" in times and "兩筆七分鐘" in times, "both comparisons")
	gm.set_decision("ajie_statement", "coerced")
	gm.set_dialogue_flag("ajie_statement_resolved")
	scene._show_map()
	var scroll := await _panel("LocationMap")
	scroll.scroll_vertical = 99999
	await _layout()
	var labels := ""
	for label in scroll.find_children("*", "Label", true, false):
		labels += label.text
	_check("向阿傑更正指認" in labels and "問美玲生日影像" in labels, "pending choices before departure")
	_check("這裡還能" in labels and gm.get_first_question() in labels, "current location and revised question at departure")
	_capture("handoff")

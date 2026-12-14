extends "res://tests/test_character_threads.gd"
## All four personal threads must coexist on one eight-reading budget.
## Run against the same scenes, dialogs, map and case files as the isolated thread tests.

const REUNIONS := [
	["taps", "appeal", "paper", "paper", "named", "message", "空白的貨號欄", "我寫你的名字"],
	["kitchen", "log", "phone", "phone", "private", "dinner", "這一筆不談", "我姐在洗碗"],
	["taps", "log", "paper", "paper", "private", "payer", "杯墊要先攤平", "每次接到轉來的客人"]
]
var index := 0
var first_items: Array = []

func _run() -> void:
	gm = root.get_node("GameManager")
	sm = root.get_node("SceneManager")
	saves = root.get_node("SaveManager")
	saves.save_directory = "user://test_ch1_reunion/"
	Engine.time_scale = 20.0
	for n in ENDINGS.size():
		index = n
		ending_under_test = "all_" + ENDINGS[n]
		for i in THREAD_KEYS.size():
			expected_choices[THREAD_KEYS[i]] = REUNIONS[n][i]
		hq_rescue_first = n == 0
		trace.clear()
		if not await _playthrough(ENDINGS[n]):
			failed = true
			break
		_check(_save_roundtrip(), "Four completed threads survive reload")
		_check_choices()
		_check(gm.get_dialogue_flag("first_question_answered") and gm.get_dialogue_flag("snake_reply_checked"), "Both private callbacks coexist")
		_check(gm.decisions.first_question == REUNIONS[n][5] and gm.decisions.snake_guarantee == REUNIONS[n][4], "No overwritten choice")
		print("CH1_REUNION ", ENDINGS[n], " ", REUNIONS[n].slice(0, 6), " remaining=", gm.remaining_scans())
	_restore_test_save()
	Engine.time_scale = 1.0
	root.get_node("AudioManager").release_playback()
	await create_timer(0.6).timeout
	await process_frame
	print("CH1_REUNION_FAIL" if failed else "CH1_REUNION_PASS")
	quit(1 if failed else 0)

func _action(dialogue_id: String, choices: Array = [], expected_evidence: Array = []) -> bool:
	if dialogue_id == "ch1_three_evidence_inference":
		if REUNIONS[index][5] == "payer":
			await _read_board_cards(["masked_client_receipt"])
		choices = choices + ["question_" + REUNIONS[index][5]]
	if not await super._action(dialogue_id, choices, expected_evidence):
		return false
	if dialogue_id == "ch1_snake_data_chip_choice":
		await _read_board_cards(["data_chip"])
		if not await super._action("ch1_snake_signature"):
			return false
		if not await super._action("ch1_snake_guarantee", ["guarantee_" + REUNIONS[index][4]]):
			return false
	if dialogue_id == "ch1_ajie_statement_check" and index == 0:
		_check(gm.get_dialogue_flag("ajie_kept_copy"), "Signed duplicate retained")
	if dialogue_id == "ch3_secure_core_evidence":
		var line := "拒保回條" if index == 0 else "我答應過她不錄音"
		_check(line in "\n".join(last_dialogue_text), "Filing and Snake recalled together")
	return not failed

func _next_chapter(chapter: int) -> bool:
	if chapter == 2:
		first_items = gm.collected_evidence.duplicate()
	if not await super._next_chapter(chapter):
		return false
	if not await _review_first_chapter():
		return false
	if chapter == 2:
		_check(gm.remaining_scans() == 3, "Four cards plus a receipt or a payer question")
		if index == 0:
			await _read_board_cards(["black_market_entry_hint"])
			if not await super._action("ch2_missing_recipient"):
				return false
		return await super._action("ch2_snake_reply")
	return true

func _press_archive_key(key: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.pressed = down
		root.push_input(event, true)
	await process_frame
	await process_frame

func _review_first_chapter() -> bool:
	var before: Dictionary = gm.get_save_data()
	await _press_archive_key(KEY_I)
	var notebook = get_first_node_in_group("reading_panel")
	if not _check(notebook != null and notebook._tabs.current_tab == 4, "I opens the archive after moving chapters"):
		return false
	var archive = notebook._tabs.get_tab_control(4)
	archive._chapter.select(1)
	archive._chapter.item_selected.emit(1)
	var expected := first_items.duplicate()
	if index != 2:
		expected.append("eye_ajie_receipt_scanned")
	_check(archive._content.get_child_count() == expected.size(), "Chapter filter includes only owned evidence and scans")
	for id in expected:
		var button := archive._content.get_node_or_null(NodePath(id)) as Button
		if not _check(button != null and button.icon != null, "Archive thumbnail " + id):
			return false
		button.pressed.emit()
		var labels: PackedStringArray = []
		var image := false
		for child in archive._content.get_children():
			if child is Label:
				labels.append(child.text)
			if child is TextureRect and child.texture != null:
				image = true
		var text := "\n".join(labels)
		_check(image and "第 1 章" in text and "舊檔未記錄" not in text, "Record shows image and origin " + id)
		if id in ["masked_client_receipt", "clinic_eye_warning_log"]:
			_check("付款人仍然不明" in text, "Pair conclusion carried on both cards")
		if id in ["data_chip", "family_memory_clip", "clinic_anonymous_case_note", "abyss_surveillance_delay_log"]:
			_check("免費回看" in text, "No new charge on " + id)
		if id == "eye_ajie_receipt_scanned":
			_check("列印　＋07 分" in text, "Field result remains separate from booking code")
		archive._back.pressed.emit()
	await _press_archive_key(KEY_ESCAPE)
	_check(get_first_node_in_group("reading_panel") == null and gm.current_state == gm.GameState.PLAYING, "Archive returns to exploration")
	_check(before == gm.get_save_data(), "Viewing previous evidence never changes the case or meter")
	print("CH1_ARCHIVE ", ENDINGS[index], " chapter=", gm.current_chapter, " records=", expected.size(), " remaining=", gm.remaining_scans())
	return not failed

func _complete_second_route() -> bool:
	if index == 2 and not await super._action("ch2_family_update", ["family_update_guarded"]):
		return false
	if index != 0:
		return await super._complete_second_route()
	_check(gm.remaining_scans() == 0, "Filing remains possible at zero")
	if not await _move("referral_waiting_station") or not await _action("ch2_manual_referral", ["file_copy"]):
		return false
	if not await _move("bitstorm_cafe"):
		return false
	return _check(gm.get_dialogue_flag("medical_paper_filed") and not gm.get_dialogue_flag("eye_referral_scanned"), "Manual filing preserves unknown details")

func _play_ending(ending_id: String) -> bool:
	if not await super._play_ending(ending_id):
		return false
	return _check(REUNIONS[index][6] in "\n".join(last_dialogue_text), "Snake outcome coexists with family, shift and clinic")

func _move(target: String, choices: Array = []) -> bool:
	if not await super._move(target, choices):
		return false
	if target == "office_epilogue":
		_check(REUNIONS[index][7] in "\n".join(last_dialogue_text), "Hao Ran's reply survives all other threads")
	return not failed

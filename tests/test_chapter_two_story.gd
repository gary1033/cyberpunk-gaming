extends "res://tests/test_playthrough.gd"
## Focused state/restore tests. The playthrough tests cover reaching these states through the UI.

const ITEM_DATA = preload("res://scripts/data/evidence_data.gd")
const HANDOFF_CASES := [
	["medical_paper_filed", "", "", "referral_paper"],
	["", "patient", "", "referral_call"],
	["", "batch", "", "referral_batch"],
	["market_paper_filed", "", "", "market_stub"],
	["", "ledger", "named", "market_pages"],
	["", "ledger", "public", "market_pages"],
	["", "dispatch", "public", "market_departure"]
]
var checks := 0

func _run() -> void:
	gm = root.get_node("GameManager")
	sm = root.get_node("SceneManager")
	saves = root.get_node("SaveManager")
	saves.save_directory = "user://tests/chapter_two_story/"
	Engine.time_scale = 12.0
	ending_under_test = "chapter_two"
	_test_guidance()
	_test_provenance()
	await _test_illustrations()
	await _test_paid_and_free()
	await _test_people()
	await _test_sample_preview()
	await _test_before_warehouse()
	if current_scene:
		current_scene.queue_free()
	await process_frame
	root.get_node("AudioManager").release_playback()
	Engine.time_scale = 1.0
	# Give the mixer real time to drain streams after the last button press.
	var drain_until := Time.get_ticks_msec() + 550
	while Time.get_ticks_msec() < drain_until:
		await process_frame
	print("CHAPTER_TWO_%s: checks=%d" % ["FAIL" if failed else "PASS", checks])
	quit(1 if failed else 0)

func _expect(value: bool, label: String) -> void:
	checks += 1
	_check(value, label)

func _reset(route := "clinic", left := 8) -> void:
	gm.new_game()
	gm.current_chapter = 2
	gm.current_location = "bitstorm_cafe"
	gm.set_decision("chapter_2_route", route)
	gm.eagle_eye_energy = left * gm.SCAN_COST
	gm.set_dialogue_flag("visited_bitstorm_cafe")
	for id in ["hao_ran_diary", "victim_list"]:
		gm.collect_evidence(id, "倉庫")
	gm.set_dialogue_flag("warehouse_investigated")

func _test_guidance() -> void:
	for left in [0, 1, 2]:
		_reset("clinic", left)
		_expect(gm.handoff_readings_needed("clinic") == 2 and "2 次" in gm.handoff_cost_text("clinic"), "Unpaid clinic total")
		_expect("紙本" in gm.get_chapter_branch_hint(), "Accessible paper fallback")
		if left == 1:
			_expect("改查交割" in gm.get_chapter_branch_hint(), "Last scan can still cover auction")
		gm.set_dialogue_flag("eye_referral_scanned")
		_expect("免費重看" in gm.get_chapter_branch_hint(), "Re-read the paid referral")
		gm.set_dialogue_flag("referral_number_checked")
		_expect(gm.handoff_readings_needed("clinic") == 1, "Later signature check only needs carbon")
		gm.set_dialogue_flag("eye_withdrawal_scanned")
		_expect("免費比對" in gm.get_chapter_branch_hint() and gm.handoff_readings_needed("clinic") == 0, "Last clinic scan")
		gm.set_dialogue_flag("referral_reroute_checked")
		_expect("先封存" in gm.get_chapter_branch_hint(), "Choice beats budget")
		_reset("black_market", left)
		_expect(gm.handoff_readings_needed("black_market") == 1, "Unpaid auction")
		gm.set_dialogue_flag("eye_auction_scanned")
		_expect("免費重看" in gm.get_chapter_branch_hint(), "Re-read the paid seal")
		gm.set_dialogue_flag("auction_batch_checked")
		_expect("公開查表" in gm.get_chapter_branch_hint(), "Access remains available")
		gm.set_dialogue_flag("auction_access_resolved")
		_expect("先保帳頁" in gm.get_chapter_branch_hint() and "不必再花" in gm.handoff_cost_text("black_market"), "Priority and cost after access")
		gm.set_dialogue_flag("ch2_branch_complete")
		gm.set_decision("chapter_2_route", "clinic")
		_expect(gm.get_chapter_2_route() == "black_market" and "趙明" in gm.get_chapter_branch_hint(), "Handoff closes the route")
		gm.set_dialogue_flag("ch2_investigation_complete")
		_expect("網咖" in gm.get_chapter_branch_hint(), "Return for coordinates")
		gm.set_dialogue_flag("chapter_2_complete")
		_expect("第三章" in gm.get_chapter_branch_hint() and "網咖" not in gm.get_chapter_branch_hint(), "No second conclusion")
		gm.current_chapter = 3
		gm.set_decision("ch2_evidence_channel", "independent")
		var blockers: Array = gm.get_ending_requirements(ENDINGS[0])
		_expect(blockers.size() == 1 and "已關閉公開舉報" in blockers[0], "Closed route has no impossible tasks")
		for other in [ENDINGS[1], ENDINGS[2]]:
			_expect("署名" not in "".join(gm.get_ending_requirements(other)), "B/C remain independent")

func _test_provenance() -> void:
	_reset()
	for id in ["comm_frequency", "warehouse_map", "trade_ledger", "memory_sample"]:
		var total: int = gm.collected_evidence.size()
		gm.collect_evidence(id, "甲")
		gm.current_location = "sewer_passage"
		gm.collect_evidence(id, "乙")
		gm.collect_evidence(id, "乙")
		var origin: Dictionary = gm.evidence_origins[id]
		_expect(origin.source == "甲" and origin.corroboration.size() == 1 and origin.corroboration[0].source == "乙", "Sources kept in order: " + id)
		_expect(gm.collected_evidence.size() == total + 1, "No duplicate item " + id)
		gm.current_location = "bitstorm_cafe"
	var expected: Dictionary = gm.evidence_origins.duplicate(true)
	_expect(_save_roundtrip() and gm.evidence_origins == expected, "Sources survive disk roundtrip")
	var legacy: Dictionary = gm.get_save_data().duplicate(true)
	for origin in legacy.evidence_origins.values():
		origin.erase("corroboration")
	gm.load_save_data(legacy)
	_expect(gm.evidence_origins.comm_frequency.source == "甲", "Older single-source archive readable")
	gm.evidence_origins.comm_frequency["corroboration"] = ["bogus"]
	_expect(saves.save_game(TEST_SAVE_SLOT) and not saves.load_game(TEST_SAVE_SLOT), "Malformed nested source rejected")
	saves.delete_save(TEST_SAVE_SLOT)

func _at_cafe() -> void:
	await sm.change_scene("bitstorm_cafe")
	await _settle()

func _test_illustrations() -> void:
	var music := root.get_node("AudioManager")
	for story in HANDOFF_CASES:
		_reset("clinic" if story[3].begins_with("referral") else "black_market", 0)
		gm.set_dialogue_flag("ch2_branch_complete")
		gm.set_dialogue_flag("ch2_investigation_complete")
		gm.set_dialogue_flag("family_update_resolved")
		if story[0] != "":
			gm.set_dialogue_flag(story[0])
		elif story[2] == "":
			gm.set_decision("ch2_medical_priority", story[1])
		else:
			gm.set_decision("ch2_market_priority", story[1])
			gm.set_decision("ch2_market_access", story[2])
		await _at_cafe()
		var ds := get_first_node_in_group("dialogue_system")
		ds.start_dialogue(DialogueDataScript.get_dialogue("ch2_conclude_investigation"))
		ds._finish_typing()
		var before: Dictionary = ds.get_snapshot()
		var path := "cg_ch2_%s.png" % story[3]
		_expect(str(before.cg).ends_with(path), "Only the actual handoff is illustrated: " + path)
		_expect(music._current_bgm == music.DIALOGUE_THEMES.down_ten, "Conclusion theme")
		_expect(saves.save_game(TEST_SAVE_SLOT), "Save mid-handoff")
		await saves.restore_game(TEST_SAVE_SLOT)
		await _settle()
		ds = get_first_node_in_group("dialogue_system")
		var after: Dictionary = ds.get_snapshot()
		_expect(not after.is_empty() and after.cg == before.cg and after.index == before.index, "Restored image and line " + path)
		_expect(music._current_bgm == music.DIALOGUE_THEMES.down_ten and gm.remaining_scans() == 0, "Restored cue and budget")
		var player = music._bgm_player
		ds._advance(true)
		_expect(music._bgm_player == player, "Dialogue track continues between rows")
		await _dialogue(["end"])
		_expect(not gm.can_advance_chapter() and music._current_bgm == music.CHAPTER_TWO_ROOMS.bitstorm_cafe, "Leaving returns to cafe and preserves choice")
		_expect(saves.has_save(TEST_SAVE_SLOT), "Manual save survives leaving")
	saves.delete_save(TEST_SAVE_SLOT)

func _test_paid_and_free() -> void:
	for route in ["clinic", "black_market"]:
		_reset(route, 1)
		await _at_cafe()
		var ds := get_first_node_in_group("dialogue_system")
		var id := "ch2_manual_referral" if route == "clinic" else "ch2_manual_market"
		ds.start_dialogue(DialogueDataScript.get_dialogue(id))
		_expect(gm.handoff_cost_text(route) in "".join(ds._current_entry_pages), "Rendered cost before lock")
		await _dialogue(["end"])
		_expect(not gm.is_chapter_branch_complete() and gm.remaining_scans() == 1, "Paper cancel refunds nothing, consumes nothing")
		ds.start_dialogue(DialogueDataScript.get_dialogue(id))
		await _dialogue(["file_copy"])
		_expect(gm.is_chapter_branch_complete() and gm.remaining_scans() == 1, "Free handoff commits once")
	_reset("clinic", 1)
	await _at_cafe()
	gm.set_state(gm.GameState.EVIDENCE_BOARD)
	_expect(gm.read_evidence_card("hao_ran_diary") and gm.remaining_scans() == 0, "One diary reading")
	var erosion: int = gm.get_eye_erosion()
	_expect(gm.read_evidence_card("hao_ran_diary") and gm.get_eye_erosion() == erosion, "Free read at zero")
	_expect(not gm.read_evidence_card("victim_list"), "Unread card at zero blocked")
	gm.set_state(gm.GameState.PLAYING)
	_expect("可追問" in "".join(gm.get_chapter_two_findings().hao_ran_diary), "Paid lead opens without granting interview")
	await _action("ch2_diary_margin", ["end"])
	_expect(not gm.get_dialogue_flag("diary_margin_done") and not gm.get_dialogue_flag("xiao_diary_asked"), "Card or deferral is not a completed interview")
	await _action("ch2_diary_margin", ["diary_margin_check"])
	_expect(gm.get_dialogue_flag("diary_margin_done") and gm.get_eye_erosion() == erosion, "Free interview at zero")
	_expect(_save_roundtrip(), "Completed finding roundtrip")
	gm.current_chapter = 3
	_expect("已查證" in "".join(gm.get_chapter_two_findings().hao_ran_diary), "Finding follows player")
	_expect(gm.card_reading_expired(ITEM_DATA.get_evidence("victim_list")), "Late cards need explicit consent")
	gm.eagle_eye_energy = gm.SCAN_COST
	gm.set_state(gm.GameState.EVIDENCE_BOARD)
	_expect(not gm.read_evidence_card("victim_list") and gm.remaining_scans() == 1, "Late card cancel")
	_expect(gm.read_evidence_card("victim_list", true) and "未追問" in "".join(gm.get_chapter_two_findings().victim_list), "Late card does not manufacture an interview")
	gm.set_state(gm.GameState.PLAYING)

func _speak(id: String, choices: Array = []) -> String:
	get_first_node_in_group("dialogue_system").start_dialogue(DialogueDataScript.get_dialogue(id))
	await _dialogue(choices)
	return "".join(last_dialogue_text)

func _test_people() -> void:
	_reset()
	await _at_cafe()
	var heard := await _speak("ch2_ghost_encounter", ["ghost_threaten"])
	_expect(gm.get_dialogue_flag("ghost_antagonized") and "威脅" in heard, "Threat registered")
	heard = await _speak("ch2_ghost_identity_reveal", ["ghost_protect"])
	_expect("比對兩筆時間" in heard and not gm.get_dialogue_flag("ghost_identity_resolved"), "Threat forces corroboration first")
	await _speak("ch2_ghost_trace", ["trace_verify"])
	await _speak("ch2_ghost_identity_reveal", ["ghost_expose"])
	await _speak("ch2_ghost_followup", ["followup_repair"])
	_expect(gm.get_dialogue_flag("ghost_repaired") and "註銷" in gm.evidence_origins.ghost_relay_token.source, "Repaired relay source is distinct")
	_expect("出賣幽靈" in "".join(gm.get_public_record_facts()), "Revocation cannot undo disclosure")
	gm.current_chapter = 3
	gm.set_decision("hq_entry_route", "independent")
	heard = await _speak("ch3_epilogue_contacts")
	_expect("燈都沒亮" in heard and "三號門關好了" not in heard, "Unused relay")
	gm.set_decision("hq_entry_route", "ghost")
	heard = await _speak("ch3_epilogue_contacts")
	_expect("三號門關好了" in heard and "燈都沒亮" not in heard, "Used relay")
	_reset()
	await _at_cafe()
	heard = await _speak("ch3_epilogue_contacts")
	_expect("幽靈" not in heard, "Never met Ghost")
	await _speak("ch2_ghost_identity_reveal", ["ghost_protect"])
	heard = await _speak("ch2_ghost_encounter")
	_expect("你是誰" not in heard and "兩筆時間" in heard, "Early protected call is remembered")
	_reset()
	await _at_cafe()
	gm.set_decision("memory_trade_method", "refuse")
	gm.set_dialogue_flag("code_strip_done")
	heard = await _speak("ch2_eye_market_claim", ["claim_code_only"])
	_expect("主動找到人" in heard and gm.decisions.market_claim_resolution == "none" and not gm.get_dialogue_flag("market_claim_pledged"), "Anonymous check cannot trade a contact")
	await _speak("ch2_eye_market_claim", ["claim_bounded"])
	heard = await _speak("ch3_epilogue_contacts")
	_expect("排除欄" in heard and "沒欠下一次報價權" not in heard, "Declining a sample does not negate later terms")

func _active_previews(audio: Node) -> Array:
	return audio._sfx_players.filter(func(player): return player.playing and player.stream.resource_path == audio.SAMPLE_PREVIEW)

func _test_sample_preview() -> void:
	_reset("black_market", 0)
	await _at_cafe()
	var audio := root.get_node("AudioManager")
	var ds := get_first_node_in_group("dialogue_system")
	ds.start_dialogue(DialogueDataScript.get_dialogue("ch2_memory_trade_choice"))
	_expect(_active_previews(audio).size() == 1, "Market plays the warehouse rhythm")
	ds._finish_typing()
	_expect(saves.save_game(TEST_SAVE_SLOT), "Save during preview")
	await saves.restore_game(TEST_SAVE_SLOT)
	await _settle()
	_expect(_active_previews(audio).is_empty(), "Restore presents text without re-triggering SFX")
	saves.delete_save(TEST_SAVE_SLOT)
	await _dialogue(["end"])
	_expect(gm.get_dialogue_flag("market_preview_heard") and not gm.get_dialogue_flag("market_trade_resolved") and not gm.has_evidence("memory_sample"), "Listening and leaving grants nothing")
	await _speak("ch2_memory_trade_choice", ["trade_refuse"])
	_expect(gm.decisions.memory_trade_method == "refuse" and not gm.has_evidence("memory_sample") and gm.remaining_scans() == 0, "Refusal after replay stays free")
	_reset("black_market", 0)
	await _at_cafe()
	await _speak("ch2_memory_trade_choice", ["trade_intrude"])
	_expect("密封" in gm.evidence_origins.memory_sample.source and gm.has_evidence("trade_ledger") and not gm.has_evidence("warehouse_map"), "Sealed duplicate and ledger have separate provenance")
	for player in _active_previews(audio):
		player.stop()
	var archive = load("res://scripts/ui/evidence_archive.gd").new()
	root.add_child(archive)
	archive._content.get_node("trade_ledger").pressed.emit()
	_expect(not archive._content.has_node("ReplayPump"), "No recording on unrelated evidence")
	archive._back.pressed.emit()
	archive._content.get_node("memory_sample").pressed.emit()
	var button = archive._content.get_node("ReplayPump")
	var before: Dictionary = gm.get_save_data().duplicate(true)
	var level: float = audio.sfx_volume
	audio.set_sfx_volume(0.0)
	button.pressed.emit()
	_expect(_active_previews(audio).is_empty(), "Archive respects muted Effects")
	audio.set_sfx_volume(level)
	button.pressed.emit()
	button.pressed.emit()
	_expect(_active_previews(audio).size() == 1, "Rapid presses do not layer the three beats")
	_expect(gm.get_save_data() == before, "Archive playback at zero changes no flags, evidence, energy or erosion")
	archive.free()

func _test_before_warehouse() -> void:
	gm.new_game()
	gm.current_chapter = 2
	gm.current_location = "bitstorm_cafe"
	gm.set_decision("chapter_2_route", "clinic")
	gm.set_dialogue_flag("visited_bitstorm_cafe")
	await _at_cafe()
	await _move("zhengtek_exterior", ["zhao_trust", "zhao_trusted"])
	var first := "".join(last_dialogue_text)
	_expect("夜班紀錄" in first and "日記" not in first, "Early Zhao only knows the payment")
	_expect(gm.has_evidence("zhengtek_memo") and not gm.has_evidence("hao_ran_diary"), "Early visit yields the memo only")
	_expect(not gm.get_dialogue_flag("trusted_zhao_ming"), "Early trust question does not stand in for a signature")
	await _move("sewer_passage")
	await _move("abandoned_warehouse", ["list_first", "warehouse_align", "warehouse_match"])
	_expect("趙明那頁預算" in "".join(last_dialogue_text), "Return with the delivery slip if the memo was already found")
	await _move("sewer_passage")
	await _move("zhengtek_exterior")
	await _action("ch2_verify_zhengtek_memo", ["end"])
	_expect(not gm.get_dialogue_flag("ch2_investigation_complete"), "Deferral keeps the choice")
	await _action("ch2_verify_zhengtek_memo", ["verify_public"])
	_expect(gm.get_dialogue_flag("trusted_zhao_ming") and "簽上封袋" in "".join(last_dialogue_text), "Witness signs the bag on a later visit")

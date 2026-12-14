extends "res://tests/test_playthrough.gd"
## Replay the same main endings with all interviews, one interview or just the cards.

const THREAD_KEYS := ["family_greeting", "ajie_shift", "chen_offer", "hao_ran_reply"]
const RUNS := {
	"family": [ENDINGS[0], "taps", "none", "none", "none"],
	"bar": [ENDINGS[0], "none", "appeal", "none", "none"],
	"combined_a": [ENDINGS[0], "taps", "appeal", "paper", "paper"],
	"combined_b": [ENDINGS[1], "kitchen", "log", "phone", "phone"],
	"clinic": [ENDINGS[2], "none", "none", "phone", "phone"],
	"cards_only": [ENDINGS[2], "none", "none", "none", "none"]
}
const ENDING_LINES := {
	"ending_a_justice": ["浩然先敲", "第一次聽證", "店裡補發", "這週的工錢", "第一次面談", "時段留給了陳醫師"],
	"ending_b_grey_deal": ["今天不想談", "等到叫號", "早餐店端盤子", "新承包商", "補助代表", "半分鐘風扇"],
	"ending_c_memory_rebirth": ["整首生日歌", "破冰箱", "申訴通知", "第二聯給明天的你", "你的床欄", "借你聽了一會兒電話"]
}
var expected_choices: Dictionary


func _run() -> void:
	gm = root.get_node("GameManager")
	sm = root.get_node("SceneManager")
	saves = root.get_node("SaveManager")
	saves.save_directory = "user://test_character_threads/"
	Engine.time_scale = 20.0
	for scenario in RUNS:
		var route: String = RUNS[scenario][0]
		ending_under_test = scenario
		for i in THREAD_KEYS.size():
			expected_choices[THREAD_KEYS[i]] = RUNS[scenario][i + 1]
		hq_rescue_first = route == ENDINGS[0]
		trace.clear()
		if not await _playthrough(route):
			failed = true
			break
		_check_choices()
		_check(_save_roundtrip(), "Resolved personal outcomes must survive reload")
		_check_choices()
		print("THREADS_ROUTE ", scenario, " ", RUNS[scenario], " scans_left=", gm.remaining_scans())
	if not failed and saved_fixtures.size() == ENDINGS.size():
		_check_endings()
		_check_legacy_and_reset()
	else:
		failed = true
	_restore_test_save()
	Engine.time_scale = 1.0
	root.get_node("AudioManager").release_playback()
	await create_timer(0.6).timeout
	await process_frame
	print("THREADS_FAIL" if failed else "THREADS_PASS")
	quit(1 if failed else 0)


func _check_choices(reset := false) -> void:
	for key in THREAD_KEYS:
		_check(gm.decisions[key] == ("none" if reset else expected_choices[key]), "Unexpected choice for " + key)


func _read_and_ask(card: String, interview: String, detail: String, selected: bool) -> void:
	if not selected and ending_under_test != "cards_only":
		_locked_action(interview)
		return
	var before: int = gm.remaining_scans()
	await _read_board_cards([card])
	if selected:
		await super._action(interview)
		_check(detail in "\n".join(last_dialogue_text), "Interview did not establish " + detail)
		_locked_action(interview)
	_check(gm.remaining_scans() == before - 1, "Charge once for reading, never for the interview")


func _move(target: String, choices: Array = []) -> bool:
	if gm.current_location == "mei_ling_apartment" and target == "east_district_street":
		await _read_and_ask("family_memory_clip", "ch1_birthday_light", "昨天我也試了一次", expected_choices.family_greeting != "none")
	if not await super._move(target, choices):
		return false
	if target == "abyss_bar" and gm.has_evidence("abyss_surveillance_delay_log"):
		await _read_and_ask("abyss_surveillance_delay_log", "ch1_bar_access", "我把抽屜關了", expected_choices.ajie_shift != "none")
	elif target == "abandoned_warehouse":
		if expected_choices.chen_offer == "none":
			return _locked_action("ch2_chen_offer")
		await super._action("ch2_chen_offer", ["end"])
		_check(not gm.get_dialogue_flag("chen_offer_ready"), "Postponing Chen must leave the rooftop closed")
		await super._action("ch2_chen_offer", ["chen_" + expected_choices.chen_offer])
		_locked_action("ch2_chen_offer")
	elif target == "bitstorm_cafe" and gm.get_dialogue_flag("warehouse_investigated") and gm.decisions.ajie_shift == "none":
		if expected_choices.ajie_shift == "none":
			return _locked_action("ch2_ajie_shift")
		await _check_shift()
	elif target == "rooftop":
		if expected_choices.chen_offer == "none":
			return _locked_action("ch3_hao_ran_reply")
		await _check_reply()
	return not failed


func _check_shift() -> void:
	var before: Dictionary = gm.get_save_data().duplicate(true)
	if ending_under_test == "combined_a":
		# Replaying both coerced states must never expose the joint appeal.
		gm.set_decision("ajie_statement", "coerced")
		for corrected in [false, true]:
			gm.set_dialogue_flag("ajie_statement_retracted", corrected)
			await super._action("ch2_ajie_shift", ["shift_appeal", "end"])
			var text := "\n".join(last_dialogue_text)
			_check(("更正我收到了" in text) == corrected and ("私人頻道還是拒接" in text) != corrected, "Retraction changed the wrong response")
			_check(gm.decisions.ajie_shift == "none" and not gm.get_public_record_facts().is_empty(), "Pressure cannot grant a signature or erase its history")
		gm.load_save_data(before)
	await super._action("ch2_ajie_shift", ["end"])
	_check(gm.decisions.ajie_shift == "none", "Postponement spent the shift choice")
	await super._action("ch2_ajie_shift", ["shift_appeal", "shift_log"])
	_check(gm.decisions.ajie_shift == expected_choices.ajie_shift, "Joint appeal requires voluntary testimony")
	_check(gm.eagle_eye_energy == before.eagle_eye_energy, "Shift paperwork must be free")
	_locked_action("ch2_ajie_shift")
	_save_roundtrip()


func _check_reply() -> void:
	var before: Dictionary = gm.get_save_data().duplicate(true)
	var wrong := "reply_phone" if expected_choices.chen_offer == "paper" else "reply_paper"
	await super._action("ch3_hao_ran_reply", [wrong, "end"])
	_check(gm.decisions.hao_ran_reply == "none", "Unavailable offer or postponement changed the answer")
	await super._action("ch3_hao_ran_reply", ["reply_wait"])
	_check(gm.decisions.hao_ran_reply == "wait" and "今晚不用等" in gm.get_case_summary(), "Respect the decision to stop for tonight")
	_locked_action("ch3_hao_ran_reply")
	gm.load_save_data(before)
	await super._action("ch3_hao_ran_reply", ["reply_" + expected_choices.hao_ran_reply])
	_check_choices()
	_check(not gm.get_dialogue_flag("hao_ran_testimony_consented") and gm.decisions.hao_ran_aftercare == "none", "A private reply must not authorize testimony")
	_check(gm.eagle_eye_energy == before.eagle_eye_energy, "Passing a message must not charge another reading")
	_locked_action("ch3_hao_ran_reply")
	_save_roundtrip()


func _action(dialogue_id: String, choices: Array = [], expected_evidence: Array = []) -> bool:
	if dialogue_id == "ch2_family_update" and not choices.has("end"):
		choices = choices + ["family_" + expected_choices.family_greeting]
	if not await super._action(dialogue_id, choices, expected_evidence):
		return false
	var text := "\n".join(last_dialogue_text)
	match dialogue_id:
		"ch1_clinic_anonymous_case_note":
			await _read_and_ask("clinic_anonymous_case_note", "ch1_patient_symptoms", "半夜三點", expected_choices.chen_offer != "none")
		"ch2_family_update":
			var greeting: String = "none" if choices.has("end") else expected_choices.family_greeting
			_check(gm.decisions.family_greeting == greeting, "Greeting must follow a completed call")
		"ch3_rescue_hao_ran":
			_check(("妳先唱" in text) == (expected_choices.family_greeting == "taps") and ("先別掛" in text) == (expected_choices.family_greeting == "kitchen"), "Rescue must honor the family call")
		"ch3_secure_core_evidence":
			_check(("申訴收件章" in text) == (expected_choices.ajie_shift == "appeal") and ("第一張交班存根" in text) == (expected_choices.ajie_shift == "log"), "Shift result does not match the filing")
		"ch3_epilogue_contacts":
			_check(("牌子送他了" in text) == (expected_choices.hao_ran_reply == "paper") and ("記得開風扇" in text) == (expected_choices.hao_ran_reply == "phone"), "Doctor recalled a different reply")
	return not failed


func _play_ending(ending_id: String) -> bool:
	if not await super._play_ending(ending_id):
		return false
	_check_lines(ending_id, "\n".join(last_dialogue_text))
	return not failed


func _check_lines(ending_id: String, text: String) -> void:
	var markers: Array = ENDING_LINES[ending_id]
	var expected := [gm.decisions.family_greeting == "taps", gm.decisions.family_greeting == "kitchen",
		gm.decisions.ajie_shift == "appeal", gm.decisions.ajie_shift == "log",
		gm.decisions.hao_ran_reply == "paper", gm.decisions.hao_ran_reply == "phone"]
	for i in markers.size():
		_check((markers[i] in text) == expected[i], ending_id + " mismatched payoff " + markers[i])


func _check_endings() -> void:
	# Pure condition checks supplement the real routes. These are not playthroughs.
	for ending in ENDINGS:
		gm.load_save_data(saved_fixtures[ending])
		var entries := DialogueDataScript.get_dialogue(ending)
		for greeting in ["none", "taps", "kitchen"]:
			for shift in ["none", "appeal", "log"]:
				for reply in ["none", "paper", "phone", "wait"]:
					gm.set_decision("family_greeting", greeting)
					gm.set_decision("ajie_shift", shift)
					gm.set_decision("hao_ran_reply", reply)
					var visible: Array[String] = []
					for entry in entries:
						if gm.meets_story_conditions(entry):
							visible.append(entry.text)
					_check_lines(ending, "\n".join(visible))
					_check(gm.calculate_ending() == ending, "Side stories changed the main ending")
	if not failed:
		print("THREADS_ENDINGS_PASS 108 conditions")


func _check_legacy_and_reset() -> void:
	var legacy: Dictionary = saved_fixtures[ENDINGS[2]].duplicate(true)
	for key in THREAD_KEYS:
		legacy.decisions.erase(key)
	gm.load_save_data(legacy)
	_check_choices(true)
	_check(gm._get_case_promises().is_empty(), "Old saves must not invent promises")
	gm.load_save_data(saved_fixtures[ENDINGS[0]])
	gm.new_game()
	_check_choices(true)
	_check(gm._get_case_promises().is_empty() and not gm.get_dialogue_flag("chen_offer_ready"), "New playthrough inherited an offer")
	if not failed:
		print("THREADS_GATES_PASS")

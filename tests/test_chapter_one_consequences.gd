extends "res://tests/test_playthrough.gd"
## Walk each ending via its normal prerequisites, with both kinds of guarantee.
## Two controls separate reading a card from asking, and asking from collecting the reply.
## Run again with -- --reverse-chip to keep the ending and reverse the original transaction.

const ROUTES := {
	"clinic_early": [0, "named", "dinner", "early"],
	"clinic_late": [0, "private", "wake", "late"],
	"market_late": [1, "named", "message", "late"],
	"market_early": [1, "private", "payer", "early"],
	"memory_named": [2, "named", "wake", "early"],
	"memory_private": [2, "private", "message", "late"],
	"read_only": [1, "none", "none", "skip"],
	"missed_reply": [0, "named", "none", "early"]
}
const QUESTION_LINES := {
	"dinner": ["買那個蛋糕", "她笑出來那聲"],
	"message": ["先翻到最後一頁", "我寫你的名字"],
	"wake": ["一條鬧鐘提醒", "我記得我把手伸過去"],
	"payer": ["翻到最後，還是沒看見", "每次接到轉來的客人"]
}
const OUTCOMES := [
	["空白的貨號欄", "未能核實"],
	["補寄一張保證書", "這一筆不談"],
	["抽屜裡壓著一張拒保回條", "杯墊要先攤平"]
]

var route: int
var guarantee: String
var question: String
var order: String
var reply: bool
var checked_ending := false

func _run() -> void:
	gm = root.get_node("GameManager")
	sm = root.get_node("SceneManager")
	saves = root.get_node("SaveManager")
	saves.save_directory = "user://test_ch1_consequences/"
	Engine.time_scale = 20.0
	reverse_chip_deal = "--reverse-chip" in OS.get_cmdline_user_args()
	for scenario in ROUTES:
		ending_under_test = scenario
		route = ROUTES[scenario][0]
		guarantee = ROUTES[scenario][1]
		question = ROUTES[scenario][2]
		order = ROUTES[scenario][3]
		reply = scenario not in ["read_only", "missed_reply"]
		checked_ending = false
		hq_rescue_first = route == 0
		trace.clear()
		if not await _playthrough(ENDINGS[route]):
			failed = true
			break
		_check(checked_ending and _save_roundtrip(), "Ending and choices survive a real save/load")
		_check(gm.decisions.first_question == question and gm.decisions.snake_guarantee == guarantee, "No route crossover")
		_check(gm.get_dialogue_flag("first_question_answered") == (question != "none"), "Only a written question gets an answer")
		_check(gm.get_dialogue_flag("snake_reply_checked") == reply, "Only an opened reply counts")
		print("CH1_CONSEQUENCE ", scenario, " ", ENDINGS[route], " ", guarantee, " ", question, " copy=", gm.decisions.accepted_snake_deal, " remaining=", gm.remaining_scans())
	if not failed:
		_check_old_saves()
	_restore_test_save()
	Engine.time_scale = 1.0
	root.get_node("AudioManager").release_playback()
	await create_timer(0.6).timeout
	await process_frame
	print("CH1_CONSEQUENCES_FAIL" if failed else "CH1_CONSEQUENCES_PASS")
	quit(1 if failed else 0)

func _check_old_saves() -> void:
	var old: Dictionary = gm.get_save_data().duplicate(true)
	for key in ["first_question", "snake_guarantee"]:
		old.decisions.erase(key)
	for key in ["snake_guarantee_resolved", "snake_reply_checked", "first_question_written", "first_question_answered"]:
		old.dialogue_flags.erase(key)
	gm.load_save_data(old)
	for repeat in 2:
		_check(gm.decisions.snake_guarantee == "none" and gm.get_first_question().is_empty(), "Old saves and restarts never invent promises")
		_check(not gm.get_dialogue_flag("snake_reply_checked"), "No inherited receipt")
		gm.new_game()

func _trade(choices: Array) -> bool:
	_locked_action("ch1_snake_guarantee")
	var before: int = gm.remaining_scans()
	if order != "late":
		await _read_board_cards(["data_chip"])
	if order == "early":
		await super._action("ch1_snake_data_chip_choice", ["snake_ask_signature", "end"])
		_check(gm.get_dialogue_flag("snake_signature_done") and not gm.get_dialogue_flag("snake_data_chip_choice_resolved"), "A quote is not a trade")
		_locked_action("ch1_snake_guarantee")
	if not await super._action("ch1_snake_data_chip_choice", choices):
		return false
	var sold := (route == 1) != reverse_chip_deal
	_check(gm.decisions.accepted_snake_deal == sold and gm.has_evidence("data_chip"), "Chip ownership")
	if order == "late":
		_locked_action("ch1_snake_guarantee")
		await _read_board_cards(["data_chip"])
		await super._action("ch1_snake_signature")
		_check(("副本一送出去" in "\n".join(last_dialogue_text)) == sold, "Later signature reflects the deal")
	if order == "skip":
		return _locked_action("ch1_snake_guarantee")
	_locked_action("ch1_snake_signature")
	var public_before: Array = gm.get_public_record_facts()
	var original: Dictionary = gm.evidence_origins.data_chip.duplicate(true)
	await super._action("ch1_snake_guarantee", ["end"])
	_check(gm.decisions.snake_guarantee == "none" and not gm.get_dialogue_flag("snake_guarantee_resolved"), "No commitment on cancel")
	_check(gm.get_dialogue_flag("snake_guarantee_heard"), "Postponement is remembered")
	if not await super._action("ch1_snake_guarantee", ["guarantee_" + guarantee]):
		return false
	var revisit := "\n".join(last_dialogue_text)
	_check("筆尖" in revisit and "兩個格子透著光" not in revisit, "A second visit resumes at the choice")
	_check(gm.decisions.snake_guarantee == guarantee and _locked_action("ch1_snake_guarantee"), "Unique guarantee")
	_check(gm.get_public_record_facts() == public_before and original == gm.evidence_origins.data_chip, "No liability or source rewrite")
	_check(gm.remaining_scans() == before - 1, "One charge for chip only")
	_check(_save_roundtrip(), "Save guarantee in the bar")
	return not failed

func _next_chapter(expected_chapter: int) -> bool:
	if not await super._next_chapter(expected_chapter):
		return false
	if expected_chapter != 2:
		return true
	var intro := "\n".join(last_dialogue_text)
	_check(("拒保回條已送達" in intro) == (guarantee == "named") and ("有個女人問你杯墊" in intro) == (guarantee == "private"), "Matching chapter opening")
	if guarantee == "none":
		return _locked_action("ch2_snake_reply")
	var before: int = gm.remaining_scans()
	var origin: String = gm.decisions.chapter_1_route_chosen
	var other := "clinic" if origin == "black_market" else "black_market"
	var other_label := "market" if other == "black_market" else "clinic"
	var back_label := "market" if origin == "black_market" else "clinic"
	if not await super._action("ch2_branch_direction", ["switch_" + other_label, "switched_" + other_label]):
		return false
	_check(gm.get_chapter_2_route() == other, "The alternate desk remains reachable")
	if reply:
		if not await super._action("ch2_snake_reply"):
			return false
		var response := "\n".join(last_dialogue_text)
		_check(("杯墊上有幾格" in response) == (guarantee == "private"), "No private audio in named route")
		_check(("關掉錄音" in response) == (guarantee == "private"), "Private call stays off record")
		var tell: String
		if guarantee == "named":
			tell = "被櫃檯退了" if gm.decisions.accepted_snake_deal else "沒收到副本"
		else:
			tell = "連你的名字一起買" if gm.decisions.accepted_snake_deal else "沒收到你的副本"
		_check(tell in response and _locked_action("ch2_snake_reply"), "Reply remembers sale, not the current route")
		_check(_save_roundtrip(), "Reply survived reload")
	await super._action("ch2_branch_direction", ["switch_" + back_label, "switched_" + back_label])
	_check(gm.get_chapter_2_route() == origin and gm.decisions.chapter_1_route_chosen == origin, "Original route recorded")
	_check(gm.remaining_scans() == before, "No charges on rereading or switching")
	return not failed

func _check_question_lines(slot: int) -> void:
	var text := "\n".join(last_dialogue_text)
	for key in QUESTION_LINES:
		_check((QUESTION_LINES[key][slot] in text) == (key == question), "Only the chosen question is recalled: " + key)

func _action(dialogue_id: String, choices: Array = [], expected_evidence: Array = []) -> bool:
	if dialogue_id == "ch1_snake_data_chip_choice":
		return await _trade(choices)
	if dialogue_id == "ch1_three_evidence_inference":
		var extra := {"wake": "kai_eye_glitch_log", "payer": "masked_client_receipt"}
		if question in extra:
			# First write about the family, then earn a new lead and revise it.
			await super._action(dialogue_id, choices + ["question_dinner"])
			_check(gm.decisions.first_question == "dinner", "Free question")
			var source: Dictionary = gm.evidence_origins.black_market_entry_hint.duplicate(true)
			await _read_board_cards([extra[question]])
			_check(gm.evidence_origins.black_market_entry_hint == source, "Keep initial source")
		if question != "none":
			choices = choices + ["question_" + question]
	if not await super._action(dialogue_id, choices, expected_evidence):
		return false
	var text := "\n".join(last_dialogue_text)
	match dialogue_id:
		"ch1_three_evidence_inference":
			_check(gm.decisions.first_question == question and gm.can_advance_chapter(), "Writing does not block travel")
			_check(gm.get_first_question().is_empty() == (question == "none"), "Question summary")
			if question in ["payer", "wake"]:
				_check("上次寫下「為什麼特地留下那頓生日晚餐？」" in text, "Revisit shows the current entry")
		"ch2_warehouse_explore":
			_check_question_lines(0)
		"ch3_rescue_hao_ran":
			_check(("那個問題跟了你一路" in text) == (question != "none"), "Rescue puts family first")
		"ch3_secure_core_evidence":
			var recalled := "拒保回條" in text or "我答應過她不錄音" in text
			_check(recalled == reply, "No reply from an unopened message")
	return not failed

func _play_ending(ending_id: String) -> bool:
	if not await super._play_ending(ending_id):
		return false
	var text := "\n".join(last_dialogue_text)
	for index in 2:
		var expected: bool = reply and guarantee == ["named", "private"][index]
		if route == 0 and index == 0:
			_check(("第一份副本是你交出去的" in text) == (expected and reverse_chip_deal), "The hearing preserves the original sale")
			expected = expected and not reverse_chip_deal
		_check((OUTCOMES[route][index] in text) == expected, "Wrong guarantee in " + ending_id)
	checked_ending = true
	return not failed

func _move(target: String, choices: Array = []) -> bool:
	var consent: bool = gm.get_dialogue_flag("hao_ran_testimony_consented")
	if not await super._move(target, choices):
		return false
	if target == "office_epilogue":
		_check_question_lines(1)
		_check(gm.get_dialogue_flag("hao_ran_testimony_consented") == consent, "Family conversation is private")
	return not failed

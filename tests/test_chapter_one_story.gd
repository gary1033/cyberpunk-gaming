extends "res://tests/test_playthrough.gd"
## Exercise story knowledge through the real map, investigation, dialogue and save controls.

const LETTER_REPLIES := {
	"listen": "這回一行都沒劃掉", "press": "你旁邊還有誰在聽",
	"clients": "他沒再打來", "silent": "是我自己想跟你說的"
}

const TRADE_MEMORIES := {
	"listen": "她怕我把信推回去", "press": "我逼她說清楚",
	"clients": "美玲接過那個客人的電話", "silent": "我沒問她"
}

func _run() -> void:
	gm = root.get_node("GameManager")
	sm = root.get_node("SceneManager")
	saves = root.get_node("SaveManager")
	saves.save_directory = "user://test_chapter_one_story/"
	Engine.time_scale = 20.0
	for response in LETTER_REPLIES:
		ending_under_test = response
		await _route(response)
		if failed:
			break
	if not failed:
		await _free_paths()
	if not failed:
		await _legacy_album()
	Engine.time_scale = 1.0
	root.get_node("AudioManager").release_playback()
	await create_timer(0.6).timeout
	await process_frame
	_restore_test_save()
	print("CH1_STORY_FAIL" if failed else "CH1_STORY_PASS")
	quit(1 if failed else 0)

func _spoken() -> String:
	return "\n".join(last_dialogue_text)

func _begin() -> void:
	gm.new_game()
	sm.change_scene("detective_office")
	await _settle()
	await _dialogue(["mei_ling_found_kai", "mei_ling_workshop"])
	_check("每天十一點" in _spoken() and "備份" not in _spoken(), "The shortest opener establishes the routine without guessing the backup")
	current_scene._open_evidence_board()
	var board = current_scene.get_node("EvidenceBoardLayer").get_child(0)
	var booking = board._cards.abyss_receipt.find_child("ReadEvidence", true, false)
	_check(booking != null and "查包廂預約碼" in booking.text and "20 能量" in booking.text, "The card identifies the separate booking-code reading")
	board.close()
	await process_frame
	await _action("ch1_case_materials_review")
	_check("翻過來" in _spoken() and gm.evidence_origins.commission_letter.source == "美玲交付", "Review keeps original handoff")
	await _move("mei_ling_apartment")
	await _action("ch1_family_memory_clip")
	_check("黑市" not in _spoken() and "白光" not in _spoken() and "我得仔細檢查" in _spoken(), "Birthday-first knowledge")
	_check(gm.remaining_scans() == 8, "Birthday is free")

func _once(id: String, line: String) -> void:
	var left: int = gm.remaining_scans()
	await _action(id)
	_check(line in _spoken() and left == gm.remaining_scans(), "Earned follow-up: " + id)
	_locked_action(id)

func _route(response: String) -> void:
	var full := response == "listen"
	var police := response == "press"
	var early := response == "clients"
	var market := full or early
	await _begin()
	_locked_action("ch1_letter_pressure")
	var apartment: Dictionary = CaseDataScript.get_chapter_data(1).locations.mei_ling_apartment
	var prompt := "問美玲委託信上劃掉的字"
	_check(prompt not in current_scene._pending_follow_ups(apartment), "No premature map prompt")
	await _read_board_cards(["commission_letter"])
	_check(prompt in current_scene._pending_follow_ups(apartment), "Reading adds the map prompt")
	await _action("ch1_letter_pressure", ["letter_" + response])
	_check(gm.decisions.letter_response == response and gm.remaining_scans() == 7, "Commit one response after a paid reading")
	_locked_action("ch1_letter_pressure")
	_check(prompt not in current_scene._pending_follow_ups(apartment), "A finished lead leaves the map")
	await _action("ch1_hao_ran_drawer_search")
	_check("晶片" not in _spoken(), "No second trade chip in the drawer")
	var affinity: int = gm.character_affinity.mei_ling
	await _action("ch1_original_backup_album", ["backup_reassure" if market else "backup_cautious"])
	var after: int = gm.character_affinity.mei_ling
	_check(after == affinity + (2 if market else 1), "First album choice only")
	_save_roundtrip()
	await _action("ch1_original_backup_album", ["backup_cautious" if market else "backup_reassure"])
	_check(after == gm.character_affinity.mei_ling and ("按住翹起" if market else "哪一頁") in _spoken(), "Revisit remembers the choice without farming")
	if early:
		await _move("east_district_street")
		await _move("hao_ran_workshop")
		await _action("ch1_hao_ran_encrypted_message")
		_check("撥通美玲" in _spoken() and "得回美玲" in _spoken() and "喚醒" not in _spoken() and not gm.has_evidence("kai_eye_glitch_log"), "Message-first path")
		await _move("east_district_street")
		await _move("mei_ling_apartment")
	await _action("ch1_kai_eye_glitch_scan")
	if full or police:
		await _action("ch1_eleven_pm_call_log")
		_check("十一點整" in _spoken() and "警署" not in _spoken(), "Call alone does not implicate the police")
	await _move("east_district_street")
	if full or police:
		await _move("old_city_police_outpost")
		await _action("ch1_old_city_queue_ticket")
		await _action("ch1_old_city_police_outpost")
		_check("企業風險碼" not in _spoken(), "Free rejection does not reveal code")
		await _move("east_district_street")
		await _action("ch1_street_camera_gap")
		_check("23:04" in _spoken() and "遠端遮蔽" not in _spoken(), "Camera observation before analysis")
	if police:
		await _read_board_cards(["old_city_queue_ticket", "rejected_missing_person_report", "eleven_pm_call_log", "street_camera_gap"])
		await _move("old_city_police_outpost")
		await _once("ch1_queue_history", "分流機")
		await _once("ch1_report_code", "三次轉窗")
		await _once("ch1_compare_call_and_camera", "四分鐘")
		await _move("east_district_street")
	if full:
		await _read_board_cards(["broken_memory_player", "kai_eye_glitch_log"])
	await _move("hao_ran_workshop")
	if full:
		await _once("ch1_player_request", "佩戴者")
	else:
		_locked_action("ch1_player_request")
	await _once("ch1_comm_recording", "J-06")
	_check(gm.evidence_origins.comm_recording.source == "工作室離線終端的未接留言", "Recording has a real origin")
	await _deduce_available()
	await _action("ch1_dr_chen_eye_warning")
	_check("維修貼紙" in _spoken(), "Before the clinic a service label supplies the phone number")
	await _action("ch1_hao_ran_encrypted_message")
	_check(("手動喚醒" in _spoken()) == full and ("撥通美玲" in _spoken()) != early, "Message remembers reading and call")
	if full:
		await _action("ch1_hao_ran_family_motive")
		await _action("ch1_eye_signature_decode")
	await _move("east_district_street")
	var question := "chen_details" if full else ("chen_clients" if police else "chen_nervous")
	await _move("dr_chen_clinic", [question])
	_check("電話裡說的" in _spoken() and "J-06" in _spoken() and ("其中幾秒" in _spoken()) == full and ("他就換了話題" in _spoken()) == police, "Medical first meeting and exclusive answers")
	_locked_action("ch1_appointment_code")
	await _deduce_available()
	await _once("ch1_appointment_code", "誰拿著這個號碼")
	await _action("ch1_clinic_anonymous_case_note")
	await _action("ch1_dr_chen_clinic_followup")
	if early:
		await _read_board_cards(["clinic_anonymous_case_note", "clinic_eye_warning_log"])
		await _once("ch1_patient_symptoms", "車站")
		await _once("ch1_warning_revision", "紙背")
	await _move("east_district_street")
	await _move("abyss_bar", ["ajie_ask", "ajie_receipt"])
	await _action("ch1_ajie_followup")
	_check("原圖" in _spoken() and "照片傳到" not in _spoken(), "No duplicate photo")
	if full or police:
		await _action("ch1_eye_ajie_statement", ["hypothesis_monitor"])
		await _action("ch1_ajie_terminal_check", ["terminal_confirm"])
		await _action("ch1_ajie_statement_check", ["statement_coerced"])
		_check("自己猜的名字" in _spoken(), "Source of coerced name is visible")
		await _action("ch1_ajie_retraction", ["statement_retracted"])
		await _action("ch1_ajie_followup")
		_check("更正我看到了" in _spoken() and "逼我說的" not in _spoken() and gm.decisions.ajie_statement == "coerced", "Correction acknowledged without erasing coercion")
	if full:
		await _read_board_cards(["data_chip", "abyss_receipt"])
		await _once("ch1_bar_booking", "訂位")
		await _action("ch1_snake_data_chip_choice", ["snake_ask_signature", "end"])
		_check(TRADE_MEMORIES[response] in _spoken(), "Personal stake in the first offer")
		_check("外行" in _spoken() and gm.get_dialogue_flag("snake_signature_done"), "Signature negotiation before trade")
		_locked_action("ch1_snake_signature")
	await _action("ch1_snake_data_chip_choice", ["snake_trade_accept" if market else "snake_trade_reject"])
	for key in TRADE_MEMORIES:
		_check((TRADE_MEMORIES[key] in _spoken()) == (key == response and not full), "Only the chosen memory, once per negotiation")
	if early:
		await _read_board_cards(["data_chip"])
		await _once("ch1_snake_signature", "副本一送出去")
	await _move("abyss_bar_backroom")
	await _action("ch1_abyss_backroom_investigation")
	await _action("ch1_abyss_surveillance_delay_log")
	await _deduce_available()
	await _move("abyss_bar")
	if full or police:
		await _once("ch1_compare_seven", "延遲三分鐘")
	if full:
		await _read_board_cards(["abyss_surveillance_delay_log", "masked_client_receipt"])
		await _once("ch1_bar_access", "交班")
	await _move("east_district_street")
	await _move("hao_ran_workshop")
	await _action("ch1_three_evidence_inference", ["route_black_market" if market else "route_clinic"])
	_check(("另有其人" in _spoken()) == full and ("臨時身分" in _spoken()) == full and ("這一批" in _spoken()) == full, "Only earned chapter-end deductions")
	if full:
		_check(gm.collected_evidence.size() == 23 and gm.evidence_connections.size() == 15 and gm.decisions.correct_deductions == 15, "Full evidence inventory and connections")
		_check(gm.remaining_scans() == 0, "All eight readings used")
		print("CH1_FULL items=", gm.collected_evidence.size(), " pairs=", gm.evidence_connections.size(), " scans=", gm.remaining_scans())
	_save_roundtrip()
	await _next_chapter(2)
	_check(gm.evidence_origins.comm_recording.chapter == 1, "Chapter-two recording retains provenance")
	_locked_action("ch2_missing_recipient")
	if not full:
		await _read_board_cards(["black_market_entry_hint"])
		await _once("ch2_missing_recipient", "交割原簿" if market else "簽收用兩張紙")
	await _move("sewer_passage")
	await _move("abandoned_warehouse")
	await _move("sewer_passage")
	await _move("bitstorm_cafe")
	await _action("ch2_family_update", ["family_update_candid"])
	for key in LETTER_REPLIES:
		_check((LETTER_REPLIES[key] in _spoken()) == (key == response), "Exactly the chosen letter response comes back")
	print("CH1_CALLBACK ", response, " ", gm.decisions.chapter_1_route_chosen, " scans=", gm.remaining_scans())

func _legacy_album() -> void:
	ending_under_test = "legacy album"
	await _begin()
	await _action("ch1_hao_ran_drawer_search")
	await _action("ch1_original_backup_album", ["backup_reassure"])
	var legacy: Dictionary = gm.get_save_data()
	var before: int = gm.character_affinity.mei_ling
	legacy.dialogue_flags.erase("album_reassured")
	legacy.decisions.erase("letter_response")
	gm.load_save_data(legacy)
	await _action("ch1_original_backup_album")
	_check("封底的標籤還在" in _spoken() and gm.character_affinity.mei_ling == before, "A legacy album cannot grant new affinity")
	_check(gm.decisions.letter_response == "none" and not gm.get_dialogue_flag("album_cautious") and not gm.get_dialogue_flag("album_reassured"), "No invented answer in a legacy save")
	print("CH1_LEGACY album affinity=", before, " letter=", gm.decisions.letter_response)

func _free_paths() -> void:
	for market in [true, false]:
		ending_under_test = "no readings"
		await _begin()
		await _action("ch1_kai_eye_glitch_scan")
		await _move("east_district_street")
		await _move("dr_chen_clinic", ["chen_nervous"])
		_check("電話裡說的" not in _spoken(), "No invented phone call")
		await _action("ch1_dr_chen_clinic_followup")
		await _move("east_district_street")
		await _move("hao_ran_workshop")
		await _move("east_district_street")
		await _move("abyss_bar", ["ajie_ask", "ajie_receipt"])
		await _action("ch1_snake_data_chip_choice", ["snake_trade_accept" if market else "snake_trade_reject"])
		await _move("abyss_bar_backroom")
		await _action("ch1_abyss_backroom_investigation")
		current_scene._open_evidence_board()
		var board = current_scene.get_node("EvidenceBoardLayer").get_child(0)
		board._handle_connection("masked_client_receipt")
		board._handle_connection("clinic_eye_warning_log")
		board.close()
		await process_frame
		await _move("abyss_bar")
		await _move("east_district_street")
		await _move("hao_ran_workshop")
		await _action("ch1_three_evidence_inference", ["route_black_market" if market else "route_clinic"])
		_check("圈起付款人欄裡那串臨時代碼" in _spoken() and "空白的付款人" not in _spoken(), "Payer has a code even before reading")
		_check("浩然知道這件事嗎" in _spoken() and "手動喚醒" not in _spoken(), "Basic inference")
		_check(gm.evidence_connections.size() == 1 and gm.remaining_scans() == 8, "Only the required pairing and no charge")
		await _next_chapter(2)
		_check(gm.get_chapter_2_route() == ("black_market" if market else "clinic") and gm.remaining_scans() == 8, "Free path crosses chapters")
		print("CH1_FREE ", gm.get_chapter_2_route())
		# First optional reading is in chapter two. Switch before following up.
		await _read_board_cards(["black_market_entry_hint"])
		await _action("ch2_branch_direction", ["switch_clinic", "switched_clinic"] if market else ["switch_market", "switched_market"])
		var target := "clinic" if market else "black_market"
		_check(gm.get_chapter_2_route() == target and gm.decisions.accepted_snake_deal == market, "Switch without rewriting the chip transaction")
		await _once("ch2_missing_recipient", "簽收用兩張紙" if market else "交割原簿")
		_check(("交割原簿" if market else "簽收用兩張紙") not in _spoken(), "No answer from the other contact")
		print("CH2_SWITCH ", gm.decisions.chapter_1_route_chosen, " -> ", target, " scans=", gm.remaining_scans())

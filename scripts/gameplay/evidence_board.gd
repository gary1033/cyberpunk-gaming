extends Control
class_name EvidenceBoard

const RuntimeAssetsScript = preload("res://scripts/core/runtime_assets.gd")
## EvidenceBoard - Full-screen evidence board where players connect clues to form deductions.
## Native scrolling and explicit buttons support mouse, keyboard and touch.

signal board_closed

const UI_SPRITE_DIR := "res://assets/sprites/ui"
const MEMORY_SIGNATURE_REVEAL_SFX := "res://assets/audio/sfx/memory_signature_reveal.ogg"

# Node references (resolved in _ready, not @onready, for safe dynamic instantiation)
var board_container: Control = null
var cards_layer: Control = null
var scroll_container: ScrollContainer = null
var feedback_label: RichTextLabel = null
var progress_label: Label = null
var progress_bar: ProgressBar = null
var close_button: Button = null

# Valid deductions - {from_id: to_id} pairs
const valid_connections := {
	# Chapter 1
	"commission_letter": "work_id",
	"abyss_receipt": "stranger_photo",
	"data_chip": "memory_device_log",
	"comm_recording": "dr_chen_schedule",
	"family_memory_clip": "broken_memory_player",
	"original_backup_hint": "hao_ran_encrypted_message",
	"broken_memory_player": "memory_device_log",
	"kai_eye_glitch_log": "data_chip",
	"eleven_pm_call_log": "rejected_missing_person_report",
	"rejected_missing_person_report": "street_camera_gap",
	"masked_client_receipt": "stranger_photo",
	"clinic_eye_warning_log": "masked_client_receipt",
	"old_city_queue_ticket": "rejected_missing_person_report",
	"clinic_anonymous_case_note": "clinic_eye_warning_log",
	"abyss_surveillance_delay_log": "masked_client_receipt",
	"hao_ran_drawer_note": "broken_memory_player",
	# Chapter 2
	"echo_symbol": "warehouse_map",
	"memory_sample": "victim_list",
	"hao_ran_diary": "trade_ledger",
	"zhengtek_memo": "comm_frequency",
	"rusty_key": "fake_id_chip",
	# Chapter 3
	"overwrite_report": "zhengtek_funding",
	"dr_xiao_journal": "overwritten_profiles",
	"hao_ran_sos": "memory_sample",
	"lab_keycard": "authorization_order",
	"echo_ai_log": "kai_memory_fragment",
	"dr_xiao_comms": "zhengtek_funding",
}

const valid_connection_flags: Dictionary = {
	"commission_letter:work_id": "deduced_badge_owner",
	"data_chip:memory_device_log": "deduced_batch_log",
	"hao_ran_drawer_note:broken_memory_player": "deduced_player_note",
	"abyss_receipt:stranger_photo": "deduced_empty_chair",
	"comm_recording:dr_chen_schedule": "deduced_appointment_code",
	"family_memory_clip:broken_memory_player": "deduced_hao_ran_family_motive",
	"original_backup_hint:hao_ran_encrypted_message": "deduced_mei_ling_original_backup",
	"broken_memory_player:memory_device_log": "deduced_player_echo_codec",
	"kai_eye_glitch_log:data_chip": "deduced_eye_echo_signature",
	"eleven_pm_call_log:rejected_missing_person_report": "deduced_police_suppression",
	"rejected_missing_person_report:street_camera_gap": "deduced_city_system_suppression",
	"masked_client_receipt:stranger_photo": "deduced_ch1_black_market_route",
	"clinic_eye_warning_log:masked_client_receipt": "deduced_ch1_three_evidence_gate",
	"old_city_queue_ticket:rejected_missing_person_report": "deduced_old_city_system_delay",
	"clinic_anonymous_case_note:clinic_eye_warning_log": "deduced_clinic_pattern_warning",
	"abyss_surveillance_delay_log:masked_client_receipt": "deduced_abyss_paid_silence",
	"echo_symbol:warehouse_map": "deduced_wall_stamp",
	"memory_sample:victim_list": "deduced_sample_seal",
	"hao_ran_diary:trade_ledger": "deduced_labor_fee",
	"zhengtek_memo:comm_frequency": "deduced_relay_rent",
	"rusty_key:fake_id_chip": "deduced_locker_tag",
}

var _cards: Dictionary = {}  # {evidence_id: CardNode}
var _connecting_from: String = ""
var _suggestion: Array[String] = []
var _hint_button: Button

func _ready() -> void:
	visible = false

	# Resolve nodes safely — supports both .tscn and dynamic instantiation
	scroll_container = get_node_or_null("Scroll") as ScrollContainer
	board_container = get_node_or_null("Scroll/BoardContainer")
	if board_container:
		cards_layer = board_container.get_node_or_null("CardsLayer")

	var ui := get_node_or_null("UI")
	if ui:
		feedback_label = ui.get_node_or_null("Feedback") as RichTextLabel
		progress_label = ui.get_node_or_null("ProgressText") as Label
		progress_bar = ui.get_node_or_null("ProgressBar") as ProgressBar
		close_button = ui.get_node_or_null("CloseButton") as Button
		_hint_button = ui.get_node_or_null("PairHint") as Button
		if _hint_button:
			_hint_button.pressed.connect(_toggle_pair_hint)

	if close_button:
		close_button.pressed.connect(_on_close)

	resized.connect(_on_board_resized)

func open() -> void:
	visible = true
	GameManager.set_state(GameManager.GameState.EVIDENCE_BOARD)
	_connecting_from = ""
	_suggestion.clear()
	_refresh_cards()
	_update_progress()
	_set_feedback(_get_ajie_summary())

func close() -> void:
	visible = false
	GameManager.set_state(GameManager.GameState.PLAYING)
	board_closed.emit()

func _refresh_cards() -> void:
	if not cards_layer:
		return

	# Clear existing cards
	for child in cards_layer.get_children():
		cards_layer.remove_child(child)
		child.queue_free()
	_cards.clear()

	# Create cards for collected evidence
	var evidence_list := _suggestion.duplicate()
	for id in GameManager.collected_evidence:
		if id not in _suggestion:
			evidence_list.append(id)
	var padding := 12.0
	var cols := clampi(int((size.x - 60.0) / 258.0), 1, 5)
	var card_width := floorf((size.x - 52.0 - (cols + 1) * padding) / cols)
	var card_size := Vector2(card_width, 282)

	for i in range(evidence_list.size()):
		var evidence_id: String = evidence_list[i]
		var card := _create_card(evidence_id, card_size)

		# Grid layout
		var col: int = i % cols
		var row: int = int(i / cols)
		card.position = Vector2(
			padding + col * (card_size.x + padding),
			padding + row * (card_size.y + padding)
		)

		cards_layer.add_child(card)
		_cards[evidence_id] = card
		_refresh_card_style(evidence_id)

	var rows := int(ceil(float(evidence_list.size()) / cols))
	board_container.custom_minimum_size = Vector2(0, padding + rows * (card_size.y + padding))

func _create_card(evidence_id: String, card_size: Vector2) -> PanelContainer:
	var card := PanelContainer.new()
	card.mouse_filter = Control.MOUSE_FILTER_PASS
	card.custom_minimum_size = card_size
	card.size = card_size
	card.add_theme_stylebox_override("panel", _create_card_style(Color(0.0, 0.7, 0.7)))

	var vbox := VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_PASS
	var header := HBoxContainer.new()
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_theme_constant_override("separation", 8)
	vbox.add_child(header)
	var icon := TextureRect.new()
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.texture = _load_evidence_icon(evidence_id)
	icon.custom_minimum_size = Vector2(60, 60)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	header.add_child(icon)

	var name_label := Label.new()
	name_label.text = _get_evidence_display_name(evidence_id)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 17)
	name_label.add_theme_color_override("font_color", Color("ffcf75") if evidence_id in _suggestion else Color("9ff5e9"))
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	header.add_child(name_label)

	var reading_text := _get_evidence_reading_text(evidence_id)
	if reading_text != "":
		card.tooltip_text = reading_text
		var reading_label := Label.new()
		reading_label.name = "ReadingText"
		reading_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
		reading_label.text = _summarize_reading(reading_text)
		reading_label.add_theme_font_size_override("font_size", 15)
		reading_label.add_theme_color_override("font_color", Color("ffc2dc") if GameManager.get_dialogue_flag("card_read_" + evidence_id) else Color("c6d4df"))
		reading_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vbox.add_child(reading_label)

	var item := preload("res://scripts/data/evidence_data.gd").get_evidence(evidence_id)
	if not str(item.get("eye_reading", "")).is_empty():
		var scan := Button.new()
		scan.name = "ReadEvidence"
		scan.mouse_filter = Control.MOUSE_FILTER_PASS
		scan.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		scan.custom_minimum_size.y = 48
		scan.add_theme_font_size_override("font_size", 15)
		var known := GameManager.get_dialogue_flag("card_read_" + evidence_id)
		scan.text = "免費回看鷹眼紀錄"
		var late := not known and GameManager.card_reading_expired(item)
		if not known:
			var hint := GameManager.card_reading_hint(item)
			var purpose := "僅補讀內容" if late else hint
			scan.text = ("讀取 " if purpose.is_empty() else purpose + "\n") + _reading_cost()
			scan.tooltip_text = hint
		scan.disabled = not known and (GameManager.remaining_scans() == 0 or GameManager.get_dialogue_flag("final_choice_resolved"))
		if not known:
			scan.add_theme_color_override("font_color", Color("f4cb83"))
			if scan.disabled:
				scan.text = "本案已定案" if GameManager.get_dialogue_flag("final_choice_resolved") else "本周目讀取次數已用完"
			scan.pressed.connect(_confirm_reading.bind(evidence_id, item))
		else:
			scan.add_theme_color_override("font_color", Color("b1efd7"))
			scan.pressed.connect(_read_card.bind(evidence_id))
		vbox.add_child(scan)

	card.add_child(vbox)
	card.set_meta("evidence_id", evidence_id)

	var select := Button.new()
	select.name = "SelectEvidence"
	select.mouse_filter = Control.MOUSE_FILTER_PASS
	select.text = "選取"
	select.custom_minimum_size.y = 44
	select.pressed.connect(_handle_connection.bind(evidence_id))
	vbox.add_child(select)

	return card

func _reading_cost() -> String:
	return "%d 能量／侵蝕 +%d" % [GameManager.SCAN_COST, GameManager.SCAN_EROSION]

func _confirm_reading(evidence_id: String, item: Dictionary) -> void:
	if has_node("LateReading") or has_node("FirstReading"):
		return
	if GameManager.get_dialogue_flag("card_read_" + evidence_id):
		_read_card(evidence_id)
		return
	if GameManager.remaining_scans() == 0:
		return
	var late := GameManager.card_reading_expired(item)
	var dialog := ConfirmationDialog.new()
	dialog.name = "LateReading" if late else "FirstReading"
	dialog.title = ("補讀" if late else "首次讀取") + "「%s」" % item.name
	var purpose := GameManager.card_reading_hint(item)
	if late:
		purpose += "\n無法回到當時追問或重做推理。"
	else:
		purpose = (purpose + "。\n" if not purpose.is_empty() else "") + "三章共用額度，配對和回看免費。"
	dialog.dialog_text = "%s\n\n%s，讀取後剩 %d 次。" % [purpose, _reading_cost(), GameManager.remaining_scans() - 1]
	dialog.ok_button_text = "花費一次補讀" if late else "花費一次讀取"
	dialog.cancel_button_text = "保留能量"
	_style_reading_button(dialog.get_ok_button(), Color("f4cb83"))
	_style_reading_button(dialog.get_cancel_button(), Color("a3efda"))
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color("101925")
	panel.border_color = Color("548e9c")
	panel.set_border_width_all(1)
	panel.set_content_margin_all(16)
	dialog.add_theme_stylebox_override("panel", panel)
	var border := panel.duplicate() as StyleBoxFlat
	border.set_expand_margin(SIDE_TOP, 32.0)
	dialog.add_theme_stylebox_override("embedded_border", border)
	dialog.canceled.connect(dialog.queue_free)
	dialog.confirmed.connect(func():
		dialog.queue_free()
		_read_card(evidence_id, late)
	)
	add_child(dialog)
	dialog.popup_centered()
	dialog.get_cancel_button().grab_focus()

func _style_reading_button(button: Button, color: Color) -> void:
	# AcceptDialog resets its buttons' minimum sizes during layout.
	button.add_theme_color_override("font_color", color)
	for state in ["normal", "hover", "pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("172738") if state == "normal" else Color("244358")
		style.border_color = Color(color, 0.55 if state == "normal" else 1.0)
		style.set_border_width_all(1)
		style.set_corner_radius_all(4)
		style.set_content_margin_all(13)
		button.add_theme_stylebox_override(state, style)

func _read_card(evidence_id: String, confirm_late := false) -> void:
	var known := GameManager.get_dialogue_flag("card_read_" + evidence_id)
	if GameManager.read_evidence_card(evidence_id, confirm_late):
		if not known:
			_refresh_cards()
		_update_progress()
		_set_feedback(_get_evidence_reading_text(evidence_id) + "（剩 %d 次）" % GameManager.remaining_scans())

func _on_board_resized() -> void:
	if visible:
		_refresh_cards()

func _set_feedback(message: String) -> void:
	if feedback_label:
		feedback_label.text = message

func _get_ajie_summary() -> String:
	if not GameManager.get_dialogue_flag("eye_ajie_receipt_scanned"):
		return "配對只用手上的證據。需要方向時可按「配對提示」，卡片的鷹眼讀取另計。" if GameManager.current_chapter == 1 else "先選一項證據閱讀，再選另一項核對關係。尚未支持的猜測可以繼續查，不會扣分。"
	return GameManager.get_receipt_finding()

func _suggest_pair() -> Array[String]:
	# Only surface held, unlinked cards. A selected card narrows the search.
	var candidates := valid_connections.keys()
	if GameManager.current_chapter == 1:
		candidates.erase("clinic_eye_warning_log")
		candidates.push_front("clinic_eye_warning_log")
	for first: String in candidates:
		var second: String = valid_connections[first]
		if not GameManager.has_evidence(first) or not GameManager.has_evidence(second):
			continue
		if _connecting_from != "" and _connecting_from not in [first, second]:
			continue
		var linked := false
		for pair in GameManager.evidence_connections:
			if pair.get("correct", false) and ((pair.from == first and pair.to == second) or (pair.from == second and pair.to == first)):
				linked = true
				break
		if not linked:
			return [first, second]
	return []

func _toggle_pair_hint() -> void:
	if _suggestion.is_empty():
		_suggestion = _suggest_pair()
		if _suggestion.is_empty():
			_set_feedback("這張卡目前沒有新的配對。可再按一次已選卡取消，或繼續調查。" if _connecting_from != "" else "手上的卡片暫時沒有新的配對。可以再去調查或到證據庫回看核對結果。")
			return
		_hint_button.text = "還原排序"
		_set_feedback("可以比對「%s」和「%s」。兩張卡已移到最前面，請自行選取。" % [_get_evidence_display_name(_suggestion[0]), _get_evidence_display_name(_suggestion[1])])
	else:
		_suggestion.clear()
		_hint_button.text = "配對提示"
		_set_feedback("已按取得順序排列。")
	_refresh_cards()
	scroll_container.scroll_vertical = 0

func _handle_connection(evidence_id: String) -> void:
	if not GameManager.has_evidence(evidence_id):
		return
	if _connecting_from == "":
		# Start connection
		_connecting_from = evidence_id
		_refresh_card_style(evidence_id)
		_set_feedback("已選取：" + _get_evidence_display_name(evidence_id) + "。" + _get_evidence_reading_text(evidence_id))
	else:
		# Complete connection
		var from_id := _connecting_from
		_connecting_from = ""

		if from_id == evidence_id:
			_refresh_card_style(from_id)
			_set_feedback(_get_ajie_summary())
			return

		# Check if connection is valid
		var is_correct := _check_connection(from_id, evidence_id)
		var added := GameManager.add_evidence_connection(from_id, evidence_id, is_correct)

		# Visual feedback
		_refresh_card_style(from_id)

		var pair_text := _get_evidence_display_name(from_id) + " ↔ " + _get_evidence_display_name(evidence_id)
		if is_correct:
			var deduction_flag := get_connection_flag(from_id, evidence_id)
			if deduction_flag != "":
				GameManager.set_dialogue_flag(deduction_flag)
			var result := ("已支持：" if added else "已核對過，不重複計數：") + pair_text + "。" + get_connection_conclusion(from_id, evidence_id)
			var lead := get_pair_lead(deduction_flag)
			if not lead.is_empty():
				result += lead
			if deduction_flag == "deduced_ch1_three_evidence_gate" and GameManager.current_chapter == 1:
				result += GameManager.get_chapter_branch_hint()
			_set_feedback(result)
			if AudioManager and AudioManager.has_method("play_optional_sfx"):
				AudioManager.play_optional_sfx(MEMORY_SIGNATURE_REVEAL_SFX)
			_flash_connection(from_id, evidence_id, Color(0.0, 1.0, 0.3))
		else:
			_set_feedback("尚未支持：" + pair_text + "。現有資料不足以連結，換一組來源或繼續詢問；不扣分。")
			# Red flash then fade
			_flash_connection(from_id, evidence_id, Color(1.0, 0.2, 0.2))

		_update_progress()

func _check_connection(from_id: String, to_id: String) -> bool:
	return (valid_connections.get(from_id) == to_id or
			valid_connections.get(to_id) == from_id)

static func get_connection_flag(from_id: String, to_id: String) -> String:
	var direct_key := "%s:%s" % [from_id, to_id]
	var reverse_key := "%s:%s" % [to_id, from_id]
	return valid_connection_flags.get(direct_key, valid_connection_flags.get(reverse_key, ""))

static func get_pair_lead(flag: String) -> String:
	if flag.is_empty() or flag == "deduced_ch1_three_evidence_gate":
		return ""
	for chapter in [1, 2]:
		for place in CaseData.get_chapter_data(chapter).locations.values():
			for action in place.get("story_actions", []):
				if action.get("requires_flag", "") != flag or not action.has("hide_after_flag"):
					continue
				if GameManager.get_dialogue_flag(action.hide_after_flag):
					return "已查證｜" + str(action.get("finding", action.title))
				if GameManager.current_chapter > chapter:
					return ("第一章未追問｜" if chapter == 1 else "第二章未追問｜") + action.title
				return "可追問｜%s・%s" % [place.name, action.title]
	return ""

static func get_connection_conclusion(from_id: String, to_id: String) -> String:
	var conclusions := {
		"hao_ran_drawer_note": "這是浩然家裡那台播放器的維修指示。不能重啟，也不能連網。",
		"comm_recording": "兩處都有 J-06。編號相同，仍無法認出留言裡的聲音。",
		"commission_letter": "委託信上的失聯日可以和工作證的出勤紀錄比對。",
		"abyss_receipt": "消費與照片指向同次包廂會面，仍無法辨識面具下的人。",
		"data_chip": "晶片邊緣有半個批號，可以對照設備日誌的提取批次。",
		"family_memory_clip": "家庭片段與被改造的播放器連起浩然保護家人的動機。",
		"original_backup_hint": "備份座標能對讀加密留言；保管與使用私人內容仍須分開。",
		"broken_memory_player": "播放器與提取設備使用同類協定，可以追問義眼的呼叫來源。",
		"kai_eye_glitch_log": "義眼異常與晶片簽章相符，可解讀共同的回聲線索。",
		"eleven_pm_call_log": "一聲來電與被退回的報案分屬兩個時段。電話那頭的人沒有開口。",
		"rejected_missing_person_report": "通報被退回，街口又缺七分鐘。仍缺兩者有關的證明。",
		"masked_client_receipt": "照片裡有塊桌牌，可以核對包廂帳單，還看不出付款人的身分。",
		"clinic_eye_warning_log": "包廂留下黑市預約碼，診所證實義眼能從外部喚醒。付款人仍然不明。",
		"old_city_queue_ticket": "等候號碼與退件紀錄有相同的末兩碼，能再找存根確認。",
		"clinic_anonymous_case_note": "匿名病歷支持義眼污染並非單一個案，不能直接認作浩然。",
		"abyss_surveillance_delay_log": "包廂附近的監控延遲三分鐘，仍要另查付款人。",
		"echo_symbol": "地圖折痕可能是螺旋缺的另一半。",
		"rusty_key": "兩種憑證邊緣都有缺齒，可以請小鬼比對發卡機。",
		"memory_sample": "樣本與受害者名單可核對來源，不等於使用私人記憶的同意。",
		"hao_ran_diary": "日記裡的工時和帳頁件數相近，還要找出計價方式。",
		"zhengtek_memo": "通訊頻率的尾碼出現在備忘錄的月租欄。",
		"overwrite_report": "覆寫研究與資金流向共同顯示企業支持，仍須另查操作責任。",
		"echo_ai_log": "迴響紀錄能與凱的記憶碎片互核，支持繼續追查自己的過去。"
	}
	var source := from_id if valid_connections.get(from_id) == to_id else to_id
	return conclusions.get(source, "兩份紀錄有可核對的關係，仍須保留各自來源與未證實的部分。")

func _flash_connection(from_id: String, to_id: String, color: Color) -> void:
	for card_id in [from_id, to_id]:
		if card_id in _cards:
			var card: PanelContainer = _cards[card_id]
			var tween := create_tween()
			tween.tween_property(card, "modulate", color, 0.2)
			tween.tween_property(card, "modulate", Color.WHITE, 0.3)

func _refresh_card_style(evidence_id: String) -> void:
	if evidence_id in _cards:
		var card: PanelContainer = _cards[evidence_id]
		var select := card.find_child("SelectEvidence", true, false) as Button
		var selected := evidence_id == _connecting_from
		card.modulate = Color(1.0, 0.83, 0.94) if selected else Color.WHITE
		select.text = "已選取（再按取消）" if selected else "選取配對"
		select.add_theme_color_override("font_color", Color("ffcf75") if selected or evidence_id in _suggestion else Color("94f5e5"))

func _create_card_style(border_color: Color) -> StyleBox:
	var texture := RuntimeAssetsScript.load_texture("%s/evidence_card.png" % UI_SPRITE_DIR)
	if texture:
		var generated_style := StyleBoxTexture.new()
		generated_style.texture = texture
		generated_style.region_rect = Rect2(32, 32, 448, 304)
		generated_style.set_texture_margin_all(48)
		generated_style.set_content_margin_all(30)
		generated_style.set_content_margin(SIDE_TOP, 29)
		generated_style.set_content_margin(SIDE_BOTTOM, 18)
		return generated_style

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.08, 0.15, 0.9)
	style.border_color = border_color
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	return style

func _update_progress() -> void:
	var total_valid := 0
	for from_id in valid_connections:
		if GameManager.has_evidence(from_id) and GameManager.has_evidence(valid_connections[from_id]):
			total_valid += 1
	var correct_count := 0
	for connection in GameManager.evidence_connections:
		if connection.get("correct", false) and _check_connection(connection.from, connection.to):
			correct_count += 1
	if progress_bar:
		progress_bar.max_value = maxi(1, total_valid)
		progress_bar.value = correct_count
	if progress_label:
		progress_label.text = "證據配對 %d/%d｜鷹眼剩 %d 次" % [correct_count, total_valid, GameManager.remaining_scans()]
		progress_label.tooltip_text = "分母只計已取得證據可組成的配對；取得新證據後可能增加。"

func _on_close() -> void:
	close()

func _get_evidence_display_name(evidence_id: String) -> String:
	var EvidenceDataScript: GDScript = load("res://scripts/data/evidence_data.gd")
	return str(EvidenceDataScript.get_evidence(evidence_id).get("name", evidence_id))

func _get_evidence_reading_text(evidence_id: String) -> String:
	var EvidenceDataScript: GDScript = load("res://scripts/data/evidence_data.gd")
	var evidence: Dictionary = EvidenceDataScript.get_evidence(evidence_id)
	if evidence.is_empty():
		return ""
	if GameManager.get_dialogue_flag("card_read_" + evidence_id) and evidence.get("eye_reading", "") != "":
		return "鷹眼讀取：" + evidence.get("eye_reading", "")
	return evidence.get("description", "")

func _summarize_reading(reading_text: String) -> String:
	var limit := 30
	if reading_text.length() <= limit:
		return reading_text
	return reading_text.substr(0, limit - 1) + "..."

func _load_evidence_icon(evidence_id: String) -> Texture2D:
	return EvidenceData.get_icon_texture(EvidenceData.get_evidence(evidence_id), evidence_id)

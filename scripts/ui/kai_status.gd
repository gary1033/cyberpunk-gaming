extends ScrollContainer
## Read-only dossier. All observations come from witnessed events.

const CYAN := Color("66cbb9")
const PINK := Color("ed79ac")
const GOLD := Color("edc66c")
var _metrics: GridContainer

func _ready() -> void:
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	follow_focus = true
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for edge in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + edge, 16)
	add_child(margin)
	var body := VBoxContainer.new()
	body.name = "StatusBody"
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 18)
	margin.add_child(body)
	var identity := _card(body, CYAN)
	_add_text(identity, "KAI  /  川崎 凱", CYAN, 28)
	_add_text(identity, "義眼與身體紀錄  ·  第 %d 章" % GameManager.current_chapter)
	_add_text(identity, "閱讀已暫停 · 返回後繼續原來的探索或對話。", Color("94a5b9"), 16)
	_metrics = GridContainer.new()
	_metrics.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_metrics.add_theme_constant_override("h_separation", 16)
	_metrics.add_theme_constant_override("v_separation", 16)
	body.add_child(_metrics)
	var energy := _card(_metrics, CYAN)
	_add_text(energy, "01  /  義眼能量", CYAN)
	_add_meter(energy, GameManager.eagle_eye_energy, GameManager.eagle_eye_max_energy, CYAN)
	_add_text(energy, "本周目剩 %d 次掃描" % GameManager.remaining_scans(), CYAN)
	_add_text(energy, "現場掃描和證據卡共用額度。觀察與回看免費，休整只補行動力。", Color("b8c6d7"), 18)
	var erosion := GameManager.get_eye_erosion()
	var accent := CYAN if erosion < 30 else (GOLD if erosion < 60 else PINK)
	var risk := _card(_metrics, accent)
	_add_text(risk, "02  /  侵蝕", accent)
	_add_meter(risk, erosion, 100, accent)
	_add_text(risk, GameManager.get_erosion_stage(), accent)
	var next_threshold := 30 if erosion < 30 else (60 if erosion < 60 else 85)
	_add_text(risk, "距下一階段 %d 點" % (next_threshold - erosion) if erosion < 85 else "已進入臨界區間", Color("b8c6d7"), 18)
	_add_text(risk, "休整不降低侵蝕。", Color("b8c6d7"), 18)
	var stages := _card(body, Color("445269"))
	_add_text(stages, "侵蝕階段", GOLD)
	_add_text(stages, "0–29 穩定  ·  30–59 記憶缺漏\n60–84 關係疏離  ·  85–100 臨界", Color("b8c6d7"), 18)
	_add_text(stages, "階段表示風險；下方只記錄你已經經歷的異常。", Color("94a5b9"), 16)
	var condition := _card(body, GOLD)
	_add_text(condition, "身體與認知  /  已觀察", GOLD)
	_add_text(condition, GameManager.get_kai_condition_text())
	var connection := _card(body, CYAN)
	_add_text(connection, "義眼接入  /  已知資訊", CYAN)
	_add_text(connection, GameManager.get_kai_connection_text())
	var history := _card(body, Color("445269"))
	_add_text(history, "近期變化  /  新到舊", GOLD)
	_add_text(history, "最多顯示 12 筆；來源與當時地點一起保留。", Color("94a5b9"), 16)
	if GameManager.kai_status_events.is_empty():
		_add_text(history, "尚無變化紀錄。舊檔的侵蝕數值會保留，未記錄的來源不補造。")
	else:
		var events: Array = GameManager.kai_status_events.slice(-12)
		events.reverse()
		for event in events:
			history.add_child(HSeparator.new())
			_add_text(history, "第 %d 章  /  %s" % [event.chapter, event.location], CYAN, 16)
			_add_text(history, event.text)
	resized.connect(_fit_columns)
	_fit_columns()

func _fit_columns() -> void:
	_metrics.columns = 2 if size.x >= 850 else 1

func _card(parent: Control, accent: Color) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = Color("111d2c")
	style.border_color = Color(accent, 0.45)
	style.border_width_left = 3
	style.set_corner_radius_all(8)
	for side in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
		style.set_content_margin(side, 18)
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)
	return column

func _add_text(parent: Control, text: String, color: Color = Color("d4dce6"), font_size := 20) -> void:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size", font_size + int(SaveManager.reading_settings.font_step) * 2)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)

func _add_meter(parent: Control, value: float, maximum: float, color: Color) -> void:
	_add_text(parent, "%.0f / %.0f" % [value, maximum], color, 32)
	var bar := ProgressBar.new()
	bar.max_value = maximum
	bar.value = value
	bar.show_percentage = false
	bar.custom_minimum_size.y = 14
	for part in ["fill", "background"]:
		var style := StyleBoxFlat.new()
		style.bg_color = color if part == "fill" else Color("263447")
		style.set_corner_radius_all(6)
		bar.add_theme_stylebox_override(part, style)
	parent.add_child(bar)

extends VBoxContainer
## Read-only view of the evidence and scans already saved in this case.

var _records: Array[Dictionary] = []
var _search := LineEdit.new()
var _chapter := OptionButton.new()
var _filters := HBoxContainer.new()
var _scroll := ScrollContainer.new()
var _content := VBoxContainer.new()
var _back := Button.new()
var _list_position := 0
var _selected_id := ""
var _built := false

func _ready() -> void:
	add_theme_constant_override("separation", 8)
	add_child(_filters)
	_search.placeholder_text = "搜尋已取得的證據或紀錄"
	_search.clear_button_enabled = true
	_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search.custom_minimum_size.y = 44
	_filters.add_child(_search)
	_chapter.add_item("全部章節", 0)
	for chapter in range(1, GameManager.current_chapter + 1):
		_chapter.add_item("第 %d 章" % chapter, chapter)
	_filters.add_child(_chapter)
	_back.text = "返回證據清單"
	_back.custom_minimum_size.y = 44
	_back.hide()
	_back.pressed.connect(_return_to_list)
	add_child(_back)
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_scroll)
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 8)
	_scroll.add_child(_content)
	_search.text_changed.connect(func(_value: String): _show_list())
	_chapter.item_selected.connect(func(_index: int): _show_list())
	visibility_changed.connect(_build_if_visible)
	_build_if_visible()

func _build_if_visible() -> void:
	if _built or not is_visible_in_tree():
		return
	_built = true
	_collect_records()
	_show_list()

func _collect_records() -> void:
	var items := EvidenceData.get_all_evidence()
	var findings := GameManager.get_chapter_two_findings()
	for id in GameManager.collected_evidence:
		var item: Dictionary = items.get(id, {})
		var body: String = item.get("description", "")
		if GameManager.get_dialogue_flag("card_read_" + id) and item.has("eye_reading"):
			body += "\n\n已解讀的鷹眼紀錄（免費回看）\n" + str(item.eye_reading)
		elif item.has("eye_use"):
			body += "\n\n鷹眼尚未讀取　" + GameManager.card_reading_hint(item)
			if not GameManager.card_reading_expired(item):
				body += "\n在證據板選讀需 %d 能量，侵蝕 +%d。" % [GameManager.SCAN_COST, GameManager.SCAN_EROSION]
		if id == "abyss_receipt" and GameManager.get_dialogue_flag("eye_ajie_receipt_scanned"):
			body += "\n\n案件筆記\n" + GameManager.get_receipt_finding()
		if id == "ghost_relay_token":
			if GameManager.decisions.hq_entry_route == "ghost":
				body += "\n\n已用於三號門。交付或救援只能選一次支援。"
			elif GameManager.get_dialogue_flag("hq_entry_resolved"):
				body += "\n\n已從別處進入總部，這次接應沒有啟用。"
			else:
				body += "\n\n尚未啟用。可在總部前室選擇三號門。"
		if id == "data_chip":
			var history := GameManager.get_chip_history()
			if not history.is_empty():
				body += "\n\n晶片去向｜深淵酒吧\n" + "\n".join(history)
		var links: PackedStringArray = []
		for pair in GameManager.evidence_connections:
			if not pair.get("correct", false) or (pair.from != id and pair.to != id):
				continue
			var other: String = pair.to if pair.from == id else pair.from
			var conclusion := EvidenceBoard.get_connection_conclusion(id, other)
			var lead := EvidenceBoard.get_pair_lead(EvidenceBoard.get_connection_flag(id, other))
			if not lead.is_empty() and not findings.has(id):
				conclusion += "\n" + lead
			links.append("• %s\n%s" % [items.get(other, {}).get("name", other), conclusion])
		if not links.is_empty():
			body += "\n\n已核對的證據\n" + "\n\n".join(links)
		if findings.has(id):
			body += "\n\n現場追查\n" + "\n".join(findings[id])
		var origin: Dictionary = GameManager.evidence_origins.get(id, {})
		for other in origin.get("corroboration", []):
			body += "\n\n另有來源｜第 %d 章・%s\n%s" % [other.chapter, other.location, other.source]
		var source := PackedStringArray()
		for field in ["location", "source"]:
			if not str(origin.get(field, "")).is_empty():
				source.append(origin[field])
		_records.append({"location": "取得來源　" + ("舊檔未記錄" if source.is_empty() else "・".join(source)), "id": id, "title": item.get("name", id), "chapter": origin.get("chapter", item.get("chapter", 0)),
			"body": body, "kind": "證據", "item": item})
	for saved in GameManager.get_saved_scene_scans():
		var action: Dictionary = saved.action
		var summary: String = action.scan_summary
		if action.get("scan_visual", "") == "bar_receipt":
			summary += "\n\n案件筆記\n" + GameManager.get_receipt_finding()
		_records.append({"id": action.scan_flag, "title": action.get("record_title", action.title), "chapter": saved.chapter,
			"body": summary, "kind": "現場掃描", "location": saved.location,
			"visual": action.get("scan_visual", "")})

func _clear_content() -> void:
	for child in _content.get_children():
		_content.remove_child(child)
		child.queue_free()

func _show_list() -> void:
	_clear_content()
	_scroll.scroll_vertical = 0
	var query := _search.text.strip_edges()
	for record in _records:
		if _chapter.get_selected_id() > 0 and record.chapter != _chapter.get_selected_id():
			continue
		var origin := "第 %d 章　·　" % record.chapter if _chapter.get_selected_id() == 0 and record.chapter > 0 else ""
		var caption := "%s%s　·　%s" % [origin, record.kind, record.title]
		if not query.is_empty() and not (caption + str(record.get("location", "")) + str(record.body)).containsn(query):
			continue
		var button := Button.new()
		button.name = record.id
		button.icon = _record_texture(record)
		button.expand_icon = true
		button.add_theme_constant_override("icon_max_width", 42)
		button.text = caption
		button.add_theme_font_size_override("font_size", 20 + int(SaveManager.reading_settings.font_step) * 2)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.custom_minimum_size.y = 44
		button.pressed.connect(_open_record.bind(record))
		_content.add_child(button)
	if _content.get_child_count() == 0:
		_text("尚無已取得的證據或掃描紀錄。" if _records.is_empty() else "找不到符合條件的紀錄。")

func _record_texture(record: Dictionary) -> Texture2D:
	var visual: String = record.get("visual", "")
	if not visual.is_empty():
		return preload("res://scripts/ui/clue_marker.gd").get_clue_texture(visual)
	return EvidenceData.get_icon_texture(record.item, record.id) if record.has("item") else null

func _open_record(record: Dictionary) -> void:
	_list_position = _scroll.scroll_vertical
	_selected_id = record.id
	_filters.hide()
	_back.show()
	_clear_content()
	_scroll.scroll_vertical = 0
	_text(record.title, 24)
	var origin := "第 %d 章・" % record.chapter if record.chapter > 0 else ""
	_text(origin + str(record.get("location", record.kind)), 16)
	if record.get("visual", "") == "east_grid_cabinet":
		var chart := preload("res://scripts/ui/grid_comparison.gd").new()
		chart.custom_minimum_size.y = 154
		_content.add_child(chart)
	elif record.get("visual", "") == "bar_receipt":
		_text("結帳　＋00 分　／　列印　＋07 分")
	var texture := _record_texture(record) if record.get("visual", "") != "east_grid_cabinet" else null
	if texture:
		var picture := TextureRect.new()
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size.y = 130
		picture.texture = texture
		_content.add_child(picture)
	if record.id == "memory_sample":
		var replay := Button.new()
		replay.name = "ReplayPump"
		replay.custom_minimum_size.y = 44
		replay.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		replay.text = "重聽裝箱環境聲（免費）"
		replay.pressed.connect(AudioManager.play_optional_sfx.bind(AudioManager.SAMPLE_PREVIEW))
		_content.add_child(replay)
		_text("兩聲短響，一聲長響。私人記憶仍然封存。", 18)
	_text(record.body)
	_back.grab_focus()

func _return_to_list() -> void:
	_back.hide()
	_filters.show()
	_show_list()
	var button := _content.get_node_or_null(NodePath(_selected_id)) as Button
	if button:
		button.grab_focus()
	_scroll.set_deferred("scroll_vertical", _list_position)

func _text(value: String, font_size := 20) -> void:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size + int(SaveManager.reading_settings.font_step) * 2)
	_content.add_child(label)

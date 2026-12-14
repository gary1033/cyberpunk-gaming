extends CanvasLayer
## Non-blocking invitation; the guide only pauses play after the player opens it.

const PAGES := [
	["先接下委託", "點一下先顯示整句，再點一下繼續。選項需要自己選；對話中按「狀態／紀錄」可暫停閱讀、查看凱的狀態與已讀對話，關閉後接回原處。探索時也能按 C 或「凱的狀態」。\n\n下一步：打開「調查」，整理美玲留下的資料。", "開啟調查", "_show_story_actions"],
	["地圖與休整", "地圖列出目前能去的地方；移動消耗 1 行動點。不能去的地點需要先取得線索。\n\n行動點不足就休整，補滿行動點。耗盡不會自動換章。", "查看地圖", "_show_map"],
	["鷹眼找出待查線索", "按 E 或「鷹眼」開啟觀察，移動滑鼠或用手指拖曳鏡片。物件進入圈內才會顯現，觀察免費。點選找到的物件再決定是否讀取，之後也可從調查清單檢視。首次掃描花 20 能量、侵蝕 +3；深入讀取另加 18，確認前可拒絕。\n\n每周目共 8 次，三章共用。場景和證據卡使用同一份能量，休整不降低侵蝕。保存的紀錄可免費回看，結果仍需查證，不能直接判定人物說謊。公寓床邊的播放器可以直接檢視，這次特殊調查沒有額外掃描費用。", "查看調查清單", "_show_story_actions"],
	["證據要互相核對", "按 Tab 或「證據板」，選兩份證據核對，再點同一份可取消。配對不限次數，未支持的配對不扣分。\n\n按 I 或證據板上的「證據庫」可回看原件與已讀紀錄，換章後仍保留。連線成功不等於證明某人有罪；也不需要完成所有配對才繼續調查。", "開啟證據板", "_open_evidence_board"],
	["存檔與選擇", "選單提供三格手動存檔，覆寫前會確認。自動檔獨立保存最近一段調查開始前的狀態，不是每一句對話。\n\n重要選擇前可手動存檔；教學隨時能從選單重看。", "開始調查", "_show_story_actions"],
]

var expanded := false
var page := 0
var _previous_state: int
var _paused := false
var _content: Control
var scan_action: Dictionary = {}

static func needs_hint(topic: String) -> bool:
	return GameManager.get_dialogue_flag("onboarding_v09") and not GameManager.get_dialogue_flag("guide_seen_" + topic)

static func add_context_hint(parent: VBoxContainer, topic: String, message: String) -> void:
	if not needs_hint(topic):
		return
	var box := VBoxContainer.new()
	box.name = "Guide_" + topic
	var label := Label.new()
	label.text = message
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 20 + int(SaveManager.reading_settings.font_step) * 2)
	box.add_child(label)
	var dismiss := Button.new()
	dismiss.text = "知道了"
	dismiss.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dismiss.custom_minimum_size.y = 44
	dismiss.pressed.connect(box.queue_free)
	box.add_child(dismiss)
	parent.add_child(box)
	GameManager.set_dialogue_flag("guide_seen_" + topic)

func _ready() -> void:
	layer = 116
	add_to_group("tutorial" if scan_action.is_empty() else "scan_confirmation")
	if expanded:
		_open()
	else:
		var box := VBoxContainer.new()
		box.position = Vector2(24, 135)
		box.size.x = minf(420.0, get_viewport().get_visible_rect().size.x - 48.0)
		var description := Label.new()
		description.text = "開始調查\n美玲留下了委託資料與酒吧收據。可以先整理資料，再決定從哪裡查起。"
		description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		description.add_theme_font_size_override("font_size", 20)
		box.add_child(description)
		var start := Button.new()
		start.add_theme_font_size_override("font_size", 22)
		start.text = "整理委託資料"
		start.custom_minimum_size.y = 48
		start.pressed.connect(func():
			var location := get_parent()
			_close()
			location.call_deferred("_show_story_actions")
		)
		box.add_child(start)
		var skip := Button.new()
		skip.text = "自行調查（選單可看教學）"
		skip.custom_minimum_size.y = 40
		skip.pressed.connect(_close)
		box.add_child(skip)
		add_child(box)
		_content = box
		_process(0.0)

func _process(_delta: float) -> void:
	if not expanded and is_instance_valid(_content):
		_content.visible = GameManager.get_dialogue_flag("accepted_case") and GameManager.current_state == GameManager.GameState.PLAYING and not SceneManager.is_transitioning() and get_tree().get_first_node_in_group("reading_panel") == null and get_parent().get_node_or_null("StoryActions") == null and get_parent().get_node_or_null("LocationMap") == null and get_parent().get_node_or_null("PauseMenu") == null

func _open() -> void:
	if _paused or GameManager.current_state != GameManager.GameState.PLAYING or SceneManager.is_transitioning():
		return
	expanded = true
	_previous_state = GameManager.current_state
	_paused = true
	GameManager.set_state(GameManager.GameState.PAUSED)
	add_to_group("reading_panel")
	_draw_page()

func _draw_page() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.08, 0.96)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	add_child(margin)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	margin.add_child(layout)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(scroll)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 16)
	scroll.add_child(column)
	var label := Label.new()
	label.text = "新手教學 %d / %d｜%s\n\n%s" % [page + 1, PAGES.size(), PAGES[page][0], PAGES[page][1]] if scan_action.is_empty() else "掃描會留下代價\n\n%s\n\n本次消耗 %d 能量，侵蝕增加 3。這是本周目剩下 %d 次中的一次，休整只補行動力。掃描結果仍需其他來源核對。\n\n確認前可以返回，保留額度。" % [scan_action.title, int(scan_action.get("scan_cost", 20)), GameManager.remaining_scans()]
	if scan_action.has("scan_preview"):
		var preview := preload("res://scripts/ui/clue_marker.gd").make_preview(scan_action.scan_visual, clampf(get_viewport().get_visible_rect().size.y * 0.28, 90, 240))
		column.add_child(preview)
		var left := GameManager.remaining_scans()
		var cost := "首次讀取用 1 次（20 能量），侵蝕 +3。全案還剩 %d 次。回看免費。" % left if left > 0 else "鷹眼次數已用完。觀察免費，仍能進行一般調查和紙本交接。"
		label.text = "%s\n%s\n\n%s" % [scan_action.title, scan_action.scan_preview, cost]
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 24 + int(SaveManager.reading_settings.font_step) * 2)
	column.add_child(label)
	var captions: Array = [PAGES[page][2], "下一頁" if page < PAGES.size() - 1 else "完成教學", "上一頁", "關閉／稍後再看"] if scan_action.is_empty() else ["開始掃描", "稍後再查"]
	for caption in captions:
		var button := Button.new()
		button.text = caption
		button.custom_minimum_size.y = 48
		button.add_theme_font_size_override("font_size", 22)
		button.disabled = (caption == "上一頁" and page == 0) or (caption == "開始掃描" and GameManager.remaining_scans() == 0)
		button.pressed.connect(_choose.bind(caption))
		layout.add_child(button)

func _choose(caption: String) -> void:
	if not scan_action.is_empty():
		if is_queued_for_deletion():
			return
		var location := get_parent()
		GameManager.set_dialogue_flag("guide_seen_scan_cost")
		_close()
		if caption == "開始掃描":
			location.call_deferred("_run_story_action", scan_action)
		return
	if caption == "下一頁" or caption == "上一頁":
		page += 1 if caption == "下一頁" else -1
		_draw_page()
		return
	var location := get_parent()
	var practice: bool = caption == PAGES[page][2]
	_close()
	if practice:
		location.call_deferred(PAGES[page][3])

func _close() -> void:
	if scan_action.is_empty():
		GameManager.set_dialogue_flag("tutorial_dismissed")
	if _paused:
		GameManager.set_state(_previous_state)
		_paused = false
		remove_from_group("reading_panel")
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if expanded and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


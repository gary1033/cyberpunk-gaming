extends CanvasLayer

var saving := false
var _column: VBoxContainer
var _status: Label
var _busy := false
var _previous_state: int

func _ready() -> void:
	layer = 115
	add_to_group("save_slots")
	add_to_group("reading_panel")
	_previous_state = GameManager.current_state
	GameManager.set_state(GameManager.GameState.PAUSED)
	SaveManager.restore_failed.connect(_on_restore_failed)
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.03, 0.06, 0.98)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for edge in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + edge, 24)
	add_child(margin)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	margin.add_child(scroll)
	_column = VBoxContainer.new()
	_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_column.add_theme_constant_override("separation", 12)
	scroll.add_child(_column)
	_status = Label.new()
	_status.add_theme_font_size_override("font_size", 24)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.text = ("選擇手動存檔位置；讀檔從目前這頁對話繼續。" if _previous_state == GameManager.GameState.DIALOGUE else "選擇手動存檔位置") if saving else "選擇要繼續的存檔；自動檔會回到該段調查開始前。"
	_column.add_child(_status)
	for slot in range(1 if saving else 0, SaveManager.MAX_SAVE_SLOTS + 1):
		var info := SaveManager.get_save_info(slot)
		var caption := "自動存檔" if slot == 0 else "存檔 %d" % slot
		if not info.is_empty():
			var chapter: Dictionary = load("res://scripts/data/case_data.gd").get_chapter_data(int(info.chapter))
			var place: String = chapter.get("locations", {}).get(info.location, {}).get("name", info.location)
			caption += "｜第 %d 章・%s\n%s｜%s" % [info.chapter, place, info.timestamp, info.context]
		else:
			caption += "｜無法讀取" if SaveManager.has_save(slot) else "｜空白"
		var button := _button(caption, _select_slot.bind(slot))
		button.name = "Slot%d" % slot
		button.disabled = not saving and info.is_empty()
	_button("返回", queue_free).grab_focus()

func _button(text: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.add_theme_font_size_override("font_size", 22)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.custom_minimum_size.y = 72
	button.pressed.connect(callback)
	_column.add_child(button)
	return button

func _select_slot(slot: int) -> void:
	if _busy or SceneManager.is_transitioning():
		return
	if saving:
		if SaveManager.has_save(slot):
			var confirm := ConfirmationDialog.new()
			confirm.title = "確認覆寫"
			confirm.dialog_text = "要覆寫存檔 %d 嗎？其他存檔與自動檔不會變動。" % slot
			confirm.ok_button_text = "覆寫"
			confirm.cancel_button_text = "取消"
			confirm.confirmed.connect(func(): _write_slot(slot); confirm.queue_free())
			confirm.canceled.connect(confirm.queue_free)
			add_child(confirm)
			confirm.popup_centered(Vector2i(380, 180))
		else:
			_write_slot(slot)
		return
	_busy = true
	SaveManager.restore_game(slot)

func _on_restore_failed(message: String) -> void:
	_status.text = message
	_busy = false

func _write_slot(slot: int) -> void:
	if _previous_state not in [GameManager.GameState.PLAYING, GameManager.GameState.DIALOGUE]:
		return
	GameManager.set_state(_previous_state)
	var saved := SaveManager.save_game(slot)
	GameManager.set_state(GameManager.GameState.PAUSED)
	if saved:
		_status.text = "存檔 %d 已完成。" % slot
		var info := SaveManager.get_save_info(slot)
		_column.get_node("Slot%d" % slot).text = "存檔 %d｜第 %d 章\n%s｜%s" % [slot, info.chapter, info.timestamp, info.context]
	else:
		_status.text = "存檔未完成。請等操作結束，並確認磁碟空間與權限；原檔保留。"

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not _busy:
		get_viewport().set_input_as_handled()
		queue_free()

func _exit_tree() -> void:
	if not _busy:
		GameManager.set_state(_previous_state)

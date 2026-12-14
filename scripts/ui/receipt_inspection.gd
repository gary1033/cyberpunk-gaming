extends CanvasLayer
## Inspect the physical receipt before choosing a hypothesis.

const PAPER_PATH := "res://assets/sprites/items/abyss_receipt_scan.png"
const RuntimeAssetsScript = preload("res://scripts/core/runtime_assets.gd")

var action: Dictionary
var journal_only := false
var _revealed := false

func _ready() -> void:
	add_to_group("reading_panel")
	GameManager.set_state(GameManager.GameState.PAUSED)
	%Paper.texture = RuntimeAssetsScript.load_texture(PAPER_PATH)
	%PaperArea.resized.connect(_layout_paper)
	%Back.pressed.connect(_leave)
	%Inspect.pressed.connect(_inspect)
	_revealed = GameManager.get_dialogue_flag(action.scan_flag)
	_refresh()
	_layout_paper()
	%Back.grab_focus()

func _layout_paper() -> void:
	var area: Vector2 = %PaperArea.size
	if area.y <= 0 or %Paper.texture == null:
		return
	var source: Vector2 = %Paper.texture.get_size()
	var scale_factor := minf(area.x / source.x, area.y / source.y)
	%Paper.size = source * scale_factor
	%Paper.position = (area - %Paper.size) * 0.5
	%Print.add_theme_font_size_override("font_size", clampi(roundi(%Paper.size.x / 10.0), 16, 32))

func _refresh() -> void:
	%Print.text = "交易明細\n\n結帳　···\n列印　···" if not _revealed else "同筆交易\n結帳起算\n────────\n結帳　＋00 分\n列印　＋07 分"
	%Inspect.text = "整理假設" if _revealed else "掃描　%d 能量／侵蝕 +3（剩 %d 次）" % [int(action.scan_cost), GameManager.remaining_scans()]
	%Inspect.visible = not journal_only
	%Back.text = "返回紀錄" if journal_only else "放回"

func _inspect() -> void:
	if is_queued_for_deletion() or journal_only:
		return
	var location := get_parent()
	if _revealed:
		_close()
		location._finish_story_action(action)
		return
	GameManager.set_state(GameManager.GameState.PLAYING)
	if not location._begin_story_action(action):
		_close()
		return
	GameManager.set_dialogue_flag("guide_seen_scan_cost")
	GameManager.set_state(GameManager.GameState.PAUSED)
	_revealed = true
	_refresh()

func _close() -> void:
	remove_from_group("reading_panel")
	GameManager.set_state(GameManager.GameState.PLAYING)
	queue_free()

func _leave() -> void:
	if is_queued_for_deletion():
		return
	_close()
	if journal_only:
		get_parent()._show_scan_journal()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not event.is_echo():
		get_viewport().set_input_as_handled()
		_leave()

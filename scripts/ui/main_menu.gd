extends Control

const RuntimeAssetsScript = preload("res://scripts/core/runtime_assets.gd")
## Main Menu - Title screen with responsive layout for desktop and mobile.

@onready var new_game_btn: Button = $TitleContainer/NewGameButton
@onready var continue_btn: Button = $TitleContainer/ContinueButton
@onready var controls_btn: Button = $TitleContainer/ControlsButton
@onready var settings_btn: Button = $TitleContainer/SettingsButton
@onready var quit_btn: Button = $TitleContainer/QuitButton
@onready var title_label: Label = $TitleContainer/Title
@onready var subtitle_label: Label = $TitleContainer/Subtitle

const MAIN_MENU_BACKGROUND_PATH := "res://assets/sprites/ui/main_menu_background.png"
const CaseDataScript: GDScript = preload("res://scripts/data/case_data.gd")

func _ready() -> void:
	$VersionLabel.text = "V" + str(ProjectSettings.get_setting("application/config/version"))
	AudioManager.play_location_bgm("main_menu")
	GameManager.set_state(GameManager.GameState.MAIN_MENU)
	_setup_generated_background()

	new_game_btn.pressed.connect(_on_new_game)
	continue_btn.pressed.connect(_on_continue)
	controls_btn.pressed.connect(_on_controls)
	settings_btn.pressed.connect(_on_settings)
	quit_btn.visible = not OS.has_feature("web") and not InputManager.is_mobile
	quit_btn.pressed.connect(_on_quit)

	# Check for save files
	continue_btn.disabled = not SaveManager.has_any_save()
	if continue_btn.disabled:
		continue_btn.modulate.a = 0.4

	# Adapt for mobile
	_style_main_menu_buttons()
	_adapt_layout()
	get_viewport().size_changed.connect(_adapt_layout)

	# Title animation
	_animate_title()

func _setup_generated_background() -> void:
	var texture := RuntimeAssetsScript.load_texture(MAIN_MENU_BACKGROUND_PATH)
	if not texture:
		return

	var generated_bg := TextureRect.new()
	generated_bg.name = "GeneratedBackground"
	generated_bg.texture = texture
	generated_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	generated_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	generated_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	generated_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(generated_bg)
	move_child(generated_bg, 0)

	var fallback_tint := get_node_or_null("Background") as ColorRect
	if fallback_tint:
		fallback_tint.color = Color(0.0, 0.0, 0.0, 0.34)
		move_child(fallback_tint, 1)

func _adapt_layout() -> void:
	var viewport_size := get_viewport_rect().size
	var compact := viewport_size.y < 600 or viewport_size.x < 650
	var width := minf(560.0, viewport_size.x - 48.0)
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.add_theme_font_size_override("font_size", 32 if compact else 48)
	subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle_label.add_theme_font_size_override("font_size", 16 if compact else 18)
	$TitleContainer.add_theme_constant_override("separation", 8 if compact else 14)
	$TitleContainer/Spacer.custom_minimum_size.y = 8 if compact else 16
	for btn in [new_game_btn, continue_btn, controls_btn, settings_btn, quit_btn]:
		btn.custom_minimum_size = Vector2(0, 44 if compact else 54)
		btn.add_theme_font_size_override("font_size", 20 if compact else 24)
		for style_name in ["normal", "hover", "pressed", "disabled"]:
			var style := btn.get_theme_stylebox(style_name) as StyleBoxFlat
			style.set_content_margin(SIDE_TOP, 8 if compact else 10)
			style.set_content_margin(SIDE_BOTTOM, 8 if compact else 10)
	$TitleContainer.offset_left = -width / 2.0
	$TitleContainer.offset_right = width / 2.0
	var height: float = $TitleContainer.get_combined_minimum_size().y
	$TitleContainer.offset_top = -height / 2.0
	$TitleContainer.offset_bottom = height / 2.0

func _on_quit() -> void:
	if OS.has_feature("web") or SceneManager.is_transitioning():
		return
	quit_btn.disabled = true
	SceneManager.request_quit()

func _style_main_menu_buttons() -> void:
	var buttons := [new_game_btn, continue_btn, controls_btn, settings_btn, quit_btn]
	for btn in buttons:
		btn.custom_minimum_size.x = maxf(btn.custom_minimum_size.x, 560.0 if not InputManager.is_mobile else 0.0)
		btn.add_theme_color_override("font_color", Color(0.0, 0.92, 0.95))
		btn.add_theme_color_override("font_hover_color", Color(0.95, 0.05, 0.62))
		btn.add_theme_color_override("font_pressed_color", Color(1.0, 1.0, 1.0))
		btn.add_theme_color_override("font_disabled_color", Color(0.36, 0.42, 0.48, 0.72))
		btn.add_theme_font_size_override("font_size", 24 if not InputManager.is_mobile else 20)
		btn.add_theme_stylebox_override(
			"normal",
			_create_menu_button_style(Color(0.015, 0.028, 0.045, 0.88), Color(0.0, 0.72, 0.76, 0.58), 2)
		)
		btn.add_theme_stylebox_override(
			"hover",
			_create_menu_button_style(Color(0.02, 0.04, 0.07, 0.96), Color(0.95, 0.05, 0.62, 0.88), 2)
		)
		btn.add_theme_stylebox_override(
			"pressed",
			_create_menu_button_style(Color(0.0, 0.12, 0.14, 0.98), Color(0.0, 0.95, 0.95, 1.0), 3)
		)
		btn.add_theme_stylebox_override(
			"disabled",
			_create_menu_button_style(Color(0.01, 0.015, 0.025, 0.72), Color(0.2, 0.26, 0.32, 0.55), 1)
		)
		btn.add_theme_stylebox_override(
			"focus",
			_create_menu_button_style(Color(0, 0, 0, 0), Color(0.0, 0.95, 0.95, 0.9), 2)
		)

func _create_menu_button_style(bg_color: Color, border_color: Color, border_width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg_color
	style.border_color = border_color
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(4)
	style.shadow_color = Color(0.0, 0.95, 0.95, 0.16)
	style.shadow_size = 8
	style.shadow_offset = Vector2(0, 0)
	style.set_content_margin(SIDE_LEFT, 24)
	style.set_content_margin(SIDE_RIGHT, 24)
	style.set_content_margin(SIDE_TOP, 14)
	style.set_content_margin(SIDE_BOTTOM, 14)
	return style

func _animate_title() -> void:
	title_label.modulate.a = 0.0
	subtitle_label.modulate.a = 0.0
	new_game_btn.modulate.a = 0.0
	continue_btn.modulate.a = 0.0
	controls_btn.modulate.a = 0.0
	settings_btn.modulate.a = 0.0
	quit_btn.modulate.a = 0.0

	var tween := create_tween()
	tween.tween_property(title_label, "modulate:a", 1.0, 1.0)
	tween.tween_property(subtitle_label, "modulate:a", 1.0, 0.5)
	tween.tween_interval(0.3)
	tween.tween_property(new_game_btn, "modulate:a", 1.0, 0.3)
	tween.tween_property(continue_btn, "modulate:a", 1.0 if not continue_btn.disabled else 0.4, 0.3)
	tween.tween_property(controls_btn, "modulate:a", 1.0, 0.3)
	tween.tween_property(settings_btn, "modulate:a", 1.0, 0.3)
	tween.tween_property(quit_btn, "modulate:a", 1.0, 0.3)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		var popups := get_tree().get_nodes_in_group("dismissible_popup")
		if not popups.is_empty():
			var popup := popups.back() as CanvasLayer
			if popup:
				popup.queue_free()
				get_viewport().set_input_as_handled()

func _on_new_game() -> void:
	if new_game_btn.disabled or SceneManager.is_transitioning():
		return
	# Disable buttons to prevent double-click during transition
	new_game_btn.disabled = true
	continue_btn.disabled = true
	controls_btn.disabled = true
	settings_btn.disabled = true
	quit_btn.disabled = true

	GameManager.new_game()
	var chapter_data: Dictionary = CaseDataScript.get_chapter_data(1)
	SceneManager.transition_failed.connect(_on_scene_transition_failed, CONNECT_ONE_SHOT)
	SceneManager.change_scene_with_chapter_title(
		str(chapter_data.get("starting_location", "")), 1, str(chapter_data.get("title", ""))
	)

func _on_continue() -> void:
	if continue_btn.disabled or SceneManager.is_transitioning():
		return
	if get_tree().get_first_node_in_group("save_slots") == null:
		continue_btn.disabled = true
		var slots = load("res://scripts/ui/save_slots.gd").new()
		slots.tree_exited.connect(_refresh_continue_button)
		add_child(slots)

func _refresh_continue_button() -> void:
	continue_btn.disabled = not SaveManager.has_any_save()

func _on_scene_transition_failed(_scene_name: String) -> void:
	GameManager.set_state(GameManager.GameState.MAIN_MENU)
	new_game_btn.disabled = false
	continue_btn.disabled = not SaveManager.has_any_save()
	continue_btn.modulate.a = 0.4 if continue_btn.disabled else 1.0
	controls_btn.disabled = false
	settings_btn.disabled = false
	quit_btn.disabled = false
	subtitle_label.text = "無法開啟場景，請重試。"

func _on_controls() -> void:
	var popup_layer := CanvasLayer.new()
	popup_layer.name = "ControlsPopup"
	popup_layer.layer = 95
	_configure_dismissible_popup(popup_layer)
	var dimmer := ColorRect.new()
	dimmer.color = Color(0, 0, 0, 0.7)
	dimmer.set_anchors_preset(Control.PRESET_FULL_RECT)
	popup_layer.add_child(dimmer)
	var panel := PanelContainer.new()
	panel.name = "ControlsPanel"
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.05, 0.15, 0.98)
	style.border_color = Color(0.0, 0.7, 0.7)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", style)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 20)
	panel.add_child(margin)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	margin.add_child(layout)
	var title := Label.new()
	title.name = "ControlsTitle"
	title.text = "操作說明｜Esc 關閉"
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	layout.add_child(title)
	var scroll := ScrollContainer.new()
	scroll.name = "ControlsScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.follow_focus = true
	layout.add_child(scroll)
	var body_margin := MarginContainer.new()
	body_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_margin.add_theme_constant_override("margin_right", 16)
	scroll.add_child(body_margin)
	var vbox := VBoxContainer.new()
	vbox.name = "ControlsBody"
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 14)
	vbox.add_theme_font_size_override("font_size", 20 + int(SaveManager.reading_settings.font_step) * 2)
	body_margin.add_child(vbox)
	if InputManager.is_mobile:
		_add_section(vbox, "觸控操作")
		_add_control_row(vbox, "互動", "點擊物件")
		_add_control_row(vbox, "鷹眼模式", "畫面上的切換按鈕")
		_add_control_row(vbox, "縮放場景", "雙指捏合")
		_add_control_row(vbox, "長按檢視", "長按 0.5 秒")
		_add_control_row(vbox, "提示", "提示按鈕")
	else:
		_add_section(vbox, "鍵盤 + 滑鼠")
		_add_control_row(vbox, "互動 / 推進對話", "滑鼠左鍵")
		_add_control_row(vbox, "鷹眼模式", "E")
		_add_control_row(vbox, "證據板", "Tab")
		_add_control_row(vbox, "證據庫／持有物品", "I")
		_add_control_row(vbox, "對話加速", "長按滑鼠左鍵")
		_add_control_row(vbox, "跳過打字效果", "點擊滑鼠左鍵")
	_add_control_row(vbox, "凱的狀態 / 對話中查看", "C 或狀態／紀錄")
	_add_control_row(vbox, "暫停／存讀檔／回主選單", "Esc 或選單")
	_add_control_row(vbox, "關閉說明 / 設定", "Esc")
	_add_section(vbox, "遊戲系統")
	_add_system_description(vbox, "場景移動", "開啟地圖選擇目的地，每次移動消耗 1 行動點。尚未開放的地點會列出需要的線索；休整可以補滿行動力。")
	_add_system_description(vbox, "鷹眼能量", "每周目 160 能量，現場與證據板共用 8 次讀取。觀察免費，休整只補行動力。開啟觀察後，再點目標旁的「掃描」才執行讀取；也能從調查清單進入。")
	_add_system_description(vbox, "掃描與侵蝕", "首次一般掃描消耗 20 能量、侵蝕 +3；深入讀取另加 18，確認前可拒絕。休整不降低侵蝕，它會影響對話與結局。保存的紀錄可以免費回看。")
	_add_system_description(vbox, "鷹眼線索", "掃描找出待核對線索，不能直接判定人物說謊。公寓播放器回傳記憶屬於特殊調查，與一般掃描的操作不同。")
	_add_system_description(vbox, "證據核對", "選兩份證據連線，配對不限次數，未支持的配對不扣分。讀完結論，再決定找誰追問、去哪裡查證；連線成功不等於證明某人有罪。")
	var close_btn := Button.new()
	close_btn.name = "ControlsBack"
	close_btn.text = "返回"
	close_btn.custom_minimum_size.y = 48
	close_btn.pressed.connect(popup_layer.queue_free)
	layout.add_child(close_btn)
	_add_centered_popup_panel(popup_layer, panel)
	var center := panel.get_parent() as CenterContainer
	center.resized.connect(_fit_controls.bind(panel))
	add_child(popup_layer)
	_fit_controls(panel)

func _fit_controls(panel: Control) -> void:
	var viewport_size := get_viewport_rect().size
	panel.custom_minimum_size = Vector2(minf(900.0, viewport_size.x * 0.94), minf(640.0, viewport_size.y - 32.0))
	panel.size = panel.custom_minimum_size

func _add_system_description(parent: VBoxContainer, heading: String, description: String) -> void:
	var label := Label.new()
	label.text = heading + "\n" + description
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color(0.7, 0.9, 0.92))
	label.add_theme_font_size_override("font_size", 20 + int(SaveManager.reading_settings.font_step) * 2)
	parent.add_child(label)

func _add_section(parent: VBoxContainer, text: String) -> void:
	var sep := HSeparator.new()
	sep.add_theme_constant_override("separation", 8)
	parent.add_child(sep)
	var lbl := Label.new()
	lbl.text = "[ %s ]" % text
	lbl.add_theme_color_override("font_color", Color(1.0, 0.0, 0.6))
	lbl.add_theme_font_size_override("font_size", 18)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(lbl)

func _add_control_row(parent: VBoxContainer, action: String, key: String) -> void:
	var row := BoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var action_lbl := Label.new()
	action_lbl.text = action
	action_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	action_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(action_lbl)
	var key_lbl := Label.new()
	key_lbl.text = key
	key_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	key_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	key_lbl.add_theme_color_override("font_color", Color(0.0, 0.9, 0.9))
	row.add_child(key_lbl)
	for label in [action_lbl, key_lbl]:
		label.add_theme_font_size_override("font_size", 20 + int(SaveManager.reading_settings.font_step) * 2)
	parent.add_child(row)
	row.vertical = parent.size.x < 500.0
	parent.resized.connect(func(): row.vertical = parent.size.x < 500.0)

func _configure_dismissible_popup(popup_layer: CanvasLayer) -> void:
	popup_layer.add_to_group("dismissible_popup")

func _add_centered_popup_panel(popup_layer: CanvasLayer, panel: Control) -> void:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.add_child(panel)
	popup_layer.add_child(center)

func _on_settings() -> void:
	var popup_layer := CanvasLayer.new()
	popup_layer.layer = 95
	_configure_dismissible_popup(popup_layer)

	var dimmer := ColorRect.new()
	dimmer.color = Color(0, 0, 0, 0.7)
	dimmer.set_anchors_preset(Control.PRESET_FULL_RECT)
	popup_layer.add_child(dimmer)

	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.05, 0.15, 0.95)
	style.border_color = Color(0.0, 0.7, 0.7)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", style)
	var viewport_size := get_viewport().get_visible_rect().size
	panel.custom_minimum_size = Vector2(minf(660.0, viewport_size.x * 0.9), 0)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 16)

	var title := Label.new()
	title.text = "設定"
	title.add_theme_color_override("font_color", Color(0.0, 0.9, 0.9))
	title.add_theme_font_size_override("font_size", 24)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	var esc_hint := Label.new()
	esc_hint.text = "Esc 關閉"
	esc_hint.add_theme_color_override("font_color", Color(0.45, 0.9, 0.9, 0.8))
	esc_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(esc_hint)

	# Window Mode
	var window_label := Label.new()
	window_label.text = "視窗模式"
	window_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
	vbox.add_child(window_label)

	var _status_label := Label.new()
	_status_label.add_theme_color_override("font_color", Color(0.9, 0.5, 0.2))
	_status_label.add_theme_font_size_override("font_size", 12)
	_status_label.visible = false
	vbox.add_child(_status_label)

	var window_options := OptionButton.new()
	window_options.add_item("視窗", 0)
	window_options.add_item("全螢幕", 1)
	window_options.add_item("無邊框全螢幕", 2)
	window_options.custom_minimum_size = Vector2(0, 36)
	window_options.add_theme_color_override("font_color", Color(0.0, 0.9, 0.9))

	var current_wm := DisplayServer.window_get_mode()
	if current_wm == DisplayServer.WINDOW_MODE_FULLSCREEN:
		window_options.selected = 1
	elif current_wm == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
		window_options.selected = 2
	else:
		window_options.selected = 0

	var status_ref := _status_label
	window_options.item_selected.connect(func(idx: int):
		var prev_mode := DisplayServer.window_get_mode()
		match idx:
			0:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
				DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
			1:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			2:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
		# Check if mode actually changed (embedded window blocks this)
		var new_mode := DisplayServer.window_get_mode()
		if new_mode == prev_mode and idx != 0:
			status_ref.text = "嵌入式視窗不支援此模式，請關閉編輯器的嵌入式遊戲視窗"
			status_ref.visible = true
	)
	vbox.add_child(window_options)

	# Resolution
	var res_label := Label.new()
	res_label.text = "解析度"
	res_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
	vbox.add_child(res_label)

	var res_options := OptionButton.new()
	var resolutions := [
		Vector2i(960, 540),
		Vector2i(1024, 576),
		Vector2i(1280, 720),
		Vector2i(1366, 768),
		Vector2i(1600, 900),
		Vector2i(1920, 1080),
	]
	var current_size := DisplayServer.window_get_size()
	var selected_idx := 2  # default 1280x720
	for i in resolutions.size():
		var r: Vector2i = resolutions[i]
		res_options.add_item("%d x %d" % [r.x, r.y], i)
		if r == current_size:
			selected_idx = i
	res_options.selected = selected_idx
	res_options.custom_minimum_size = Vector2(0, 36)
	res_options.add_theme_color_override("font_color", Color(0.0, 0.9, 0.9))
	res_options.item_selected.connect(func(idx: int):
		var r: Vector2i = resolutions[idx]
		DisplayServer.window_set_size(r)
		var screen_size := DisplayServer.screen_get_size()
		var pos := Vector2i((screen_size.x - r.x) / 2, (screen_size.y - r.y) / 2)
		DisplayServer.window_set_position(pos)
	)
	vbox.add_child(res_options)

	var reading_btn := Button.new()
	reading_btn.text = "閱讀設定（字級／打字速度）"
	reading_btn.custom_minimum_size.y = 44
	reading_btn.pressed.connect(func():
		if get_tree().get_first_node_in_group("reading_panel") == null:
			var notebook = load("res://scripts/ui/case_notebook.gd").new()
			notebook.initial_tab = 2
			add_child(notebook)
	)
	vbox.add_child(reading_btn)

	vbox.add_child(load("res://scripts/ui/audio_settings.gd").new())

	# Close button
	var close_btn := Button.new()
	close_btn.text = "返回"
	close_btn.custom_minimum_size = Vector2(0, 48)
	close_btn.add_theme_color_override("font_color", Color(0.0, 0.9, 0.9))
	close_btn.pressed.connect(popup_layer.queue_free)
	vbox.add_child(close_btn)

	var scroll := ScrollContainer.new()
	var max_scroll_height: float = minf(440.0, maxf(220.0, viewport_size.y - 120.0))
	scroll.custom_minimum_size = Vector2(0, max_scroll_height)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(vbox)

	margin.add_child(scroll)
	panel.add_child(margin)
	_add_centered_popup_panel(popup_layer, panel)
	add_child(popup_layer)

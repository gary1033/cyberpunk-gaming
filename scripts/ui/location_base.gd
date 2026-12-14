extends Node2D

const RuntimeAssetsScript = preload("res://scripts/core/runtime_assets.gd")
## LocationBase - Base script for all location scenes.
## Sets up common UI elements: dialogue box, HUD, map button, hint button.

@export var location_id: String = ""
@export var location_name: String = ""
@export var bg_color: Color = Color(0.05, 0.05, 0.12)

const UI_SPRITE_DIR := "res://assets/sprites/ui"
const SegmentedEnergyBarScript: GDScript = preload("res://scripts/ui/segmented_energy_bar.gd")
const HUD_ENERGY_BAR_RECT := Rect2(-536.0, 20.0, 512.0, 96.0)
const DIALOGUE_FRAME_SOURCE_SIZE := Vector2(1280.0, 280.0)
const DIALOGUE_FRAME_OFFSET := Vector2(0.0, -18.0)
const DIALOGUE_PORTRAIT_RECT := Rect2(68.0, 42.0, 252.0, 150.0)
const DIALOGUE_NAME_RECT := Rect2(68.0, 192.0, 252.0, 26.0)
const DIALOGUE_BLUE_CONTENT_RECT := Rect2(370.0, 44.0, 834.0, 184.0)
const MEI_LING_EAGLE_EYE_VARIANT := "res://assets/sprites/locations/mei_ling_apartment_eye_scan_variant.png"
const MEI_LING_FAMILY_MEMORY_VARIANT := "res://assets/sprites/locations/mei_ling_apartment_family_memory_variant.png"
const FAMILY_MEMORY_FRAGMENT_SFX := "res://assets/audio/sfx/family_memory_fragment.ogg"
const BROKEN_PLAYER_SCAN_SFX := "res://assets/audio/sfx/broken_player_scan.ogg"
const EAGLE_EYE_ANOMALY_ACTIONS := {
	"review_family_memory_clip": true,
	"inspect_original_backup_album": true,
	"scan_broken_memory_player": true,
	"decode_eye_signature": true,
	"decode_hao_ran_last_message": true,
	"consult_dr_chen_eye_warning": true,
	"inspect_eleven_pm_call_log": true,
	"review_east_district_camera_gap": true,
	"visit_dr_chen_clinic": true,
	"compile_ch1_three_evidence_inference": true,
}
const CaseDataScript: GDScript = preload("res://scripts/data/case_data.gd")
const DialogueDataScript: GDScript = preload("res://scripts/data/dialogue_data.gd")
const ClueMarker = preload("res://scripts/ui/clue_marker.gd")
const ReceiptInspection = preload("res://scenes/ui/receipt_inspection.tscn")
const TutorialScript: GDScript = preload("res://scripts/ui/tutorial.gd")

var _augmented_vision: CanvasLayer = null
var _background_texture_rect: TextureRect = null
var _base_background_texture: Texture2D = null
var _lens_background: TextureRect
var _family_memory_background_texture: Texture2D = null
var _ap_widget: Control = null
var _ap_status_bar: SegmentedEnergyBarScript = null
var _ap_label: Label = null
var _scan_markers: Array[Button] = []
var _scan_status: Label
var _status_button: Button
var _status_notice: Label
var _status_notice_time := 0.0

func _ready() -> void:
	AudioManager.play_location_bgm(location_id, SaveManager.pending_dialogue.get("ending", ""))
	_setup_background()
	_setup_ui()
	_setup_augmented_vision()
	get_viewport().size_changed.connect(_fit_hud)
	_fit_hud()
	_setup_scan_markers()
	_trigger_initial_dialogue()
	if location_id == "detective_office" and GameManager.current_chapter == 1 and GameManager.get_dialogue_flag("onboarding_v09") and not GameManager.get_dialogue_flag("tutorial_dismissed"):
		add_child(load("res://scripts/ui/tutorial.gd").new())

var _chapter_two_search_hint := ""

func _setup_scan_markers() -> void:
	if GameManager.current_chapter == 2:
		_chapter_two_search_hint = CaseDataScript.get_chapter_data(2).locations.get(location_id, {}).get("search_hint", "")
	if _base_background_texture == null:
		set_process(false)
		return
	var layer := CanvasLayer.new()
	layer.name = "ScanMarkers"
	layer.layer = 51
	_scan_status = Label.new()
	_scan_status.name = "ScanStatus"
	_scan_status.position = Vector2(24, 124)
	_scan_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_scan_status.add_theme_font_size_override("font_size", 20)
	_scan_status.add_theme_color_override("font_shadow_color", Color.BLACK)
	_scan_status.add_theme_constant_override("shadow_outline_size", 6)
	_scan_status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_scan_status)
	for action in _get_location_story_actions():
		if not action.has("scan_position"):
			continue
		var marker: Button
		if ClueMarker.VISUALS.has(action.get("scan_visual", "")):
			marker = ClueMarker.new()
		else:
			marker = Button.new()
		marker.name = "Scan_" + str(action.id)
		if not marker is ClueMarker:
			marker.custom_minimum_size = Vector2(112, 50)
		marker.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		marker.add_theme_font_size_override("font_size", 18)
		marker.add_theme_color_override("font_color", Color("66cbb9"))
		marker.set_meta("action", action)
		marker.visible = false
		marker.pressed.connect(func():
			if marker.is_visible_in_tree() and _augmented_vision.is_aiming_at(marker.get_global_rect()) and GameManager.eagle_eye_active and not SceneManager.is_transitioning():
				_request_story_action(action)
		)
		_augmented_vision.lens_mask.add_child(marker)
		if marker is ClueMarker:
			marker.set_aperture_material(_augmented_vision.clue_material)
		else:
			marker.material = _augmented_vision.clue_material
		_scan_markers.append(marker)
	add_child(layer)
	_augmented_vision.aim_changed.connect(_refresh_scan_markers)
	if _scan_markers.size() == 1 and _scan_markers[0] is ClueMarker:
		get_viewport().size_changed.connect(_frame_physical_clue)
		_frame_physical_clue()

func _covered_background_size(view_size: Vector2) -> Vector2:
	var source_size := _base_background_texture.get_size()
	return source_size * maxf(view_size.x / source_size.x, view_size.y / source_size.y)

func _frame_physical_clue() -> void:
	# On narrow screens shift the whole crop, never the prop alone.
	var viewport_size := get_viewport_rect().size
	var covered := _covered_background_size(viewport_size)
	var point: Array = _scan_markers[0].get_meta("action").scan_position
	var target := Vector2(point[0], point[1]) * covered
	var margin := Vector2(112, 100).min(viewport_size * 0.25)
	var centered := (viewport_size - covered) * 0.5
	var offset := (target + centered).clamp(margin, viewport_size - margin) - target
	offset = offset.clamp(viewport_size - covered, Vector2.ZERO)
	for background in [_background_texture_rect, _lens_background]:
		if not background:
			continue
		if offset.is_equal_approx(centered):
			# Let KEEP_ASPECT_COVERED handle fractional overscan at e.g. 854 × 480.
			background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		else:
			background.set_anchors_preset(Control.PRESET_TOP_LEFT)
			background.size = covered
			background.position = offset

func _process(_delta: float) -> void:
	if is_instance_valid(_status_button):
		_status_button.visible = _can_open_kai_status() and GameManager.current_state == GameManager.GameState.PLAYING
	if is_instance_valid(_status_notice):
		if get_tree().get_first_node_in_group("reading_panel") == null:
			_status_notice_time = maxf(0.0, _status_notice_time - _delta)
		_status_notice.visible = _status_notice_time > 0 and get_tree().get_first_node_in_group("reading_panel") == null
	if _ap_label:
		_ap_label.text = "AP %d/%d｜侵蝕 %d・%s" % [GameManager.action_points, GameManager.max_action_points, GameManager.get_eye_erosion(), GameManager.get_erosion_stage()]
	_refresh_scan_markers()

func _refresh_scan_markers() -> void:
	var viewport_size := get_viewport_rect().size
	var scan_count := 0
	var search_hint := ""
	for marker in _scan_markers:
		if GameManager.is_story_action_available(marker.get_meta("action")):
			scan_count += 1
			if GameManager.current_chapter == 2:
				search_hint = _chapter_two_search_hint
	var unobstructed := GameManager.current_state == GameManager.GameState.PLAYING and not SceneManager.is_transitioning() and get_tree().get_first_node_in_group("reading_panel") == null and get_node_or_null("StoryActions") == null and get_node_or_null("LocationMap") == null and get_node_or_null("PauseMenu") == null
	if is_instance_valid(_scan_status):
		_scan_status.size.x = minf(600.0, viewport_size.x - 48.0)
		_scan_status.position.y = 184 if viewport_size.x < 900 else 124
		_scan_status.visible = unobstructed and (GameManager.eagle_eye_active or (scan_count > 0 and TutorialScript.needs_hint("scan_controls")))
		if GameManager.eagle_eye_active:
			_scan_status.text = "移動滑鼠或拖曳鏡片，讓中央小圈掃過可疑物件。觀察免費。" if scan_count > 0 else "這裡目前沒有可掃描的物件。"
			if not search_hint.is_empty():
				_scan_status.text = search_hint + "。中央小圈掃過時外框會變色。"
			if location_id == "mei_ling_apartment" and not GameManager.get_dialogue_flag("located_scan_broken_memory_player"):
				_scan_status.text = "往右邊的臥室找。中央小圈掃到線索時，外框會變色。"
			if scan_count > 0 and location_id != "mei_ling_apartment":
				GameManager.set_dialogue_flag("guide_seen_scan_controls")
		else:
			_scan_status.text = "按 E 或點「鷹眼」，移動鏡片搜索現場。"

	var has_visible_clue := false
	var aperture_contact := false
	for marker in _scan_markers:
		var action: Dictionary = marker.get_meta("action")
		if not GameManager.eagle_eye_active or not unobstructed or not GameManager.is_story_action_available(action):
			marker.hide()
			continue
		var point := Vector2(action.scan_position[0], action.scan_position[1])
		var frame := _background_texture_rect.get_rect()
		var covered := _covered_background_size(frame.size)
		marker.position = frame.get_center() + (point - Vector2(0.5, 0.5)) * covered - marker.size * 0.5
		if not marker is ClueMarker:
			marker.text = "檢視訊號"
		marker.position.x = clampf(marker.position.x, 12.0, maxf(12.0, viewport_size.x - marker.size.x - 12.0))
		marker.position.y = clampf(marker.position.y, 205.0, maxf(205.0, viewport_size.y - marker.size.y - 72.0))

		var bounds := marker.get_global_rect()
		var artwork: Rect2 = marker.artwork_bounds() if marker is ClueMarker else bounds
		marker.visible = _augmented_vision.lens_overlaps(artwork)
		aperture_contact = aperture_contact or marker.visible
		var focused: bool = _augmented_vision.is_aiming_at(bounds)
		marker.mouse_filter = Control.MOUSE_FILTER_STOP if focused else Control.MOUSE_FILTER_IGNORE
		marker.focus_mode = Control.FOCUS_ALL if focused else Control.FOCUS_NONE
		if marker is ClueMarker and marker.visible:
			var distance := bounds.get_center().distance_to(_augmented_vision.lens_mask.center)
			marker.set_caption_focus(1.0 - smoothstep(20.0, _augmented_vision.APERTURE_RADIUS, distance))
		if focused:
			has_visible_clue = true
			if marker is ClueMarker:
				if not action.has("scan_flag"):
					_scan_status.text = "已對準。點一下檢查實物，免費。"
				elif GameManager.get_dialogue_flag(action.scan_flag):
					_scan_status.text = "已讀取。點一下免費回看。"
				elif GameManager.remaining_scans() > 0:
					_scan_status.text = "首次讀取會用掉 1 次，侵蝕 +3。還剩 %d 次。" % GameManager.remaining_scans()
				else:
					_scan_status.text = "本周目已無讀取次數。一般調查仍可繼續。"
			var seen_flag := "located_" + str(action.id)
			if not GameManager.get_dialogue_flag(seen_flag):
				GameManager.set_dialogue_flag(seen_flag)
	_augmented_vision.has_visible_clue = has_visible_clue
	_augmented_vision.set_clue_contact(aperture_contact)

func _setup_background() -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = -10

	var bg_texture := _load_location_background()

	if bg_texture:
		var bg_img := TextureRect.new()
		bg_img.texture = bg_texture
		bg_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg_img.set_anchors_preset(Control.PRESET_FULL_RECT)
		bg_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		canvas.add_child(bg_img)
		_background_texture_rect = bg_img
		_base_background_texture = bg_texture
		_family_memory_background_texture = RuntimeAssetsScript.load_texture(_get_family_memory_background_variant_path())
	else:
		var bg := ColorRect.new()
		bg.color = bg_color
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		canvas.add_child(bg)

	add_child(canvas)

func _load_location_background() -> Texture2D:
	var bg_path := "res://assets/sprites/locations/%s.png" % location_id
	return RuntimeAssetsScript.load_texture(bg_path)

func _get_eagle_eye_background_variant_path() -> String:
	if location_id == "mei_ling_apartment":
		return MEI_LING_EAGLE_EYE_VARIANT
	return "res://assets/sprites/locations/%s_eye_scan_variant.png" % location_id

func _get_family_memory_background_variant_path() -> String:
	if location_id == "mei_ling_apartment":
		return MEI_LING_FAMILY_MEMORY_VARIANT
	return ""

func _load_ui_texture(asset_name: String) -> Texture2D:
	return RuntimeAssetsScript.load_texture("%s/%s.png" % [UI_SPRITE_DIR, asset_name])

func _setup_augmented_vision() -> void:
	var AugmentedVisionScript: GDScript = load("res://scripts/gameplay/augmented_vision.gd")
	_augmented_vision = AugmentedVisionScript.new()
	_augmented_vision.name = "AugmentedVision"
	add_child(_augmented_vision)
	var variant := RuntimeAssetsScript.load_texture(_get_eagle_eye_background_variant_path())
	if variant:
		_lens_background = TextureRect.new()
		_lens_background.texture = variant
		_lens_background.self_modulate.a = 0.065
		_lens_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_lens_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_lens_background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_lens_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_augmented_vision.lens_mask.add_child(_lens_background)
		_augmented_vision.lens_mask.move_child(_lens_background, 0)
	if _augmented_vision.has_signal("eagle_eye_activated"):
		_augmented_vision.eagle_eye_activated.connect(func():
			_set_eagle_eye_background_active(true)
			_set_ap_widget_visible(false)
		)
	if _augmented_vision.has_signal("eagle_eye_deactivated"):
		_augmented_vision.eagle_eye_deactivated.connect(func():
			_set_eagle_eye_background_active(false)
			_set_ap_widget_visible(true)
		)
	_set_eagle_eye_background_active(GameManager.eagle_eye_active)
	_set_ap_widget_visible(not GameManager.eagle_eye_active)

func _set_eagle_eye_background_active(active: bool) -> void:
	if _lens_background:
		_lens_background.visible = active

func _set_ap_widget_visible(is_visible: bool) -> void:
	if _ap_widget:
		_ap_widget.visible = is_visible and GameManager.current_state != GameManager.GameState.DIALOGUE

func _create_generated_panel_style(asset_name: String, fallback_color: Color, border_color: Color, margin: int) -> StyleBox:
	var texture := _load_ui_texture(asset_name)
	if texture:
		var generated_style := StyleBoxTexture.new()
		generated_style.texture = texture
		generated_style.set_texture_margin_all(24)
		generated_style.set_content_margin_all(margin)
		return generated_style

	var flat_style := StyleBoxFlat.new()
	flat_style.bg_color = fallback_color
	flat_style.border_color = border_color
	flat_style.set_border_width_all(2)
	flat_style.set_corner_radius_all(8)
	flat_style.set_content_margin_all(margin)
	return flat_style

func _get_dialogue_frame_scale() -> Vector2:
	# Keep reading height and font size when the viewport becomes narrower.
	return Vector2(minf(get_viewport_rect().size.x / DIALOGUE_FRAME_SOURCE_SIZE.x, 1.0), 1.12)

func _apply_source_rect(control: Control, source_rect: Rect2, frame_scale: Vector2) -> void:
	control.set_anchors_preset(Control.PRESET_TOP_LEFT)
	control.position = source_rect.position * frame_scale
	control.size = source_rect.size * frame_scale

func _setup_ui() -> void:
	var ui_layer := CanvasLayer.new()
	ui_layer.layer = 10
	ui_layer.name = "UILayer"
	add_child(ui_layer)

	_setup_hud(ui_layer)
	_setup_toolbar(ui_layer)
	_setup_dialogue_system(ui_layer)
	var status_layer := CanvasLayer.new()
	status_layer.layer = 52
	add_child(status_layer)
	_status_button = Button.new()
	_status_button.name = "KaiStatusButton"
	_status_button.text = "凱的狀態（C）"
	_status_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_status_button.offset_left = -190
	_status_button.offset_right = -24
	_status_button.offset_top = 130
	_status_button.offset_bottom = 174
	_status_button.pressed.connect(_show_kai_status)
	status_layer.add_child(_status_button)
	_status_notice = Label.new()
	_status_notice.text = "狀態有更新｜C 或「狀態／紀錄」查看"
	_status_notice.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_status_notice.offset_left = 24
	_status_notice.offset_right = -24
	_status_notice.offset_top = 52
	_status_notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_notice.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_notice.add_theme_color_override("font_color", Color("edc66c"))
	_status_notice.add_theme_color_override("font_shadow_color", Color.BLACK)
	_status_notice.add_theme_constant_override("shadow_outline_size", 5)
	_status_notice.visible = false
	status_layer.add_child(_status_notice)
	GameManager.kai_status_changed.connect(func(_message: String): _status_notice_time = 4.0)

	# Update AP display when it changes
	GameManager.action_points_changed.connect(func(remaining: int):
		_update_ap_label(remaining)
	)

func _setup_hud(ui_layer: CanvasLayer) -> void:
	var hud := HBoxContainer.new()
	hud.set_anchors_preset(Control.PRESET_TOP_WIDE)
	hud.offset_bottom = 40
	hud.offset_left = 24
	hud.offset_top = 24
	hud.name = "HUD"

	var info_label := Label.new()
	info_label.text = "第%d章 | %s" % [GameManager.current_chapter, location_name]
	info_label.add_theme_color_override("font_color", Color(0.0, 0.9, 0.9, 0.8))
	info_label.name = "LocationName"
	info_label.add_theme_font_size_override("font_size", 20)
	info_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	info_label.add_theme_constant_override("shadow_offset_x", 2)
	info_label.add_theme_constant_override("shadow_offset_y", 2)
	hud.add_child(info_label)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hud.add_child(spacer)

	ui_layer.add_child(hud)

	_ap_widget = _create_ap_widget()
	_ap_widget.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_ap_widget.offset_left = HUD_ENERGY_BAR_RECT.position.x
	_ap_widget.offset_top = HUD_ENERGY_BAR_RECT.position.y
	_ap_widget.offset_right = HUD_ENERGY_BAR_RECT.position.x + HUD_ENERGY_BAR_RECT.size.x
	_ap_widget.offset_bottom = HUD_ENERGY_BAR_RECT.position.y + HUD_ENERGY_BAR_RECT.size.y
	ui_layer.add_child(_ap_widget)

func _setup_toolbar(ui_layer: CanvasLayer) -> void:
	var toolbar := HBoxContainer.new()
	toolbar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	toolbar.offset_top = -56
	toolbar.alignment = BoxContainer.ALIGNMENT_CENTER
	toolbar.add_theme_constant_override("separation", 20)
	toolbar.name = "Toolbar"

	var toolbar_texture := _load_ui_texture("toolbar_buttons")
	if toolbar_texture:
		var toolbar_backdrop := TextureRect.new()
		toolbar_backdrop.texture = toolbar_texture
		toolbar_backdrop.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		toolbar_backdrop.offset_top = -64
		toolbar_backdrop.offset_bottom = 0
		toolbar_backdrop.stretch_mode = TextureRect.STRETCH_SCALE
		toolbar_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_layer.add_child(toolbar_backdrop)

	if not _get_location_story_actions().is_empty():
		var investigate_btn := _create_toolbar_button("調查", Color(1.0, 0.0, 0.6), Callable(self, "_show_story_actions"))
		toolbar.add_child(investigate_btn)

	var map_btn := _create_toolbar_button("地圖", Color(0.0, 0.9, 0.9), Callable(self, "_show_map"))
	toolbar.add_child(map_btn)

	var eye_btn := _create_toolbar_button("鷹眼", Color(0.9, 0.9, 0.0), Callable(self, "_toggle_eagle_eye"))
	toolbar.add_child(eye_btn)

	var board_btn := _create_toolbar_button("證據板", Color(0.0, 0.9, 0.9), Callable(self, "_open_evidence_board"))
	toolbar.add_child(board_btn)

	if InputManager.is_mobile:
		var hint_btn := _create_toolbar_button("提示", Color(0.5, 0.9, 0.5), Callable(self, "_hint_scan_markers"))
		toolbar.add_child(hint_btn)

	var menu_btn := _create_toolbar_button("選單", Color(0.5, 0.5, 0.5), Callable(self, "_show_pause_menu"))
	menu_btn.name = "PauseButton"
	menu_btn.gui_input.connect(func(event: InputEvent):
		if event is InputEventScreenTouch and event.index == 0:
			menu_btn.accept_event()
			if not event.pressed and not event.canceled and Rect2(Vector2.ZERO, menu_btn.size).has_point(event.position):
				_show_pause_menu()
	)
	toolbar.add_child(menu_btn)

	ui_layer.add_child(toolbar)

func _fit_hud() -> void:
	var width := get_viewport_rect().size.x
	var compact := width < 730
	var toolbar: HBoxContainer = get_node("UILayer/Toolbar")
	toolbar.add_theme_constant_override("separation", 3 if compact else 20)
	for child in toolbar.get_children():
		child.custom_minimum_size.x = 52 if compact else 80
		child.add_theme_font_size_override("font_size", 15 if compact else 16)
		child.size_flags_horizontal = Control.SIZE_EXPAND_FILL if compact and not get_node("UILayer/DialogueSystem").visible else Control.SIZE_FILL
	if compact:
		_ap_widget.custom_minimum_size = Vector2.ZERO
		_ap_widget.offset_left = -width + 12
		_ap_widget.offset_right = -12
		_ap_widget.offset_top = 50
		_ap_widget.offset_bottom = 124
		_ap_label.offset_top = -6
		_ap_label.add_theme_font_size_override("font_size", 15)
		_augmented_vision.energy_bar.offset_left = -width + 12
		_augmented_vision.energy_bar.offset_right = -12
		_augmented_vision.energy_bar.offset_top = 84
		_augmented_vision.energy_bar.offset_bottom = 138
		_augmented_vision.scan_label.offset_right = width - 12
		_augmented_vision.scan_label.offset_top = 52
		_augmented_vision.scan_label.offset_bottom = 80
		_status_notice.offset_top = 130
	else:
		_ap_widget.custom_minimum_size = HUD_ENERGY_BAR_RECT.size
		for widget in [_ap_widget, _augmented_vision.energy_bar]:
			widget.offset_left = HUD_ENERGY_BAR_RECT.position.x
			widget.offset_right = HUD_ENERGY_BAR_RECT.end.x
			widget.offset_top = HUD_ENERGY_BAR_RECT.position.y
			widget.offset_bottom = HUD_ENERGY_BAR_RECT.end.y
		_ap_label.offset_top = 8
		_ap_label.add_theme_font_size_override("font_size", 18)
		_augmented_vision.scan_label.offset_right = minf(420, width - 542)
		_augmented_vision.scan_label.offset_top = 58
		_augmented_vision.scan_label.offset_bottom = 88
		_status_notice.offset_top = 52
	_status_button.text = "凱的狀態" if InputManager.is_mobile else "凱的狀態（C）"
	_status_button.offset_left = -140 if compact else -190
	_status_button.offset_top = 138 if compact else 130
	_status_button.offset_bottom = _status_button.offset_top + 44

func _fit_dialogue_toolbar() -> void:
	if not is_inside_tree() or not is_node_ready():
		return
	var toolbar: HBoxContainer = get_node("UILayer/Toolbar")
	var reading: bool = get_node("UILayer/DialogueSystem").visible
	toolbar.set_anchors_preset(Control.PRESET_TOP_WIDE if reading else Control.PRESET_BOTTOM_WIDE)
	toolbar.offset_top = 12 if reading else -56
	toolbar.offset_bottom = 60 if reading else 0
	toolbar.offset_right = -16 if reading else 0
	toolbar.alignment = BoxContainer.ALIGNMENT_END if reading else BoxContainer.ALIGNMENT_CENTER
	for child in toolbar.get_children():
		child.visible = not reading or child.name == "PauseButton"
	_fit_hud()

func _create_toolbar_button(text: String, color: Color, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(80, 48)
	button.add_theme_color_override("font_color", color)
	button.pressed.connect(callback)
	return button

func _setup_dialogue_system(ui_layer: CanvasLayer) -> void:
	var dialogue_system := Control.new()
	dialogue_system.name = "DialogueSystem"
	dialogue_system.set_anchors_preset(Control.PRESET_FULL_RECT)
	dialogue_system.set_script(load("res://scripts/gameplay/dialogue_system.gd"))
	dialogue_system.pause_button = ui_layer.get_node("Toolbar/PauseButton")
	dialogue_system.add_to_group("dialogue_system")

	var dialogue_frame_scale := _get_dialogue_frame_scale()
	var dialogue_frame_size := DIALOGUE_FRAME_SOURCE_SIZE * dialogue_frame_scale

	var dialogue_frame_root := Control.new()
	dialogue_frame_root.name = "DialogueFrameRoot"
	dialogue_frame_root.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	dialogue_frame_root.offset_left = DIALOGUE_FRAME_OFFSET.x
	dialogue_frame_root.offset_right = DIALOGUE_FRAME_OFFSET.x + dialogue_frame_size.x
	dialogue_frame_root.offset_top = DIALOGUE_FRAME_OFFSET.y - dialogue_frame_size.y
	dialogue_frame_root.offset_bottom = DIALOGUE_FRAME_OFFSET.y
	dialogue_frame_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dialogue_system.add_child(dialogue_frame_root)

	var dialogue_frame_texture := TextureRect.new()
	dialogue_frame_texture.name = "DialogueFrameTexture"
	dialogue_frame_texture.texture = _load_ui_texture("dialogue_panel")
	dialogue_frame_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dialogue_frame_texture.set_anchors_preset(Control.PRESET_FULL_RECT)
	dialogue_frame_texture.stretch_mode = TextureRect.STRETCH_SCALE
	dialogue_frame_texture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dialogue_frame_root.add_child(dialogue_frame_texture)

	var portrait_left := TextureRect.new()
	portrait_left.name = "PortraitLeft"
	_apply_source_rect(portrait_left, DIALOGUE_PORTRAIT_RECT, dialogue_frame_scale)
	portrait_left.custom_minimum_size = DIALOGUE_PORTRAIT_RECT.size * dialogue_frame_scale
	portrait_left.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait_left.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait_left.clip_contents = true
	portrait_left.z_index = 2
	portrait_left.visible = false
	dialogue_frame_root.add_child(portrait_left)

	var name_label := Label.new()
	name_label.name = "NameLabel"
	_apply_source_rect(name_label, DIALOGUE_NAME_RECT, dialogue_frame_scale)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	name_label.z_index = 4
	name_label.add_theme_color_override("font_color", Color(1.0, 0.0, 0.6))
	name_label.add_theme_font_size_override("font_size", 18)
	dialogue_frame_root.add_child(name_label)

	# Dialogue panel content is positioned in the source image's blue frame.
	var dialogue_panel := Control.new()
	dialogue_panel.name = "DialoguePanel"
	_apply_source_rect(dialogue_panel, DIALOGUE_BLUE_CONTENT_RECT, dialogue_frame_scale)
	dialogue_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	dialogue_panel.clip_contents = true

	var vbox := VBoxContainer.new()
	vbox.name = "VBox"
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 4)

	var dialogue_text := RichTextLabel.new()
	dialogue_text.name = "DialogueText"
	dialogue_text.bbcode_enabled = true
	dialogue_text.fit_content = false
	dialogue_text.clip_contents = true
	dialogue_text.scroll_active = false
	dialogue_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dialogue_text.add_theme_color_override("default_color", Color(0.9, 0.9, 0.9))
	dialogue_text.add_theme_font_size_override("normal_font_size", 24 if not InputManager.is_mobile else 20)
	dialogue_text.custom_minimum_size = Vector2(0, 106 if not InputManager.is_mobile else 76)
	vbox.add_child(dialogue_text)

	var choices_container := VBoxContainer.new()
	choices_container.name = "ChoicesContainer"
	choices_container.add_theme_constant_override("separation", 5)
	choices_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choices_container.visible = false
	var choices_scroll := ScrollContainer.new()
	choices_scroll.name = "ChoicesScroll"
	choices_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	choices_scroll.follow_focus = true
	choices_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	choices_scroll.visible = false
	choices_scroll.add_child(choices_container)
	vbox.add_child(choices_scroll)

	var continue_indicator := Label.new()
	continue_indicator.name = "ContinueIndicator"
	continue_indicator.text = "▼"
	continue_indicator.add_theme_color_override("font_color", Color(0.0, 0.9, 0.9, 0.7))
	continue_indicator.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	continue_indicator.visible = false
	vbox.add_child(continue_indicator)

	var dialogue_margin := MarginContainer.new()
	dialogue_margin.name = "DialogueContentMargin"
	dialogue_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	dialogue_margin.add_theme_constant_override("margin_left", 24)
	dialogue_margin.add_theme_constant_override("margin_right", 24)
	dialogue_margin.add_theme_constant_override("margin_top", 0)
	dialogue_margin.add_theme_constant_override("margin_bottom", 0)
	dialogue_margin.add_child(vbox)

	dialogue_panel.add_child(dialogue_margin)
	dialogue_frame_root.add_child(dialogue_panel)

	ui_layer.add_child(dialogue_system)
	ui_layer.move_child(ui_layer.get_node("Toolbar"), -1)
	dialogue_system.visibility_changed.connect(_fit_dialogue_toolbar)
	dialogue_system.player_signal_returned.connect(func(): _trigger_eagle_eye_anomaly({"id": "scan_broken_memory_player"}))

func _update_ap_label(remaining: int) -> void:
	if _ap_label:
		_ap_label.text = "AP: %d/%d" % [remaining, GameManager.max_action_points]
	_update_ap_status_bar(remaining)

func _update_ap_status_bar(remaining: int) -> void:
	if _ap_status_bar:
		_ap_status_bar.set_energy(float(remaining), float(GameManager.max_action_points))

func _create_ap_widget() -> Control:
	var widget := Control.new()
	widget.name = "APWidget"
	widget.custom_minimum_size = HUD_ENERGY_BAR_RECT.size

	_ap_status_bar = SegmentedEnergyBarScript.new()
	_ap_status_bar.name = "APStatusBar"
	_ap_status_bar.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ap_status_bar.stretch_mode = TextureRect.STRETCH_SCALE
	_ap_status_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	widget.add_child(_ap_status_bar)

	_ap_label = Label.new()
	_ap_label.name = "APLabel"
	_ap_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ap_label.offset_left = 24
	_ap_label.offset_right = -32
	_ap_label.offset_top = 8
	_ap_label.offset_bottom = 40
	_ap_label.add_theme_color_override("font_color", Color(0.95, 0.66, 0.05))
	_ap_label.add_theme_font_size_override("font_size", 18)
	_ap_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_ap_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_update_ap_label(GameManager.action_points)
	widget.add_child(_ap_label)
	GameManager.game_state_changed.connect(func(_state: String):
		_set_ap_widget_visible(not GameManager.eagle_eye_active)
	)
	return widget

func _trigger_initial_dialogue() -> void:
	if not SaveManager.pending_dialogue.is_empty():
		var snapshot: Dictionary = SaveManager.pending_dialogue.duplicate(true)
		SaveManager.pending_dialogue.clear()
		await get_tree().process_frame
		get_tree().get_first_node_in_group("dialogue_system").restore_snapshot(snapshot)
		return
	var chapter_data: Dictionary = CaseDataScript.get_chapter_data(GameManager.current_chapter)
	var loc_data: Dictionary = chapter_data.get("locations", {}).get(location_id, {})
	var initial_dialogue: String = loc_data.get("initial_dialogue", "")

	if initial_dialogue != "" and not GameManager.get_dialogue_flag("visited_" + location_id):
		SaveManager.save_checkpoint(location_name + "初次對話")
		GameManager.set_dialogue_flag("visited_" + location_id)
		var dialogue_entries: Array = DialogueDataScript.get_dialogue(initial_dialogue)
		if dialogue_entries.size() > 0:
			await get_tree().process_frame
			var ds := get_tree().get_first_node_in_group("dialogue_system")
			if ds and ds.has_method("start_dialogue"):
				ds.start_dialogue(dialogue_entries)

func _get_location_story_actions() -> Array:
	var chapter_data: Dictionary = CaseDataScript.get_chapter_data(GameManager.current_chapter)
	var loc_data: Dictionary = chapter_data.get("locations", {}).get(location_id, {})
	var actions: Array = loc_data.get("story_actions", [])
	for action in actions:
		if action.has("review_title") and GameManager.is_investigation_review(action):
			action.title = action.review_title
	return actions

func _get_available_story_actions() -> Array:
	return _get_location_story_actions().filter(GameManager.is_story_action_available)

func _create_popup_layer(dim_alpha: float) -> CanvasLayer:
	var popup_layer := CanvasLayer.new()
	popup_layer.layer = 95

	var dimmer := ColorRect.new()
	dimmer.color = Color(0, 0, 0, dim_alpha)
	dimmer.set_anchors_preset(Control.PRESET_FULL_RECT)
	popup_layer.add_child(dimmer)

	return popup_layer

func _create_popup_content(popup_layer: CanvasLayer, min_width: float, border_color: Color, title_text: String, title_color: Color, native_panel := false) -> VBoxContainer:
	var panel := PanelContainer.new()
	var navigation := popup_layer.name in ["LocationMap", "StoryActions"]
	if native_panel:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("0b1523fa")
		style.border_color = border_color
		style.set_border_width_all(1)
		style.border_width_top = 3
		style.set_corner_radius_all(10)
		style.shadow_color = Color(0, 0, 0, 0.42)
		style.shadow_size = 12
		panel.add_theme_stylebox_override("panel", style)
	else:
		panel.add_theme_stylebox_override("panel", _create_generated_panel_style("popup_panel", Color(0.05, 0.05, 0.15, 0.95), border_color, 20))
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 24 if native_panel else 40)
	margin.add_theme_constant_override("margin_right", 24 if native_panel else 40)
	margin.add_theme_constant_override("margin_top", 68 if navigation else (24 if native_panel else 40))
	margin.add_theme_constant_override("margin_bottom", 24 if native_panel else 40)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8 if navigation else 12)

	var title := Label.new()
	title.text = title_text
	title.add_theme_color_override("font_color", title_color)
	title.add_theme_font_size_override("font_size", 22)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(vbox)
	margin.add_child(scroll)
	panel.add_child(margin)
	if navigation:
		# The close control stays reachable even on the longest handoff.
		var header := HBoxContainer.new()
		header.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		header.add_theme_constant_override("separation", 18)
		header.add_child(Control.new())
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		title.clip_text = true
		header.add_child(title)
		var dismiss := _create_popup_button("返回", Color("b8cbd7"), popup_layer.queue_free)
		dismiss.custom_minimum_size = Vector2(80, 50)
		header.add_child(dismiss)
		header.add_child(Control.new())
		panel.add_child(header)
	else:
		vbox.add_child(title)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.add_child(panel)
	popup_layer.add_child(center)
	var fit := func():
		var bounds := center.size - Vector2(40, 36)
		var chrome := 98.0 if navigation else (56.0 if native_panel else 120.0)
		panel.custom_minimum_size = Vector2(minf(maxf(min_width, 480), bounds.x), minf(vbox.get_combined_minimum_size().y + chrome, bounds.y))
	vbox.minimum_size_changed.connect(fit)
	center.resized.connect(fit)
	fit.call()

	return vbox

func _create_popup_button(text: String, color: Color, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.custom_minimum_size = Vector2(0, 48)
	button.add_theme_color_override("font_color", color)
	button.add_theme_color_override("font_hover_color", Color("f6fffb"))
	button.add_theme_font_size_override("font_size", 18)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("142538")
	style.set_corner_radius_all(5)
	style.set_content_margin_all(8)
	button.add_theme_stylebox_override("normal", style)
	var highlighted: StyleBoxFlat = style.duplicate()
	highlighted.bg_color = Color("1d3d50")
	highlighted.border_color = color
	highlighted.set_border_width_all(1)
	button.add_theme_stylebox_override("hover", highlighted)
	button.add_theme_stylebox_override("focus", highlighted)
	button.pressed.connect(callback)
	return button

func _section(vbox: VBoxContainer, heading: String, color := Color("8dc4d0")) -> void:
	var label := Label.new()
	label.text = heading
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", color)
	vbox.add_child(label)

func _chapter_two_section(action: Dictionary) -> String:
	match action.get("dialogue", ""):
		"ch2_branch_direction", "ch2_verify_zhengtek_memo", "ch2_conclude_investigation", "ch2_referral_priority", "ch2_referral_reassigned", "ch2_manual_referral", "ch2_auction_access", "ch2_auction_priority", "ch2_manual_market":
			return "交接與主線"
		"ch2_snake_reply", "ch2_custody_contact", "ch2_family_update", "ch2_ajie_shift", "ch2_chen_offer", "ch2_offline_test", "ch2_ghost_followup":
			return "來電與口信"
	return "物證追問" if action.get("follow_up", false) else "現場調查"

func _show_story_actions(message: String = "") -> void:
	if SceneManager.is_transitioning() or GameManager.current_state != GameManager.GameState.PLAYING:
		return
	var existing := get_node_or_null("StoryActions")
	if existing != null and not existing.is_queued_for_deletion():
		return
	var available := _get_available_story_actions()
	var actions := available.filter(GameManager.can_list_investigation)

	var popup_layer := _create_popup_layer(0.6)
	popup_layer.name = "StoryActions"
	var vbox := _create_popup_content(popup_layer, 606, Color("ce568b"), "調查　" + location_name, Color("ff96b9"), true)
	var branch_hint := GameManager.get_chapter_branch_hint()
	if not branch_hint.is_empty():
		var route_label := Label.new()
		route_label.text = branch_hint
		route_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		route_label.add_theme_font_size_override("font_size", 18)
		vbox.add_child(route_label)
	if not message.is_empty():
		var notice := Label.new()
		notice.text = message
		notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vbox.add_child(notice)

	if available.size() > actions.size():
		var search := _create_popup_button("返回現場，用鷹眼搜尋   ·   觀察免費", Color("8af5e0"), func():
			popup_layer.queue_free()
			if not GameManager.eagle_eye_active:
				_toggle_eagle_eye()
		)
		vbox.add_child(search)
	if GameManager.current_chapter == 1 and GameManager.has_evidence("clinic_eye_warning_log") and GameManager.has_evidence("masked_client_receipt") and not GameManager.get_dialogue_flag("deduced_ch1_three_evidence_gate"):
		vbox.add_child(_create_popup_button("開啟證據板   ·   配對免費", Color("8af5e0"), func():
			popup_layer.queue_free()
			_open_evidence_board()
		))
	if available.is_empty():
		var empty_label := Label.new()
		empty_label.text = "目前沒有新的調查行動"
		empty_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
		empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vbox.add_child(empty_label)
	else:
		var groups := {"可追問": [], "現場調查": [], "鷹眼選讀": [], "免費回看": []}
		if GameManager.current_chapter == 2:
			groups = {"交接與主線": [], "現場調查": [], "來電與口信": [], "物證追問": [], "鷹眼選讀": [], "免費回看": []}
		for action in actions:
			if GameManager.is_investigation_review(action):
				groups["免費回看"].append(action)
			elif action.has("scan_flag"):
				groups["鷹眼選讀"].append(action)
			elif GameManager.current_chapter == 2:
				groups[_chapter_two_section(action)].append(action)
			elif action.get("follow_up", false):
				groups["可追問"].append(action)
			else:
				groups["現場調查"].append(action)
		for heading in groups:
			if groups[heading].is_empty():
				continue
			var color := Color("f4cb83") if heading in ["可追問", "鷹眼選讀", "交接與主線", "物證追問"] else Color("8af5e0")
			if heading == "免費回看":
				color = Color("bacbdb")
			_section(vbox, "%s   ·   %d" % [heading, groups[heading].size()], color)
			for action_data: Dictionary in groups[heading]:
				var title := str(action_data.get("title", "調查"))
				if action_data.has("scan_flag") and not GameManager.get_dialogue_flag(action_data.scan_flag):
					title += "（能量 %d／侵蝕 +3）" % int(action_data.scan_cost)
				vbox.add_child(_create_popup_button(title, color, func():
					popup_layer.queue_free()
					_request_story_action(action_data)
				))

	var journal_btn := _create_popup_button("查看已保存的鷹眼紀錄", Color("edc66c"), func():
		popup_layer.queue_free()
		_show_scan_journal()
	)
	vbox.add_child(journal_btn)
	var close_btn := _create_popup_button("取消", Color(0.5, 0.5, 0.5), Callable(popup_layer, "queue_free"))
	vbox.add_child(close_btn)

	add_child(popup_layer)

func _hint_scan_markers() -> void:
	if GameManager.current_state != GameManager.GameState.PLAYING or SceneManager.is_transitioning():
		return
	var shown := false
	for marker in _scan_markers:
		if not marker.visible:
			continue
		shown = true
		var tween := marker.create_tween()
		tween.tween_property(marker, "modulate", Color("edc66c"), 0.25)
		tween.tween_property(marker, "modulate", Color.WHITE, 0.25)
	if not shown:
		_show_story_actions("開啟鷹眼，移動鏡片搜索現場。已找到的物件可從調查清單再次檢視。")

func _show_scan_journal() -> void:
	if GameManager.current_state != GameManager.GameState.PLAYING or SceneManager.is_transitioning() or get_node_or_null("ScanJournal") != null:
		return
	if GameManager.eagle_eye_active:
		_augmented_vision._deactivate()
	var journal := _create_popup_layer(0.75)
	journal.name = "ScanJournal"
	var content := _create_popup_content(journal, 560.0, Color("66cbb9"), "鷹眼紀錄｜回看不耗能", Color("66cbb9"))
	var status := Label.new()
	status.add_theme_font_size_override("font_size", 20)
	status.text = "侵蝕 %d/100・%s\n整個案件的掃描額度共用，休整只補行動力。首次掃描 +3；深入讀取另加 18。" % [GameManager.get_eye_erosion(), GameManager.get_erosion_stage()]
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(status)
	var records := GameManager.get_saved_scene_scans()
	for record in records:
		var action: Dictionary = record.action
		if action.has("scan_preview"):
			content.add_child(ClueMarker.make_preview(action.scan_visual, 96))
		var reading := Label.new()
		reading.text = "第%d章・%s\n%s\n%s" % [record.chapter, record.location, action.get("record_title", action.title), action.scan_summary]
		reading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		reading.add_theme_font_size_override("font_size", 20)
		content.add_child(reading)
		if action.get("scan_visual") == "bar_receipt":
			content.add_child(_create_popup_button("翻看收據", Color("66cbb9"), func():
				journal.queue_free()
				_show_receipt_inspection(action, true)
			))
		content.add_child(HSeparator.new())
	if records.is_empty():
		var empty := Label.new()
		empty.text = "還沒有掃描紀錄。先移動鷹眼找到物件，再確認讀取。"
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		content.add_child(empty)
	content.add_child(_create_popup_button("返回調查", Color("66cbb9"), func():
		journal.queue_free()
		_show_story_actions()
	))
	add_child(journal)

func _request_story_action(action_data: Dictionary) -> void:
	if GameManager.current_state != GameManager.GameState.PLAYING or SceneManager.is_transitioning() or get_tree().get_first_node_in_group("reading_panel") != null or action_data not in _get_available_story_actions():
		return
	if action_data.get("scan_visual") == "bar_receipt":
		GameManager.set_dialogue_flag("guide_seen_receipt_focus")
		_show_receipt_inspection(action_data)
		return
	if action_data.has("scan_flag") and not GameManager.get_dialogue_flag(action_data.scan_flag):
		var guide = TutorialScript.new()
		guide.scan_action = action_data.duplicate(true)
		guide.expanded = true
		add_child(guide)
		return
	_run_story_action(action_data)

func _show_receipt_inspection(action: Dictionary, journal_only := false) -> void:
	var panel = ReceiptInspection.instantiate()
	panel.action = action
	panel.journal_only = journal_only
	add_child(panel)

func _run_story_action(action_data: Dictionary) -> void:
	if _begin_story_action(action_data):
		_finish_story_action(action_data)

func _begin_story_action(action_data: Dictionary) -> bool:
	if GameManager.current_state != GameManager.GameState.PLAYING or action_data not in _get_available_story_actions():
		return false
	var scan_flag: String = action_data.get("scan_flag", "")
	if not scan_flag.is_empty() and not GameManager.get_dialogue_flag(scan_flag):
		var was_active := GameManager.eagle_eye_active
		if not GameManager.perform_eagle_eye_scan(float(action_data.get("scan_cost", 20.0)), str(action_data.get("title", "一般掃描"))):
			_show_story_actions("鷹眼能量不足。本周目的額度已用完。可改查紙本、詢問人物，或免費回看已讀紀錄。")
			return false
		if was_active and not GameManager.eagle_eye_active:
			_augmented_vision._deactivate()
		GameManager.set_dialogue_flag(scan_flag)
		_augmented_vision.trigger_glitch_pulse(false)
	else:
		SaveManager.save_checkpoint(str(action_data.get("title", "調查")))
	return true

func _finish_story_action(action_data: Dictionary) -> void:
	var flag: String = action_data.get("set_flag", "")
	if flag != "":
		GameManager.set_dialogue_flag(flag)

	var flags: Array = action_data.get("set_flags", [])
	for flag_id in flags:
		GameManager.set_dialogue_flag(str(flag_id))

	var evidence: String = action_data.get("give_evidence", "")
	if evidence != "":
		GameManager.collect_evidence(evidence, action_data.get("title", ""))

	var dialogue_id: String = ""
	if action_data.get("use_calculated_ending", false):
		dialogue_id = GameManager.calculate_ending()
	else:
		dialogue_id = action_data.get("dialogue", "")
	if dialogue_id == "":
		return

	# The player has stopped sweeping the scene to examine the object.
	if GameManager.eagle_eye_active and ClueMarker.VISUALS.has(action_data.get("scan_visual", "")):
		_augmented_vision._deactivate()
	if action_data.get("id") != "scan_broken_memory_player":
		_trigger_eagle_eye_anomaly(action_data)

	var dialogue_entries: Array = DialogueDataScript.get_dialogue(dialogue_id)
	if dialogue_entries.is_empty():
		return
	if action_data.get("show_ending_requirements", false):
		var status_entries: Array = [{"speaker": "narrator", "text": "目前侵蝕 %d/100・%s。休整不會恢復失去的記憶；這份狀態將隨最後決定保存，影響凱的結局。" % [GameManager.get_eye_erosion(), GameManager.get_erosion_stage()]}]
		var ending_titles := {"ending_a_justice": "正義之光", "ending_b_grey_deal": "灰色交易", "ending_c_memory_rebirth": "記憶重生"}
		for ending_id in ending_titles:
			var missing := GameManager.get_ending_requirements(ending_id)
			var status_text: String = ending_titles[ending_id] + "："
			if ending_id == "ending_a_justice" and GameManager.is_public_ending_closed():
				status_text += missing[0] + "。"
			else:
				status_text += "已準備就緒。" if missing.is_empty() else "尚需" + "、".join(missing) + "。"
			status_entries.append({"speaker": "narrator", "text": status_text})
		status_entries.append_array(dialogue_entries)
		dialogue_entries = status_entries

	var ds := get_tree().get_first_node_in_group("dialogue_system")
	if ds and ds.has_method("start_dialogue"):
		if action_data.get("use_calculated_ending", false):
			AudioManager.play_ending_music(dialogue_id)
		var ending_id := dialogue_id if action_data.get("use_calculated_ending", false) else ""
		ds.start_dialogue(dialogue_entries, ending_id, action_data.get("story_cg", ""))

func _trigger_eagle_eye_anomaly(action_data: Dictionary) -> void:
	var action_id: String = action_data.get("id", "")
	if not EAGLE_EYE_ANOMALY_ACTIONS.has(action_id):
		return
	if action_data.has("review_after_flag") and GameManager.is_investigation_review(action_data):
		return
	if action_id == "review_family_memory_clip":
		_show_family_memory_variant()
		_play_optional_sfx(FAMILY_MEMORY_FRAGMENT_SFX)
	elif action_id == "scan_broken_memory_player":
		_play_optional_sfx(BROKEN_PLAYER_SCAN_SFX)
	if _augmented_vision and _augmented_vision.has_method("trigger_glitch_pulse"):
		_augmented_vision.trigger_glitch_pulse(str(action_data.get("scan_flag", "")).is_empty())

func _play_optional_sfx(path: String) -> void:
	if AudioManager and AudioManager.has_method("play_optional_sfx"):
		AudioManager.play_optional_sfx(path)

func _show_family_memory_variant() -> void:
	if not _background_texture_rect or not _family_memory_background_texture:
		return
	_background_texture_rect.texture = _family_memory_background_texture
	var tween := create_tween()
	tween.tween_interval(3.2)
	tween.tween_callback(func():
		if not _background_texture_rect:
			return
		_background_texture_rect.texture = _base_background_texture
	)

func _pending_follow_ups(location: Dictionary) -> PackedStringArray:
	var titles := PackedStringArray()
	for action in location.get("story_actions", []):
		if action.get("follow_up", false) and GameManager.is_story_action_available(action) and GameManager.can_list_investigation(action):
			titles.append(action.title)
	return titles

func _show_map(message: String = "") -> void:
	if SceneManager.is_transitioning() or GameManager.current_state != GameManager.GameState.PLAYING:
		return
	if get_node_or_null("LocationMap") != null:
		return
	var chapter_data: Dictionary = CaseDataScript.get_chapter_data(GameManager.current_chapter)
	var current_loc: Dictionary = chapter_data.get("locations", {}).get(location_id, {})
	var connections: Array = current_loc.get("connections", [])

	var popup_layer := _create_popup_layer(0.6)
	popup_layer.name = "LocationMap"
	var vbox := _create_popup_content(popup_layer, 606, Color("379795"), "地圖　" + location_name, Color("8af5e0"), true)
	TutorialScript.add_context_hint(vbox, "map", "選擇自己想查的地點；每次移動消耗 1 行動力。行動力不足可以休整。先去哪裡由你決定。")
	var ap_label := Label.new()
	ap_label.text = "行動力 %d / %d｜移動消耗 1 點\n休整只補行動力。本周目還可掃描 %d 次。" % [GameManager.action_points, GameManager.max_action_points, GameManager.remaining_scans()]
	if GameManager.current_chapter in [1, 2]:
		var hint := GameManager.get_chapter_branch_hint()
		if not hint.is_empty():
			ap_label.text += "\n" + hint
	if GameManager.current_chapter == 2 and GameManager.get_dialogue_flag("ghost_identity_resolved") and not GameManager.get_dialogue_flag("ghost_followup_resolved"):
		ap_label.text += "\n回下水道處理幽靈的離線約定。" if GameManager.get_dialogue_flag("ghost_trace_verified") else "\n幽靈的約定還沒處理。到下水道比對兩筆時間，再回撥。"
	ap_label.add_theme_font_size_override("font_size", 16)
	ap_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(ap_label)
	if not message.is_empty():
		var status_label := Label.new()
		status_label.text = message
		status_label.add_theme_color_override("font_color", Color(1.0, 0.6, 0.3))
		vbox.add_child(status_label)

	var first_destination := vbox.get_child_count()
	for conn_id in connections:
		var target_location_id := str(conn_id)
		var loc: Dictionary = chapter_data.get("locations", {}).get(target_location_id, {})
		if loc.is_empty():
			continue
		if not GameManager.meets_story_conditions(loc):
			var locked := Label.new()
			var reason := "先完成相關調查"
			if loc.has("requires_chapter_route") and GameManager.current_chapter == 2:
				reason = "另一窗口已交接，今晚停止收件" if GameManager.get_dialogue_flag("ch2_branch_complete") else "回比特風暴網咖換方向"
			elif loc.has("locked_hint"):
				reason = loc.locked_hint
			elif loc.has("requires_evidence"):
				reason = "先取得「%s」" % str(EvidenceData.get_evidence(loc.requires_evidence).get("name", "相關證據"))
			elif loc.get("requires_flag", "") == "hao_ran_rescued":
				reason = "先救出浩然"
			locked.text = "%s｜尚未開放：%s" % [loc.get("name", target_location_id), reason]
			locked.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			vbox.add_child(locked)
			continue

		var btn := _create_popup_button(str(loc.get("name", target_location_id)), Color(0.0, 0.9, 0.9), _travel_from_map.bind(target_location_id, popup_layer))
		btn.disabled = GameManager.action_points < 1
		btn.add_theme_color_override("font_hover_color", Color(1.0, 0.0, 0.6))
		vbox.add_child(btn)
		var prompts := _pending_follow_ups(loc)
		if not prompts.is_empty():
			var follow_up := Label.new()
			follow_up.text = "可追問　" + "、".join(prompts)
			follow_up.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			follow_up.add_theme_font_size_override("font_size", 16)
			follow_up.add_theme_color_override("font_color", Color("edc66c"))
			vbox.add_child(follow_up)
		var scan_count := 0
		for action in loc.get("story_actions", []):
			if action.has("scan_flag") and GameManager.is_story_action_available(action) and not GameManager.get_dialogue_flag(action.scan_flag):
				scan_count += 1
		if scan_count > 0:
			var scan_note := Label.new()
			scan_note.text = "鷹眼調查 %d 處未掃描（部分需先取得線索）" % scan_count if GameManager.remaining_scans() > 0 else "本周目額度已用完，仍可進行一般調查。"
			scan_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			scan_note.add_theme_font_size_override("font_size", 16)
			scan_note.add_theme_color_override("font_color", Color("66cbb9"))
			vbox.add_child(scan_note)

	var rest_btn := _create_popup_button("休整（補滿行動力）", Color(0.5, 0.9, 0.6), _rest_from_map.bind(popup_layer))
	rest_btn.disabled = GameManager.action_points >= GameManager.max_action_points
	vbox.add_child(rest_btn)
	if GameManager.can_advance_chapter():
		var next_chapter: Dictionary = CaseDataScript.get_chapter_data(GameManager.current_chapter + 1)
		var chapter_btn := _create_popup_button("前往下一章：%s" % str(next_chapter.get("title", "")), Color(1.0, 0.8, 0.3), _advance_chapter_from_map.bind(popup_layer))
		var handoff := Label.new()
		handoff.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		handoff.text = "隨案帶入下一章：%d 件證據、%d 筆現場掃描。已讀內容可免費回看。" % [GameManager.collected_evidence.size(), GameManager.get_saved_scene_scans().size()]
		if GameManager.current_chapter == 1:
			handoff.text += "\n離開後無法回來追問或重做本章推理。"
			if GameManager.remaining_scans() > 0:
				handoff.text += "未讀卡仍可花費能量補讀。"
			else:
				handoff.text += "鷹眼額度已用完，換章後不會補充。"
			if GameManager.has_evidence("black_market_entry_hint") and (GameManager.remaining_scans() > 0 or GameManager.get_dialogue_flag("card_read_black_market_entry_hint")):
				handoff.text += "\n「記憶黑市入口提示」的追問在第二章。"
			if GameManager.get_first_question().is_empty():
				handoff.text += "\n筆記最後一行還空著。可在工作室留一句想問浩然的話。"
			else:
				handoff.text += "\n留給浩然「%s」可在工作室改寫。" % GameManager.get_first_question()
		elif GameManager.current_chapter == 2:
			handoff.text += "\n進入總部後，無法再回來追問。鷹眼剩 %d 次，換章不補充。" % GameManager.remaining_scans()
			if GameManager.decisions.ch2_evidence_channel == "independent":
				handoff.text += "\n文件由你保管，沒有趙明署名，公開舉報已關閉。"
		for target in chapter_data.locations:
			var location: Dictionary = chapter_data.locations[target]
			# Direct destinations already show their open leads under the travel button.
			if target in connections or not GameManager.meets_story_conditions(location):
				continue
			var pending := _pending_follow_ups(location)
			if not pending.is_empty():
				var where := "這裡還能" if target == location_id else "換章前可回" + str(location.name)
				handoff.text += "\n%s　%s" % [where, "、".join(pending)]
		vbox.add_child(handoff)
		vbox.add_child(chapter_btn)
		if GameManager.current_chapter == 2:
			vbox.move_child(chapter_btn, first_destination)
			vbox.move_child(handoff, first_destination + 1)

	var close_btn := _create_popup_button("取消", Color(0.5, 0.5, 0.5), Callable(popup_layer, "queue_free"))
	vbox.add_child(close_btn)

	add_child(popup_layer)

func _travel_from_map(target_location_id: String, popup_layer: CanvasLayer) -> void:
	if not is_instance_valid(popup_layer) or popup_layer.is_queued_for_deletion() or SceneManager.is_transitioning():
		return
	popup_layer.queue_free()
	if not SceneManager.transition_failed.is_connected(_on_map_transition_failed):
		SceneManager.transition_failed.connect(_on_map_transition_failed, CONNECT_ONE_SHOT)
	SceneManager.travel_to_location(target_location_id)

func _rest_from_map(popup_layer: CanvasLayer) -> void:
	if not is_instance_valid(popup_layer) or popup_layer.is_queued_for_deletion() or SceneManager.is_transitioning():
		return
	if GameManager.eagle_eye_active:
		_augmented_vision._deactivate()
	if not GameManager.rest():
		return
	popup_layer.queue_free()
	await get_tree().process_frame
	_show_map("休整完成，可以繼續調查。")

func _advance_chapter_from_map(popup_layer: CanvasLayer) -> void:
	if not is_instance_valid(popup_layer) or popup_layer.is_queued_for_deletion() or SceneManager.is_transitioning():
		return
	if not GameManager.can_advance_chapter():
		return
	popup_layer.queue_free()
	if not SceneManager.transition_failed.is_connected(_on_map_transition_failed):
		SceneManager.transition_failed.connect(_on_map_transition_failed, CONNECT_ONE_SHOT)
	GameManager.advance_chapter()

func _on_map_transition_failed(_scene_name: String) -> void:
	await get_tree().process_frame
	_show_map("轉場未完成，行動力與調查進度已保留。")

func _toggle_eagle_eye() -> void:
	if _augmented_vision and _augmented_vision.has_method("toggle"):
		_augmented_vision.toggle()
	else:
		if GameManager.eagle_eye_active:
			GameManager.deactivate_eagle_eye()
		else:
			GameManager.activate_eagle_eye()

func _open_evidence_board() -> void:
	if SceneManager.is_transitioning() or GameManager.current_state != GameManager.GameState.PLAYING:
		return
	var EvidenceBoardScript: GDScript = load("res://scripts/gameplay/evidence_board.gd")
	var board: Control = EvidenceBoardScript.new()
	board.set_anchors_preset(Control.PRESET_FULL_RECT)
	var canvas := CanvasLayer.new()
	canvas.layer = 80
	canvas.name = "EvidenceBoardLayer"

	# Build board UI structure
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.03, 0.08, 1.0)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)

	var scroll := ScrollContainer.new()
	scroll.name = "Scroll"
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 16
	scroll.offset_right = -16
	scroll.offset_top = 112
	scroll.offset_bottom = -76
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	var board_container := Control.new()
	board_container.name = "BoardContainer"
	board_container.mouse_filter = Control.MOUSE_FILTER_PASS
	board_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var cards_layer := Control.new()
	cards_layer.name = "CardsLayer"
	cards_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	cards_layer.mouse_filter = Control.MOUSE_FILTER_PASS
	board_container.add_child(cards_layer)
	scroll.add_child(board_container)

	var ui_container := Control.new()
	ui_container.name = "UI"
	ui_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var help := Label.new()
	help.text = "證據板｜選兩張卡核對，再按同一張取消。配對不限次數、不扣分。"
	help.set_anchors_preset(Control.PRESET_TOP_WIDE)
	help.offset_left = 20
	help.offset_right = -160
	help.offset_top = 12
	help.add_theme_font_size_override("font_size", 16)
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ui_container.add_child(help)
	var pair_hint := Button.new()
	pair_hint.name = "PairHint"
	pair_hint.text = "配對提示"
	pair_hint.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	pair_hint.offset_left = -148
	pair_hint.offset_right = -20
	pair_hint.offset_top = 6
	pair_hint.offset_bottom = 50
	pair_hint.add_theme_color_override("font_color", Color("ffcf75"))
	ui_container.add_child(pair_hint)
	var feedback := RichTextLabel.new()
	feedback.name = "Feedback"
	feedback.set_anchors_preset(Control.PRESET_TOP_WIDE)
	feedback.offset_left = 20
	feedback.offset_right = -20
	feedback.offset_top = 54
	feedback.offset_bottom = 110
	feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	feedback.add_theme_font_size_override("normal_font_size", 16)
	feedback.add_theme_color_override("default_color", Color(0.7, 0.95, 0.9))
	ui_container.add_child(feedback)
	var progress_text := Label.new()
	progress_text.name = "ProgressText"
	progress_text.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	progress_text.offset_left = 20
	progress_text.offset_right = -20
	progress_text.offset_top = -70
	progress_text.offset_bottom = -44
	ui_container.add_child(progress_text)
	var progress := ProgressBar.new()
	progress.name = "ProgressBar"
	progress.show_percentage = false
	progress.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	progress.offset_left = 20
	progress.offset_right = -300
	progress.offset_top = -38
	progress.offset_bottom = -20
	ui_container.add_child(progress)

	var close_btn := Button.new()
	var archive_btn := Button.new()
	archive_btn.text = "證據庫"
	archive_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	archive_btn.offset_left = -285
	archive_btn.offset_right = -177
	archive_btn.offset_top = -62
	archive_btn.offset_bottom = -16
	archive_btn.pressed.connect(_open_archive)
	ui_container.add_child(archive_btn)
	close_btn.name = "CloseButton"
	close_btn.text = "關閉證據板"
	close_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	close_btn.offset_left = -168
	close_btn.offset_right = -16
	close_btn.offset_top = -62
	close_btn.offset_bottom = -16
	close_btn.custom_minimum_size = Vector2(150, 44)
	close_btn.add_theme_color_override("font_color", Color(0.9, 0.3, 0.3))
	ui_container.add_child(close_btn)
	var fit_board := func():
		var compact := board.size.x < 690
		help.text = "證據板｜免費配對" if compact else "證據板｜選兩張卡核對，再按同一張取消。配對不限次數、不扣分。"
		var feedback_bottom := 164 if compact else 110
		feedback.offset_bottom = feedback_bottom
		scroll.offset_top = feedback_bottom + 2
		scroll.offset_bottom = -102 if compact else -76
		progress_text.offset_top = -98 if compact else -70
		progress_text.offset_bottom = -72 if compact else -44
		progress.visible = not compact
	board.resized.connect(fit_board)

	board.add_child(bg)
	board.add_child(scroll)
	board.add_child(ui_container)
	canvas.add_child(board)
	add_child(canvas)
	fit_board.call()

	board.board_closed.connect(func(): canvas.queue_free())
	board.open()
	if TutorialScript.needs_hint("evidence"):
		if not GameManager.get_dialogue_flag("eye_ajie_receipt_scanned") and GameManager.evidence_connections.is_empty():
			board._set_feedback("先看證據內容，再選兩份核對。連線成功不等於證明某人有罪，也不需要完成所有配對才能繼續。")
		GameManager.set_dialogue_flag("guide_seen_evidence")

func _can_open_kai_status() -> bool:
	if SceneManager.is_transitioning() or GameManager.current_state not in [GameManager.GameState.PLAYING, GameManager.GameState.DIALOGUE] or get_tree().get_first_node_in_group("reading_panel") != null:
		return false
	for panel in ["StoryActions", "LocationMap", "PauseMenu", "ScanJournal"]:
		if get_node_or_null(panel) != null:
			return false
	return true

func _show_kai_status() -> void:
	if not _can_open_kai_status():
		return
	var notebook = load("res://scripts/ui/case_notebook.gd").new()
	notebook.initial_tab = 3
	add_child(notebook)

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	var board_layer := get_node_or_null("EvidenceBoardLayer")
	if board_layer and GameManager.current_state == GameManager.GameState.EVIDENCE_BOARD and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		board_layer.get_child(0).close()
		return
	if GameManager.current_state != GameManager.GameState.PLAYING or not _can_open_kai_status():
		return
	if event.is_action_pressed("open_evidence_board"):
		get_viewport().set_input_as_handled()
		_open_evidence_board()
	elif event.is_action_pressed("open_inventory"):
		get_viewport().set_input_as_handled()
		_open_archive()

func _open_archive() -> void:
	if get_tree().get_first_node_in_group("reading_panel") != null:
		return
	var notebook = preload("res://scripts/ui/case_notebook.gd").new()
	notebook.initial_tab = 4
	add_child(notebook)

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_C and _can_open_kai_status():
		get_viewport().set_input_as_handled()
		_show_kai_status()

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel") or event.is_echo() or SceneManager.is_transitioning():
		return
	var menu := get_node_or_null("PauseMenu")
	if menu and get_tree().get_first_node_in_group("save_slots") == null:
		get_viewport().set_input_as_handled()
		_close_pause_menu(menu)
		return
	if get_tree().get_first_node_in_group("reading_panel") != null:
		return
	for panel_name in ["StoryActions", "LocationMap", "ScanJournal"]:
		var panel := get_node_or_null(panel_name)
		if panel:
			get_viewport().set_input_as_handled()
			panel.queue_free()
			return
	if GameManager.current_state in [GameManager.GameState.PLAYING, GameManager.GameState.DIALOGUE]:
		get_viewport().set_input_as_handled()
		_show_pause_menu()

func _close_pause_menu(menu: CanvasLayer) -> void:
	if menu.is_queued_for_deletion():
		return
	menu.remove_from_group("reading_panel")
	menu.set_meta("closed", true)
	GameManager.set_state(int(menu.get_meta("previous_state")))
	if menu.has_meta("previous_focus"):
		var previous_focus: Control = menu.get_meta("previous_focus").get_ref()
		if previous_focus and previous_focus.is_visible_in_tree():
			previous_focus.grab_focus()
	menu.queue_free()

func _show_pause_menu() -> void:
	if SceneManager.is_transitioning() or get_tree().get_first_node_in_group("reading_panel") != null or get_node_or_null("PauseMenu") != null:
		return
	if GameManager.current_state not in [GameManager.GameState.PLAYING, GameManager.GameState.DIALOGUE]:
		return
	var previous_state := GameManager.current_state
	var popup_layer := _create_popup_layer(0.85)
	popup_layer.name = "PauseMenu"
	popup_layer.set_meta("previous_state", previous_state)
	var focus_owner := get_viewport().gui_get_focus_owner()
	if focus_owner:
		popup_layer.set_meta("previous_focus", weakref(focus_owner))
	popup_layer.tree_exiting.connect(func():
		if not popup_layer.get_meta("closed", false):
			GameManager.set_state(previous_state)
	)
	popup_layer.add_to_group("reading_panel")
	var vbox := _create_popup_content(popup_layer, 660.0, Color("66cbb9"), "暫停 · NEON MEMORIES", Color("66cbb9"), true)
	var resume := _create_popup_button("繼續遊戲（Esc）", Color("66cbb9"), func(): _close_pause_menu(popup_layer))
	vbox.add_child(resume)
	TutorialScript.add_context_hint(vbox, "save", "三格手動存檔，覆寫前會確認。對話中存檔會從目前這頁繼續；自動檔另存調查開始前。")
	vbox.add_child(_create_popup_button("存檔", Color("66cbb9"), func():
		_close_pause_menu(popup_layer)
		var slots = load("res://scripts/ui/save_slots.gd").new()
		slots.saving = true
		add_child(slots)
	))
	vbox.add_child(_create_popup_button("讀取存檔", Color("66cbb9"), func():
		_close_pause_menu(popup_layer)
		add_child(load("res://scripts/ui/save_slots.gd").new())
	))
	vbox.add_child(_create_popup_button("凱的狀態", Color("66cbb9"), func():
		_close_pause_menu(popup_layer)
		var notebook = load("res://scripts/ui/case_notebook.gd").new()
		notebook.initial_tab = 3
		add_child(notebook)
	))
	vbox.add_child(_create_popup_button("案件摘要／對話回看／閱讀設定", Color("66cbb9"), func():
		_close_pause_menu(popup_layer)
		add_child(load("res://scripts/ui/case_notebook.gd").new())
	))
	var tutorial_btn := _create_popup_button("新手教學", Color("66cbb9"), func():
		_close_pause_menu(popup_layer)
		var existing := get_tree().get_first_node_in_group("tutorial")
		if existing:
			existing._open()
		else:
			var guide = TutorialScript.new()
			guide.expanded = true
			add_child(guide)
	)
	tutorial_btn.disabled = previous_state != GameManager.GameState.PLAYING
	vbox.add_child(tutorial_btn)
	vbox.add_child(load("res://scripts/ui/audio_settings.gd").new())
	vbox.add_child(_create_popup_button("回到主選單", Color("edc66c"), func():
		var confirm := ConfirmationDialog.new()
		confirm.title = "回到主選單"
		confirm.dialog_text = "未存檔的進度將不會保留。要回到主選單嗎？"
		confirm.ok_button_text = "回到主選單"
		confirm.cancel_button_text = "留在遊戲"
		confirm.confirmed.connect(func():
			_close_pause_menu(popup_layer)
			SceneManager.transition_failed.connect(_on_pause_transition_failed, CONNECT_ONE_SHOT)
			SceneManager.change_scene("main_menu")
		)
		confirm.canceled.connect(confirm.queue_free)
		popup_layer.add_child(confirm)
		confirm.popup_centered(Vector2i(380, 180))
	))
	vbox.move_child(vbox.get_child(vbox.get_child_count() - 1), 4)
	add_child(popup_layer)
	GameManager.set_state(GameManager.GameState.PAUSED)
	resume.grab_focus()

func _on_pause_transition_failed(_scene_name: String) -> void:
	await get_tree().process_frame
	_show_pause_menu()

extends CanvasLayer

const RuntimeAssetsScript = preload("res://scripts/core/runtime_assets.gd")
## AugmentedVision (Eagle Eye) - Toggleable enhanced vision mode.
## Builds its own runtime UI so every location can mount it safely.

signal aim_changed
signal eagle_eye_activated
signal eagle_eye_deactivated
signal energy_changed(energy: float, max_energy: float)

const EAGLE_EYE_OVERLAY_PATH := "res://assets/sprites/ui/eagle_eye_scan_overlay_ch1.png"
const EAGLE_EYE_RETICLE_PATH := "res://assets/sprites/ui/eagle_eye_focus_reticle_ch1.png"
const EAGLE_EYE_GLITCH_NOISE_PATH := "res://assets/sprites/ui/eagle_eye_glitch_noise_ch1.png"
const EAGLE_EYE_ACTIVATION_CUTIN_PATH := "res://assets/sprites/cg/eagle_eye_activation_cutin_ch1.png"
const EAGLE_EYE_GLITCH_STING_SFX := "res://assets/audio/sfx/eagle_eye_glitch_sting.ogg"
const SegmentedEnergyBarScript: GDScript = preload("res://scripts/ui/segmented_energy_bar.gd")
const EAGLE_EYE_ENERGY_BAR_RECT := Rect2(-536.0, 20.0, 512.0, 96.0)

var overlay: ColorRect = null
var generated_overlay: TextureRect = null
var generated_reticle: TextureRect = null
var glitch_noise: TextureRect = null
var activation_cutin: TextureRect = null
var energy_bar: Control = null
var energy_bar_texture: SegmentedEnergyBarScript = null
var toggle_button: Button = null
var scan_label: Label = null
var focus_reticle: ColorRect = null

var _shader_material: ShaderMaterial = null
var _overlay_tween: Tween = null
var _reticle_position: Vector2 = Vector2.ZERO
var _pointer_position := Vector2.ZERO
var _reticle_scan_timer: float = 0.0
var _last_focused_hotspot: Node = null
var has_visible_clue := false
var _focus_amount := 0.0
var _search_phase := 0.0

const SCAN_OVERLAY_OPACITY := 0.07
const EAGLE_EYE_RETICLE_SIZE := Vector2(192, 192)
const EAGLE_EYE_LENS_RADIUS := 84.0
const APERTURE_RADIUS := 44.0
const EAGLE_EYE_RETICLE_SCAN_RADIUS := 72.0

# One stencil clips the scan treatment, transient effects and clue artwork together.
class LensMask extends Control:
	var center := Vector2.ZERO

	func _draw() -> void:
		draw_circle(center, EAGLE_EYE_LENS_RADIUS, Color.WHITE, true, -1.0, true)

class LensRim extends Node2D:
	var contacting := false:
		set(value):
			if contacting != value:
				contacting = value
				if value:
					warmth = 1.0
	var warmth := 0.0:
		set(value):
			if warmth != value:
				warmth = value
				queue_redraw()

	func _draw() -> void:
		var blend := smoothstep(0.0, 1.0, warmth)
		var rim_color := Color(0.66, 0.85, 0.85, 0.54).lerp(Color("#ffc56c"), blend)
		draw_arc(Vector2.ZERO, EAGLE_EYE_LENS_RADIUS - 1.0, 0.0, TAU, 112, rim_color, lerpf(1.2, 2.0, blend), true)
		draw_arc(Vector2.ZERO, APERTURE_RADIUS, 0.0, TAU, 80, Color(0.68, 0.91, 0.89, 0.60), 1.0, true)

var lens_mask := LensMask.new()
var _rim := LensRim.new()
var clue_material := ShaderMaterial.new()

func _ready() -> void:
	layer = 50
	clue_material.shader = preload("res://assets/shaders/eagle_eye_aperture.gdshader")
	clue_material.set_shader_parameter("aperture_radius", APERTURE_RADIUS)
	get_viewport().size_changed.connect(_update_aperture_viewport)
	_update_aperture_viewport()
	lens_mask.name = "ScanLens"
	lens_mask.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lens_mask.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	lens_mask.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(lens_mask)
	_ensure_runtime_nodes()
	lens_mask.add_child(_rim)
	_rim.z_index = 1
	_setup_shader_fallback()
	_setup_generated_overlay()
	_update_energy_bar()
	if GameManager.eagle_eye_active:
		_set_reticle_target(get_viewport().get_mouse_position())
		if generated_reticle:
			generated_reticle.modulate.a = 0.9
	_set_overlay_visible(GameManager.eagle_eye_active)

func _ensure_runtime_nodes() -> void:
	_ensure_overlay_nodes()
	_ensure_reticle_nodes()
	_ensure_activation_cutin()
	_ensure_energy_bar()
	_ensure_status_controls()

func _ensure_overlay_nodes() -> void:
	if overlay == null:
		overlay = ColorRect.new()
		overlay.name = "Overlay"
		overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
		overlay.color = Color(0.55, 0.72, 0.73, 0.025)
		overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		overlay.visible = false
		lens_mask.add_child(overlay)

	if generated_overlay == null:
		generated_overlay = TextureRect.new()
		generated_overlay.name = "GeneratedOverlay"
		generated_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
		generated_overlay.stretch_mode = TextureRect.STRETCH_SCALE
		generated_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		generated_overlay.modulate = Color(1, 1, 1, SCAN_OVERLAY_OPACITY)
		generated_overlay.visible = false
		lens_mask.add_child(generated_overlay)

	if glitch_noise == null:
		glitch_noise = TextureRect.new()
		glitch_noise.name = "GlitchNoise"
		glitch_noise.set_anchors_preset(Control.PRESET_FULL_RECT)
		glitch_noise.stretch_mode = TextureRect.STRETCH_SCALE
		glitch_noise.mouse_filter = Control.MOUSE_FILTER_IGNORE
		glitch_noise.modulate = Color(1, 1, 1, 0.0)
		glitch_noise.visible = false
		lens_mask.add_child(glitch_noise)

func _ensure_reticle_nodes() -> void:
	if generated_reticle == null:
		generated_reticle = TextureRect.new()
		generated_reticle.name = "GeneratedFocusReticle"
		generated_reticle.set_anchors_preset(Control.PRESET_TOP_LEFT)
		generated_reticle.custom_minimum_size = EAGLE_EYE_RETICLE_SIZE
		generated_reticle.pivot_offset = EAGLE_EYE_RETICLE_SIZE * 0.5
		generated_reticle.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		generated_reticle.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		generated_reticle.mouse_filter = Control.MOUSE_FILTER_IGNORE
		generated_reticle.modulate = Color(1, 1, 1, 0.0)
		generated_reticle.visible = false
		lens_mask.add_child(generated_reticle)

	if focus_reticle == null:
		focus_reticle = ColorRect.new()
		focus_reticle.name = "FallbackFocusReticle"
		focus_reticle.color = Color(0.0, 0.95, 0.95, 0.16)
		focus_reticle.custom_minimum_size = Vector2(180, 2)
		focus_reticle.pivot_offset = focus_reticle.custom_minimum_size * 0.5
		focus_reticle.set_anchors_preset(Control.PRESET_TOP_LEFT)
		focus_reticle.mouse_filter = Control.MOUSE_FILTER_IGNORE
		focus_reticle.visible = false
		lens_mask.add_child(focus_reticle)

func _ensure_activation_cutin() -> void:
	if activation_cutin == null:
		activation_cutin = TextureRect.new()
		activation_cutin.name = "ActivationCutin"
		activation_cutin.set_anchors_preset(Control.PRESET_FULL_RECT)
		activation_cutin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		activation_cutin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		activation_cutin.modulate = Color(1, 1, 1, 0.0)
		activation_cutin.visible = false
		lens_mask.add_child(activation_cutin)

func _ensure_energy_bar() -> void:
	if energy_bar == null:
		energy_bar = Control.new()
		energy_bar.name = "EnergyBar"
		energy_bar.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		energy_bar.offset_left = EAGLE_EYE_ENERGY_BAR_RECT.position.x
		energy_bar.offset_top = EAGLE_EYE_ENERGY_BAR_RECT.position.y
		energy_bar.offset_right = EAGLE_EYE_ENERGY_BAR_RECT.position.x + EAGLE_EYE_ENERGY_BAR_RECT.size.x
		energy_bar.offset_bottom = EAGLE_EYE_ENERGY_BAR_RECT.position.y + EAGLE_EYE_ENERGY_BAR_RECT.size.y
		energy_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		energy_bar.visible = false
		add_child(energy_bar)
		_build_energy_texture_widget()

func _ensure_status_controls() -> void:
	if scan_label == null:
		scan_label = Label.new()
		scan_label.name = "ScanLabel"
		scan_label.text = "[ EAGLE EYE ACTIVE ]"
		scan_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
		scan_label.offset_left = 24
		scan_label.offset_top = 58
		scan_label.offset_right = 420
		scan_label.offset_bottom = 88
		scan_label.add_theme_color_override("font_color", Color(0.0, 0.95, 0.95, 0.9))
		scan_label.add_theme_font_size_override("font_size", 14)
		scan_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		scan_label.visible = false
		add_child(scan_label)

	if toggle_button == null:
		toggle_button = Button.new()
		toggle_button.name = "ToggleButton"
		toggle_button.text = "鷹眼"
		toggle_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		toggle_button.offset_left = -116
		toggle_button.offset_right = -24
		toggle_button.offset_top = 120
		toggle_button.offset_bottom = 164
		toggle_button.visible = InputManager.is_mobile
		toggle_button.pressed.connect(toggle)
		add_child(toggle_button)
		GameManager.game_state_changed.connect(func(state: String):
			toggle_button.visible = InputManager.is_mobile and state == "playing"
			energy_bar.visible = state != "dialogue" and GameManager.eagle_eye_active
		)

func _build_energy_texture_widget() -> void:
	if energy_bar == null:
		return

	energy_bar_texture = SegmentedEnergyBarScript.new()
	energy_bar_texture.name = "TechEnergyTexture"
	energy_bar_texture.spectrum_enabled = true
	energy_bar_texture.set_anchors_preset(Control.PRESET_FULL_RECT)
	energy_bar_texture.stretch_mode = TextureRect.STRETCH_SCALE
	energy_bar_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	energy_bar_texture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	energy_bar_texture.set_energy(GameManager.eagle_eye_energy, GameManager.eagle_eye_max_energy)
	energy_bar.add_child(energy_bar_texture)

func _setup_shader_fallback() -> void:
	if overlay == null:
		return

	var shader := load("res://assets/shaders/scanline.gdshader") as Shader
	if shader:
		_shader_material = ShaderMaterial.new()
		_shader_material.shader = shader
		overlay.material = _shader_material

func _setup_generated_overlay() -> void:
	if generated_overlay == null:
		return

	var texture := RuntimeAssetsScript.load_texture(EAGLE_EYE_OVERLAY_PATH)
	if texture:
		generated_overlay.texture = texture
	var reticle_texture := RuntimeAssetsScript.load_texture(EAGLE_EYE_RETICLE_PATH)
	if reticle_texture:
		generated_reticle.texture = reticle_texture
	var glitch_texture := RuntimeAssetsScript.load_texture(EAGLE_EYE_GLITCH_NOISE_PATH)
	if glitch_texture:
		glitch_noise.texture = glitch_texture
	var cutin_texture := RuntimeAssetsScript.load_texture(EAGLE_EYE_ACTIVATION_CUTIN_PATH)
	if cutin_texture:
		activation_cutin.texture = cutin_texture

func _process(delta: float) -> void:
	if GameManager.current_state == GameManager.GameState.PAUSED or get_tree().get_first_node_in_group("reading_panel") != null:
		return
	if GameManager.eagle_eye_active:
		_scan_hotspots_under_reticle(delta)
		if GameManager.current_state == GameManager.GameState.PLAYING:
			_advance_reticle(delta)
			if not _rim.contacting:
				_rim.warmth = move_toward(_rim.warmth, 0.0, delta / 0.16)
			_animate_reticle(delta)

	_update_energy_bar()

func _animate_reticle(delta: float) -> void:
	# Contract only the artwork. The lens stencil and hit radius stay fixed.
	_focus_amount = move_toward(_focus_amount, 1.0 if has_visible_clue else 0.0, delta * 3.5)
	var focus := smoothstep(0.0, 1.0, _focus_amount)
	_search_phase = fmod(_search_phase + delta * (1.0 - focus), 12.0)
	var angle := TAU * _search_phase / 12.0
	var radius_scale := lerpf(0.98 + 0.02 * sin(angle * 3.0), 0.80, focus)
	var ring: Control = generated_reticle if generated_reticle.texture else focus_reticle
	ring.rotation = angle
	ring.scale = Vector2.ONE * radius_scale

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_eagle_eye"):
		toggle()

func _input(event: InputEvent) -> void:
	if not GameManager.eagle_eye_active or GameManager.current_state != GameManager.GameState.PLAYING:
		return

	if event is InputEventMouseMotion:
		_set_reticle_target(event.position, true)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_set_reticle_target(event.position)
	elif event is InputEventScreenDrag:
		_set_reticle_target(event.position, true)
	elif event is InputEventScreenTouch and event.pressed:
		_set_reticle_target(event.position)

func toggle() -> void:
	if get_tree().get_first_node_in_group("reading_panel") != null:
		return
	if GameManager.eagle_eye_active:
		_deactivate()
	else:
		_activate()

func _activate() -> void:
	if GameManager.activate_eagle_eye():
		_cancel_overlay_transition()
		_set_reticle_target(get_viewport().get_mouse_position())
		_set_overlay_visible(true)
		scan_label.text = "[ EAGLE EYE ACTIVE ]"

		overlay.modulate.a = 0.0
		if generated_overlay:
			generated_overlay.modulate.a = 0.0
		_overlay_tween = create_tween()
		_overlay_tween.tween_property(overlay, "modulate:a", 1.0, 0.3)
		if generated_overlay and generated_overlay.texture:
			_overlay_tween.parallel().tween_property(generated_overlay, "modulate:a", SCAN_OVERLAY_OPACITY, 0.3)
		if generated_reticle and generated_reticle.texture:
			_overlay_tween.parallel().tween_property(generated_reticle, "modulate:a", 0.9, 0.3)
		_play_activation_cutin()

		eagle_eye_activated.emit()

func _deactivate() -> void:
	GameManager.deactivate_eagle_eye()
	has_visible_clue = false
	set_clue_contact(false)
	_rim.warmth = 0.0
	_focus_amount = 0.0
	_cancel_overlay_transition()
	_last_focused_hotspot = null

	_overlay_tween = create_tween()
	_overlay_tween.tween_property(overlay, "modulate:a", 0.0, 0.2)
	if generated_overlay:
		_overlay_tween.parallel().tween_property(generated_overlay, "modulate:a", 0.0, 0.2)
	if generated_reticle:
		_overlay_tween.parallel().tween_property(generated_reticle, "modulate:a", 0.0, 0.2)
	if glitch_noise:
		_overlay_tween.parallel().tween_property(glitch_noise, "modulate:a", 0.0, 0.2)
	_overlay_tween.tween_callback(func():
		if not GameManager.eagle_eye_active:
			_set_overlay_visible(false)
	)

	eagle_eye_deactivated.emit()

func _cancel_overlay_transition() -> void:
	if _overlay_tween and _overlay_tween.is_valid():
		_overlay_tween.kill()
	_overlay_tween = null

func _set_overlay_visible(is_visible: bool) -> void:
	lens_mask.visible = is_visible
	if overlay:
		overlay.visible = is_visible
	if generated_overlay:
		generated_overlay.visible = is_visible and generated_overlay.texture != null
	if generated_reticle:
		generated_reticle.visible = is_visible and generated_reticle.texture != null
	if focus_reticle:
		focus_reticle.visible = is_visible and (not generated_reticle or generated_reticle.texture == null)
	if glitch_noise:
		glitch_noise.visible = false
	if activation_cutin:
		activation_cutin.visible = false
	if scan_label:
		scan_label.visible = is_visible
	if energy_bar:
		energy_bar.visible = is_visible and GameManager.current_state != GameManager.GameState.DIALOGUE
	if is_visible:
		_apply_reticle_position(_reticle_position)

func trigger_glitch_pulse(play_sound: bool = true) -> void:
	var was_active := GameManager.eagle_eye_active
	if play_sound and AudioManager and AudioManager.has_method("play_optional_sfx"):
		AudioManager.play_optional_sfx(EAGLE_EYE_GLITCH_STING_SFX)
	_set_overlay_visible(true)
	if scan_label:
		scan_label.text = "[ ECHO SIGNATURE DESYNC ]"
	if generated_overlay and generated_overlay.texture:
		generated_overlay.modulate.a = maxf(generated_overlay.modulate.a, SCAN_OVERLAY_OPACITY)
	if generated_reticle and generated_reticle.texture:
		generated_reticle.modulate.a = maxf(generated_reticle.modulate.a, 0.9)

	if not glitch_noise or glitch_noise.texture == null:
		if not was_active:
			var fallback_tween := create_tween()
			fallback_tween.tween_interval(0.35)
			fallback_tween.tween_callback(func():
				if not GameManager.eagle_eye_active:
					_set_overlay_visible(false)
			)
		return

	glitch_noise.visible = true
	glitch_noise.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(glitch_noise, "modulate:a", 0.58, 0.08)
	tween.tween_property(glitch_noise, "modulate:a", 0.16, 0.14)
	tween.tween_property(glitch_noise, "modulate:a", 0.42, 0.08)
	tween.tween_property(glitch_noise, "modulate:a", 0.0, 0.18)
	tween.tween_callback(func():
		if scan_label:
			scan_label.text = "[ EAGLE EYE ACTIVE ]"
		if not GameManager.eagle_eye_active:
			_set_overlay_visible(false)
	)

func _play_activation_cutin() -> void:
	if not activation_cutin or activation_cutin.texture == null:
		return
	activation_cutin.visible = true
	activation_cutin.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(activation_cutin, "modulate:a", 0.68, 0.08)
	tween.tween_property(activation_cutin, "modulate:a", 0.0, 0.22)
	tween.tween_callback(func():
		if activation_cutin:
			activation_cutin.visible = false
	)

func _set_reticle_target(screen_position: Vector2, follow_motion := false) -> void:
	var following := _pointer_position != _reticle_position
	_pointer_position = screen_position.clamp(Vector2.ZERO, get_viewport().get_visible_rect().size)
	if follow_motion and (_rim.contacting or following):
		return
	_move_reticle(_pointer_position)

func _advance_reticle(delta: float) -> void:
	if _pointer_position == _reticle_position:
		return
	var distance := _reticle_position.distance_to(_pointer_position)
	var step := distance * (1.0 - exp(-28.0 * delta))
	if _rim.contacting:
		# Keep a fast flick from skipping the entire visible slice in one frame.
		step = minf(step, 470.0 * delta)
	_move_reticle(_reticle_position.move_toward(_pointer_position, distance if distance < 0.25 else step))

func _move_reticle(point: Vector2) -> void:
	_reticle_position = point
	_apply_reticle_position(_reticle_position)
	aim_changed.emit()

func _apply_reticle_position(screen_position: Vector2) -> void:
	lens_mask.center = screen_position
	clue_material.set_shader_parameter("lens_center", screen_position)
	_rim.position = screen_position
	lens_mask.queue_redraw()
	if generated_reticle:
		generated_reticle.offset_left = screen_position.x - EAGLE_EYE_RETICLE_SIZE.x * 0.5
		generated_reticle.offset_right = screen_position.x + EAGLE_EYE_RETICLE_SIZE.x * 0.5
		generated_reticle.offset_top = screen_position.y - EAGLE_EYE_RETICLE_SIZE.y * 0.5
		generated_reticle.offset_bottom = screen_position.y + EAGLE_EYE_RETICLE_SIZE.y * 0.5
	if focus_reticle:
		focus_reticle.offset_left = screen_position.x - 90
		focus_reticle.offset_right = screen_position.x + 90
		focus_reticle.offset_top = screen_position.y - 1
		focus_reticle.offset_bottom = screen_position.y + 1

func is_aiming_at(target: Rect2) -> bool:
	return target.get_center().distance_squared_to(_reticle_position) <= APERTURE_RADIUS * APERTURE_RADIUS

func lens_overlaps(target: Rect2) -> bool:
	var nearest := _reticle_position.clamp(target.position, target.end)
	return nearest.distance_squared_to(_reticle_position) < APERTURE_RADIUS * APERTURE_RADIUS

func set_clue_contact(contacting: bool) -> void:
	_rim.contacting = contacting

func _update_aperture_viewport() -> void:
	clue_material.set_shader_parameter("viewport_size", get_viewport().get_visible_rect().size)

func _scan_hotspots_under_reticle(delta: float) -> void:
	_reticle_scan_timer += delta
	if _reticle_scan_timer < 0.18:
		return
	_reticle_scan_timer = 0.0

	var closest_hotspot: Node = null
	var closest_distance := EAGLE_EYE_RETICLE_SCAN_RADIUS
	for hotspot in get_tree().get_nodes_in_group("hotspots"):
		if not (hotspot is Node2D):
			continue
		if not (hotspot as Node2D).visible:
			continue
		var hotspot_screen_pos := (hotspot as Node2D).get_global_transform_with_canvas().origin
		var distance := hotspot_screen_pos.distance_to(_reticle_position)
		if distance <= closest_distance:
			closest_distance = distance
			closest_hotspot = hotspot

	if closest_hotspot != null and closest_hotspot != _last_focused_hotspot:
		_last_focused_hotspot = closest_hotspot
		_pulse_scanned_hotspot(closest_hotspot)

func _pulse_scanned_hotspot(hotspot: Node) -> void:
	var sprite := hotspot.get_node_or_null("Sprite2D") as Sprite2D
	if sprite == null:
		return
	var tween := sprite.create_tween()
	tween.tween_property(sprite, "modulate", Color(0.0, 0.95, 0.95, 1.0), 0.08)
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.22)

func _update_energy_bar() -> void:
	if scan_label and GameManager.eagle_eye_active:
		scan_label.text = "本周目剩 %d 次掃描｜侵蝕 %d/100・%s" % [GameManager.remaining_scans(), GameManager.get_eye_erosion(), GameManager.get_erosion_stage()]
	if energy_bar_texture:
		energy_changed.emit(GameManager.eagle_eye_energy, GameManager.eagle_eye_max_energy)
		energy_bar_texture.set_energy(GameManager.eagle_eye_energy, GameManager.eagle_eye_max_energy)

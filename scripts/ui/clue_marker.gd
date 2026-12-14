extends Button
## A physical clue and a nearby caption, with a touch target larger than the artwork.

const VISUALS := {
	"bar_receipt": ["abyss_receipt_scan", "檢視收據", Vector2(50, 24)],
	"broken_memory_player": ["broken_memory_player", "檢視播放器", Vector2(74, 58)],
	"east_grid_cabinet": ["east_grid_cabinet", "檢視配電箱", Vector2(60, 80)],
	"unsent_cache_cartridge": ["unsent_cache_cartridge", "檢視備份匣", Vector2(76, 68)],
	"market_quote_docket": ["market_quote_docket", "檢視報價單", Vector2(73, 70)],
	"warehouse_service_plate": ["warehouse_service_plate", "檢視銘牌", Vector2(86, 66)],
	"dispatch_time_roller": ["dispatch_time_roller", "檢視滾輪", Vector2(78, 72)],
	"referral_routing_stub": ["referral_routing_stub", "檢視叫號紙", Vector2(68, 72)],
	"auction_dispatch_seal": ["auction_dispatch_seal", "檢視封條", Vector2(72, 76)],
	"withdrawal_carbon_copy": ["withdrawal_carbon_copy", "檢視回執", Vector2(71, 80)],
}
const RuntimeAssetsScript = preload("res://scripts/core/runtime_assets.gd")

var _caption := Label.new()
var _prop := TextureRect.new()

static func get_clue_texture(id: String) -> Texture2D:
	if not VISUALS.has(id):
		return null
	return RuntimeAssetsScript.load_texture("res://assets/sprites/items/%s.png" % VISUALS[id][0])

static func make_preview(id: String, height: float) -> TextureRect:
	var picture := TextureRect.new()
	picture.name = "CluePreview"
	picture.custom_minimum_size.y = height
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.texture = get_clue_texture(id)
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return picture

func _ready() -> void:
	var visual: Array = VISUALS[get_meta("action").scan_visual]
	var prop_size: Vector2 = visual[2]
	custom_minimum_size = Vector2(96, maxf(prop_size.y + 18, 56))
	flat = true
	tooltip_text = ""
	for state in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())
	accessibility_name = visual[1]
	_prop.texture = get_clue_texture(get_meta("action").scan_visual)
	_prop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_prop.size = prop_size
	_prop.position = (custom_minimum_size - prop_size) * 0.5
	_prop.pivot_offset = _prop.size * 0.5
	if visual[0] == "abyss_receipt_scan":
		_prop.rotation_degrees = -10
	else:
		_prop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_prop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_prop)
	_caption.text = visual[1]
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.size.x = custom_minimum_size.x
	_caption.position.y = _prop.position.y + prop_size.y + 2
	_caption.add_theme_color_override("font_color", Color("b4fff1"))
	_caption.add_theme_constant_override("outline_size", 5)
	_caption.add_theme_color_override("font_outline_color", Color("0b1520"))
	_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_caption)

func set_caption_focus(amount: float) -> void:
	_caption.modulate.a = amount

func set_aperture_material(aperture: ShaderMaterial) -> void:
	_prop.material = aperture

func artwork_bounds() -> Rect2:
	var extent := _prop.size
	if _prop.texture and _prop.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED:
		var texture_size := _prop.texture.get_size()
		extent = texture_size * minf(extent.x / texture_size.x, extent.y / texture_size.y)
	return _prop.get_global_transform() * Rect2((_prop.size - extent) * 0.5, extent)

extends Control
## Aligned qualitative intervals. The case establishes partial overlap, not exact timestamps.

const RuntimeAssetsScript = preload("res://scripts/core/runtime_assets.gd")
var cabinet := RuntimeAssetsScript.load_texture("res://assets/sprites/items/east_grid_cabinet.png")

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func _draw() -> void:
	var font := get_theme_default_font()
	var ink := Color("cef0ea")
	var mint := Color("70d7c2")
	var amber := Color("efbe72")
	draw_rect(Rect2(Vector2.ZERO, size), Color("0a1824"))
	draw_rect(Rect2(Vector2.ZERO, size), Color("47767b"), false, 2)
	var pad := 14.0
	var art_width := 0.0
	if size.x > 460.0 and cabinet:
		var art_size := cabinet.get_size() * minf((size.y - 2 * pad) / cabinet.get_height(), size.x * 0.18 / cabinet.get_width())
		draw_texture_rect(cabinet, Rect2(Vector2(pad, (size.y - art_size.y) * 0.5), art_size), false)
		art_width = art_size.x + pad
	var left := pad + art_width
	var width := size.x - left - pad
	var font_size := clampi(roundi(size.y * 0.13), 14, 22)
	draw_string(font, Vector2(left, font_size + 8), "配電箱紀錄比對　／　相對時間示意", HORIZONTAL_ALIGNMENT_LEFT, width, font_size, ink)
	var plot_left := left + font_size * 4.7
	var plot_width := size.x - pad - plot_left
	var h := maxf(8, size.y * 0.085)
	var y1 := size.y * 0.50
	var y2 := size.y * 0.78
	var start := plot_left + plot_width * 0.08
	var stop := plot_left + plot_width * 0.57
	for y in [y1, y2]:
		draw_line(Vector2(plot_left, y), Vector2(size.x - pad, y), Color("405460"), 2)
	draw_string(font, Vector2(left, y1 + font_size * 0.32), "市電停電", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, mint)
	draw_string(font, Vector2(left, y2 + font_size * 0.32), "監控缺畫", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, amber)
	draw_rect(Rect2(start, y1-h/2, stop-start, h), mint)
	draw_rect(Rect2(start, y2-h/2, plot_left+plot_width*0.91-start, h), amber)
	draw_dashed_line(Vector2(stop, y1-h), Vector2(stop, y2+h), ink, 1.5, 4)

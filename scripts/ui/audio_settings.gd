extends VBoxContainer
## Shared sliders: perceptual travel, precise keyboard steps, short gain ramps.

func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 14)
	_add_volume("背景音樂", AudioManager.bgm_volume, AudioManager.set_bgm_volume)
	_add_volume("音效與環境聲", AudioManager.sfx_volume, AudioManager.set_sfx_volume)

func _add_volume(title: String, gain: float, setter: Callable) -> void:
	var caption := Label.new()
	caption.add_theme_font_size_override("font_size", 20)
	add_child(caption)
	var slider := HSlider.new()
	slider.name = "MusicVolume" if title == "背景音樂" else "EffectsVolume"
	slider.max_value = 1.0
	slider.step = 0.001
	slider.value = sqrt(gain)
	slider.custom_minimum_size.y = 40
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	caption.text = "%s  ·  %.1f%%" % [title, slider.value * 100]
	slider.value_changed.connect(func(value: float):
		caption.text = "%s  ·  %.1f%%" % [title, value * 100]
		setter.call(value * value, true)
	)
	add_child(slider)

extends VBoxContainer

func _ready() -> void:
	for slider: LabelledSlider in get_children():
		var bus_name = slider.get_meta("AudioSlider")
		if not bus_name:
			continue
		var function_map = {
			"Music" : Audio.set_music_volume,
			"SFX" : Audio.set_sfx_volume,
			"UI" : Audio.set_ui_volume
		}
		var audio_func = function_map.get(bus_name)
		if audio_func:
			slider.slider_ui.value_changed.connect(audio_func)

		slider.slider_ui.value = Audio.get_volume(bus_name)

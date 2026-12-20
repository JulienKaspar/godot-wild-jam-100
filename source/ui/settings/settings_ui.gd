extends Control

@onready var audio_sliders_ui := %AudioSliders_VBox

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for slider: LabelledSlider in audio_sliders_ui.get_children():
		var slider_name = slider.get_meta("AudioSlider")
		if not slider_name:
			continue
		var function_map = {
			"Music" : Audio.set_music_volume,
			"SFX" : Audio.set_sfx_volume,
			"UI" : Audio.set_ui_volume
		}
		var audio_func = function_map.get(slider_name)
		if audio_func:
			slider.slider_ui.value_changed.connect(audio_func)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

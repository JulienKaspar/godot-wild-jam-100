extends Control

@onready var audio_sliders_ui := %AudioSliders_VBox
@onready var submenu_butts := %Submenus_HBox

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var all_butts: Array[Control]
	all_butts.assign(submenu_butts.get_children())
	for submenu_but: CuteButt in all_butts:
		submenu_but.pressed.connect(toggle_butt_group.bind(all_butts, submenu_but))
	all_butts[0].press()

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

func toggle_butt_group(all_butts: Array[Control], butt: Control):
	for other_butt in all_butts:
		var tween = create_tween()
		var offset = 0
		if butt == other_butt:
			offset = 100
		else:
			other_butt.button_pressed = false
		tween.tween_property(other_butt, "offset_transform_position:y", offset, 0.1)\
			.set_trans(Tween.TRANS_CUBIC)\
			.set_ease(Tween.EASE_OUT)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

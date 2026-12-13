extends Node2D

@onready var control: Control = $Control

func _ready() -> void:
	Audio.setup_ui_audio(control)
	Audio.start_music_player()
	pass

func _on_button_pressed() -> void:
	Audio.cue_music_track(Audio.MUSIC_TRACKS.LOOP_CALM_1)

func _on_button_2_pressed() -> void:
	Audio.cue_music_track(Audio.MUSIC_TRACKS.LOOP_CALM_2)

func _on_button_3_pressed() -> void:
	Audio.pause_menu_dim(true)

func _on_button_4_pressed() -> void:
	Audio.pause_menu_dim(false)

func _on_button_5_pressed() -> void:
	Audio.stop_music_player()

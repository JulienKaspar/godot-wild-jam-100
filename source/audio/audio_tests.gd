extends Node2D

@onready var audio: Node = $Audio
@onready var control: Control = $Control

func _ready() -> void:
	audio.setup_ui_audio(control)

func _on_button_pressed() -> void:
	audio.play_music(audio.music_track_day)

func _on_button_2_pressed() -> void:
	audio.play_music(audio.music_track_night)

func _on_button_3_pressed() -> void:
	audio.pause_menu_dim(true)

func _on_button_4_pressed() -> void:
	audio.pause_menu_dim(false)

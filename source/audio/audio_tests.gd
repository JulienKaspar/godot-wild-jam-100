extends Node2D

@onready var control: Control = $Control

func _ready() -> void:
	pass
	
#func _process(delta: float) -> void:
#	Audio.update_music()
	

func _on_button_pressed() -> void:
	Audio.cue_music_track(Audio.MUSIC_TRACKS.LOOP_MENU_MAIN)

func _on_button_2_pressed() -> void:
	Audio.cue_music_track(Audio.MUSIC_TRACKS.LOOP_NEUTRAL)

func _on_button_3_pressed() -> void:
	Audio.pause_menu_dim(true)

func _on_button_4_pressed() -> void:
	Audio.pause_menu_dim(false)

func _on_button_5_pressed() -> void:
	Audio.play_emote(Audio.EMOTE_SOUNDS.REACT_CROWD_GASP, control.global_position)

func _on_button_6_pressed() -> void:
	Audio.play_sfx(Audio.SFX_SOUNDS.SLAP, control.global_position)

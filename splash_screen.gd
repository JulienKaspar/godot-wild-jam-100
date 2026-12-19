extends Control

var main_menu:= preload("res://source/ui/main_menu/main_menu.tscn")

@export var sprite_2D:ImportableSprite2D

func _ready() -> void:
	splash_screen_animation()
	
func splash_screen_animation():
	await get_tree().create_timer(0.5).timeout
	sprite_2D.play("godot_logo_anim_splash_screen")
	await sprite_2D.animation_finished
	await get_tree().create_timer(1.0).timeout
	get_tree().change_scene_to_packed(main_menu)

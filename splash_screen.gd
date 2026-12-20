extends Control

@export var sprite_2D:ImportableSprite2D

func _ready() -> void:
	Game.go_main_menu()
	splash_screen_animation()
	
func splash_screen_animation():
	show()
	await get_tree().create_timer(0.5).timeout
	sprite_2D.play("godot_logo_anim_splash_screen")
	await sprite_2D.animation_finished
	await get_tree().create_timer(0.85).timeout
	hide()

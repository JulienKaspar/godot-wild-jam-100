extends ColorRect

class_name FailureMenu

@onready var but_retry: TextureButton = %Retry
@onready var but_quit: TextureButton = %Quit

func _ready():
	but_retry.pressed.connect(Game.switch_scene.bind("res://source/main/main.tscn"))
	but_quit.pressed.connect(Game.quit)
	EventBus.pressed_escape.connect(toggle)

func toggle():
	visible = not visible
	Audio.pause_menu_dim(visible)

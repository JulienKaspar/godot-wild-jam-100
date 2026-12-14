extends ColorRect

@onready var but_retry: TextureButton = %Retry
@onready var but_quit: TextureButton = %Quit

func _ready():
	but_retry.pressed.connect(Game.switch_scene.bind("res://source/main/main.tscn"))
	but_quit.pressed.connect(Game.quit)
	EventBus.pressed_escape.connect(pause_unpause)

func pause_unpause():
	if visible:
		visible = false
		Audio.pause_menu_dim(false)
	else:
		visible = true
		Audio.pause_menu_dim(true)

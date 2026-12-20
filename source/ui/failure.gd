extends ColorRect

class_name FailureMenu

@onready var but_retry: TextureButton = %Retry
@onready var but_quit: TextureButton = %Quit

func _ready():
	but_retry.pressed.connect(Game.start_game)
	but_quit.pressed.connect(Game.go_main_menu)
	if OS.has_feature("editor"):
		# Let devs continue after fail
		EventBus.pressed_escape.connect(toggle)

func toggle():
	visible = not visible

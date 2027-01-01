extends ColorRect

class_name FailureMenu

@onready var but_retry: TextureButton = %Retry
@onready var but_quit: TextureButton = %Quit
@onready var message_ui: RichTextLabel = %EndGameMessage
@onready var win_ui: Control = %Win
@onready var meek_gustave: Sprite2D = %MeekGustave
@onready var mid_gustave: Sprite2D = %MidGustave
@onready var great_gustave: Sprite2D = %GreatGustave
@onready var epic_gustave: Sprite2D = %EpicGustave


func _ready():
	but_retry.pressed.connect(Game.start_game)
	but_quit.pressed.connect(Game.go_main_menu)
	if OS.has_feature("editor"):
		# Let devs continue after fail
		EventBus.pressed_escape.connect(toggle)

	update_end_screen()

func update_end_screen():
	if not (Game.level and Game.level.planets):
		return
	
	for child in win_ui.get_children():
		child.hide()
	
	var num_planets:int = Game.level.planets.get_children().size()
	var msg := ""
	match num_planets:
		1, 2, 3, 4, 5:
			msg = "{num} planets joined your ball. A meek performance."
			meek_gustave.show()
		5, 6, 7, 8, 9:
			msg = "{num} guests had a good time. Almost a crowd."
			mid_gustave.show()
		18:
			msg = "All {num} guests somehow participated. A star system for others to envy."
			epic_gustave.show()
		_:
			msg = "{num} guests revelled in her majesty's glorious warmth! What an illustrious celebration!"
			great_gustave.show()
	message_ui.text = msg.format({"num": num_planets})

func toggle():
	update_end_screen()
	visible = not visible
	if visible:
		EventBus.request_grab_release.emit()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("escape") and OS.has_feature("editor"):
		toggle()

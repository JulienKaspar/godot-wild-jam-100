class_name PauseMenu
extends Control

@onready var button_container = %Buttons
@onready var help_menu: HelpMenu = %HelpMenu

func button_click(button: Control):
	match button.name:
		"Resume":
			resume()
		"Retry":
			Game.start_game()
		"HelpBut":
			help_menu.set_enabled(true)
		"MainMenuBut":
			Game.go_main_menu()

func _ready():
	for butt in button_container.get_children():
		butt.pressed.connect(button_click.bind(butt))

func resume():
	visible = false
	Game.set_paused(false)

func toggle():
	if Game.game_state == Game.GameState.GAME_OVER and not visible:
		return
	visible = not visible
	Game.set_paused(visible)
	if visible:
		EventBus.request_grab_release.emit()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("escape") and not event.is_echo() and Game.game_state != Game.GameState.GAME_OVER:
		toggle()
		get_viewport().set_input_as_handled()

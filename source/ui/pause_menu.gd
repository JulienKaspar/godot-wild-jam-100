class_name PauseMenu
extends Control

@onready var retry_but = %Retry
@onready var help_but = %HelpBut
@onready var menu_but = %MainMenuBut
@onready var help_menu: HelpMenu = %HelpMenu

func button_click(button: Control):
	match button.name:
		"Retry":
			Game.start_game()
		"HelpBut":
			help_menu.set_enabled(true)
		"MainMenuBut":
			Game.go_main_menu()

func _ready():
	retry_but.pressed.connect(button_click.bind(retry_but))
	help_but.pressed.connect(button_click.bind(help_but))
	menu_but.pressed.connect(button_click.bind(menu_but))

func resume():
	visible = false
	Game.set_paused(false)

func toggle():
	if Game.game_state == Game.GameState.GAME_OVER:
		return
	visible = not visible
	Game.set_paused(visible)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("escape") and not event.is_echo():
		toggle()
		get_viewport().set_input_as_handled()

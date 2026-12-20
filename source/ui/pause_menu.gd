class_name PauseMenu
extends Control

func button_click(button: TextureButton):
	if not button.has_meta("ButtonName"):
		return
	match button.get_meta("ButtonName"):
		"Retry":
			Game.start_game()
		"HelpMenu":
			pass
		"MainMenu":
			Game.go_main_menu()

func _ready():
	EventBus.button_clicked.connect(button_click)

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

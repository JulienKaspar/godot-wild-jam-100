extends Node

# Not final game states, change if needed.
enum GameState {
	MAIN_MENU = 0,
	PLAYING = 1,
	PAUSED = 2,
	GAME_OVER = 3
}

var game_state = GameState.MAIN_MENU

func quit():
	get_tree().quit(0)

func switch_scene(scene_path: String):
	get_tree().change_scene_to_file(scene_path)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("escape"):
		EventBus.pressed_escape.emit()

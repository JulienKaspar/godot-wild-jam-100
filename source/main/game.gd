extends Node

# Not final game states, change if needed.
enum GameState {
	MAIN_MENU = 0,
	PLAYING = 1,
	PAUSED = 2,
	GAME_OVER = 3
}

var game_state = GameState.MAIN_MENU
var grabbed_body: CelestialBody = null
var use_relative_drag := false
var orbit_solver: OrbitSolver
var level: GameLevel
var ui: GameplayUI

func _ready():
	EventBus.body_grab_start.connect(grab_body)

func grab_body(planet: CelestialBody):
	grabbed_body = planet

func quit():
	get_tree().quit(0)

func switch_scene(scene_path: String):
	get_tree().change_scene_to_file(scene_path)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("escape"):
		EventBus.pressed_escape.emit()
	if event.is_action_released("grab"):
		if grabbed_body:
			grabbed_body.drag_length = 0.0
			EventBus.body_grab_end.emit(grabbed_body)
			grabbed_body.drag_highlight.visible = false
			grabbed_body = null

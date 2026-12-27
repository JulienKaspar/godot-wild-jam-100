extends Node

var main_menu:= preload("res://source/ui/main_menu/main_menu.tscn")
var game_scene = preload("res://source/main/main.tscn")

# Not final game states, change if needed.
enum GameState {
	MAIN_MENU = 0,
	PLAYING = 1,
	PAUSED = 2,
	GAME_OVER = 3,
	INTRO = 4,
}

@export var pulse_timer:float = 8.0

var game_state = GameState.MAIN_MENU
var use_relative_drag := false
var level: GameLevel
var ui: GameplayUI

var debug: bool
var debug_show_clickable_areas := false
var debug_show_interaction_lines := false
var debug_enable_follow_cam := false

var 	pulse:float = pulse_timer
signal 	on_pulse

func _ready():
	debug = OS.has_feature("editor")


func _process(delta:float):
	var scaled_delta:float = delta / Engine.time_scale
	# Decrease timer for next animation
	if pulse > 0:
		pulse -= scaled_delta
		if pulse < 0:
			on_pulse.emit()
			pulse = pulse_timer
		

func game_over():
	Game.game_state = Game.GameState.GAME_OVER
	ui.failure_menu.toggle()
	Audio.update_music()

func quit():
	get_tree().quit(0)

func switch_scene(packed_scene: PackedScene):
	get_tree().change_scene_to_packed(packed_scene)

func start_game():
	set_paused(false)
	game_state = GameState.PLAYING
	Audio.update_music()
	switch_scene(game_scene)

func go_main_menu():
	set_paused(false)
	game_state = GameState.MAIN_MENU
	switch_scene(main_menu)
	Audio.update_music()

func set_paused(paused=false):
	get_tree().paused = paused
	Audio.pause_menu_dim(paused)
	if paused:
		game_state = GameState.PAUSED
	else:
		game_state = GameState.PLAYING

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("escape"):
		EventBus.pressed_escape.emit()

	if is_debug_keypress(event, Key.KEY_O):
		debug_show_clickable_areas = not debug_show_clickable_areas
		EventBus.debug_toggle_clickable_areas.emit(debug_show_clickable_areas)
	
	if is_debug_keypress(event, Key.KEY_P):
		EventBus.debug_spawn_planet.emit()
	
	if is_debug_keypress(event, Key.KEY_I):
		debug_show_interaction_lines = not debug_show_interaction_lines

	if is_debug_keypress(event, Key.KEY_K):
		debug_enable_follow_cam = not debug_enable_follow_cam


func is_debug_keypress(event: InputEvent, keycode: Key):
	return (
		debug and 
		event is InputEventKey and
		event.is_pressed() and
		not event.is_echo() and
		event.keycode == keycode
	)

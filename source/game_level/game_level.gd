extends Node2D
class_name GameLevel

const game_speed_default := 0.5
const game_speed_fast := 1.5
const game_speed_max := 8.0


var overall_happiness: float
var day_time: float

var game_speed: float:
	get:
		return orbit_solver.dt_mult
	set(value):
		orbit_solver.dt_mult = value

@onready var planets: Node2D = %Planets
@onready var sun: CelestialBody = %Sun
var orbit_solver: OrbitSolver
@onready var planet_spawner: PlanetSpawner = %PlanetSpawner
@onready var zoomy_cam: ZoomyCam = %ZoomyCam


var hovered_body: CelestialBody = null:
	set(value):
		if hovered_body and value != hovered_body:
			hovered_body.is_hovered = false
			EventBus.body_unhovered.emit(hovered_body)

		hovered_body = value

		if value:
			hovered_body.is_hovered = true
			EventBus.body_hovered.emit(hovered_body)

var selected_body: CelestialBody = null:
	set(value):
		if value == selected_body:
			return
		selected_body = value
		EventBus.planet_selected.emit(value)

# Note: If there is a grabbed_body, avoid setting a hovered_body.
var grabbed_body: CelestialBody = null:
	set(value):
		if value:
			value.drag_length = 0.0
			value.drag_highlight.visible = false
		else:
			EventBus.body_grab_end.emit(grabbed_body)

		grabbed_body = value
		hovered_body = null

@export var camera_pan_accept_radius:float = 100.0

var game_over_playing:bool = false

func set_physics_speed(speed: float):
	orbit_solver.dt_mult = speed

func speed_button_click(button: TextureButton):
	if not button.has_meta("ButtonName"):
		return
	match button.get_meta("ButtonName"):
		"PauseButton":
			game_speed = 0.0
		"Speed1Button":
			game_speed = game_speed_default
		"Speed2Button":
			game_speed = game_speed_fast
		"Speed3Button":
			game_speed = game_speed_max

	EventBus.speed_changed.emit(game_speed)

func _enter_tree() -> void:
	Game.level = self

func _ready():
	EventBus.request_planet_select.connect(func(planet: CelestialBody): selected_body=planet)

	EventBus.body_grab_start.connect(grab_body)
	EventBus.body_grab_end.connect(_fade_in_orbit_lines)

	# Opening menus might ask us to release the grabbed planet, to recover mouse cursor.
	EventBus.request_grab_release.connect(func(): grabbed_body = null)

	EventBus.button_clicked.connect(speed_button_click)

	Game.game_state = Game.GameState.PLAYING
	Game.level.selected_body = sun
	Game.ui.side_column.show_planet_in_ui(sun)
	Game.set_paused(false)
	Game.ui.pause_menu.resume()

	Audio.play_sfx_gustav_writes(false)
	
	game_speed = game_speed_default

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("escape"):
		EventBus.pressed_escape.emit()
	if event.is_action_released("grab"):
		if grabbed_body:
			grabbed_body = null
	

func grab_body(planet: CelestialBody):
	grabbed_body = planet

	_fade_out_orbit_lines()

func _fade_out_orbit_lines():
	for body: CelestialBody in planets.get_children():
		if body != grabbed_body:
			var tween = create_tween().set_parallel(true)
			tween.tween_property(body.line, "modulate:a", 0.3, 0.4)

func _fade_in_orbit_lines(_planet: CelestialBody):
	for body: CelestialBody in planets.get_children():
		var tween = create_tween().set_parallel(true)
		tween.tween_property(body.line, "modulate:a", 1.0, 0.4)

func _death_anim():
	game_over_playing = true
	await zoomy_cam.pan_to(sun.global_position, camera_pan_accept_radius)
	await sun.explode()
	Game.game_over()
	game_over_playing = false

func _process(_delta: float) -> void:
	if not planet_spawner: return
	
	var sun_happiness := sun.state.mood_meter
	if sun_happiness == 1.0 and not planet_spawner.visible:
		planet_spawner.prepare_next_spawn()

	if not grabbed_body:
		# Determine planet hover/unhover.
		# Only one planet hovered at a time!
		# No planet is hovered while a planet is grabbed!
		var closest_to_cursor: CelestialBody = null
		var least_distance_to_cursor := 10000.0
		var hoverables: Array[CelestialBody]
		hoverables.append_array(planets.get_children())
		hoverables.append(sun)
		for planet: CelestialBody in hoverables:
			if not planet.is_potentially_hovered:
				continue
			var planet_distance_to_cursor = (planet.global_position - get_global_mouse_position()).length()
			if planet_distance_to_cursor < least_distance_to_cursor:
				closest_to_cursor = planet
				least_distance_to_cursor = planet_distance_to_cursor

		if closest_to_cursor != hovered_body:
			if (Input.is_action_pressed("grab")
				and hovered_body
				and hovered_body.draggable
				and hovered_body.is_potentially_hovered
			):
				# If a draggable body is already being clicked and a drag is about to be initiated,
				# do not allow another body to yoink the grab action.
				pass
			else:
				hovered_body = closest_to_cursor

	if !game_over_playing and is_equal_approx(sun_happiness, -1.0) and Game.game_state == Game.GameState.PLAYING:
		_death_anim()

extends Node2D
class_name GameLevel

const day_length := 30.0 ## Total daytime in seconds. Same amount of time for the night.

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
			game_speed = 1.0
		"Speed2Button":
			game_speed = 2.0
		"Speed3Button":
			game_speed = 8.0

func _enter_tree() -> void:
	Game.level = self

func _ready():
	EventBus.button_clicked.connect(speed_button_click)
	Game.game_state = Game.GameState.PLAYING
	Game.ui.side_column.show_planet_in_ui(sun)
	Game.set_paused(false)
	Game.ui.pause_menu.resume()


func _death_anim():
	game_over_playing = true
	await zoomy_cam.pan_to(sun.global_position, camera_pan_accept_radius)
	await sun.explode()
	Game.game_over()
	game_over_playing = false

func _process(_delta: float) -> void:
	if not planet_spawner: return
	
	var sun_happiness := sun.state.mood_meter
	
	if sun_happiness == 1.0 and planet_spawner.visible:
		sun.state.mood_meter = 0.0 # Reset suns mood and music. 
		planet_spawner.spawn_planet(Vector2(50, 50))
	if sun_happiness == 1.0 and planet_spawner.ready_to_spawn():
		sun.state.mood_meter = 0.0 # Reset suns mood and music. 
		planet_spawner.prepare_next_spawn()
		
	if !game_over_playing and is_equal_approx(sun_happiness, -1.0) and Game.game_state == Game.GameState.PLAYING:
		_death_anim()

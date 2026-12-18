extends Node2D
class_name GameLevel

const day_length := 30.0 ## Total daytime in seconds. Same amount of time for the night.

var overall_happiness: float
var day_time: float

var game_speed := 1.0

@export var orbit_solver: OrbitSolver
@onready var planets: Node2D = %Planets
@onready var sun: CelestialBody = %Sun
@onready var solver: OrbitSolver = %OrbitSolver
@onready var planet_spawner: PlanetSpawner = %PlanetSpawner




func set_physics_speed(speed: float):
	solver.dt_mult = speed

func speed_button_click(button: TextureButton):
	if not button.has_meta("ButtonName"):
		return
	match button.get_meta("ButtonName"):
		"PauseButton":
			set_physics_speed(0.0)
			game_speed = 0.0
		"Speed1Button":
			set_physics_speed(1.0)
			game_speed = 0.4
		"Speed2Button":
			set_physics_speed(3.0)
			game_speed = 1.5
		"Speed3Button":
			set_physics_speed(8.0)
			game_speed = 8.0

func _ready():
	EventBus.button_clicked.connect(speed_button_click)
	Game.level = self


func _process(delta: float) -> void:
	if not planet_spawner: return
	
	var sun_happiness := sun.state.mood_meter
	
	if sun_happiness == 1.0 and planet_spawner.ready_to_spawn():
		planet_spawner.prepare_spawn(
			PlanetSpawner.random_point_in_ring(600, 1200, Game.level.sun.position), 
			PlanetSpawner.random_planet_name()
		)
		sun.state.mood_meter = 0.0 # Reset suns mood and music. 

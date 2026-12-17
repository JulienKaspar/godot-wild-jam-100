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

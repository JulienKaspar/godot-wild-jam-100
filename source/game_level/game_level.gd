extends Node2D
class_name GameLevel

const day_length := 30.0 ## Total daytime in seconds. Same amount of time for the night.

var overall_happiness: float
var day_time: float

@onready var orbit_solver: OrbitSolver = %OrbitSolver
@onready var planets: Node2D = %Planets


func _ready() -> void:
	_init_planets()


func _init_planets() -> void:
	for planet in planets.get_children():
		if planet is not CelestialBody: continue
		#orbit_solver.register_body(planet, Vector2.RIGHT * 5.0)

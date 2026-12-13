extends Node2D
class_name GameLevel

const day_length := 30.0 ## Total daytime in seconds. Same amount of time for the night.

var overall_happiness: float
var day_time: float

@export var orbit_solver: OrbitSolver
@onready var planets: Node2D = %Planets

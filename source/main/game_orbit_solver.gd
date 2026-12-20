extends OrbitSolver


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Game.level.orbit_solver = self
	pass # Replace with function body.

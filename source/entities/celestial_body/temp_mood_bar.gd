extends ProgressBar

@onready var planet: CelestialBody = owner


func _process(_delta: float) -> void:
	value = planet.state.mood_meter

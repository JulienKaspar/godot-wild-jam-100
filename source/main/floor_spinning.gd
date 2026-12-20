extends Node2D

@export var speed := 2.0

func _process(delta: float) -> void:
	rotation_degrees += speed * delta

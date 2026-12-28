extends Node2D

@onready var asteroids: Node2D = %Asteroids

func _ready():
	EventBus.speed_changed.connect(set_asteroid_speed)

func set_asteroid_speed(speed: float):
	for child: GPUParticles2D in asteroids.get_children():
		child.speed_scale = speed

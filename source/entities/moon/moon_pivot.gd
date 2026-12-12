extends Marker2D

@onready var moon_sprite: Sprite2D = %MoonSprite
@onready var moon_position: Marker2D = %MoonPosition

@onready var moon: Moon = owner

func _ready() -> void:
	moon_position.position.x = moon.distance

func _physics_process(delta: float) -> void:
	rotate(moon.speed_multiplier * moon.direction * delta)
	moon_sprite.global_position = moon_position.global_position

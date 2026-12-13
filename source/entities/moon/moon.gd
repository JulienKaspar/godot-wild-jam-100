@tool
extends Node2D
class_name Moon

@export var size := 0.1:
	set(value):
		size = value
		if moon_sprite:
			_update_moon_size(value)
@export var speed_multiplier := 0.5 ## Use negative value for the opposite direction
@export var distance := 100.0: ## In pixels.
	set(value):
		distance = value
		if moon_pivot:
			moon_pivot.update_distance(value)
@export var angle := 0.0: ## In degrees.
	set(value):
		angle = value
		if moon_pivot:
			moon_pivot.update_rotation(value)

@onready var moon_pivot: MoonPivot = $MoonPivot
@onready var moon_sprite: Sprite2D = %MoonSprite


func _ready() -> void:
	_update_moon_size(size)


func _update_moon_size(new_size: float) -> void:
	moon_sprite.scale = Vector2.ONE * new_size

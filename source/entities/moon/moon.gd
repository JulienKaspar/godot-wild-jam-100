@tool
extends Node2D
class_name Moon

enum MoonType {
	MOON_GREY_MEDIUM = 0,
	PUPPY_MOON_MEDIUM = 1,
}

@export var tint := Color.WHITE:
	set(value):
		tint = value
		if moon_sprite:
			_update_moon_tint(value)
@export var moon_type: MoonType = MoonType.MOON_GREY_MEDIUM:
	set(value):
		moon_type = value
		if moon_sprite:
			_update_moon_type(value)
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
@onready var moon_sprite: ImportableSprite2D = %MoonSprite


func _ready() -> void:
	_update_moon_tint(tint)
	_update_moon_size(size)
	_update_moon_type(moon_type)
	moon_sprite.play()


func _update_moon_tint(new_tint: Color) -> void:
	moon_sprite.modulate = new_tint


func _update_moon_size(new_size: float) -> void:
	moon_sprite.scale = Vector2.ONE * new_size


func _update_moon_type(type: MoonType) -> void:
	var animation_name: String = MoonType.find_key(type).to_lower()
	moon_sprite.play(animation_name)

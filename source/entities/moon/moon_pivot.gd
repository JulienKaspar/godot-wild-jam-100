@tool
extends Node2D
class_name MoonPivot

@onready var moon_sprite: ImportableSprite2D = %MoonSprite
@onready var moon_position: Node2D = %MoonPosition

@onready var moon: Moon = owner

var current_angle := 0.0
@onready var starting_angle := moon.angle


func _ready() -> void:
	update_distance(moon.distance)
	update_rotation(moon.angle)


func update_distance(distance: float) -> void:
	var moon_vector := (moon_position.position - self.position).normalized()
	moon_position.position = moon_vector * distance


func update_rotation(angle: float) -> void:
	rotation = current_angle + deg_to_rad(angle)


func _physics_process(delta: float) -> void:
	current_angle += moon.speed_multiplier * delta
	rotation = current_angle + deg_to_rad(moon.angle)
	moon_sprite.global_position = moon_position.global_position

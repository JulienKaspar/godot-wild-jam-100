extends Node2D
class_name FacePivot

@onready var planet: CelestialBody = owner
@onready var face: ImportableSprite2D = %Face


func _process(_delta: float) -> void:
	var mouse_position := get_viewport().get_mouse_position()
	
	var distance_to_mouse_cursor := mouse_position - planet.global_position
	var looking_direction := distance_to_mouse_cursor.normalized()
	
	face.flip_h = sign(looking_direction.x) < 0.0
	if planet._body_parts.permanently_flipped_face:
		face.flip_h = not face.flip_h
	position = looking_direction * 7.0

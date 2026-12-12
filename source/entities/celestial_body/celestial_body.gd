@tool
extends Node2D
class_name CelestialBody

enum BodyTypes {
	SUN = 0,
	TERRA = 1,
	WATER = 2,
	FIRE = 3,
}
enum FaceTypes {
	NEUTRAL = 0,
	DISPLEASED = 1,
	PISSED = 2,
	SCREAMING = 3,
	SLEEPY = 4,
}

# Configuration
@export_group("Body Parts")
@export var body_type := BodyTypes.TERRA:
	set(value):
		body_type = value
		if body_parts:
			body_parts.init_body_type(value)
@export var face_type := FaceTypes.NEUTRAL:
	set(value):
		face_type = value
		if body_parts:
			body_parts.init_face_type(value)

# Local reference variables
@onready var body_parts: BodyParts = %BodyParts


func _ready() -> void:
	body_parts.init_body_type(body_type)
	body_parts.init_face_type(face_type)

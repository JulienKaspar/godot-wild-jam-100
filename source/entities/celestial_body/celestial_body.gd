@tool
extends Node2D
class_name CelestialBody

enum BodyTypes {
	SUN = 0,
	TERRA = 1,
	WATER = 2,
	FIRE = 3,
}

enum EyeTypes {
	BIG = 1,
	TIRED = 2,
	ALERT = 3
}

enum MouthTypes {
	SMALL = 1,
	FROWN = 2,
	SMILE = 3
}

# Configuration
@export_group("Body Parts")
@export var body_type := BodyTypes.TERRA:
	set(value):
		body_type = value
		if body_parts:
			body_parts.init_body_type(value)
@export var eye_type := EyeTypes.BIG:
	set(value):
		eye_type = value
		if body_parts:
			body_parts.init_eyes_type(value)
@export var mouth_type := MouthTypes.SMALL:
	set(value):
		mouth_type = value
		if body_parts:
			body_parts.init_mouth_type(value)

# Local reference variables
@onready var body_parts: BodyParts = %BodyParts

extends Node2D
class_name CelestialBody

enum BodyTypes {
	SUN = 1,
	TERRA = 2,
	LUNA = 3,
}

enum EyeTypes {
	ONE = 1,
	TWO = 2,
	THREE = 3
}

enum MouthTypes {
	ONE = 1,
	TWO = 2,
	THREE = 3
}

# Configuration
@export_group("Body Parts")
@export var body_type := BodyTypes.TERRA
@export var eye_type := EyeTypes.ONE
@export var mouth_type := MouthTypes.ONE

# Local reference variables
@onready var body_sprite : Sprite2D = %Body
@onready var mouth: Sprite2D = %Mouth
@onready var eyes: Sprite2D = %Eyes

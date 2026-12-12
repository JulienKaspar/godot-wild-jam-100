@tool
extends Node2D
class_name BodyParts

# Reference variables
@onready var body: ImportableSprite2D = %Body
@onready var face: ImportableSprite2D = %Face


## Set a default body animation based on the set type.
func init_body_type(type: CelestialBody.BodyTypes) -> void:
	match type:
		CelestialBody.BodyTypes.SUN:
			body.play("sun_neutral")
		CelestialBody.BodyTypes.WATER:
			body.play("water_neutral")
		CelestialBody.BodyTypes.FIRE:
			body.play("fire_neutral")


## Set a default face animation based on the set type.
func init_face_type(type: CelestialBody.FaceTypes) -> void:
	match type:
		CelestialBody.FaceTypes.SUN:
			face.play("sun_pleased")
		CelestialBody.FaceTypes.JULES:
			face.play("jules_neutral")

@tool
extends Node2D
class_name BodyParts

# Reference variables
@onready var planet: CelestialBody = owner
@onready var body: ImportableSprite2D = %Body
@onready var face: ImportableSprite2D = %Face

@onready var body_prefix: String
@onready var face_prefix: String


func init_body_tint(color: Color) -> void:
	body.modulate = color


## Set a default body animation based on the set type.
func init_body_type(type: CelestialBody.BodyTypes) -> void:
	match type:
		CelestialBody.BodyTypes.SUN:
			body.play("sun_neutral")
			body_prefix = "sun"
		CelestialBody.BodyTypes.WATER:
			body.play("water_neutral")
			body_prefix = "water"
		CelestialBody.BodyTypes.FIRE:
			body.play("fire_neutral")
			body_prefix = "fire"
		CelestialBody.BodyTypes.GAS:
			body.play("gas_neutral")
			body_prefix = "gas"


## Set a default face animation based on the set type.
func init_face_type(type: CelestialBody.FaceTypes) -> void:
	match type:
		CelestialBody.FaceTypes.SUN:
			face.play("sun_pleased")
			face_prefix = "sun"
		CelestialBody.FaceTypes.JULES:
			face.play("jules_neutral")
			face_prefix = "jules"
		CelestialBody.FaceTypes.BUBU:
			face.play("bubu_neutral")
			face_prefix = "bubu"
		CelestialBody.FaceTypes.HUGO:
			face.play("hugo_neutral")
			face_prefix = "hugo"
		CelestialBody.FaceTypes.HENRI:
			face.play("henri_neutral")
			face_prefix = "henri"
		CelestialBody.FaceTypes.JOSEPHINE:
			face.play("josephine_neutral")
			face_prefix = "josephine"


func play_neutral_animation() -> void:
	body.play(body_prefix + "_neutral")
	face.play(face_prefix + "_neutral")


func play_happy_animation() -> void:
	body.play(body_prefix + "_good")
	face.play(face_prefix + "_good")


func play_sad_animation() -> void:
	body.play(body_prefix + "_bad")
	face.play(face_prefix + "_bad")

@tool
extends Node2D
class_name BodyParts

@export var body_water_frames: SpriteFrames
@export var body_fire_frames: SpriteFrames

@onready var body: ImportableSprite2D = %Body
@onready var face: ImportableSprite2D = %Face


func init_body_type(type: CelestialBody.BodyTypes) -> void:
	match type:
		CelestialBody.BodyTypes.SUN:
			body.play("sun_neutral")
		CelestialBody.BodyTypes.WATER:
			body.play("water_neutral")
		CelestialBody.BodyTypes.FIRE:
			body.play("fire_neutral")


func init_face_type(type: CelestialBody.FaceTypes) -> void:
	match type:
		CelestialBody.FaceTypes.SUN:
			face.play("sun_pleased")
		CelestialBody.FaceTypes.JULES:
			face.play("jules_neutral")

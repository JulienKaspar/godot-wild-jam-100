@tool
extends Node2D
class_name BodyParts

@onready var body: AnimatedSprite2D = %Body
@onready var mouth: AnimatedSprite2D = %Mouth
@onready var eyes: AnimatedSprite2D = %Eyes


func init_body_type(type: CelestialBody.BodyTypes) -> void:
	match type:
		CelestialBody.BodyTypes.SUN:
			body.play("body_sun")
		CelestialBody.BodyTypes.TERRA:
			body.play("body_terra")
		CelestialBody.BodyTypes.BARREN:
			body.play("body_barren")


func init_eyes_type(type: CelestialBody.EyeTypes) -> void:
	match type:
		CelestialBody.EyeTypes.BIG:
			eyes.play("eyes_big")
		CelestialBody.EyeTypes.TIRED:
			eyes.play("eyes_tired")
		CelestialBody.EyeTypes.ALERT:
			eyes.play("eyes_alert")


func init_mouth_type(type: CelestialBody.MouthTypes) -> void:
	match type:
		CelestialBody.MouthTypes.SMALL:
			mouth.play("mouth_small")
		CelestialBody.MouthTypes.FROWN:
			mouth.play("mouth_frown")
		CelestialBody.MouthTypes.SMILE:
			mouth.play("mouth_smile")

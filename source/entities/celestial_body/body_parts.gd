@tool
extends Node2D
class_name BodyParts

# Reference variables
@onready var planet: CelestialBody = owner
@onready var body: ImportableSprite2D = %Body
@onready var face: ImportableSprite2D = %Face
@onready var emotes: ImportableSprite2D = %Emotes

@onready var body_prefix: String
@onready var face_prefix: String


func _ready() -> void:
	emotes.hide()


func init_body_tint(color: Color) -> void:
	body.modulate = color


## Set a default body animation based on the set type. 
## As long as the animation name matches the enum key name it all works automagically.
func init_body_type(type: CelestialBody.BodyTypes) -> void:
	var enum_name : String = CelestialBody.BodyTypes.find_key(type)
	body_prefix = enum_name.to_lower()
	play_animation("neutral")


## Set a default face animation based on the set type.
## As long as the animation name matches the enum key name it all works automagically.
func init_face_type(type: CelestialBody.FaceTypes) -> void:
	var enum_name : String = CelestialBody.FaceTypes.find_key(type)
	face_prefix = enum_name.to_lower()
	play_animation("neutral")


## Uses the configured body and face types to choose the matching animation.
func play_animation(animation_name: String) -> void:
	body.play(body_prefix + "_" + animation_name)
	face.play(face_prefix + "_" + animation_name)


func play_emote(animation_name: String) -> void:
	emotes.show()
	emotes.play(animation_name)


func stop_emotes() -> void:
	emotes.stop()
	emotes.hide()

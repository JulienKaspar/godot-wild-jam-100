@tool
extends Node2D
class_name CelestialBody

enum BodyTypes {
	SUN = 0,
	TERRA = 1,
	WATER = 2,
	FIRE = 3,
	GAS = 4,
}
enum FaceTypes {
	SUN = 0,
	JULES = 1,
	BUBU = 2,
	HUGO = 3,
	HENRI = 4,
	JOSEPHINE = 5,
}

# Configuration
@export_group("Body Parts")
@export var color_tint := Color.WHITE:
	set(value):
		color_tint = value
		if _body_parts:
			_body_parts.init_body_tint(value)
@export var body_type := BodyTypes.WATER:
	set(value):
		body_type = value
		if _body_parts:
			_body_parts.init_body_type(value)
@export var face_type := FaceTypes.JULES:
	set(value):
		face_type = value
		if _body_parts:
			_body_parts.init_face_type(value)


# Likes & Dislikes
@export_group("Likes & Dislikes")
@export var likes_body_type := Traits.PlanetTypes.NONE
@export var likes_size := Traits.Sizes.NONE
@export var likes_satelites := Traits.Satelites.NONE
@export var dislikes_body_type := Traits.PlanetTypes.NONE
@export var dislikes_size := Traits.Sizes.NONE
@export var dislikes_satelites := Traits.Satelites.NONE

# Local reference variables
@onready var _body_parts: BodyParts = %BodyParts
@onready var moons: Node2D = %Moons
@onready var clickable_area: Area2D = %ClickableArea
@onready var state: PlanetState = $PlanetState
@onready var traits := Traits.new(self)


func _ready() -> void:
	_body_parts.init_body_tint(color_tint)
	_body_parts.init_body_type(body_type)
	_body_parts.init_face_type(face_type)
	
	clickable_area.input_event.connect(_on_clicked)
	
	# Connect animations playing when state changes
	state.got_happy.connect(_body_parts.play_happy_animation)
	state.got_neutral.connect(_body_parts.play_neutral_animation)
	state.got_sad.connect(_body_parts.play_sad_animation)


func _on_clicked(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is not InputEventMouseButton: return
	state.start_happyness()



class Traits:
	enum PlanetTypes {
		NONE = 0 ,
		NEUTRAL = 1,
		HOSPITABLE = 2,
		RADIOACTIVE = 3,
		GAS = 4,
		WATER = 5,
		FIRE = 6,
		ICE = 7,
	}
	enum Sizes {
		NONE = 0,
		AVERAGE = 1,
		SMALL = 2,
		BIG = 3,
	}
	enum Satelites {
		NONE = 0,
		MOON = 1,
		MANY_MOONS = 2,
		RING = 3
	}
	
	var planet_type: PlanetTypes
	var size: Sizes
	var satelite: Satelites
	
	
	func _init(planet: CelestialBody) -> void:
		
		match planet.body_type:
			CelestialBody.BodyTypes.TERRA:
				planet_type = PlanetTypes.HOSPITABLE
			CelestialBody.BodyTypes.WATER:
				planet_type = PlanetTypes.WATER
			CelestialBody.BodyTypes.FIRE:
				planet_type = PlanetTypes.FIRE
			CelestialBody.BodyTypes.GAS:
				planet_type = PlanetTypes.GAS
			_:
				planet_type = PlanetTypes.NEUTRAL
		
		# TODO: Size TBA
		
		var moon_amount := planet.moons.get_children().size()
		if moon_amount > 1:
			satelite = Satelites.MANY_MOONS
		elif moon_amount > 0:
			satelite = Satelites.MOON
		# TODO: RINGS TBA
		else:
			satelite = Satelites.NONE

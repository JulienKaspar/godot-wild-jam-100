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
@onready var moons: Node2D = %Moons
@onready var traits := Traits.new(self)


func _ready() -> void:
	body_parts.init_body_type(body_type)
	body_parts.init_face_type(face_type)


class Bias:
	
	
	func _init() -> void:
		pass

class Traits:
	enum PlanetTypes {
		NEUTRAL = 0,
		HOSPITABLE = 1,
		RADIOACTIVE = 2,
		GAS = 3,
		WATER = 4,
		FIRE = 5,
		ICE = 6,
	}
	enum Sizes {
		AVERAGE = 0,
		SMALL = 1,
		BIG = 2,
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

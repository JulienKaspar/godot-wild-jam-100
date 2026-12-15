extends Resource
class_name BodyTraits

enum PlanetTypes {
	NONE = 0,
	NEUTRAL = 1,
	HOSPITABLE = 2,
	RADIOACTIVE = 3,
	GAS = 4,
	WATER = 5,
	FIRE = 6,
	ICE = 7,
	SUN = 8,
	MAX = 9 # Last value of this enum
}
enum Sizes {
	NONE = 0,
	AVERAGE = 1,
	SMALL = 2,
	BIG = 3, 
	MAX = 4 # Last value of this enum
}
enum Satelites {
	NONE = 0,
	NO_MOONS = 1,
	MOON = 2,
	MANY_MOONS = 3,
	RING = 4,
	MAX = 5 # Last value of this enum
}

@export var planet_type: PlanetTypes
@export var size: Sizes
@export var satelite: Satelites


func init_from_starting_configuration(planet: CelestialBody) -> void:
	
	match planet.body_type:
		CelestialBody.BodyTypes.SUN:
			planet_type = PlanetTypes.SUN
		CelestialBody.BodyTypes.LIFE:
			planet_type = PlanetTypes.HOSPITABLE
		CelestialBody.BodyTypes.FIRE_BODY_ADULT:
			planet_type = PlanetTypes.FIRE
		CelestialBody.BodyTypes.FIRE_BODY_SENIOR:
			planet_type = PlanetTypes.FIRE
		CelestialBody.BodyTypes.FIRE_BODY_TINY:
			planet_type = PlanetTypes.FIRE
		CelestialBody.BodyTypes.GAS:
			planet_type = PlanetTypes.GAS
	
	var enum_name : String = CelestialBody.BodyTypes.find_key(planet.body_type)
	if enum_name.contains("tiny"):
		size = Sizes.SMALL
	elif enum_name.contains("senior"):
		size = Sizes.BIG
	else:
		size = Sizes.AVERAGE
	
	var moon_amount := planet.moons.get_children().size()
	if moon_amount > 1:
		satelite = Satelites.MANY_MOONS
	elif moon_amount > 0:
		satelite = Satelites.MOON
	# TODO: RINGS TBA
	else:
		satelite = Satelites.NONE

func trait_to_mask() -> int:
	var res:int = 0
	if planet_type != BodyTraits.PlanetTypes.NONE:
		res |= (1 << planet_type)
	
	var planet_end := BodyTraits.PlanetTypes.MAX
	if size != BodyTraits.Sizes.NONE:
		res |= (1 << (size + planet_end))
		
	var size_end := planet_end + BodyTraits.PlanetTypes.MAX
	if satelite != BodyTraits.Satelites.NONE:
		res |= (1 << (satelite + size_end))
	
	assert(BodyTraits.Satelites.MAX + size_end < 64, "Traits don't fit in one 64 bit mask anymore, how did we end up with so many traits??!!")
		
	return res

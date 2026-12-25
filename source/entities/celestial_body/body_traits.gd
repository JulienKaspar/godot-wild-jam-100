extends Resource
class_name BodyTraits

enum PlanetTypes {
	NONE = 0,
	NEUTRAL = 1,
	HOSPITABLE = 2,
	RADIOACTIVE = 3,
	GAS = 4,
	FIRE = 6,
	ICE = 7,
	SUN = 8,
	BARREN = 9,
	MAX = 10 # Last value of this enum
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
	planet_type = get_planet_type_from_celestial_body(planet)
	size = get_size_from_celestial_body(planet)
	satelite = get_satelite_from_celestial_body(planet)


static func get_planet_type_from_celestial_body(planet: CelestialBody) -> PlanetTypes:
	var enum_name: String = CelestialBody.BodyTypes.find_key(planet.body_type).to_lower()
	if enum_name.contains("sun"):
		return PlanetTypes.SUN
	elif enum_name.contains("water"):
		return PlanetTypes.HOSPITABLE
	elif enum_name.contains("fire"):
		return PlanetTypes.FIRE
	elif enum_name.contains("gas"):
		return PlanetTypes.GAS
	elif enum_name.contains("ice"):
		return PlanetTypes.ICE
	elif enum_name.contains("radioactive"):
		return PlanetTypes.RADIOACTIVE
	elif enum_name.contains("barren"):
		return PlanetTypes.BARREN
	return PlanetTypes.NONE

static func get_size_from_celestial_body(planet: CelestialBody) -> Sizes:
	var enum_name: String = CelestialBody.BodyTypes.find_key(planet.body_type).to_lower()
	if enum_name.contains("tiny"):
		return Sizes.SMALL
	elif enum_name.contains("senior"):
		return Sizes.BIG
	elif enum_name.contains("sun"):
		return Sizes.NONE
	else:
		return Sizes.AVERAGE

static func get_satelite_from_celestial_body(planet: CelestialBody) -> Satelites:
	var moon_amount: int = planet.find_child("Moons").get_children().size()
	if moon_amount > 1:
		return Satelites.MANY_MOONS
	elif moon_amount > 0:
		return Satelites.MOON
	elif planet.find_child("Rings").visible:
		return Satelites.RING
	else:
		return Satelites.NONE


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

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
	var enum_name: String = CelestialBody.BodyTypes.find_key(planet.body_type).to_lower()
	
	if enum_name.contains("sun"):
		planet_type = PlanetTypes.SUN
	elif enum_name.contains("water"):
		planet_type = PlanetTypes.HOSPITABLE
	elif enum_name.contains("fire"):
		planet_type = PlanetTypes.FIRE
	elif enum_name.contains("gas"):
		planet_type = PlanetTypes.GAS
	elif enum_name.contains("ice"):
		planet_type = PlanetTypes.ICE
	elif enum_name.contains("radioactive"):
		planet_type = PlanetTypes.RADIOACTIVE
	elif enum_name.contains("barren"):
		planet_type = PlanetTypes.BARREN
	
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
	elif planet._body_parts.rings.visible:
		satelite = Satelites.RING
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

extends Resource

class_name BodyTraits

enum PlanetTypes {
	UNSPECIFIED = 0,
	NEUTRAL = 1,
	HOSPITABLE = 2,
	RADIOACTIVE = 3,
	GAS = 4,
	WATER = 5,
	FIRE = 6,
	ICE = 7,
	MAX = 8 # Last value of this enum
}
enum Sizes {
	UNSPECIFIED = 0,
	AVERAGE = 1,
	SMALL = 2,
	BIG = 3, 
	MAX = 4 # Last value of this enum
}
enum Satelites {
	UNSPECIFIED = 0,
	NONE = 1,
	MOON = 2,
	MANY_MOONS = 3,
	RING = 4,
	MAX = 5 # Last value of this enum
}

@export var planet_type: PlanetTypes
@export var size: Sizes
@export var satelite: Satelites

func trait_to_mask() -> int:
	var res:int = 0
	if planet_type != BodyTraits.PlanetTypes.UNSPECIFIED:
		res |= (1 << planet_type)
	
	var planet_end := BodyTraits.PlanetTypes.MAX
	if size != BodyTraits.Sizes.UNSPECIFIED:
		res |= (1 << (size + planet_end))
		
	var size_end := planet_end + BodyTraits.PlanetTypes.MAX
	if satelite != BodyTraits.Satelites.UNSPECIFIED:
		res |= (1 << (satelite + size_end))
	
	assert(BodyTraits.Satelites.MAX + size_end < 64, "Traits don't fit in one 64 bit mask anymore, how did we end up with so many traits??!!")
		
	return res

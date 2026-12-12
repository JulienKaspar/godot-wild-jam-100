extends Node2D
class_name PlanetState

enum Moods {
	NEUTRAL = 0,
	BAD = 1,
	GOOD = 2,
}
enum Reactions {
	NONE = 0,
	ANGERED = 1,
	DELIGHTED = 2,
}

var current_mood := Moods.NEUTRAL

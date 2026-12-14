extends Node2D
class_name PlanetState

signal got_happy
signal got_sad
signal got_neutral
signal reacted(reaction: Reactions)

const idle_mood_deterioration := 0.03
const mood_change_speed := 0.2

enum Moods {
	NEUTRAL = 0,
	BAD = 1,
	GOOD = 2,
}
enum ProgressiveEffects {
	NONE = 0,
	NEGATIVE = 1,
	POSITIVE = 2,
}
enum Reactions {
	NONE = 0,
	ANGERED = 1,
	DELIGHTED = 2,
	STARTLED = 3,
	BEMUSED = 4,
	
}
var reaction_effects : Dictionary[Reactions, Callable] = {
	Reactions.NONE 		: reset_reaction,
	Reactions.ANGERED 	: trigger_progressive_bad,
	Reactions.DELIGHTED : trigger_progressive_good,
	Reactions.STARTLED 	: trigger_one_off_bad,
	Reactions.BEMUSED 	: trigger_one_off_good
}

var mood_meter := 0.0
var current_mood := Moods.NEUTRAL
var current_progressive_effects := ProgressiveEffects.NONE


func _process(delta: float) -> void:
	# Gradual shift or resetting of the mood
	match current_progressive_effects:
		ProgressiveEffects.NONE:
			if mood_meter > 0.0:
				mood_meter = lerp(mood_meter, 0.0, idle_mood_deterioration * delta)
		ProgressiveEffects.NEGATIVE:
			mood_meter -= mood_change_speed * delta
		ProgressiveEffects.POSITIVE:
			mood_meter += mood_change_speed * delta


func receive_body_interaction(reaction: Reactions) -> void:
	pass


## Instant one time hit to the mood.
func trigger_one_off_bad() -> void:
	mood_meter -= 0.4


## Instant one time boost to the mood.
func trigger_one_off_good() -> void:
	mood_meter += 0.4


func trigger_progressive_bad() -> void:
	current_progressive_effects = ProgressiveEffects.NEGATIVE


func trigger_progressive_good() -> void:
	current_progressive_effects = ProgressiveEffects.POSITIVE


func reset_reaction() -> void:
	current_progressive_effects = ProgressiveEffects.NONE

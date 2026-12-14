extends Node2D
class_name PlanetState

signal got_happy
signal got_sad
signal got_neutral
signal reacted(reaction: Reactions)
#signal reacted(reaction: Reactions)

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
	Reactions.NONE 		: func no_reaction(): pass,
	Reactions.ANGERED 	: trigger_progressive_bad,
	Reactions.DELIGHTED : trigger_progressive_good,
	Reactions.STARTLED 	: trigger_one_off_bad,
	Reactions.BEMUSED 	: trigger_one_off_good
}
## Received every game tick but processed only once per frame for performance reasons
var received_interaction : Array[Reactions]

var mood_meter := 0.0:
	set(value):
		mood_meter = clamp(value, -1.0, 1.0)
var current_mood := Moods.NEUTRAL
var current_progressive_effects := ProgressiveEffects.NONE

@onready var reaction_timout := _create_timer(0.5, reset_reaction)


func _process(delta: float) -> void:
	# TODO: Make this a function to determine the priority. Get accumilation once Ben signals me the right amount
	var accumilation := 1
	if received_interaction.has(Reactions.STARTLED):
		reaction_effects[Reactions.STARTLED].call()
	elif received_interaction.has(Reactions.BEMUSED):
		reaction_effects[Reactions.BEMUSED].call()
	elif received_interaction.has(Reactions.ANGERED):
		#accumilation = received_interaction.count(Reactions.ANGERED)
		reaction_effects[Reactions.ANGERED].call()
	elif received_interaction.has(Reactions.DELIGHTED):
		#accumilation = received_interaction.count(Reactions.DELIGHTED)
		reaction_effects[Reactions.DELIGHTED].call()
	
	# Gradual shift or resetting of the mood
	match current_progressive_effects:
		ProgressiveEffects.NONE:
			if mood_meter > 0.0:
				mood_meter = lerp(mood_meter, 0.0, idle_mood_deterioration * delta)
		ProgressiveEffects.NEGATIVE:
			mood_meter -= mood_change_speed * accumilation * delta
		ProgressiveEffects.POSITIVE:
			mood_meter += mood_change_speed * accumilation * delta
	
	# Reset received interaction until next process (ticks will set it again)
	received_interaction.clear()


## Careful! Received every tick.
func receive_body_interaction(reaction: Reactions) -> void:
	received_interaction.append(reaction)


func reset_reaction() -> void:
	current_progressive_effects = ProgressiveEffects.NONE
	got_neutral.emit()


## Instant one time hit to the mood.
func trigger_one_off_bad() -> void:
	if not reaction_timout.is_stopped():
		mood_meter -= 0.4
	reaction_timout.start()
	reacted.emit()


## Instant one time boost to the mood.
func trigger_one_off_good() -> void:
	if not reaction_timout.is_stopped():
		mood_meter += 0.4
	reaction_timout.start()


func trigger_progressive_bad() -> void:
	current_progressive_effects = ProgressiveEffects.NEGATIVE
	reaction_timout.start()


func trigger_progressive_good() -> void:
	current_progressive_effects = ProgressiveEffects.POSITIVE
	reaction_timout.start()


func _create_timer(duration: float, callback: Callable, start := false, one_shot := true) -> Timer:
	var timer := Timer.new()
	timer.wait_time = duration
	timer.autostart = start
	timer.one_shot = one_shot
	timer.timeout.connect(callback)
	add_child(timer)
	
	return timer

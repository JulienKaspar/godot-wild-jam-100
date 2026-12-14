extends Node2D
class_name PlanetState

signal got_happy
signal got_sad
signal got_neutral
signal reacted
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

var mood_meter := 0.0:
	set(value):
		mood_meter = clamp(value, -1.0, 1.0)
var current_mood := Moods.NEUTRAL
var current_progressive_effects := ProgressiveEffects.NONE

@onready var reaction_timout := _create_timer(0.5, reset_reaction)


func _process(delta: float) -> void:
	print("mood_meter = " + str(mood_meter))
	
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
	reaction_effects[reaction].call()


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


func start_happyness() -> void:
	if current_mood == Moods.GOOD: return
	current_mood = Moods.GOOD
	happy_wearoff_timer.start()
	lonely_trigger_timer.stop()
	got_happy.emit()
	
	
func receive_body_interaction(reaction: Reactions) -> void:
	pass


func onsetting_loneliness() -> void:
	if current_mood == Moods.NEUTRAL: return
	current_mood = Moods.NEUTRAL
	lonely_trigger_timer.start()
	happy_wearoff_timer.stop()
	got_neutral.emit()

func start_loneliness() -> void:
	if current_mood == Moods.BAD: return
	current_mood = Moods.BAD
	got_sad.emit()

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
enum Reactions {
	NONE = 0,
	ANGERED = 1,
	DELIGHTED = 2,
	STARTLED = 3,
	BEMUSED = 4,
	
}

var mood_meter := 0.0
var current_mood := Moods.NEUTRAL
var current_reaction := Reactions.NONE

@onready var _startled_timer := _create_timer(10.0, _end_startled)
@onready var _bemused_timer := _create_timer(10.0, _end_bemused)


func _process(delta: float) -> void:
	# Gradual shift or resetting of the mood
	match current_reaction:
		Reactions.NONE:
			if mood_meter > 0.0:
				mood_meter = lerp(mood_meter, 0.0, idle_mood_deterioration * delta)
		Reactions.ANGERED:
			mood_meter -= mood_change_speed * delta
		Reactions.DELIGHTED:
			mood_meter += mood_change_speed * delta


## Instant one time hit to the mood.
func get_startled() -> void:
	current_reaction = Reactions.STARTLED
	mood_meter -= 0.4


## Instant one time boost to the mood.
func get_bemused() -> void:
	current_reaction = Reactions.STARTLED
	mood_meter += 0.4


func _end_startled() -> void:
	if current_reaction == Reactions.STARTLED:
		current_reaction = Reactions.NONE


func _end_bemused() -> void:
	if current_reaction == Reactions.BEMUSED:
		current_reaction = Reactions.NONE


func _create_timer(duration: float, callback: Callable, start := false, one_shot := true) -> Timer:
	var timer := Timer.new()
	timer.wait_time = duration
	timer.autostart = start
	timer.one_shot = one_shot
	timer.timeout.connect(callback)
	add_child(timer)
	
	return timer

extends Node2D
class_name PlanetState

signal got_happy
signal got_sad
signal got_neutral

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

@onready var lonely_trigger_timer := _create_timer(6.0, start_loneliness, true)
@onready var happy_wearoff_timer := _create_timer(5.0, onsetting_loneliness)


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
	
	
func receive_body_interaction(_reaction: Reactions) -> void:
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

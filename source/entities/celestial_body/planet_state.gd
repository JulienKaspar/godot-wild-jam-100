extends Node2D
class_name PlanetState

signal returned_to_happy
signal returned_to_sad
signal returned_to_neutral
signal reacted(reaction: Reactions)
signal stopped_reacting
signal sun_slapped
signal interaction_discovered(BodyInteraction)

const idle_mood_deterioration := 0.03
const mood_change_speed := 0.1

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
	AGGRAVATED = 3,
	JOLLIFIED = 4,
	KERFUFFLING = 5,
	KERFUFFLED = 6,
	SUN_SLAP = 22,
	
}
var reaction_effects : Dictionary[Reactions, Callable] = {
	Reactions.NONE 			: func no_reaction(): pass,
	Reactions.AGGRAVATED 	: _trigger_one_off_bad,
	Reactions.KERFUFFLING	: _trigger_one_off_good,
	Reactions.KERFUFFLED	: _trigger_one_off_bad,
	Reactions.JOLLIFIED 	: _trigger_one_off_good,
	Reactions.SUN_SLAP		: _trigger_sun_slap,
}
## Received every game tick but processed only once per frame for performance reasons
var received_interaction : Array[BodyInteraction]

var mood_meter := 0.0:
	set(value):
		mood_meter = clamp(value, -1.0, 1.0)
		Audio.update_music()
var current_mood := Moods.NEUTRAL

@onready var planet: CelestialBody = owner
@onready var reaction_countdown := Countdown.new(2.0, _reset_reaction)


## Careful! Received every tick.
func receive_body_interaction(interaction: BodyInteraction) -> void:
	received_interaction.append(interaction)


func _process(delta: float) -> void:
	_start_reaction()
	reaction_countdown.progress(delta * Game.level.game_speed)
	
	# Gradual shift or resetting of the mood
	if _is_sun():
		#average_mood_meter()
		var original_mood := mood_meter
		var drain_speed := 0.02
		var planets : Array[Node] = Game.level.planets.get_children()
		var sad_planet := false
		var mood_weight := 0
		for child in planets:
			if child is not CelestialBody: continue
			var body: CelestialBody = child
			if body.state.mood_meter < -0.9:
				mood_weight -= 1
				sad_planet = true
			if body.state.mood_meter > 0.9:
				mood_weight += 1
			
		if sad_planet:
			mood_meter -= drain_speed * delta * Game.level.game_speed
		elif mood_weight > 0:
			mood_meter += drain_speed * delta * Game.level.game_speed
		
		if mood_meter > original_mood:
			planet._body_parts.play_emote("heart_up")
		elif mood_meter < original_mood:
			planet._body_parts.play_emote("heart_down")
		else:
			if reaction_countdown.is_finished():
				_reset_reaction()
	
	elif mood_meter > 0.0:
		mood_meter = lerp(mood_meter, 0.0, idle_mood_deterioration * delta * Game.level.game_speed)


# TODO: This is starting to get messy :D
func _start_reaction() -> void:
	# First check for sun slap
	for interaction in received_interaction:
		if not interaction.reaction: continue
		if interaction.reaction == Reactions.NONE: continue
		if not reaction_countdown.is_finished(): continue
		
		var reaction_name : String = Reactions.find_key(interaction.reaction)
		reaction_name = reaction_name.to_lower()
		
		if interaction.reaction == Reactions.SUN_SLAP:
			reaction_effects[Reactions.SUN_SLAP].call()
			sun_slapped.emit()
			
			# Early return
			received_interaction.clear()
			return
	
	# Second check for negative reactions
	var found_negative_reaction := false
	for interaction in received_interaction:
		if not interaction.reaction: continue
		if interaction.reaction == Reactions.NONE: continue
		
		if not interaction.has_triggered:
			interaction_discovered.emit(interaction)

		var reaction_name : String = Reactions.find_key(interaction.reaction)
		reaction_name = reaction_name.to_lower()

		if interaction.reaction in [Reactions.AGGRAVATED, Reactions.KERFUFFLED]:
			reaction_effects[interaction.reaction].call()
			reacted.emit(reaction_name)
			var emote_name: String = BodyParts.EmoteTypes.find_key(interaction.emote).to_lower()
			planet._body_parts.play_emote(emote_name)
			found_negative_reaction = true
			break
	
	# Only check for positive reactions if no negative reactions
	if not found_negative_reaction:
		for interaction in received_interaction:
			if not interaction.reaction: continue
			if interaction.reaction == Reactions.NONE: continue

			if not interaction.has_triggered:
				interaction_discovered.emit(interaction)

			var reaction_name : String = Reactions.find_key(interaction.reaction)
			reaction_name = reaction_name.to_lower()
			if interaction.reaction in [Reactions.JOLLIFIED, Reactions.KERFUFFLING]:
				reaction_effects[interaction.reaction].call()
				var emote_name: String = BodyParts.EmoteTypes.find_key(interaction.emote).to_lower()
				planet._body_parts.play_emote(emote_name)
				reacted.emit(reaction_name)
				break
	
	# Reset received interaction until next process (ticks will set it again)
	received_interaction.clear()


func _reset_reaction() -> void:
	stopped_reacting.emit()
	if mood_meter > 0.3:
		returned_to_happy.emit()
	elif mood_meter < -0.3:
		returned_to_sad.emit()
	else:
		returned_to_neutral.emit()


## Instant one time hit to the mood.
func _trigger_one_off_bad() -> void:
	if reaction_countdown.is_finished():
		mood_meter -= 0.4
		reaction_countdown.reset(2.0)


## Instant one time boost to the mood.
func _trigger_one_off_good() -> void:
	if reaction_countdown.is_finished():
		mood_meter += 0.4
		reaction_countdown.reset(2.0)


func _trigger_sun_slap() -> void:
	if reaction_countdown.is_finished():
		mood_meter -= 0.1
		reaction_countdown.reset(2.5)


func _is_sun() -> bool:
	return planet.body_type == CelestialBody.BodyTypes.SUN


class Countdown:
	signal finished
	
	var current_value := 2.0
	var starting_value := 2.0
	
	func _init(original_start_value: float, callback: Callable) -> void:
		starting_value = original_start_value
		current_value = starting_value
		finished.connect(callback)
	
	func progress(delta: float) -> void:
		current_value = clamp(current_value - delta, 0.0, starting_value)
		if current_value == 0.0:
			finished.emit()
	
	func reset(custom_starting_value := starting_value) -> void:
		current_value = custom_starting_value
		starting_value = custom_starting_value
	
	func is_finished() -> bool:
		return current_value == 0.0

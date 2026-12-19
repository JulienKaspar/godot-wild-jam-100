extends Node2D
class_name PlanetState

signal returned_to_happy
signal returned_to_sad
signal returned_to_neutral
signal reacted(reaction: Reactions)
signal stopped_reacting
signal interaction_triggered(BodyInteraction)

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
const reaction_priority = [Reactions.SUN_SLAP, Reactions.AGGRAVATED, Reactions.JOLLIFIED]
var reaction_effects : Dictionary[Reactions, Callable] = {
	Reactions.NONE 			: func no_reaction(): pass,
	Reactions.AGGRAVATED 	: _trigger_one_off_bad,
	Reactions.KERFUFFLING	: _trigger_one_off_good,
	Reactions.KERFUFFLED	: _trigger_one_off_bad,
	Reactions.JOLLIFIED 	: _trigger_one_off_good,
	Reactions.SUN_SLAP		: _trigger_sun_slap,
}
## Received every game tick but processed only once per frame for performance reasons
var received_interactions : Array[BodyInteraction]

var interaction_countdown := 2.0
var active_interaction: BodyInteraction:
	set(value):
		active_interaction = value
		interaction_countdown = 2.0

var mood_meter := 0.0:
	set(value):
		mood_meter = clamp(value, -1.0, 1.0)
		Audio.update_music()
var current_mood := Moods.NEUTRAL
var sun_mood_countdown := 2.0

@onready var planet: CelestialBody = owner


## Careful! Received every tick.
func receive_body_interaction(interaction: BodyInteraction) -> void:
	received_interactions.append(interaction)


func _process(delta: float) -> void:
	var physics_delta = delta * Game.level.game_speed
	_handle_reactions_by_priority()
	if active_interaction:
		interaction_countdown -= physics_delta
		if interaction_countdown <= 0.0:
			_reset_reaction()

	# Gradual shift or resetting of the mood
	if _is_sun():
		#average_mood_meter()
		sun_mood_countdown -= physics_delta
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
			mood_meter -= drain_speed *  physics_delta
		elif mood_weight > 0:
			mood_meter += drain_speed * physics_delta

		# Hacky re-implementatino of the reaction system, 
		# since the sun's mood changes are not a BodyInteraction, but they display emotes similarly.
		if sun_mood_countdown <= 0:
			sun_mood_countdown = 2.0
			if mood_meter > original_mood:
				planet._body_parts.play_emote("heart_up")
			elif mood_meter < original_mood:
				planet._body_parts.play_emote("heart_down")
		elif mood_meter == original_mood:
			planet._body_parts.stop_emotes()

	elif mood_meter > 0.0:
		mood_meter = lerp(mood_meter, 0.0, idle_mood_deterioration * physics_delta)

# TODO: This is starting to get messy :D
func _handle_reactions_by_priority() -> void:
	# How this shall work:
	# Every reaction candidate for this frame has been collected in received_interactions.
	# We keep track of the currently running reaction, if any.
	# A higher priority reaction is allowed to cancel and overwrite a currently running reaction.
	# Otherwise, the reaction lasts as long as it lasts.

	# From a neutral state (no reaction is currently active)
	for reaction_type in reaction_priority:
		# We iterate over reactions by type (NOTE: Would be faster if we sorted them instead)
		# Only the first reaction actually triggers because we always return after resolving one,
		# that's where priority matters.

		if active_interaction != null and reaction_priority.find(reaction_type) <= reaction_priority.find(active_interaction.reaction):
			# Ignore any reactions whose priority is lower or the same as the currently
			# active reaction.
			continue

		for interaction in filter_interactions_by_reaction(received_interactions, reaction_type):
			var reaction_name : String = Reactions.find_key(interaction.reaction)
			reaction_name = reaction_name.to_lower()
			reacted.emit(reaction_name)

			active_interaction = interaction
			interaction_triggered.emit(interaction)
			reaction_effects[reaction_type].call(interaction)

			# If any reaction triggered this frame, we don't trigger any others.
			break

	# Don't receive interactions while on cooldown!
	received_interactions.clear()


func filter_interactions_by_reaction(interactions: Array[BodyInteraction], reaction_type: Reactions) -> Array[BodyInteraction]:
	var ret: Array[BodyInteraction] = []
	for interaction in interactions:
		if not interaction.reaction:
			continue
		if interaction.reaction == reaction_type:
			ret.append(interaction)
	return ret

func _reset_reaction() -> void:
	stopped_reacting.emit()
	if mood_meter > 0.3:
		returned_to_happy.emit()
	elif mood_meter < -0.3:
		returned_to_sad.emit()
	else:
		returned_to_neutral.emit()
	active_interaction = null


## Instant one time hit to the mood.
func _trigger_one_off_bad(interaction: BodyInteraction) -> void:
	mood_meter -= 0.4
	_reaction_with_emote(interaction)

## Instant one time boost to the mood.
func _trigger_one_off_good(interaction: BodyInteraction) -> void:
	mood_meter += 0.4
	_reaction_with_emote(interaction)

func _trigger_sun_slap(interaction: BodyInteraction) -> void:
	mood_meter -= 0.1

	# Decide who gets slapped at the moment the slap starts.
	var victims: Array[CelestialBody] = []
	for child in Game.level.planets.get_children():
		if child.global_position.distance_to(planet.global_position) < interaction.distance:
			victims.append(child)

	planet._body_parts.play_animation("aggravated")
	planet._body_parts.play_sun_slap()     # don't await this one, it ends when the animation ends
	await planet._body_parts.sun_slap_impacted

	for victim in victims:
		planet.slap_planet_away(victim, victim.global_position - planet.global_position)

func _reaction_with_emote(interaction: BodyInteraction):
	assert(interaction.emote != BodyParts.EmoteTypes.NONE, "Emote reaction missing emote: " + planet.name)

	var emote_name: String = BodyParts.EmoteTypes.find_key(interaction.emote).to_lower()
	planet._body_parts.play_emote(emote_name)

func _is_sun() -> bool:
	return planet.body_type == CelestialBody.BodyTypes.SUN

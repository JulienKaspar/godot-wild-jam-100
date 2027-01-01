extends Node2D
class_name PlanetState

const happy_threshold := 0.8
const sad_threshold := -0.8
const sun_happy_threshold := 0.3
const sun_sad_threshold := -0.3

signal interaction_triggered(BodyInteraction)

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
	AGGRAVATED = 3,
	JOLLIFIED = 4,
	KERFUFFLING = 5,
	KERFUFFLED = 6,
	SUN_SLAP = 22,
	SLAPPED = 23,
}
const reaction_priority_list = [
	Reactions.SUN_SLAP, 
	Reactions.SLAPPED,
	Reactions.KERFUFFLED, 
	Reactions.KERFUFFLING, 
	Reactions.AGGRAVATED, 
	Reactions.JOLLIFIED
]
var reaction_effects : Dictionary[Reactions, Callable] = {
	Reactions.NONE 			: func no_reaction(_interaction: BodyInteraction): pass,
	Reactions.AGGRAVATED 	: func no_reaction(_interaction: BodyInteraction): pass,
	Reactions.KERFUFFLING	: func no_reaction(_interaction: BodyInteraction): pass,
	Reactions.KERFUFFLED	: func no_reaction(_interaction: BodyInteraction): pass,
	Reactions.JOLLIFIED 	: func no_reaction(_interaction: BodyInteraction): pass,
	Reactions.SUN_SLAP		: _trigger_sun_slap,
	Reactions.SLAPPED		: _trigger_one_off_bad,
}
## Received every game tick but processed only once per frame for performance reasons
var received_interactions : Array[BodyInteraction]

var interaction_countdown := 2.0
var active_interaction: BodyInteraction

var mood_meter := 0.0:
	set(value):
		value = clamp(value, -1.0, 1.0)
		previous_mood_meter = mood_meter
		mood_meter = value
		Audio.update_music()
var previous_mood_meter := 0.0
var current_mood := Moods.NEUTRAL
var sun_mood_countdown := 2.0

@onready var planet: CelestialBody = owner

# SUper hacky sun face fix 1h before submit
var _sun_face := ""

## Careful! Received every tick.
func receive_body_interaction(interaction: BodyInteraction):
	received_interactions.append(interaction)


func _process(delta: float):
	var physics_delta = delta * Game.level.game_speed
	interaction_countdown -= physics_delta

	_handle_reactions_by_priority()

	# Gradual shift or resetting of the mood
	if _is_sun():
		#average_mood_meter()
		var original_mood := mood_meter
		var drain_speed := 0.02
		var planets : Array[Node] = Game.level.planets.get_children()
		var planet_count := planets.size()
		var mood_weight := 0
		for child in planets:
			if child is not CelestialBody: continue
			var body: CelestialBody = child
			if body.state.mood_meter <= PlanetState.sad_threshold:
				mood_weight -= 1
			if body.state.mood_meter >= PlanetState.happy_threshold:
				mood_weight += 1

		if mood_weight == 0:
			pass
		elif mood_weight < planet_count * 0.333:
			mood_meter -= drain_speed * physics_delta
		elif mood_weight == planet_count:
			mood_meter += (drain_speed * 3.0) * physics_delta

		# Since the sun's mood changes are not a BodyInteraction, but they display emotes similarly,
		# it just gets its own countdown.
		sun_mood_countdown -= physics_delta
		if sun_mood_countdown <= 0:
			sun_mood_countdown = 2.0
			if mood_meter > original_mood:
				planet._body_parts.play_emote("heart_up")
			elif mood_meter < original_mood:
				planet._body_parts.play_emote("heart_down")
			else:
				planet._body_parts.stop_emotes()

		_set_sun_bark()
		_set_sun_face()

	else:
		_continuous_reaction_mood_effects(physics_delta)
		var maximum_happy := mood_meter == 1.0
		var maximum_sad := mood_meter  == -1.0
		var just_maxxed_mood := (maximum_happy or maximum_sad) and mood_meter != previous_mood_meter
		var is_fighting := active_interaction and [Reactions.KERFUFFLING, Reactions.KERFUFFLED].has(active_interaction.reaction)
		
		if not active_interaction or (just_maxxed_mood and not is_fighting):
			set_face_to_mood()
		if just_maxxed_mood:
			planet._body_parts.play_maxxed_mood_emote()


func set_face_to_mood() -> void:
	if mood_meter > happy_threshold:
		planet._body_parts.play_animation("good")
		planet.current_barks = [planet.default_bark_happy]
	elif mood_meter < sad_threshold:
		planet._body_parts.play_animation("bad")
		planet.current_barks = [planet.default_bark_sad]
	else:
		planet._body_parts.play_animation("neutral")
		planet.current_barks = [planet.default_bark_regular]


func _continuous_reaction_mood_effects(delta: float) -> void:
	if active_interaction:
		match active_interaction.reaction:
			PlanetState.Reactions.JOLLIFIED:
				mood_meter += mood_change_speed * delta
			PlanetState.Reactions.AGGRAVATED:
				mood_meter -= mood_change_speed * delta
			PlanetState.Reactions.KERFUFFLING:
				mood_meter += mood_change_speed * delta
			PlanetState.Reactions.KERFUFFLED:
				mood_meter -= mood_change_speed * delta
	
	elif mood_meter > 0.0:
		mood_meter = lerp(mood_meter, 0.0, idle_mood_deterioration * delta)


func _set_sun_bark():
	if mood_meter <= PlanetState.sad_threshold:
		planet.current_bark = "Some guests are unhappy! [shake rate=20.0 level=20]GUSTAVE!![/shake] [shake rate=35.0 level=30]FIX IT!![/shake]"
		return

	var early_bark = _sun_get_early_bark()
	if mood_meter >= PlanetState.happy_threshold:
		if early_bark:
			planet.current_barks = [early_bark]
		else:
			planet.current_barks = ["What a great party! I shall invite more guests!"]
	elif mood_meter <= PlanetState.sad_threshold:
		planet.current_barks = ["Some guests are unhappy! [shake rate=20.0 level=20]GUSTAVE!![/shake] [shake rate=35.0 level=30 connected=1]FIX IT!![/shake]"]
	else:
		if early_bark:
			planet.current_barks = [early_bark]
		else:
			planet.current_barks = ["Ah, the party is not catastrophic. I am whelmed."]

func _sun_get_early_bark() -> String:
	var guests: Array[CelestialBody]
	guests.assign(Game.level.planets.get_children())
	match guests.size():
		0:
			return "[wave freq=8.0 amp=20][shake rate=10.0 level=10]Gustave![/shake][/wave]  Would you be so kind as to let our first guest in?"
		1:
			return "Welcome, {guest_name}, you're my first guest! The others will arrive shortly.".format({"guest_name": guests[0].name})
		2, 3:
			return "Time to get this [wave amp=50.0 freq=5.0]ball[/wave] rolling. More guests!"

	return ""

func _set_sun_face():
	var new_face := "neutral"
	if mood_meter > sun_happy_threshold:
		new_face = "good"
	elif mood_meter < sun_sad_threshold:
		new_face = "bad"

	if new_face != _sun_face:
		_sun_face = new_face
		planet._body_parts.play_animation(new_face)

func _handle_reactions_by_priority():
	# Some notes on how this is meant to work:
	# `active_interaction` tracks the currently running reaction, if any.
	# A higher priority reaction is allowed to cancel and overwrite it.
	# Once the `interaction_countdown` runs out a different reaction can replace it or it is reset.
	
	# Here we go through each possible interaction by a reaction_priority_list.
	# We do a bunch of checks and by the end we see if the reaction is actually in the `received_interactions`.
	# If yes, we update the active interaction.
	
	var time_to_replace_reaction := interaction_countdown <= 0.0 and active_interaction
	
	var valid_reaction_found := false
	for reaction_type in reaction_priority_list:
		
		if active_interaction:
			var priority_interaction_received := reaction_priority_list.find(reaction_type) <= reaction_priority_list.find(active_interaction.reaction)
			if not priority_interaction_received: continue
		
			if not time_to_replace_reaction and not priority_interaction_received: break
		
		# Every reaction candidate for this frame has been collected in received_interactions.
		var matching_interactions := filter_interactions_by_reaction(received_interactions, reaction_type)
		if matching_interactions.is_empty(): continue
		var first_interaction := matching_interactions[0]
		
		var same_reaction_again := active_interaction and first_interaction.reaction == active_interaction.reaction
		if same_reaction_again: 
			valid_reaction_found = true
			continue
		
		valid_reaction_found = true
		active_interaction = first_interaction
		reaction_effects[reaction_type].call(first_interaction)
		_reaction_with_emote(first_interaction)
		interaction_triggered.emit(first_interaction)
		_reset_interaction_countdown()
		# If any reaction triggered this frame, we don't trigger any others.
		break
	
	var nothing_to_react_to := time_to_replace_reaction and not valid_reaction_found
	if nothing_to_react_to: 
		_reset_reaction()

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


func _reset_interaction_countdown() -> void:
	interaction_countdown = 2.0


func _reset_reaction():
	active_interaction = null
	set_face_to_mood()
	planet._body_parts.stop_emotes()
	

func _trigger_one_off_bad(_interaction: BodyInteraction):
	mood_meter -= 0.4

func _trigger_one_off_good(_interaction: BodyInteraction):
	# NOTE: Commented out bits hide emotes when they're repeating on a max happy planet.
	# This could be un-commented if we could indicate max happy planets some other way.

	#var was_already_full := mood_meter > 0.9
	mood_meter += 0.4

	# if was_already_full and interaction.has_triggered: 
	# 	planet._body_parts.stop_emotes()
	# else:

func _trigger_sun_slap(interaction: BodyInteraction):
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
	if interaction.emote == BodyParts.EmoteTypes.NONE:
		planet._body_parts.stop_emotes()
		return

	var emote_name: String = BodyParts.EmoteTypes.find_key(interaction.emote).to_lower()

	var emotes := planet._body_parts.emotes
	var is_new_emote := not (emotes.visible and emotes.animation == emote_name)
	planet._body_parts.play_emote(emote_name)
	if is_new_emote:
		# Play sound for new emotes.
		Audio.play_planet_reaction(planet, interaction.reaction)

func _is_sun() -> bool:
	return planet.body_type == CelestialBody.BodyTypes.SUN

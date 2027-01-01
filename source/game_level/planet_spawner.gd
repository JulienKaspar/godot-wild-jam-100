class_name PlanetSpawner
extends Node2D

const PLANET_DIR := "res://resources/planets/"
static var planets: Array[LoadedPlanet] = _load_planets()

@onready var clickable_area: Area2D = %Clickable
@onready var curtains: AnimatedSprite2D = %Curtains
@onready var game_level: GameLevel = owner

var planet_to_spawn: CelestialBody
var next_planet_idx := 0

# Spawns are based on real life time, not physics time, likely a temp solution.
var last_spawn := 0.0
const SPAWNER_COOLDOWN := 15.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	clickable_area.input_event.connect(input_event)
	EventBus.debug_spawn_planet.connect(prepare_next_spawn)
	prepare_next_spawn.call_deferred()
	planets = _load_planets()

func input_event(_viewport: Node, event: InputEvent, _shape_idx: int):
	if event is InputEventMouseButton:
		var e = event as InputEventMouseButton
		if e.button_index == MOUSE_BUTTON_LEFT and e.is_pressed():
			spawn_planet(Vector2(50, 50))


func prepare_random_spawn() -> void:
	prepare_spawn(
		PlanetSpawner.random_point_in_ring(600, 1200, Game.level.sun.position), 
		PlanetSpawner.random_planet_name()
	)


func prepare_next_spawn() -> void:
	if next_planet_idx == planets.size(): 
		print("Ran out of planets to spawn!")
		return
	
	var target_planet := planets[next_planet_idx]
	var orbit_distance := target_planet.spawn_distance
	if orbit_distance != 0.0:
		prepare_spawn(
			PlanetSpawner.random_point_in_ring(orbit_distance, orbit_distance, Game.level.sun.position), 
			planets[next_planet_idx].name
		)
	else:
		prepare_spawn(
			PlanetSpawner.random_point_in_ring(600, 1200, Game.level.sun.position), 
			planets[next_planet_idx].name
		)
	
	next_planet_idx += 1


func prepare_spawn(pos: Vector2, planet_name: String):
	position = pos

	# Fade in.
	EventBus.planet_spawner_appears.emit(self)
	self.modulate.a = 0.0
	visible = true
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 1.0)

	await tween.finished

	_set_planet_by_name(planet_name)


static func random_point_in_ring(min_radius: float, max_radius: float, center=Vector2.ZERO) -> Vector2:
	var length := sqrt(randf_range(min_radius * min_radius, max_radius * max_radius))
	return center + Vector2.from_angle(randf() * TAU) * length

static func random_planet_name() -> String:
	return planets.pick_random().name


func spawn_planet(initial_vel: Vector2) -> void:
	if not planet_to_spawn:
		# NOTE: This can happen if the curtains are clicked during the fade-in.
		# Currently player must wait for the fade-in to finish.
		push_warning("No planet to spawn!")
		return
	if curtains.animation == "curtain_opening_anim":
		return

	EventBus.planet_spawner_activates.emit(self, planet_to_spawn)
	curtains.animation = "curtain_opening_anim"

	planet_to_spawn.reparent(Game.level.planets)
	planet_to_spawn.line.visible = true

	# TODO: Maybe initial velocity should just be a float where positive means clockwise, 
	# its direction always tangential to the sun.
	planet_to_spawn.initial_velocity = initial_vel
	planet_to_spawn._register_in_orbit_solver()
	EventBus.request_planet_select.emit(planet_to_spawn)
	last_spawn = Time.get_ticks_msec()

	game_level.sun.state.mood_meter = 0.0

	await curtains.animation_looped

	curtains.animation = "curtain_anim"
	visible = false
	planet_to_spawn = null

func _set_planet_by_name(planet_name: String) -> CelestialBody:
	var planet_scene: PackedScene
	for loaded_planet in planets:
		if loaded_planet.name == planet_name:
			planet_scene = loaded_planet.scene
	if not planet_scene:
		push_warning("No planet named ", planet_name)
		return planet_to_spawn
	if planet_to_spawn:
		planet_to_spawn.queue_free()
	planet_to_spawn = planet_scene.instantiate()
	add_child(planet_to_spawn)
	curtains.modulate.a = 1.0
	planet_to_spawn.line.visible = false
	return planet_to_spawn


static func _load_planets() -> Array[LoadedPlanet]:
	print("Creating semi-random planet list:")
	var unsorted_list: Array[LoadedPlanet] = []
	var sorted_list: Array[LoadedPlanet] = []
	var tutorial_sequences_spotted : Array[String]
	
	# Find all planets and load them
	for file in ResourceLoader.list_directory(PLANET_DIR):
		if file.ends_with(".tscn"):
			var scene: PackedScene = load(PLANET_DIR + file)
			var planet_instance := scene.instantiate()
			var planet_name := planet_instance.name
			var spawn_distance: float = planet_instance.spawning_distance
			
			var tutorial_sequence: String
			var tutorial_step: int
			var first_word := file.get_basename().split("_")[0]
			if first_word.length() == 2:
				tutorial_sequence = first_word[0]
				if not tutorial_sequences_spotted.has(tutorial_sequence):
					tutorial_sequences_spotted.append(tutorial_sequence)
				tutorial_step = int(first_word[1])
				
			unsorted_list.append(LoadedPlanet.new(planet_name, scene, tutorial_sequence, tutorial_step, spawn_distance, file.get_basename()))
	
	# Pick a random tutorial sequence
	var chosen_sequence: String = tutorial_sequences_spotted.pick_random()
	
	# Sort planet sequence. Starting with the tutorial sequence
	var found_tutorial_steps := true
	var current_step := 1
	while found_tutorial_steps:
		var found_one := false
		for planet in unsorted_list:
			if planet.file_name[0] == chosen_sequence and planet.file_name[1] == str(current_step):
				sorted_list.append(planet)
				print("Next planet = " + planet.name)
				unsorted_list.remove_at(unsorted_list.find(planet))
				current_step += 1
				found_one = true
				break
		if not found_one:
			found_tutorial_steps = false
	
	# Shuffle remaining planets, but avoid planets that are impossible to please in the chosen sequence
	var unused_planets: Array[LoadedPlanet]
	unsorted_list.shuffle()
	
	# Check all interactions if the next planet with all planets in the already sorted list
	for next_planet in unsorted_list:
		
		if check_if_planet_can_be_happy(next_planet, sorted_list):
			sorted_list.append(next_planet)
			print("Picked planet = " + next_planet.name)
		else:
			unused_planets.append(next_planet)
			print("Filtered out planet = " + next_planet.name)
	
	# Shuffle in the last planets
	var last_planets: Array[LoadedPlanet]
	unused_planets.shuffle()
	for next_planet in unused_planets:
		if check_if_planet_can_be_happy(next_planet, sorted_list):
			print("Late addition = " + str(next_planet.name))
		else:
			print("Filtered out again = " + str(next_planet.name))
			last_planets.append(next_planet)
	
	last_planets.shuffle()
	for last_planet in last_planets:
		print("Finally added = " + str(last_planet.name))
		sorted_list.append(last_planet)
	
	return sorted_list


static func check_if_planet_can_be_happy(inspected_planet: LoadedPlanet, already_picked_planets: Array[LoadedPlanet]) -> bool:
	var inspected_planet_instance: CelestialBody = inspected_planet.scene.instantiate()
	
	# Ice, fire and life planets can always be happy from the sun
	var body_type_string: String = inspected_planet_instance.BodyTypes.find_key(inspected_planet_instance.body_type)
	if body_type_string.contains("WATER") or body_type_string.contains("ICE") or body_type_string.contains("FIRE"):
		print("Zoned planets can always be happy")
		return true
	
	if body_type_string.contains("RADIOACTIVE"):
		if count_radioactive_planets(already_picked_planets) >= 1:
			print("No more than one radioactive around the sun early on")
			return false
		else:
			print("One radioactive planet allowed around the sun")
			return true
	
	# Check every picked planet if it can match with the inspected planet
	for picked_planet in already_picked_planets:
		print("Checking if " + str(inspected_planet.name) + " can like " + str(picked_planet.name))
		var any_matching_negative_interactions := false
		var any_matching_positive_interactions := false
		
		var picked_planet_instance: CelestialBody = picked_planet.scene.instantiate()
		for interaction in inspected_planet_instance.interactions:
			if interaction.reaction == PlanetState.Reactions.NONE:
				continue
			
			for body_trait in interaction.trait_any:
				# Check if there's a matching interaction
				if (
					(body_trait.planet_type == BodyTraits.PlanetTypes.NONE or body_trait.planet_type == BodyTraits.get_planet_type_from_celestial_body(picked_planet_instance)) and
					(body_trait.satelite == BodyTraits.Satelites.NONE or body_trait.satelite == BodyTraits.get_satelite_from_celestial_body(picked_planet_instance)) and
					(body_trait.size == BodyTraits.Sizes.NONE or body_trait.size == BodyTraits.get_size_from_celestial_body(picked_planet_instance))
				):
					if interaction.reaction == PlanetState.Reactions.JOLLIFIED: 
						any_matching_positive_interactions = true
					else:
						any_matching_negative_interactions = true
					break
		
		if any_matching_positive_interactions and not any_matching_negative_interactions: 
			if check_if_other_planet_hates_them(inspected_planet, picked_planet):
				print("Yeah, but it's not mutual.")
				break
			print("Yes")
			return true
		print("Nope")
	
	print("They would like nobody")
	return false


static func check_if_other_planet_hates_them(inspected_planet: LoadedPlanet, picked_planet: LoadedPlanet) -> bool:
	var inspected_planet_instance: CelestialBody = inspected_planet.scene.instantiate()
	var picked_planet_instance: CelestialBody = picked_planet.scene.instantiate()
	
	var any_matching_negative_interactions := false
	
	for interaction in picked_planet_instance.interactions:
		for body_trait in interaction.trait_any:
			# Check if there's a matching interaction
			if (
				(body_trait.planet_type == BodyTraits.PlanetTypes.NONE or body_trait.planet_type == BodyTraits.get_planet_type_from_celestial_body(inspected_planet_instance)) and
				(body_trait.satelite == BodyTraits.Satelites.NONE or body_trait.satelite == BodyTraits.get_satelite_from_celestial_body(inspected_planet_instance)) and
				(body_trait.size == BodyTraits.Sizes.NONE or body_trait.size == BodyTraits.get_size_from_celestial_body(inspected_planet_instance))
			):
				if interaction.reaction != PlanetState.Reactions.JOLLIFIED: 
					any_matching_negative_interactions = true
				break
	
	if any_matching_negative_interactions: 
		return true
	return false


static func count_radioactive_planets(loaded_planets: Array[LoadedPlanet]) -> int:
	var counter := 0
	
	for planet in loaded_planets:
		if planet.file_name.contains("radioactive"):
			counter += 1
	
	return counter


class LoadedPlanet:
	var name: String
	var scene: PackedScene
	var tutorial_sequence: String
	var tutorial_step: int
	var spawn_distance : float
	var file_name: String
	
	func _init(
			_name: String,
			_scene: PackedScene,
			_tutorial_sequence: String,
			_tutorial_step: int,
			_spawn_distance: float,
			_file_name: String
	) -> void:
		name = _name
		scene = _scene
		tutorial_sequence = _tutorial_sequence
		tutorial_step = _tutorial_step
		spawn_distance = _spawn_distance
		file_name = _file_name

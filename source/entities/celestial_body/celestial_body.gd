@tool
extends Node2D
class_name CelestialBody

enum BodyTypes {
	SUN = 0,
	
	WATER_BODY_ADULT = 2,
	WATER_BODY_SENIOR = 20,
	WATER_BODY_TINY = 200,
	
	FIRE_BODY_ADULT = 3,
	FIRE_BODY_SENIOR = 30,
	FIRE_BODY_TINY = 300,
	
	GAS_BODY_ADULT = 4,
	GAS_BODY_SENIOR = 40,
	GAS_BODY_TINY = 400,
	
	ICE_BODY_ADULT = 5,
	ICE_BODY_SENIOR = 50,
	ICE_BODY_TINY = 500,
	
	RADIOACTIVE_BODY_ADULT = 6,
	RADIOACTIVE_BODY_SENIOR = 60,
	RADIOACTIVE_BODY_TINY = 600,
	
	BARREN_BODY_ADULT = 7,
	BARREN_BODY_SENIOR = 70,
	BARREN_BODY_TINY = 700,
}
enum FaceTypes {
	SUN = 0,
	JULES = 1,
	BUBU = 2,
	HUGO = 3,
	HENRI = 4,
	JOSEPHINE = 5,
	LOUIS = 6,
	MARGUERITE = 7,
	HELOISE = 8,
}
enum RingTypes {
	None = 0,
	PINK_RING = 1,
	SPARKLY_ICE_RING = 2,
	SPARKLY_MILITARY_SPACE_POTATO_RING = 3,
}
enum Atmospheres {
	NONE = 0,
	ATMOSPHERE_ICE = 1,
	ATMOSPHERE_RADIOACTIVE = 2,
	ATMOSPHERE_RADIOACTIVE_GLOW = 3,
	ATMOSPHERE_FIRE = 4,
	ATMOSPHERE_SUN = 5,
	ATMOSPHERE_WATER = 6,
}

# Configuration
@export_group("Personality")
@export var body_type := BodyTypes.WATER_BODY_ADULT:
	set(value):
		body_type = value
		if _body_parts:
			_body_parts.init_body_type(value)
@export var face_type := FaceTypes.JULES:
	set(value):
		face_type = value
		if _body_parts:
			_body_parts.init_face_type(value)
@export var ring_type := RingTypes.None:
	set(value):
		ring_type = value
		if _body_parts:
			_body_parts.init_ring_type(value)
@export var atmosphere_type := Atmospheres.NONE:
	set(value):
		atmosphere_type = value
		if _body_parts:
			_body_parts.init_atmpshere_type(value)
@export var interactions: Array[BodyInteraction]
@export var lore: String
@export_enum("Male", "Female") var gender := "Male"
@export var default_bark_regular := "Hmm, this is not my ideal orbit."
@export var default_bark_happy := "This is the best party ever!"
@export var default_bark_sad := "YOUR MAJESTY! THIS PARTY IS TERRIBLE!"
var current_barks: Array[String]:
	set(value):
		var changed := not is_same(value, current_barks)
		current_barks = value
		if changed:
			EventBus.bark_changed.emit(self)

@export_group("Element Transforms")
@export_range(0.5, 1.5) var body_scale := 1.0:
	set(value):
		body_scale = value
		if _body_parts:
			_body_parts.body.scale = (Vector2.ONE * value) * 0.252
@export var face_offset := Vector2.ZERO:
	set(value):
		face_offset = value
		if _body_parts:
			_body_parts.face.position = face_offset
@export_range(-1.0, 1.0) var face_rotation := 0.0:
	set(value):
		face_rotation = value
		if _body_parts:
			_body_parts.face.rotation = value
@export_range(0.5, 1.5) var face_scale := 1.0:
	set(value):
		face_scale = value
		if _body_parts:
			_body_parts.face.scale = (Vector2.ONE * value) * 0.252
@export_range(0.5, 2.0) var atmosphere_scale := 1.0:
	set(value):
		atmosphere_scale = value
		if _body_parts:
			_body_parts.atmospheres.scale = (Vector2.ONE * value) * 0.252
@export var ring_rotation := 0.0:
	set(value):
		ring_rotation = value
		if _body_parts:
			_body_parts.rings.rotation = value
@export_range(0.5, 1.5) var ring_scale := 1.0:
	set(value):
		ring_scale = value
		if _body_parts:
			_body_parts.rings.scale = (Vector2.ONE * value) * 0.252
@export var ring_flip := false:
	set(value):
		ring_flip = value
		if _body_parts:
			_body_parts.rings.flip_h = value

# Local reference variables
@onready var _body_parts: BodyParts = %BodyParts
@onready var moons: Node2D = %Moons
@onready var line: OrbitLine = %OrbitLine
@onready var clickable_area: Area2D = %ClickableArea
@onready var clickable_area_debug: ReferenceRect = %ClickableAreaDebug
@onready var collision_shape: CollisionShape2D = %Collision
@onready var light: PointLight2D = $CelestialLight
@onready var state: PlanetState = $PlanetState
@onready var traits := BodyTraits.new()
@onready var drag_highlight: Sprite2D = %DragHighlight

@export_group("Orbit Physics")
@export var initial_velocity := Vector2.RIGHT * 10.0
@export var spawning_distance := 0.0
@export var sun_interaction : BodyInteraction
@export var corentin_bully_interaction: BodyInteraction
@export var zaza_bully_interaction: BodyInteraction
@export var slapped_by_sun_reaction: BodyInteraction
@export var draggable := true
@export var interaction_arc_radius := 400
@export var self_register_physics := false

@export_group("Light Properties")
@export var light_radius := 100.0:
	set(value):
		light_radius = value
		if light:
			light.texture_scale = value

@export var light_energy := 1.0:
	set(value):
		light_energy = value
		if light:
			light.energy = value

@export var light_color := Color.WHITE:
	set(value):
		light_color = value
		if light:
			light.color = value

var is_physics_registered := false

var drag_acceleration: float = 10.0
var drag_start_pos: Vector2
var drag_offset_accumulate: Vector2
var drag_length := 0.0
var _last_frame_position: Vector2
var motion_frame_delta: Vector2

var solver_interactions:Array[OrbitalInteractionResource]

var is_potentially_hovered := false
var is_hovered := false:
	get:
		return Game.level.hovered_body == self
	set(value):
		if value:
			z_index = 1
			_body_parts.anim_hover_scale()
		else:
			z_index = 0
			_body_parts.anim_unhover_scale()
var is_selected :bool:
	get:
		return Game.level.selected_body == self
var is_grabbed := false:
	get:
		return Game.level.grabbed_body == self

# Position on previous frame. Used to accumulate total distance travelled.
# (Which is used to keep the trail looking sexy.)
var _prev_position := Vector2.ZERO
var _total_travel := 0.0

@onready var body_name: String = self.name

func _draw():
	if Engine.is_editor_hint(): return

	if !OS.has_feature("editor"):
		return

	if not (Game.debug_show_interaction_lines and is_hovered and is_physics_registered):
		return

	for i in range(interactions.size()):
		if i >= solver_interactions.size():
			push_warning("An interaction is being ignored, likely because it was added AFTER registering to the physics system!")
			continue
		var reacting_bodies:Array[Node2D] = Game.level.orbit_solver.get_all_reacting_bodies(solver_interactions[i])
		for body:Node2D in reacting_bodies:
			draw_line(Vector2.ZERO, to_local(body.global_position), Color.AQUAMARINE, 2)
			
			var dir:Vector2 = global_position.direction_to(body.global_position)
			var angle 	:= dir.angle()
			var arc_half_radius 	:= interaction_arc_radius / 2.0
			draw_arc(Vector2.ZERO, interactions[i].distance, 
				angle - arc_half_radius / (2 * PI * interactions[i].distance), angle + arc_half_radius / (2 * PI * interactions[i].distance), 
				10, Color.AQUAMARINE, 2, true)

func _ready() -> void:
	_body_parts.init_body_type(body_type)
	_body_parts.init_face_type(face_type)
	_body_parts.init_atmpshere_type(atmosphere_type)
	_body_parts.init_ring_type(ring_type)
	
	if Engine.is_editor_hint(): return
	
	drag_highlight.visible = false
	traits.init_from_starting_configuration(self)
	
	clickable_area.mouse_entered.connect(_on_hovered)
	clickable_area.mouse_exited.connect(_on_unhovered)
	clickable_area.input_event.connect(_on_clicked)
	
	# Connect animations playing when state changes
	state.returned_to_happy.connect(_body_parts.play_animation.bind("good"))
	state.returned_to_neutral.connect(_body_parts.play_animation.bind("neutral"))
	state.returned_to_sad.connect(_body_parts.play_animation.bind("bad"))
	state.stopped_reacting.connect(_body_parts.stop_emotes)
	
	state.interaction_triggered.connect(on_interaction_triggered)
	
	# Add some inherent BodyInteractions
	if body_type != BodyTypes.SUN: 
		interactions.append(sun_interaction)
	#var body_type_string: String = BodyTypes.find_key(body_type)
	#if body_type_string.contains("WATER") or body_type_string.contains("GAS") or body_type_string.contains("ICE") or body_type_string.contains("RADIOACTIVE"):
	#	interactions.append(corentin_bully_interaction)
	#if body_type_string.contains("ADULT") or body_type_string.contains("SENIOR"):
	#	interactions.append(zaza_bully_interaction)

	if self_register_physics:
		# NOTE: Make sure this happens after sun interaction has been added!!
		_register_in_orbit_solver()
		
	line.body = self
	
	EventBus.zoom_changed.connect(on_zoom_change)
	EventBus.debug_toggle_clickable_areas.connect(on_toggle_debug_clickable_areas)

	current_barks = [default_bark_regular]

func on_toggle_debug_clickable_areas(enable: bool):
	clickable_area_debug.visible = enable

func on_zoom_change(new_zoom: float):
	if new_zoom < 1.0:
		clickable_area.scale = Vector2(1.0/new_zoom, 1.0/new_zoom)

func on_interaction_triggered(interaction: BodyInteraction):
	var reaction_name: String = PlanetState.Reactions.find_key(interaction.reaction).to_lower()
	if not _body_parts.face.animation.contains(reaction_name):
		_body_parts.play_animation(reaction_name)

	if interaction.barks and not state.interaction_has_barked:
		var eligible_barks: Array[Bark]
		var specific_barks: Array[Bark]
		var generic_barks: Array[Bark]
		for bark in interaction.barks:
			if not bark: continue
			if bark.planet_name and not bark.planet_name.is_empty():
				if bark.planet_name == name:
					specific_barks.append(bark)
				continue
			if bark.trait_any:
				for bark_trait: BodyTraits in bark.trait_any:
					var is_match := (
						(bark_trait.planet_type == BodyTraits.PlanetTypes.NONE or bark_trait.planet_type == traits.planet_type) and
						(bark_trait.satelite == BodyTraits.Satelites.NONE or bark_trait.satelite == traits.satelite) and 
						(bark_trait.size == BodyTraits.Sizes.NONE or bark_trait.size == traits.size)
					)
					var is_generic := (
						bark_trait.planet_type == BodyTraits.PlanetTypes.NONE and 
						bark_trait.satelite == BodyTraits.Satelites.NONE and 
						bark_trait.size == BodyTraits.Sizes.NONE
					)
					if is_match and not is_generic:
						specific_barks.append(bark)
						break
					if is_match and is_generic:
						generic_barks.append(bark)
						break
			else:
				generic_barks.append(bark)
		
		# Prefer specific barks over generic ones
		if specific_barks:
			eligible_barks.assign(specific_barks)
		else:
			eligible_barks.assign(generic_barks)
		
		if eligible_barks:
			var planets: Array[Node]
			planets.assign(Game.level.planets.get_children())
			if planets.size() < 3:
				current_barks = [eligible_barks[0].line]
			else:
				current_barks.clear()
				for bark in eligible_barks:
					current_barks.append(bark.line)
			state.interaction_has_barked = true
	
	elif name != "Sun":
		if state.mood_meter >= state.happy_threshold:
			current_barks = [default_bark_happy]
		elif state.mood_meter <= state.sad_threshold:
			current_barks = [default_bark_sad]
		else:
			current_barks = [default_bark_regular]
		

	var interaction_discovered = not interaction.has_triggered
	interaction.has_triggered = true
	if interaction_discovered:
		EventBus.interaction_discovered.emit(self, interaction)

#func _exit_tree():
#	if is_physics_registered:
		# NOTE: Not sure what this was intended for, but all it does is an error when restarting/going to main menu.
		# remove_body() instead also throws index error.
#		Game.level.orbit_solver.remove_child(self)

## Add it to the orbit solver in the level so that the planets move.
func _register_in_orbit_solver() -> void:
	if not Game.level.orbit_solver:
		printerr("No orbit solver found. Could not register planet to orbit solver!")
		return

	var solver_iteractions:Array[OrbitalInteractionResource]
	for interaction in interactions:
		solver_iteractions.append(interaction.to_solver_resource(self))
	
	var unique_id := -1	
	if body_name != "":
		unique_id = body_name.hash()
	var trait_mask = 0
	if traits:
		trait_mask = traits.trait_to_mask()

	Game.level.orbit_solver.register_body(self, initial_velocity, unique_id, trait_mask, solver_iteractions)
	solver_interactions.append_array(solver_iteractions)
	is_physics_registered = true

func _input(event:InputEvent) -> void:
	if is_grabbed and event is InputEventMouseMotion:
		drag_offset_accumulate += event.relative

func _process(delta: float) -> void:
	if Engine.is_editor_hint(): return

	if is_physics_registered:
		_update_orbit_and_position(delta)

	motion_frame_delta = global_position - _last_frame_position
	_last_frame_position = global_position

	if is_selected or is_hovered:
		queue_redraw()

func _update_orbit_and_position(delta: float) -> void:
	if not Game.level.orbit_solver: return

	if draggable and is_grabbed and Game.level.game_speed > 0.0:
		var direction = drag_offset_accumulate.normalized()
		if Game.use_relative_drag:
			drag_length = drag_offset_accumulate.length()
		else:
			var mouse_to_object: Vector2 = (get_global_mouse_position() - global_position)
			direction = mouse_to_object.normalized()
			drag_length = maxf(mouse_to_object.length() - collision_shape.shape.radius, 0.0)
		var game_speed_correction := 1.0 / Game.level.game_speed # NOTE: Be wary of division by zero!
		Game.level.orbit_solver.set_body_acceleration(self, direction * drag_length * drag_acceleration * Game.level.orbit_solver.dt_mult * game_speed_correction * delta)

	var future_pos:PackedVector2Array = Game.level.orbit_solver.get_body_future_state_range(self, 0, Game.level.orbit_solver.compute_ahead_time)

	### Set up the orbit prediction line
	line.clear_points()
	_total_travel += future_pos[0].distance_to(_prev_position)
	_prev_position = future_pos[0]

	# Offset it backwards by modulo of all distance ever travelled / dash_length 
	# to prevent the dashed line from sliding.
	var dash_length := line.width * line.texture.get_width() / line.texture.get_height()
	var backwards := (future_pos[0] - future_pos[1]).normalized()
	line.add_point(line.to_local(future_pos[0] + backwards * fmod(_total_travel, dash_length)))
	for pos: Vector2 in future_pos:
		line.add_point(line.to_local(pos))


func slap_planet_away(planet: CelestialBody, vector: Vector2) -> void:
	var impact_force := 10000.0
	Game.level.orbit_solver.set_body_acceleration(planet, vector.normalized() * impact_force)
	# Trigger sun slapped reaction
	planet.interaction_found(planet, Game.level.sun, slapped_by_sun_reaction)

func explode():
	Audio.play_emote(Audio.EMOTE_SOUNDS.SUN_EXPLODE, global_position)
	_body_parts.play_animation("screaming", 1000)
	await _body_parts.play_animation("exploding_1", 1000)
	await get_tree().create_timer(3).timeout

## Triggered every frame where a body interaction is happening with this celestial body.
## Passes the relevent information on.
func interaction_found(body_a:CelestialBody, body_b:CelestialBody, interaction: BodyInteraction) -> void:
	if interaction.reaction:
		state.receive_body_interaction(interaction)
	if interaction.reaction == PlanetState.Reactions.KERFUFFLING:
		body_a._body_parts.kerfuffle_contact()
		body_b._body_parts.kerfuffle_contact()

func _on_clicked(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is not InputEventMouseButton:
		return

	if (event is InputEventMouseButton
		and event.is_pressed()
		and event.button_index == MOUSE_BUTTON_LEFT
		and is_hovered
	):
		Audio.play_ui_audio(Audio.UI_SOUNDS.PLANET_PICKUP, 1.0)
		Game.level.selected_body = self

func _on_hovered() -> void:
	# game_level.gd gets final say on which planet gets actually hovered, to reconcile overlaps based on distance.
	is_potentially_hovered = true

func _on_unhovered() -> void:
	if (is_physics_registered
		and Game.level.game_speed != 0.0
		and draggable
		and is_hovered
		and Input.is_action_pressed("grab")
		and Game.level.grabbed_body == null
	):
		EventBus.body_grab_start.emit(self)
		drag_highlight.visible = true

	is_potentially_hovered = false
	queue_redraw()

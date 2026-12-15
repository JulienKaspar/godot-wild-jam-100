@tool
extends Node2D
class_name CelestialBody

enum BodyTypes {
	SUN = 0,
	LIFE = 2,
	FIRE_BODY_ADULT = 3,
	FIRE_BODY_SENIOR = 30,
	FIRE_BODY_TINY = 300,
	GAS = 4,
	ICE = 5,
	RADIOACTIVE = 6,
}
enum FaceTypes {
	SUN = 0,
	JULES = 1,
	BUBU = 2,
	HUGO = 3,
	HENRI = 4,
	JOSEPHINE = 5,
	LOUIS = 6,
}

# Configuration
@export_group("Personality")
@export var color_tint := Color.WHITE:
	set(value):
		color_tint = value
		if _body_parts:
			_body_parts.init_body_tint(value)
@export var body_type := BodyTypes.LIFE:
	set(value):
		body_type = value
		if _body_parts:
			_body_parts.init_body_type(value)
@export var face_type := FaceTypes.JULES:
	set(value):
		face_type = value
		if _body_parts:
			_body_parts.init_face_type(value)

# Likes & Dislikes
@export var interactions: Array[BodyInteraction]

# Local reference variables
@onready var game_level: GameLevel = owner
@onready var _body_parts: BodyParts = %BodyParts
@onready var moons: Node2D = %Moons
@onready var line: Line2D = %OrbitLine
@onready var clickable_area: Area2D = %ClickableArea
@onready var collision_shape: CollisionShape2D = %Collision
@onready var state: PlanetState = $PlanetState
@onready var traits := BodyTraits.new()

@export_group("Orbit Physics")
@export var initial_velocity := Vector2.RIGHT * 10.0
@export var sun_interaction : BodyInteraction
@export var draggable := true
@export var interaction_arc_radius := 0.5
var drag_acceleration: float = 20.0

var selected := false
var hovered := false
var solver_interactions:Array[OrbitSolver.InteractionResource]

# Position on previous frame. Used to accumulate total distance travelled.
# (Which is used to keep the trail looking sexy.)
var _prev_position := Vector2.ZERO
var _total_travel := 0.0

@onready var body_name: String = self.name

func _draw():
	if Engine.is_editor_hint(): return
	if hovered or selected:
		for i in range(interactions.size()):
			var reacting_bodies:Array[OrbitSolver.SimulatedBody] = game_level.orbit_solver.get_all_reacting_bodies(solver_interactions[i])
			for body:OrbitSolver.SimulatedBody in reacting_bodies:
				draw_line(global_position, body.body.global_position, body.body.color_tint)
				
				var dir:Vector2 = global_position.direction_to(body.body.global_position)
				var angle 	:= dir.angle()
				var arc_half_radius 	:= interaction_arc_radius / 2
				draw_arc(global_position, interactions[i].distance, 
					angle - arc_half_radius, angle + arc_half_radius, 
					10, body.body.color_tint)

func _ready() -> void:
	traits.init_from_starting_configuration(self)
	
	_body_parts.init_body_tint(color_tint)
	_body_parts.init_body_type(body_type)
	_body_parts.init_face_type(face_type)

	clickable_area.mouse_entered.connect(_on_hovered)
	clickable_area.mouse_exited.connect(_on_unhovered)
	clickable_area.input_event.connect(_on_clicked)
	
	# Connect animations playing when state changes
	state.returned_to_happy.connect(_body_parts.play_animation.bind("good"))
	state.returned_to_neutral.connect(_body_parts.play_animation.bind("neutral"))
	state.returned_to_sad.connect(_body_parts.play_animation.bind("bad"))
	state.reacted.connect(_body_parts.play_animation)
	state.stopped_reacting.connect(_body_parts.stop_emotes)
	
	if body_type != BodyTypes.SUN: 
		interactions.append(sun_interaction)
	
	_register_in_orbit_solver()


## Add it to the orbit solver in the level so that the planets move.
func _register_in_orbit_solver() -> void:
	if not game_level:
		printerr("No game level detected. Could not register planet to orbit solver!")
		return
	if not game_level.orbit_solver: 
		printerr("No orbit solver found. Could not register planet to orbit solver!")
		return
	
	var solver_iteractions:Array[OrbitSolver.InteractionResource]
	for interaction in interactions:
		solver_iteractions.append(interaction.to_solver_resource(self))
	
	var unique_id := -1	
	if body_name != "":
		unique_id = body_name.hash()
	var trait_mask = 0
	if traits:
		trait_mask = traits.trait_to_mask()
	game_level.orbit_solver.register_body(self, initial_velocity, unique_id, trait_mask, solver_iteractions)


func _input(event:InputEvent) -> void:
	if !selected: return
	
	if event is InputEventMouseButton:
		var e = event as InputEventMouseButton
		if !e.pressed:
			selected = false


func _process(delta: float) -> void:
	if Engine.is_editor_hint(): return
	_update_orbit_and_position(delta)


func _update_orbit_and_position(delta: float) -> void:
	if not game_level.orbit_solver: return
	
	if selected and draggable:
		var mouse_to_object: Vector2 = (get_viewport().get_mouse_position() - position)
		var drag_length = mouse_to_object.length() - collision_shape.shape.radius
		game_level.orbit_solver.set_body_acceleration(self, mouse_to_object.normalized() * drag_length * drag_acceleration * delta)
	
	var future_pos:Array[Vector2] = game_level.orbit_solver.get_body_future_state_range(self, 0, game_level.orbit_solver.compute_ahead_time)

	line.clear_points()
	_total_travel += future_pos[0].distance_to(_prev_position)
	_prev_position = future_pos[0]

	var dash_length := line.width * line.texture.get_width() / line.texture.get_height()
	var backwards := (future_pos[0] - future_pos[1]).normalized()
	line.add_point(line.to_local(future_pos[0] + backwards * fmod(_total_travel, dash_length)))
	for pos: Vector2 in future_pos:
		line.add_point(line.to_local(pos))


## Triggered every frame where a body interaction is happening with this celestial body.
## Passes the relevent information on.
func interaction_found(interaction: BodyInteraction) -> void:
	if interaction.reaction:
		state.receive_body_interaction(interaction)
	if interaction.emote:
		if interaction.emote == _body_parts.EmoteTypes.NONE: return
		var emote_name :String = _body_parts.EmoteTypes.find_key(interaction.emote)
		emote_name = emote_name.to_lower()
		_body_parts.play_emote(emote_name) 


func _on_clicked(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is not InputEventMouseButton: return
	
	var e = event as InputEventMouseButton
	selected = e.pressed == true
	
	EventBus.body_clicked.emit(self, event)


func _on_hovered() -> void:
	hovered = true
	EventBus.body_hovered.emit(self)


func _on_unhovered() -> void:
	hovered = false
	EventBus.body_unhovered.emit(self)
	if draggable and Input.is_action_pressed("grab") and Game.grabbed_body == null:
		EventBus.body_grab_start.emit(self)

@tool
extends Node2D
class_name CelestialBody

enum BodyTypes {
	SUN = 0,
	TERRA = 1,
	WATER = 2,
	FIRE = 3,
	GAS = 4,
}
enum FaceTypes {
	SUN = 0,
	JULES = 1,
	BUBU = 2,
	HUGO = 3,
	HENRI = 4,
	JOSEPHINE = 5,
}

# Configuration
@export_group("Customization")
@export var color_tint := Color.WHITE:
	set(value):
		color_tint = value
		if _body_parts:
			_body_parts.init_body_tint(value)
@export var body_type := BodyTypes.WATER:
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
@export var interactions:Array[BodyInteraction]

# Local reference variables
@onready var game_level: GameLevel = owner
@onready var _body_parts: BodyParts = %BodyParts
@onready var moons: Node2D = %Moons
@onready var clickable_area: Area2D = %ClickableArea
@onready var state: PlanetState = $PlanetState
#@onready var traits := Traits.new(self)
@export var traits: BodyTraits # TASK
@onready var path: Path2D = %OrbitPath
@onready var line: Line2D = %OrbitLine

@export_group("Orbit Physics")
@export var initial_velocity:Vector2
var drag_acceleration:float = 100 # TASK: Force this to be 0 when it's a sun

var selected := false
var start_pos :Vector2

@onready var body_name: String = self.name


func _ready() -> void:
	
	_body_parts.init_body_tint(color_tint)
	_body_parts.init_body_type(body_type)
	_body_parts.init_face_type(face_type)
	
	clickable_area.input_event.connect(_on_clicked)
	
	# Connect animations playing when state changes
	state.got_happy.connect(_body_parts.play_happy_animation)
	state.got_neutral.connect(_body_parts.play_neutral_animation)
	state.got_sad.connect(_body_parts.play_sad_animation)
	
	if body_type == BodyTypes.SUN: 
		drag_acceleration = 0.0
	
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
		solver_iteractions.append(interaction.to_solver_resource())
	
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
			start_pos = Vector2.ZERO


func _process(delta: float) -> void:
	if Engine.is_editor_hint(): return
	_update_orbit_and_position(delta)


func _update_orbit_and_position(delta: float) -> void:
	if not game_level.orbit_solver: return
	
	if selected:
		var mouse_to_object = (get_viewport().get_mouse_position() - start_pos)
		game_level.orbit_solver.set_body_acceleration(self, mouse_to_object * drag_acceleration * delta)
	
	var future_pos:Array[Vector2] = game_level.orbit_solver.get_body_future_state_range(self, 0, game_level.orbit_solver.compute_ahead_time)
	line.clear_points()
	for pos:Vector2 in future_pos:
		line.add_point(to_local(pos))


func _on_clicked(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is not InputEventMouseButton: return
	state.start_happyness()
	
	var e = event as InputEventMouseButton
	selected = e.pressed == true
	start_pos = get_viewport().get_mouse_position()



class Traits:
	enum PlanetTypes {
		NONE = 0 ,
		NEUTRAL = 1,
		HOSPITABLE = 2,
		RADIOACTIVE = 3,
		GAS = 4,
		WATER = 5,
		FIRE = 6,
		ICE = 7,
	}
	enum Sizes {
		NONE = 0,
		AVERAGE = 1,
		SMALL = 2,
		BIG = 3,
	}
	enum Satelites {
		NONE = 0,
		MOON = 1,
		MANY_MOONS = 2,
		RING = 3
	}
	
	var planet_type: PlanetTypes
	var size: Sizes
	var satelite: Satelites
	
	
	func _init(planet: CelestialBody) -> void:
		
		match planet.body_type:
			CelestialBody.BodyTypes.TERRA:
				planet_type = PlanetTypes.HOSPITABLE
			CelestialBody.BodyTypes.WATER:
				planet_type = PlanetTypes.WATER
			CelestialBody.BodyTypes.FIRE:
				planet_type = PlanetTypes.FIRE
			CelestialBody.BodyTypes.GAS:
				planet_type = PlanetTypes.GAS
			_:
				planet_type = PlanetTypes.NEUTRAL
		
		# TODO: Size TBA
		
		var moon_amount := planet.moons.get_children().size()
		if moon_amount > 1:
			satelite = Satelites.MANY_MOONS
		elif moon_amount > 0:
			satelite = Satelites.MOON
		# TODO: RINGS TBA
		else:
			satelite = Satelites.NONE

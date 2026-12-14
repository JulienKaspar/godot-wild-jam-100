extends Node2D

class_name OrbitingBody

@export var interaction_radius:float
@export var mass:float
@export var initial_velocity:Vector2
@export var path:Path2D
@export var line:Line2D

@export var body_name:String = ""
@export var traits:BodyTraits

@export var drag_acceleration:float = 100

@export var interactions:Array[BodyInteraction]

var selected := false
var start_pos :Vector2
#
## Called when the node enters the scene tree for the first time.
#func _ready() -> void:
#	var solver = %OrbitSolver as OrbitSolver
#	if !solver:
#		return
#		
#	var solver_interactions:Array[OrbitSolver.InteractionResource]
#	for interaction in interactions:
#		solver_interactions.append(interaction.to_solver_resource())
#	
#	var unique_id := -1	
#	if body_name != "":
#		unique_id = body_name.hash()
#	var trait_mask = 0
#	if traits:
#		trait_mask = traits.trait_to_mask()
#	solver.register_body(self, initial_velocity, unique_id, trait_mask, solver_interactions)
#
#func _process(delta):
#	var solver = %OrbitSolver as OrbitSolver
#	if !solver:
#		return
#		
#	if selected:
#		var mouse_to_object = (get_viewport().get_mouse_position() - start_pos)
#		solver.set_body_acceleration(self, mouse_to_object * drag_acceleration * delta)
#		
#	var future_pos:Array[Vector2] = solver.get_body_future_state_range(self, 0, solver.compute_ahead_time)
#	line.clear_points()
#	for pos:Vector2 in future_pos:
#		line.add_point(to_local(pos))
#
#	#line.points = path.points
#	
func _input(event:InputEvent) -> void:
	if !selected:
		return
	
	if event is InputEventMouseButton:
		var e = event as InputEventMouseButton
		if !e.pressed:
			selected = false
			start_pos = Vector2.ZERO

func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	# Mouse in viewport coordinates.
	if event is InputEventMouseButton:
		var e = event as InputEventMouseButton
		selected = e.pressed == true
		start_pos = get_viewport().get_mouse_position()

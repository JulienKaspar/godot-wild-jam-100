extends Node2D

class_name OrbitSolver

static var cGravPull:float 				= 100
static var cStep:float 					= 0.033
@export var cSubStepFrequency:float 	= 3
@export_range(0.01, 1.0) var dt_mult:float = 1.0
@export var compute_ahead_time:float 	= 20

class BodyState:
	var position:Vector2 		= Vector2.ZERO
	var velocity:Vector2 		= Vector2.ZERO
	var acceleration:Vector2 	= Vector2.ZERO
	
class InteractionResource:
	var sim_body:SimulatedBody					# The source body of this interaction
	var interaction_mask_opt:int 	= -1		# The mask of the interaction
	var interaction_mask_req:int 	= 0			# The mask of the interaction
	var interaction_uid:int 		= -1		# The unique id of a body target of the interaction
	var strength:float				= 1.0   	# The strength of the interaction. Negative means push
	var distance:float				= 400.0 	# The distance to start the interaction

class SimulatedBody:
	var id:int 					= 0	# The id of that body resource. Can change when we add or remove bodies
	var sim_state:BodyState		
	var property_mask:int 		= 0	# Property mask of the interaction
	var uid:int 				= 0	# The unique id of that body resource
	var body:OrbitingBody

class FoundInteraction:
	var body_a_id:int
	var body_b_id:int
	var interaction:InteractionResource
	
var all_interactions:Array[FoundInteraction]
var found_interactions:Array[FoundInteraction]
	
var name_cache:Array[String]
var current_state:Array[Vector2]

var cache_state:Array[BodyState]
var possible_interactions:Array[InteractionResource]

var bodies:Array[SimulatedBody]
var state_change:Dictionary[SimulatedBody,BodyState]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func solve_step(step_state:Array[BodyState], step_interactions:Array[InteractionResource]):
	var interaction_count = 0
	
	# Resolve the interactions for the frame
	for possible_interaction in possible_interactions:
		var source_body  := possible_interaction.sim_body
		var source_state := step_state[source_body.id]
		for i in range(bodies.size()):
			var dest_body := bodies[i]
			var dest_state := step_state[dest_body.id]
			
			if dest_body == possible_interaction.sim_body:
				continue
			
			# Ignore interactions we don't care about
			# UID check
			if 	(possible_interaction.interaction_uid >= 0) && (possible_interaction.interaction_uid != dest_body.uid):
				continue
				
			# Optional interaction mask check
			if (possible_interaction.interaction_mask_opt != 0) && ((possible_interaction.interaction_mask_opt & dest_body.property_mask) == 0):
				continue
				
			# Required interaction mask check
			if (possible_interaction.interaction_mask_req != 0  && (possible_interaction.interaction_mask_req & dest_body.property_mask) == possible_interaction.interaction_mask_req):
				continue
			
			# Now check the distance
			var distance:float = source_state.position.distance_to(dest_state.position)
			if distance > possible_interaction.distance:
				continue
			
			# Interaction found, compute the properties
			#print("Interaction, body_a : ", bodies[body_a_id].body, ", body_b : ", bodies[body_b_id].body)
			step_interactions[interaction_count].body_a_id 	 = source_body.id
			step_interactions[interaction_count].body_b_id 	 = dest_body.id
			step_interactions[interaction_count].interaction = possible_interaction
			
		
	# Simulate	
	var substep_dt := cStep / cSubStepFrequency
	for substep in range(cSubStepFrequency):
		#print("Substep ", substep)
				
		# Solve forces
		for i in range(step_interactions.size()):
			var body_a_state :BodyState	= step_state[step_interactions[i].body_a_id]
			var body_b_state :BodyState	= step_state[step_interactions[i].body_b_id]
			
			var dir:Vector2 = (body_b_state.position - body_a_state.position).normalized()
			#var dist:float = body_a_state.position.distance_to(body_b_state.position)
			body_a_state.acceleration += dir * ((cGravPull * step_interactions[i].interaction.strength)) * substep_dt
			#print("Solve interaction body_a : ", body_a.body, ", b-ody_b : ", body_b.body, ", accell_a : ", body_a.sim_state.acceleration, ", accell_b : ", body_b.sim_state.acceleration)

		# Integrate
		for body in bodies:
			var sim_state :BodyState = step_state[body.id]
			sim_state.velocity += sim_state.acceleration * substep_dt
			sim_state.position += sim_state.velocity * substep_dt
			#print("Integrate body : ", body, ", position : ", body.sim_state.position)
			
	for body in bodies:
		step_state[body.id].acceleration = Vector2.ZERO

func find_body(body:OrbitingBody) -> SimulatedBody:
	var id = find_body_id(body)
	if (id < 0):
		return null
			
	return bodies[id]

func find_body_id(body:OrbitingBody) -> int:
	for i in range(bodies.size()):
		if bodies[i].body == body:
			return i
			
	return -1

func set_body_acceleration(body:OrbitingBody, acceleration:Vector2):
	var sim_body := bodies[find_body_id(body)]
	var new_state:BodyState = state_change.get_or_add(sim_body, BodyState.new())
	new_state.acceleration += acceleration
		
func register_body(body:OrbitingBody, initial_velocity:Vector2, uid:int, property_mask:int, available_interactions:Array[InteractionResource]):
	var sim_body:SimulatedBody = SimulatedBody.new()
	sim_body.id = bodies.size()
	sim_body.uid = uid
	sim_body.body = body
	sim_body.sim_state = BodyState.new()
	sim_body.sim_state.position = body.global_position
	sim_body.sim_state.velocity = initial_velocity
	sim_body.property_mask = property_mask
	bodies.append(sim_body)
	
	for interaction in available_interactions:
		interaction.sim_body = sim_body
		
	possible_interactions.append_array(available_interactions)
	
func remove_body(body:OrbitingBody):
	bodies.erase(body)
	
	# Update the body index of all bodies to have a quick packed lookup
	for i in range(bodies.size()):
		bodies[i].id = i
			
	var interactions_to_remove:Array[int]
	for i in range(possible_interactions.size()):
		if possible_interactions[i].sim_body.body == body:
			interactions_to_remove.append(i)
	for i in interactions_to_remove:
		possible_interactions.remove_at(i)
	
func get_cache_value(body_id:int, iteration:int) -> BodyState:
	var total_iterations = ceil(compute_ahead_time / cStep)
	return cache_state[body_id + clamp(iteration, 0, total_iterations) * bodies.size()]
			
func get_cache_value_interp(body_id:int, value:float) -> BodyState:
	var float_iteration_count = value / cStep
	var interp:float = float_iteration_count - floor(float_iteration_count)
	var iteration_end:int = ceil(float_iteration_count)
	
	var state_b:BodyState = get_cache_value(body_id, iteration_end)
	var state_a:BodyState

	# We are close enough to the delta passed, no need to interpolate
	if is_zero_approx(interp):
		state_a = state_b
	else:
		# Otherwise get the previous tick and interpolate
		state_a = get_cache_value(body_id, iteration_end-1)
		
	var state:BodyState = BodyState.new()
	state.position 		= lerp(state_a.position, state_b.position, interp)
	state.velocity 		= lerp(state_a.velocity, state_b.velocity, interp)
	state.acceleration 	= lerp(state_a.acceleration, state_b.acceleration, interp)
	return state
			
func get_body_future_state_range(body:OrbitingBody, start:float, end: float) -> Array[Vector2]:
	var res:Array[Vector2]
	var body_id:int = find_body_id(body)
	
	var istart:int 	= floor(start / cStep)
	var iend:int 	= ceil(end / cStep)
	res.resize(iend - istart)
	for i in range(istart, iend):
		res.append(get_cache_value(body_id, i).position)
	return res
			
func get_body_future_state(body:OrbitingBody, delta: float) -> Vector2:
	var body_id:int = find_body_id(body)
	return get_cache_value_interp(body_id, delta).position
	
func get_future_state(delta: float) -> Array[Vector2]:
	var res:Array[Vector2]
	for i in range(bodies.size()):
		res.append(get_cache_value_interp(i, delta).position)
	return res
	
func compute_future_state(delta: float):
	# Computing no iteration is not supported
	assert(delta > 0)
		
	for object:SimulatedBody in state_change:
		var new_state:BodyState = state_change[object]
		
		# for now only update acceleration
		cache_state[object.id].sim_state.acceleration = new_state.acceleration
		
	if next_body_state.size():
		for j in bodies.size():
			bodies[j].sim_state.position 		= next_body_state[j].position
			bodies[j].sim_state.velocity 		= next_body_state[j].velocity
			bodies[j].sim_state.acceleration 	= next_body_state[j].acceleration
	
	var interation_count:int = ceil(delta / cStep)
	cache_state.resize((interation_count+1) * bodies.size())
	for j in bodies.size():
		cache_state[j] = bodies[j].sim_state.position
	for i in range(interation_count):
		solve_step()
		next_body_state.resize(bodies.size())
		if i == 1:
			for j in bodies.size():
				next_body_state[j] = BodyState.new()
				next_body_state[j].position 	= bodies[j].sim_state.position
				next_body_state[j].velocity 	= bodies[j].sim_state.velocity
				next_body_state[j].acceleration = bodies[j].sim_state.acceleration
				
		for j in bodies.size():
			cache_state[(i+1) * bodies.size() + j] = bodies[j].sim_state.position
	
	state_change.clear()
			
func _process(delta: float) -> void:
	# Fist compute the state of the sim for n frames
	compute_future_state(compute_ahead_time)
	
	# Apply the state on each body
	var frame_state:Array[Vector2] = get_future_state(delta * dt_mult)
	for i in range(bodies.size()):
		#print("save position : ", bodies[i].body, ", pos : ",current_state[i])
		bodies[i].body.global_position = frame_state[i]

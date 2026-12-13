extends Node2D

class_name OrbitSolver

static var cGravPull:float 				= 100
static var cStep:float 					= 0.033
@export var cSubStepFrequency:float 	= 3
@export_range(0.01, 1.0) var dt_mult:float = 1.0
@export var compute_ahead_time:float 	= 20

class BodyState:
	var position:Vector2
	var velocity:Vector2
	var acceleration:Vector2
	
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
	var body:CelestialBody

class FoundInteraction:
	var body_a_id:int
	var body_b_id:int
	var interaction:InteractionResource
	
var name_cache:Array[String]
var current_state:Array[Vector2]
var cache_state:Array[Vector2]

var next_body_state:Array[BodyState]

var bodies:Array[SimulatedBody]
var possible_interactions:Array[InteractionResource]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func solve_step():
	var interactions:Array[FoundInteraction]
	
	# Resolve the interactions for the frame
	for possible_interaction in possible_interactions:
		var source_body := possible_interaction.sim_body
		for i in range(bodies.size()):
			var dest_body := bodies[i]
			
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
			var distance:float = source_body.sim_state.position.distance_to(dest_body.sim_state.position)
			if distance > possible_interaction.distance:
				continue
			
			# Interaction found, compute the properties
			#print("Interaction, body_a : ", bodies[body_a_id].body, ", body_b : ", bodies[body_b_id].body)
			var interaction:FoundInteraction = FoundInteraction.new()
			interaction.body_a_id = source_body.id
			interaction.body_b_id = dest_body.id
			interaction.interaction = possible_interaction
			interactions.append(interaction)
		
	# Simulate	
	var substep_dt := cStep / cSubStepFrequency
	for substep in range(cSubStepFrequency):
		#print("Substep ", substep)
		
		# Solve forces
		for i in range(interactions.size()):
			var body_a :SimulatedBody = bodies[interactions[i].body_a_id]
			var body_b :SimulatedBody = bodies[interactions[i].body_b_id]
			
			var dir:Vector2 = (body_b.sim_state.position - body_a.sim_state.position).normalized()
			var dist:float = body_a.sim_state.position.distance_to(body_b.sim_state.position)
			body_a.sim_state.acceleration += dir * ((cGravPull * interactions[i].interaction.strength)) * substep_dt
			#print("Solve interaction body_a : ", body_a.body, ", b-ody_b : ", body_b.body, ", accell_a : ", body_a.sim_state.acceleration, ", accell_b : ", body_b.sim_state.acceleration)

		# Integrate
		for body in bodies:
			body.sim_state.velocity += body.sim_state.acceleration * substep_dt
			body.sim_state.position += body.sim_state.velocity * substep_dt
			#print("Integrate body : ", body, ", position : ", body.sim_state.position)
			
	for body in bodies:
		body.sim_state.acceleration = Vector2.ZERO

func find_body(body:CelestialBody) -> SimulatedBody:
	var id = find_body_id(body)
	if (id < 0):
		return null
			
	return bodies[id]

func find_body_id(body:CelestialBody) -> int:
	for i in range(bodies.size()):
		if bodies[i].body == body:
			return i
			
	return -1

func set_body_acceleration(body:CelestialBody, acceleration:Vector2):
	next_body_state[find_body_id(body)].acceleration += acceleration
		
func register_body(body:CelestialBody, initial_velocity:Vector2, uid:int, property_mask:int, available_interactions:Array[InteractionResource]):
	var sim_body:SimulatedBody = SimulatedBody.new()
	sim_body.body = body
	sim_body.sim_state = BodyState.new()
	sim_body.sim_state.position = body.global_position
	sim_body.sim_state.velocity = initial_velocity
	sim_body.id = bodies.size()
	sim_body.uid = uid
	sim_body.property_mask = property_mask
	bodies.append(sim_body)
	
	var next_state:BodyState = BodyState.new()
	next_state.position = body.global_position
	next_state.velocity = initial_velocity
	next_body_state.append(next_state)
	
	for interaction in available_interactions:
		interaction.sim_body = sim_body
		
	possible_interactions.append_array(available_interactions)
	
func remove_body(body:CelestialBody):
	bodies.erase(body)
	next_body_state.erase(body)
	
	# Update the body index of all bodies to have a quick packed lookup
	for i in range(bodies.size()):
		bodies[i].id = i
			
	var interactions_to_remove:Array[int]
	for i in range(possible_interactions.size()):
		if possible_interactions[i].sim_body.body == body:
			interactions_to_remove.append(i)
	for i in interactions_to_remove:
		possible_interactions.remove_at(i)
			
func get_body_future_state_range(body:CelestialBody, start:float, end: float) -> Array[Vector2]:
	if cache_state.size() == 0:
		return []
	
	var iteration_start:int = floor(start / cStep)
	var iteration_end:int = ceil(end / cStep)
	var iteration_count:int = iteration_end - iteration_start
	var id:int = find_body_id(body)
	
	var res:Array[Vector2]
	res.resize(iteration_count)
	for i in range(iteration_count):
		res[i] = cache_state[min(id + (i + iteration_start) * bodies.size(), cache_state.size())]
	return res
			
func get_body_future_state(body:CelestialBody, delta: float) -> Vector2:
	var float_iteration_count = (delta * dt_mult) / cStep
	var interp:float = floor(float_iteration_count) - float_iteration_count
	var interation_end:int = ceil(float_iteration_count)
	var id:int = find_body_id(body)
	
	return lerp(cache_state[id + (interation_end-1) * bodies.size()], cache_state[id + interation_end * bodies.size()], interp)
	
func get_future_state(delta: float) -> Array[Vector2]:
	var float_iteration_count = delta / cStep
	var interp:float = float_iteration_count - floor(float_iteration_count)
	var iteration_end:int = ceil(float_iteration_count)
	var state_b:Array[Vector2]  = cache_state.slice(iteration_end * bodies.size(), iteration_end * bodies.size() + bodies.size())
	
	# We are close enough to the delta passed, no need to interpolate
	if is_zero_approx(interp):
		return state_b
		
	# Otherwise get the previous tick and interpolate
	var state_a:Array[Vector2]  = cache_state.slice((iteration_end-1) * bodies.size(), (iteration_end-1) * bodies.size() + bodies.size())
	var res:Array[Vector2]
	res.resize(state_a.size())
	for i in range(state_a.size()):
		res[i] = lerp(state_a[i], state_b[i], interp)
		
	return res
	
func compute_future_state(delta: float):
	# Computing no iteration is not supported
	assert(delta > 0)
	
	if next_body_state.size():
		for j in bodies.size():
			bodies[j].sim_state.position = next_body_state[j].position
			bodies[j].sim_state.velocity = next_body_state[j].velocity
			bodies[j].sim_state.acceleration = next_body_state[j].acceleration
	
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
			
func _process(delta: float) -> void:
	# Fist compute the state of the sim for n frames
	compute_future_state(compute_ahead_time)
	
	# Apply the state on each body
	var frame_state:Array[Vector2] = get_future_state(delta * dt_mult)
	for i in range(bodies.size()):
		#print("save position : ", bodies[i].body, ", pos : ",current_state[i])
		bodies[i].body.global_position = frame_state[i]

extends Node2D

class_name OrbitSolver

static var cGravPull:float 							= 10
static var cStep:float 								= 0.033
@export var cSubStepFrequency:float 				= 2
@export_range(0.01, 200.0) var dt_mult:float 		= 1.0
@export var compute_ahead_time:float 				= 20

@export var world_limit_radius:float				= 1300
@onready var world_limit_radius_sq:float			= world_limit_radius * world_limit_radius
@export var world_limits_transition_depth:float 	= 300
@export var world_limits_strength:Vector2			= Vector2(10000, 100000)
@export var asteroid_bouce_velocity:float			= 50
@onready var asteroid_bouce_velocity_square:float	= asteroid_bouce_velocity * asteroid_bouce_velocity
@export var maximum_velocity: float 				= 150
@onready var maximum_velocity_square 				:= maximum_velocity * maximum_velocity

var account_radius:bool							= false
var accum_delta = 0

class BodyState:
	var position:Vector2 		= Vector2.ZERO
	var velocity:Vector2 		= Vector2.ZERO
	var acceleration:Vector2 	= Vector2.ZERO
	
class InteractionResource:
	signal on_interaction 						# Connection to fire when the resource gets actevated
	
	var sim_body:SimulatedBody					# The source body of this interaction
	var interaction_mask_opt:int 	= -1		# The mask of the interaction
	var interaction_mask_req:int 	= 0			# The mask of the interaction
	var interaction_uid:int 		= -1		# The unique id of a body target of the interaction
	var strength:float				= 1.0   	# The strength of the interaction. Negative means push
	var distance:float				= 400.0 	# The distance to start the interaction
	
	var outside_trigger:bool				= false   	# Trigger only when outside the radius 
	
	var collision:bool						= false   	# Should we collide on impact
	var collision_distance_percent:float 	= 0.5 		# The percentage at which the collision triggers
	var bounce_percent:float				= 2.0   	# How much should the bodies bounce from interaction

class SimulatedBody:
	var id:int 					= 0	# The id of that body resource. Can change when we add or remove bodies
	var cache_id:int			= 0	# The id of that body resource in the state cache
	var property_mask:int 		= 0	# Property mask of the interaction
	var uid:int 				= 0	# The unique id of that body resource
	var body:CelestialBody

class FoundInteraction:
	var body_a_id:int
	var body_b_id:int
	var interaction:InteractionResource
	
var total_interaction_count = 0
var per_step_interaction_count:Array[int]
var all_interactions:Array[FoundInteraction]
var possible_interactions:Array[FoundInteraction]
var actual_interactions:Array[FoundInteraction]
var actual_interaction_count = 0
var possible_interaction_count = 0

var name_cache:Array[String]
var current_state:Array[Vector2]

var cache_state:Array[BodyState]
var cache_body_size:int = 0
var interactions:Array[InteractionResource]

var bodies:Array[SimulatedBody]
var state_change:Dictionary[SimulatedBody,BodyState]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	all_interactions.resize(32768)
	actual_interactions.resize(1024)
	per_step_interaction_count.resize(ceil(compute_ahead_time / cStep))
	Game.orbit_solver = self

func does_interaction_reacts_to_body(interaction:InteractionResource, body:SimulatedBody) -> bool:
	# Make sure we don't interact with self
	if interaction.sim_body == body:
		return false
	
	# Ignore interactions we don't care about
	# UID check
	if 	(interaction.interaction_uid >= 0) && (interaction.interaction_uid != body.uid):
		return false
		
	# Optional interaction mask check
	if (interaction.interaction_mask_opt != 0) && ((interaction.interaction_mask_opt & body.property_mask) == 0):
		return false
		
	# Required interaction mask check
	if (interaction.interaction_mask_req != 0  && (interaction.interaction_mask_req & body.property_mask) == interaction.interaction_mask_req):
		return false
		
	return true

func get_all_reacting_bodies(interaction:InteractionResource) -> Array[SimulatedBody]:
	# Resolve the interactions for the frame
	var reacting_bodies:Array[SimulatedBody]
	for i in range(bodies.size()):
		if does_interaction_reacts_to_body(interaction, bodies[i]):
			reacting_bodies.append(bodies[i])
	return reacting_bodies
	

func solve_step(prev_cache_start:int, current_cache_start:int):
	actual_interaction_count = 0
	# Go through all interactions we found possible for that simulation
	for i in range(possible_interaction_count):
		var possible_interaction:FoundInteraction = possible_interactions[i]
		var source_state := cache_state[prev_cache_start + possible_interaction.body_a_id]
		var dest_state := cache_state[prev_cache_start + possible_interaction.body_b_id]
		
		# Now check the distance
		var distance:float = source_state.position.distance_to(dest_state.position)
		if possible_interaction.interaction.outside_trigger == false:
			if distance > possible_interaction.interaction.distance:
				continue
		else:
			if distance <= possible_interaction.interaction.distance:
				continue
		
		# Interaction active, compute the properties
		#print("Interaction, body_a : ", bodies[body_a_id].body, ", body_b : ", bodies[body_b_id].body)
		all_interactions[total_interaction_count] = possible_interaction
		total_interaction_count += 1
		
		if possible_interaction.interaction.strength > 0.0:
			actual_interactions[actual_interaction_count] = possible_interaction
			actual_interaction_count += 1
			
	for body in bodies:
		var prev_sim_state :BodyState = cache_state[prev_cache_start + body.id]
		var sim_state :BodyState = cache_state[current_cache_start + body.id]
			
		# Make sure any pending sim state is applied
		sim_state.position 	= prev_sim_state.position
		sim_state.velocity 	= prev_sim_state.velocity
			
		if prev_cache_start == 0:
			sim_state.acceleration 	= prev_sim_state.acceleration
		else:
			sim_state.acceleration = Vector2.ZERO
		
	# Simulate	
	var substep_dt := cStep / cSubStepFrequency
	for substep in range(cSubStepFrequency):
		#print("Substep ", substep)
		
		# Solve forces
		for i in range(actual_interaction_count):
			var found_interaction:FoundInteraction = actual_interactions[i]
			var body_a_state :BodyState	= cache_state[current_cache_start + found_interaction.body_a_id]
			var body_b_state :BodyState	= cache_state[current_cache_start + found_interaction.body_b_id]
			
			var new_state_a :BodyState	= cache_state[current_cache_start + found_interaction.body_a_id]
			
			var dir:Vector2 = (body_b_state.position - body_a_state.position).normalized()

			if account_radius:
				var strength_mult := 500 * 500
				var dist_sq:float = body_a_state.position.distance_squared_to(body_b_state.position)
				new_state_a.acceleration += dir * ((cGravPull * found_interaction.interaction.strength * strength_mult) / dist_sq)
			else:
				new_state_a.acceleration += dir * ((cGravPull * found_interaction.interaction.strength))
			
			if found_interaction.interaction.collision:
				var distance_sq:float = body_b_state.position.distance_squared_to(body_a_state.position)
				var collision_distance = found_interaction.interaction.distance * found_interaction.interaction.collision_distance_percent
				var penetration_sq = collision_distance * collision_distance - distance_sq
				if penetration_sq > 0 :
					var new_state_b :BodyState	= cache_state[current_cache_start + found_interaction.body_b_id]					
					var velocity_a = dir.dot(new_state_b.velocity) * found_interaction.interaction.bounce_percent
					var velocity_b = dir.dot(new_state_a.velocity) * found_interaction.interaction.bounce_percent
					new_state_a.velocity	+= dir * velocity_a
					new_state_b.velocity 	-= dir * velocity_b
					
					#resolve_penetration
					new_state_a.position -= dir * sqrt(penetration_sq) / 2
					new_state_b.position += dir * sqrt(penetration_sq) / 2
			
		# Per body update
		for body in bodies:
			var sim_state :BodyState = cache_state[current_cache_start + body.id]
						
			# Apply the world boundaries
			if sim_state.position.length_squared() > world_limit_radius_sq:
				var alpha := (sim_state.position.length_squared() - world_limit_radius_sq)
				var dir := sim_state.position.normalized()
				sim_state.acceleration -= dir * lerp(world_limits_strength.x, world_limits_strength.y, clamp(0.0, 1.0, alpha)) * substep_dt
				
				# Apply a velocity damp to avoid things going crazy fast
				sim_state.velocity = sim_state.velocity.normalized() * min(sim_state.velocity.length(), asteroid_bouce_velocity)
				
			# Integrate
			sim_state.velocity += sim_state.acceleration * substep_dt
			sim_state.velocity = sim_state.velocity.normalized() * min(sim_state.velocity.length(), maximum_velocity)
			sim_state.position += sim_state.velocity * substep_dt
			
			sim_state.acceleration = Vector2.ZERO
			#print("Integrate body : ", body, ", position : ", body.sim_state.position)
			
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
	var sim_body := bodies[find_body_id(body)]
	var new_state:BodyState = state_change.get_or_add(sim_body, BodyState.new())
	
	new_state.position 		= Vector2.INF
	new_state.velocity 		= Vector2.INF
	new_state.acceleration 	+= acceleration
	#print("Acceleration applied : ", new_state.acceleration)
		
func register_body(body:CelestialBody, initial_velocity:Vector2, uid:int, property_mask:int, available_interactions:Array[InteractionResource]):
	var sim_body:SimulatedBody = SimulatedBody.new()
	sim_body.id = bodies.size()
	sim_body.cache_id = -1
	sim_body.uid = uid
	sim_body.body = body
	
	var new_state:BodyState = state_change.get_or_add(sim_body, BodyState.new())
	new_state.position = body.global_position
	new_state.velocity = initial_velocity
	
	sim_body.property_mask = property_mask
	bodies.append(sim_body)
	
	for interaction in available_interactions:
		interaction.sim_body = sim_body
		
	interactions.append_array(available_interactions)
	
	var og_size := possible_interactions.size()
	var new_size := bodies.size() * interactions.size()
	possible_interactions.resize(new_size)
	for i in range(og_size, new_size):
		possible_interactions[i] = FoundInteraction.new()
	
func remove_body(body:CelestialBody):
	assert(bodies.has(body), "Celestial body removed but was never added!")
	bodies.erase(body)
	var interactions_to_remove:Array[int]
	for i in range(interactions.size()):
		if interactions[i].sim_body.body == body:
			interactions_to_remove.append(i)
	for i in interactions_to_remove:
		interactions.remove_at(i)
	
func get_cache_value(body_id:int, iteration:int) -> BodyState:
	var total_iterations = ceil(compute_ahead_time / cStep)
	return cache_state[body_id + clamp(iteration, 0, total_iterations) * cache_body_size]
			
func get_cache_value_interp(body_id:int, value:float) -> BodyState:
	var float_iteration_count = value / cStep
	var interp:float = float_iteration_count - floor(float_iteration_count)
	var iteration_end:int = ceil(float_iteration_count)
	
	var state_a:BodyState = get_cache_value(body_id, iteration_end-1)
	var state_b:BodyState

	# We are close enough to the delta passed, no need to interpolate
	if is_zero_approx(interp):
		state_b = state_a
	else:
		# Otherwise get the previous tick and interpolate
		state_b = get_cache_value(body_id, iteration_end)
		
	var state:BodyState = BodyState.new()
	state.position 		= lerp(state_a.position, state_b.position, interp)
	state.velocity 		= lerp(state_a.velocity, state_b.velocity, interp)
	state.acceleration 	= lerp(state_a.acceleration, state_b.acceleration, interp)
	return state
			
func get_body_future_state_range(body:CelestialBody, start:float, end: float) -> Array[Vector2]:
	var res:Array[Vector2]
	var body_id:int = find_body_id(body)
	
	var istart:int 	= floor(start / cStep)
	var iend:int 	= ceil(end / cStep)
	res.resize(iend - istart)
	for i in range(istart, iend):
		res[i] = get_cache_value(bodies[body_id].cache_id, i).position
	return res
			
func get_body_future_state(body:CelestialBody, delta: float) -> Vector2:
	if body.cache_id < 0:
		assert(false, "Not implemented, not sure what to return")
		return Vector2.ZERO
		
	var body_id:int = find_body_id(body)
	return get_cache_value_interp(bodies[body_id].cache_id, delta).position
	
func get_future_state(delta: float) -> Array[Vector2]:
	var res:Array[Vector2]
	for body in bodies:
		if body.cache_id < 0:
			assert(false, "Not implemented, not sure what to return")
			res.append(Vector2.ZERO)
		else:
			res.append(get_cache_value_interp(body.cache_id, delta).position)
	return res
	
func compute_future_state(start:float, delta:float):
	# Computing no iteration is not supported
	assert(delta > 0)
		
	# No new state to compute, ignore for now
	if state_change.size() == 0 && start < cStep && cache_state.size() > 0:
		return

	total_interaction_count = 0
		
	var iteration_count:int = ceil(delta / cStep)
	var prev_size:int = cache_state.size();
	var new_size:int = (iteration_count+1) * bodies.size()

	# Start exactly on the new delta
	for body in bodies:
		# If we don't have a cache yet, ignore, it will be set when we apply the state changes
		if body.cache_id < 0:
			continue
			
		var i_start:int = floor(start / cStep)
		var state:BodyState = get_cache_value(body.cache_id, i_start)
		cache_state[body.id].position = state.position
		cache_state[body.id].velocity = state.velocity
		cache_state[body.id].acceleration = Vector2.ZERO
	
	# Only grow, keep the memory
	if new_size > prev_size:
		cache_state.resize((iteration_count+1) * bodies.size())
		for i in range(prev_size, new_size):
			cache_state[i] = BodyState.new()
			
	# Update the count of bodies we have in our cache
	cache_body_size = bodies.size()
	
	# Update the body index of all bodies to have a quick packed lookup
	for i in range(bodies.size()):
		bodies[i].cache_id = i
		
	# Apply	new states
	for object:SimulatedBody in state_change:
		var new_state:BodyState = state_change[object]
		if new_state.position != Vector2.INF:
			cache_state[object.cache_id].position 		= new_state.position
			
		if new_state.velocity != Vector2.INF:
			cache_state[object.cache_id].velocity 		= new_state.velocity
			
		if new_state.acceleration != Vector2.INF:
			cache_state[object.cache_id].acceleration 	= new_state.acceleration
			
	state_change.clear()
	possible_interaction_count = 0
	
	# Resolve the interactions for the whole computation
	for possible_interaction:InteractionResource in interactions:
		var source_body  := possible_interaction.sim_body
		for i in range(bodies.size()):
			var dest_body := bodies[i]
			if !does_interaction_reacts_to_body(possible_interaction, dest_body):
				continue
		
			possible_interactions[possible_interaction_count].body_a_id 	 = source_body.id
			possible_interactions[possible_interaction_count].body_b_id 	 = dest_body.id
			possible_interactions[possible_interaction_count].interaction	 = possible_interaction
			possible_interaction_count+=1

	for i in range(iteration_count):
		var start_interation_count:int = total_interaction_count
		
		solve_step(i * bodies.size(), (i+1) * bodies.size())
		per_step_interaction_count[i] = total_interaction_count - start_interation_count
			
func _process(delta: float) -> void:	
	accum_delta += delta * dt_mult
	
	# Fist compute the state of the sim for n frames
	compute_future_state(accum_delta, compute_ahead_time)
	
	accum_delta = fmod(accum_delta, cStep)
	
	# Apply the state on each body
	var frame_state:Array[Vector2] = get_future_state(delta)
		
	for i in range(bodies.size()):
		#print("save position : ", bodies[i].body, ", pos : ",current_state[i])
		bodies[i].body.global_position = frame_state[i]
	
	var tot = 0
	for step in range(ceil(delta/cStep)):
		for interaction in range(per_step_interaction_count[step]):
			all_interactions[tot].interaction.on_interaction.emit(bodies[all_interactions[tot].body_a_id].body, bodies[all_interactions[tot].body_b_id].body)
			tot+=1
	

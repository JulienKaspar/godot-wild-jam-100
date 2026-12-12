extends Node2D

class_name OrbitSolver

var bodies:Array[SimulatedBody]

static var cGravPull:float 			= 100000
static var cStep:float 				= 0.033
@export var cSubStepFrequency:float = 1
@export var compute_ahead_time:float = 20

class BodyState:
	var position:Vector2
	var velocity:Vector2
	var acceleration:Vector2
	
class SimulatedBody:
	var sim_state:BodyState
	var body:OrbitingBody

class Interaction:
	var body_a_id:int 
	var body_b_id:int
	
var name_cache:Array[String]
var current_state:Array[Vector2]
var cache_state:Array[Vector2]

var next_body_state:Array[BodyState]


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func solve_step():
	var interactions:Array[Interaction]
	
	# Resolve our interactions
	for body_a_id in range(bodies.size()):
		for body_b_id in range(body_a_id+1, bodies.size()):
			var distance:float = bodies[body_a_id].sim_state.position.distance_to(bodies[body_b_id].sim_state.position)
			#print("solve distance, body_a : ", bodies[body_a_id].body, ", body_b : ", bodies[body_b_id].body, ", pos_a : ", bodies[body_a_id].sim_state.position, ", pos_b : ", bodies[body_b_id].sim_state.position)
			if distance < bodies[body_a_id].body.interaction_radius or distance < bodies[body_b_id].body.interaction_radius:
				#print("Interaction, body_a : ", bodies[body_a_id].body, ", body_b : ", bodies[body_b_id].body)
				var interaction:Interaction = Interaction.new()
				interaction.body_a_id = body_a_id
				interaction.body_b_id = body_b_id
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
			body_a.sim_state.acceleration += dir * ((cGravPull * body_b.body.mass) / (dist * dist)) * substep_dt
			body_b.sim_state.acceleration += -dir * ((cGravPull * body_a.body.mass) / (dist * dist)) * substep_dt
			#print("Solve interaction body_a : ", body_a.body, ", b-ody_b : ", body_b.body, ", accell_a : ", body_a.sim_state.acceleration, ", accell_b : ", body_b.sim_state.acceleration)

		# Integrate
		for body in bodies:
			body.sim_state.velocity += body.sim_state.acceleration * substep_dt
			body.sim_state.position += body.sim_state.velocity * substep_dt
			#print("Integrate body : ", body, ", position : ", body.sim_state.position)
			
	for body in bodies:
		body.sim_state.acceleration = Vector2.ZERO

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

func body_acceleration(body:OrbitingBody, acceleration:Vector2):
	next_body_state[find_body_id(body)].acceleration += acceleration
		
func register_body(body:OrbitingBody, initialVelocity:Vector2):
	var sim_body:SimulatedBody = SimulatedBody.new()
	sim_body.body = body
	sim_body.sim_state = BodyState.new()
	sim_body.sim_state.position = body.global_position
	sim_body.sim_state.velocity = initialVelocity
	bodies.append(sim_body)
	
	var next_state:BodyState = BodyState.new()
	next_state.position = body.global_position
	next_state.velocity = initialVelocity
	next_body_state.append(next_state)
	
func remove_body(body:OrbitingBody):
	bodies.erase(body)
	next_body_state.erase(body)
			
func get_body_future_state_range(body:OrbitingBody, start:float, end: float) -> Array[Vector2]:
	var iteration_start:int = floor(start / cStep)
	var iteration_end:int = ceil(end / cStep)
	var iteration_count:int = iteration_end - iteration_start
	var id:int = find_body_id(body)
	
	var res:Array[Vector2]
	res.resize(iteration_count)
	for i in range(iteration_count):
		res[i] = cache_state[id + (i + iteration_start) * bodies.size()]
	return res
			
func get_body_future_state(body:OrbitingBody, delta: float) -> Vector2:
	var float_iteration_count = delta / cStep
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
	var frame_state:Array[Vector2] = get_future_state(delta)
	for i in range(bodies.size()):
		#print("save position : ", bodies[i].body, ", pos : ",current_state[i])
		bodies[i].body.global_position = frame_state[i]

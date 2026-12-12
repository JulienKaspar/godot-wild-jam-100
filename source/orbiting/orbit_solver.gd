extends Node2D

class_name OrbitSolver

var bodies:Array[SimulatedBody]

static var cGravPull:float 			= 1
static var cStep:float 				= 0.33
@export var cSubStepFrequency:float = 50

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

func body_impulse(body:OrbitingBody, acceleration:Vector2):
	for sim_body in bodies:
		if sim_body.body == body:
			sim_body.sim_state.acceleration += acceleration
			return
	
	# this body was never registered
	assert(false)
		
func register_body(body:OrbitingBody, initialVelocity:Vector2):
	var sim_body:SimulatedBody = SimulatedBody.new()
	sim_body.body = body
	sim_body.sim_state = BodyState.new()
	sim_body.sim_state.position = body.global_position
	sim_body.sim_state.velocity = initialVelocity
	bodies.append(sim_body)
	
func remove_body(body:OrbitingBody):
	bodies.erase(body)
			
func _process(delta: float) -> void:
	#print("physics_process : delta : ", delta)
	var remaining_delta = delta
	while (remaining_delta > 0):
		#print("solve step")
		solve_step()
		remaining_delta -= cStep
		
	for body in bodies:
		#print("save position : ", body.body, ", pos : ", body.sim_state.position)
		body.body.global_position = body.sim_state.position

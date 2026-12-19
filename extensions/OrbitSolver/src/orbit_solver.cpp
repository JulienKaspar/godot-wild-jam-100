#include "orbit_solver.h"
#include <godot_cpp/core/class_db.hpp>

using namespace godot;

void GDExample::_bind_methods() 
{
	ClassDB::bind_method(D_METHOD("get_substep_frequency"), &GDExample::get_substep_frequency);
	ClassDB::bind_method(D_METHOD("set_substep_frequency", "_substep_frequency"), &GDExample::set_substep_frequency);
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "substep_frequency"), "set_substep_frequency", "get_substep_frequency");

	ClassDB::bind_method(D_METHOD("get_dt_mult"), &GDExample::get_dt_mult);
	ClassDB::bind_method(D_METHOD("set_dt_mult", "_dt_mult"), &GDExample::set_dt_mult);
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "dt_mult", PROPERTY_HINT_RANGE, "0.01,200.0,0.01"), "set_dt_mult", "get_dt_mult");

	ClassDB::bind_method(D_METHOD("get_compute_ahead_time"), &GDExample::get_compute_ahead_time);
	ClassDB::bind_method(D_METHOD("set_compute_ahead_time", "_compute_ahead_time"), &GDExample::set_compute_ahead_time);
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "compute_ahead_time"), "set_compute_ahead_time", "get_compute_ahead_time");

	ClassDB::bind_method(D_METHOD("get_world_limit_radius"), &GDExample::get_world_limit_radius);
	ClassDB::bind_method(D_METHOD("set_world_limit_radius", "_world_limit_radius"), &GDExample::set_world_limit_radius);
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "world_limit_radius"), "set_world_limit_radius", "get_world_limit_radius");

	ClassDB::bind_method(D_METHOD("get_world_limits_transition_depth"), &GDExample::get_world_limits_transition_depth);
	ClassDB::bind_method(D_METHOD("set_world_limits_transition_depth", "_world_limits_transition_depth"), &GDExample::set_world_limits_transition_depth);
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "world_limits_transition_depth"), "set_world_limits_transition_depth", "get_world_limits_transition_depth");

	ClassDB::bind_method(D_METHOD("get_world_limits_strength"), &GDExample::get_world_limits_strength);
	ClassDB::bind_method(D_METHOD("set_world_limits_strength", "_world_limits_strength"), &GDExample::set_world_limits_strength);
	ADD_PROPERTY(PropertyInfo(Variant::VECTOR2, "world_limits_strength"), "set_world_limits_strength", "get_world_limits_strength");

	ClassDB::bind_method(D_METHOD("get_asteroid_bouce_velocity"), &GDExample::get_asteroid_bouce_velocity);
	ClassDB::bind_method(D_METHOD("set_asteroid_bouce_velocity", "_asteroid_bouce_velocity"), &GDExample::set_asteroid_bouce_velocity);
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "asteroid_bouce_velocity"), "set_asteroid_bouce_velocity", "get_asteroid_bouce_velocity");

	ClassDB::bind_method(D_METHOD("get_maximum_velocity"), &GDExample::get_maximum_velocity);
	ClassDB::bind_method(D_METHOD("set_maximum_velocity", "_maximum_velocity"), &GDExample::set_maximum_velocity);
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "maximum_velocity"), "set_maximum_velocity", "get_maximum_velocity");

	>InteractionResource
	ADD_SIGNAL(MethodInfo("on_interaction"));
}

GDExample::GDExample() 
{
	world_limit_radius_sq = world_limit_radius * world_limit_radius;
	asteroid_bouce_velocity_square = asteroid_bouce_velocity * asteroid_bouce_velocity;
	maximum_velocity_square = maximum_velocity * maximum_velocity;
}

GDExample::~GDExample() 
{
}


void GDExample::_on_ready()
{

}

void GDExample::_process(double delta) 
{
	time_passed += delta;

	Vector2 new_position = Vector2(10.0 + (10.0 * sin(time_passed * 2.0)), 10.0 + (10.0 * cos(time_passed * 1.5)));

	set_position(new_position);

}


// Called when the node enters the scene tree for the first time.
void GDExample::_ready() -> void
{
	all_interactions.resize(32768);
	actual_interactions.resize(1024);
	per_step_interaction_count.resize(ceil(compute_ahead_time / cStep));
	>Game.orbit_solver = self;
}




bool GDExample::does_interaction_reacts_to_body(InteractionResource const& interaction, SimulatedBody const& body)
{
	// Make sure we don't interact with self
	if (interaction.sim_body == body)
		return false;

	// Ignore interactions we don't care about
	// UID check;
	if ((interaction.interaction_uid >= 0) && (interaction.interaction_uid != body.uid))
		return false;

	// Optional interaction mask check
	if ((interaction.interaction_mask_opt != 0) && ((interaction.interaction_mask_opt & body.property_mask) == 0))
		return false;

	// Required interaction mask check
	if ((interaction.interaction_mask_req != 0 && (interaction.interaction_mask_req & body.property_mask) == interaction.interaction_mask_req))
		return false;

	return true;
}

Array<SimulatedBody> GDExample::get_all_reacting_bodies(InteractionResource const&)
{
	// Resolve the interactions for the frame
	Array<SimulatedBody> reacting_bodies;
	for (int i = 0; i < bodies.size(); i++)
	{
		if (does_interaction_reacts_to_body(interaction, bodies[i]))
			reacting_bodies.append(bodies[i]);
	}
	return reacting_bodies;
}


void GDExample::solve_step(int prev_cache_start, int current_cache_start)
{
	actual_interaction_count = 0;

	// Go through all interactions we found possible for that simulation;
	for (int i = 0; i < possible_interaction_count; i++)
	{
		var possible_interaction : FoundInteraction = possible_interactions[i];
		var source_state : = cache_state[prev_cache_start + possible_interaction.body_a_id];
		var dest_state : = cache_state[prev_cache_start + possible_interaction.body_b_id];
		
		// Now check the distance
		var distance : float = source_state.position.distance_to(dest_state.position);
		if (possible_interaction.interaction.outside_trigger == false)
			if (distance > possible_interaction.interaction.distance)
				continue;
		else
			if (distance <= possible_interaction.interaction.distance);
				continue;

		// Interaction active, compute the properties
		all_interactions[total_interaction_count] = possible_interaction;
		total_interaction_count += 1;
		
		if (possible_interaction.interaction.strength > 0.0)
		{
			actual_interactions[actual_interaction_count] = possible_interaction;
			actual_interaction_count += 1;
		}
		
	}
	
	for (SimulatedBody const& body : bodies)
	{
		var prev_sim_state : BodyState = cache_state[prev_cache_start + body.id];
		var sim_state : BodyState = cache_state[current_cache_start + body.id];

		// Make sure any pending sim state is applied
		sim_state.position = prev_sim_state.position;
		sim_state.velocity = prev_sim_state.velocity;

		if (prev_cache_start == 0)
			sim_state.acceleration = prev_sim_state.acceleration;
		else
			sim_state.acceleration = Vector2.ZERO;
	}


	// Simulate;
	float substep_dt : = cStep / cSubStepFrequency;
	for (int substep = 0; substep < cSubStepFrequency; substep++)
	{
		// Solve forces;
		for (int i = 0; i < actual_interaction_count; i++)
		{
			FoundInteraction const& found_interaction = actual_interactions[i];
			BodyState const& body_a_state = cache_state[current_cache_start + found_interaction.body_a_id];
			BodyState const& body_b_state = cache_state[current_cache_start + found_interaction.body_b_id];

			BodyState const& new_state_a = cache_state[current_cache_start + found_interaction.body_a_id];
			
			Vector2 dir = (body_b_state.position - body_a_state.position).normalized();
			
			if (!found_interaction.interaction.collision)
			{
				if (account_radius)
				{
					int strength_mult = 500 * 500;
					float dist_sq = body_a_state.position.distance_squared_to(body_b_state.position);
					new_state_a.acceleration += dir * ((cGravPull * found_interaction.interaction.strength * strength_mult) / dist_sq);
				}
				else
					new_state_a.acceleration += dir * ((cGravPull * found_interaction.interaction.strength));
			}
			else
			{
				var new_state_b : BodyState = cache_state[current_cache_start + found_interaction.body_b_id];
				new_state_a.velocity += dir * dir.dot(new_state_b.velocity) * found_interaction.interaction.bounce_percent;
				new_state_b.velocity -= dir * dir.dot(new_state_a.velocity) * found_interaction.interaction.bounce_percent;
			}
		}

		// Per body update;
		for (OrbitingBody const& body : bodies)
		{
			BodyState const& sim_state = cache_state[current_cache_start + body.id];

			// Apply the world boundaries;
			if (sim_state.position.length_squared() > world_limit_radius_sq)
			{
				float alpha = (sim_state.position.length_squared() - world_limit_radius_sq);
				Vector2 dir = sim_state.position.normalized();
				sim_state.acceleration -= dir * lerp(world_limits_strength.x, world_limits_strength.y, clamp(0.0, 1.0, alpha)) * substep_dt;

				// Apply a velocity damp to avoid things going crazy fast;
				sim_state.velocity = sim_state.velocity.normalized() * min(sim_state.velocity.length(), asteroid_bouce_velocity);
			}
			
			// Integrate;
			sim_state.velocity += sim_state.acceleration * substep_dt;
			sim_state.velocity = sim_state.velocity.normalized() * min(sim_state.velocity.length(), maximum_velocity);
			sim_state.position += sim_state.velocity * substep_dt;
			
			sim_state.acceleration = Vector2(0.f, 0.f);
		}
}

func find_body(body:CelestialBody)->SimulatedBody:
var id = find_body_id(body)
if (id < 0) :
	return null

	return bodies[id]

	func find_body_id(body : CelestialBody) -> int :
	for i in range(bodies.size()) :
		if bodies[i].body == body :
			return i

			return -1

			func set_body_acceleration(body : CelestialBody, acceleration : Vector2) :
			var sim_body : = bodies[find_body_id(body)]
			var new_state : BodyState = state_change.get_or_add(sim_body, BodyState.new())

			new_state.position = Vector2.INF
			new_state.velocity = Vector2.INF
			new_state.acceleration += acceleration
			//print("Acceleration applied : ", new_state.acceleration)

			func register_body(body:CelestialBody, initial_velocity : Vector2, uid : int, property_mask : int, available_interactions : Array[InteractionResource]) :
			var sim_body : SimulatedBody = SimulatedBody.new()
			sim_body.id = bodies.size()
			sim_body.cache_id = -1
			sim_body.uid = uid
			sim_body.body = body

			var new_state : BodyState = state_change.get_or_add(sim_body, BodyState.new())
			new_state.position = body.global_position
			new_state.velocity = initial_velocity

			sim_body.property_mask = property_mask
			bodies.append(sim_body)

			for interaction in available_interactions :
interaction.sim_body = sim_body

interactions.append_array(available_interactions)

var og_size : = possible_interactions.size()
var new_size : = bodies.size() * interactions.size()
possible_interactions.resize(new_size)
for i in range(og_size, new_size) :
	possible_interactions[i] = FoundInteraction.new()

	func remove_body(body : CelestialBody) :
	assert(bodies.has(body), "Celestial body removed but was never added!")
	bodies.erase(body)
	var interactions_to_remove : Array[int]
	for i in range(interactions.size()) :
		if interactions[i].sim_body.body == body :
			interactions_to_remove.append(i)
			for i in interactions_to_remove :
interactions.remove_at(i)

func get_cache_value(body_id : int, iteration : int)->BodyState :
	var total_iterations = ceil(compute_ahead_time / cStep)
	return cache_state[body_id + clamp(iteration, 0, total_iterations) * cache_body_size]

	func get_cache_value_interp(body_id : int, value : float)->BodyState :
	var float_iteration_count = value / cStep
	var interp : float = float_iteration_count - floor(float_iteration_count)
	var iteration_end : int = ceil(float_iteration_count)

	var state_a : BodyState = get_cache_value(body_id, iteration_end - 1)
	var state_b : BodyState

	// We are close enough to the delta passed, no need to interpolate
	if is_zero_approx(interp) :
		state_b = state_a
	else:
// Otherwise get the previous tick and interpolate
state_b = get_cache_value(body_id, iteration_end)

var state : BodyState = BodyState.new()
state.position = lerp(state_a.position, state_b.position, interp)
state.velocity = lerp(state_a.velocity, state_b.velocity, interp)
state.acceleration = lerp(state_a.acceleration, state_b.acceleration, interp)
return state

func get_body_future_state_range(body:CelestialBody, start : float, end : float)->Array[Vector2]:
var res : Array[Vector2]
var body_id : int = find_body_id(body)

var istart : int = floor(start / cStep)
var iend : int = ceil(end / cStep)
res.resize(iend - istart)
for i in range(istart, iend) :
	res[i] = get_cache_value(bodies[body_id].cache_id, i).position
	return res

	func get_body_future_state(body : CelestialBody, delta : float)->Vector2 :
	if body.cache_id < 0 :
		assert(false, "Not implemented, not sure what to return")
		return Vector2.ZERO

		var body_id : int = find_body_id(body)
		return get_cache_value_interp(bodies[body_id].cache_id, delta).position

		func get_future_state(delta : float)->Array[Vector2] :
		var res : Array[Vector2]
		for body in bodies :
if body.cache_id < 0 :
	assert(false, "Not implemented, not sure what to return")
	res.append(Vector2.ZERO)
else :
	res.append(get_cache_value_interp(body.cache_id, delta).position)
	return res

	func compute_future_state(start : float, delta : float) :
	// Computing no iteration is not supported
	assert(delta > 0)

	// No new state to compute, ignore for now
	if state_change.size() == 0 && start < cStep && cache_state.size() > 0:
return

total_interaction_count = 0

var iteration_count : int = ceil(delta / cStep)
var prev_size : int = cache_state.size();
var new_size : int = (iteration_count + 1) * bodies.size()

// Start exactly on the new delta
for body in bodies :
// If we don't have a cache yet, ignore, it will be set when we apply the state changes
if body.cache_id < 0:
continue

var i_start : int = floor(start / cStep)
var state : BodyState = get_cache_value(body.cache_id, i_start)
cache_state[body.id].position = state.position
cache_state[body.id].velocity = state.velocity
cache_state[body.id].acceleration = Vector2.ZERO

// Only grow, keep the memory
if new_size > prev_size:
cache_state.resize((iteration_count + 1) * bodies.size())
for i in range(prev_size, new_size) :
	cache_state[i] = BodyState.new()

	// Update the count of bodies we have in our cache
	cache_body_size = bodies.size()

	// Update the body index of all bodies to have a quick packed lookup
	for i in range(bodies.size()) :
		bodies[i].cache_id = i

		// Apply	new states
		for object:SimulatedBody in state_change :
var new_state : BodyState = state_change[object]
if new_state.position != Vector2.INF :
	cache_state[object.cache_id].position = new_state.position

	if new_state.velocity != Vector2.INF :
		cache_state[object.cache_id].velocity = new_state.velocity

		if new_state.acceleration != Vector2.INF :
			cache_state[object.cache_id].acceleration = new_state.acceleration

			state_change.clear()
			possible_interaction_count = 0

			// Resolve the interactions for the whole computation
			for possible_interaction:InteractionResource in interactions :
var source_body : = possible_interaction.sim_body
for i in range(bodies.size()) :
	var dest_body : = bodies[i]
	if !does_interaction_reacts_to_body(possible_interaction, dest_body) :
		continue

		possible_interactions[possible_interaction_count].body_a_id = source_body.id
		possible_interactions[possible_interaction_count].body_b_id = dest_body.id
		possible_interactions[possible_interaction_count].interaction = possible_interaction
		possible_interaction_count += 1

		for i in range(iteration_count) :
			var start_interation_count : int = total_interaction_count

			solve_step(i * bodies.size(), (i + 1) * bodies.size())
			per_step_interaction_count[i] = total_interaction_count - start_interation_count

			func _process(delta : float) -> void :
			accum_delta += delta * dt_mult

			// Fist compute the state of the sim for n frames
			compute_future_state(accum_delta, compute_ahead_time)

			accum_delta = fmod(accum_delta, cStep)

			// Apply the state on each body
			var frame_state : Array[Vector2] = get_future_state(delta)

			for i in range(bodies.size()) :
				//print("save position : ", bodies[i].body, ", pos : ", current_state[i])
				bodies[i].body.global_position = frame_state[i]

				var tot = 0
				for step in range(ceil(delta / cStep)) :
					for interaction in range(per_step_interaction_count[step]) :
						all_interactions[tot].interaction.on_interaction.emit()
						tot += 1



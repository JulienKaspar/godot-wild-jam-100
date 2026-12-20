#include <float.h>

#include "orbit_solver.h"
#include <godot_cpp/core/class_db.hpp>

using namespace godot;



void OrbitalInteractionResource::_bind_methods()
{
	ClassDB::bind_method(D_METHOD("get_interaction_mask_opt"), &OrbitalInteractionResource::get_interaction_mask_opt);
	ClassDB::bind_method(D_METHOD("set_interaction_mask_opt", "_interaction_mask_opt"), &OrbitalInteractionResource::set_interaction_mask_opt);
	ADD_PROPERTY(PropertyInfo(Variant::INT, "interaction_mask_opt"), "set_interaction_mask_opt", "get_interaction_mask_opt");

	ClassDB::bind_method(D_METHOD("get_interaction_mask_req"), &OrbitalInteractionResource::get_interaction_mask_req);
	ClassDB::bind_method(D_METHOD("set_interaction_mask_req", "_interaction_mask_req"), &OrbitalInteractionResource::set_interaction_mask_req);
	ADD_PROPERTY(PropertyInfo(Variant::INT, "interaction_mask_req"), "set_interaction_mask_req", "get_interaction_mask_req");

	ClassDB::bind_method(D_METHOD("get_interaction_uid"), &OrbitalInteractionResource::get_interaction_uid);
	ClassDB::bind_method(D_METHOD("set_interaction_uid", "_interaction_uid"), &OrbitalInteractionResource::set_interaction_uid);
	ADD_PROPERTY(PropertyInfo(Variant::INT, "interaction_uid"), "set_interaction_uid", "get_interaction_uid");

	ClassDB::bind_method(D_METHOD("get_strength"), &OrbitalInteractionResource::get_strength);
	ClassDB::bind_method(D_METHOD("set_strength", "_strength"), &OrbitalInteractionResource::set_strength);
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "strength"), "set_strength", "get_strength");

	ClassDB::bind_method(D_METHOD("get_distance"), &OrbitalInteractionResource::get_distance);
	ClassDB::bind_method(D_METHOD("set_distance", "_distance"), &OrbitalInteractionResource::set_distance);
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "distance"), "set_distance", "get_distance");

	ClassDB::bind_method(D_METHOD("get_outside_trigger"), &OrbitalInteractionResource::get_outside_trigger);
	ClassDB::bind_method(D_METHOD("set_outside_trigger", "_outside_trigger"), &OrbitalInteractionResource::set_outside_trigger);
	ADD_PROPERTY(PropertyInfo(Variant::BOOL, "outside_trigger"), "set_outside_trigger", "get_outside_trigger");

	ClassDB::bind_method(D_METHOD("get_collision"), &OrbitalInteractionResource::get_collision);
	ClassDB::bind_method(D_METHOD("set_collision", "_collision"), &OrbitalInteractionResource::set_collision);
	ADD_PROPERTY(PropertyInfo(Variant::BOOL, "collision"), "set_collision", "get_collision");

	ClassDB::bind_method(D_METHOD("get_collision_distance_percent"), &OrbitalInteractionResource::get_collision_distance_percent);
	ClassDB::bind_method(D_METHOD("set_collision_distance_percent", "_collision_distance_percent"), &OrbitalInteractionResource::set_collision_distance_percent);
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "collision_distance_percent"), "set_collision_distance_percent", "get_collision_distance_percent");

	ClassDB::bind_method(D_METHOD("get_bounce_percent"), &OrbitalInteractionResource::get_bounce_percent);
	ClassDB::bind_method(D_METHOD("set_bounce_percent", "_bounce_percent"), &OrbitalInteractionResource::set_bounce_percent);
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "bounce_percent"), "set_bounce_percent", "get_bounce_percent");

	ADD_SIGNAL(MethodInfo("on_interaction"));
}



void OrbitSolver::_bind_methods() 
{
	ClassDB::bind_method(D_METHOD("get_step_duration"), &OrbitSolver::get_step_duration);

	ClassDB::bind_method(D_METHOD("get_substep_frequency"), &OrbitSolver::get_substep_frequency);
	ClassDB::bind_method(D_METHOD("set_substep_frequency", "_substep_frequency"), &OrbitSolver::set_substep_frequency);
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "substep_frequency"), "set_substep_frequency", "get_substep_frequency");

	ClassDB::bind_method(D_METHOD("get_dt_mult"), &OrbitSolver::get_dt_mult);
	ClassDB::bind_method(D_METHOD("set_dt_mult", "_dt_mult"), &OrbitSolver::set_dt_mult);
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "dt_mult", PROPERTY_HINT_RANGE, "0.01,200.0,0.01"), "set_dt_mult", "get_dt_mult");

	ClassDB::bind_method(D_METHOD("get_compute_ahead_time"), &OrbitSolver::get_compute_ahead_time);
	ClassDB::bind_method(D_METHOD("set_compute_ahead_time", "_compute_ahead_time"), &OrbitSolver::set_compute_ahead_time);
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "compute_ahead_time"), "set_compute_ahead_time", "get_compute_ahead_time");

	ClassDB::bind_method(D_METHOD("get_world_limit_radius"), &OrbitSolver::get_world_limit_radius);
	ClassDB::bind_method(D_METHOD("set_world_limit_radius", "_world_limit_radius"), &OrbitSolver::set_world_limit_radius);
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "world_limit_radius"), "set_world_limit_radius", "get_world_limit_radius");

	ClassDB::bind_method(D_METHOD("get_world_limits_transition_depth"), &OrbitSolver::get_world_limits_transition_depth);
	ClassDB::bind_method(D_METHOD("set_world_limits_transition_depth", "_world_limits_transition_depth"), &OrbitSolver::set_world_limits_transition_depth);
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "world_limits_transition_depth"), "set_world_limits_transition_depth", "get_world_limits_transition_depth");

	ClassDB::bind_method(D_METHOD("get_world_limits_strength"), &OrbitSolver::get_world_limits_strength);
	ClassDB::bind_method(D_METHOD("set_world_limits_strength", "_world_limits_strength"), &OrbitSolver::set_world_limits_strength);
	ADD_PROPERTY(PropertyInfo(Variant::VECTOR2, "world_limits_strength"), "set_world_limits_strength", "get_world_limits_strength");

	ClassDB::bind_method(D_METHOD("get_asteroid_bouce_velocity"), &OrbitSolver::get_asteroid_bouce_velocity);
	ClassDB::bind_method(D_METHOD("set_asteroid_bouce_velocity", "_asteroid_bouce_velocity"), &OrbitSolver::set_asteroid_bouce_velocity);
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "asteroid_bouce_velocity"), "set_asteroid_bouce_velocity", "get_asteroid_bouce_velocity");

	ClassDB::bind_method(D_METHOD("get_maximum_velocity"), &OrbitSolver::get_maximum_velocity);
	ClassDB::bind_method(D_METHOD("set_maximum_velocity", "_maximum_velocity"), &OrbitSolver::set_maximum_velocity);
	ADD_PROPERTY(PropertyInfo(Variant::FLOAT, "maximum_velocity"), "set_maximum_velocity", "get_maximum_velocity");

	ClassDB::bind_method(D_METHOD("get_all_reacting_bodies", "interaction"), &OrbitSolver::get_all_reacting_bodies);
	ClassDB::bind_method(D_METHOD("set_body_acceleration", "body", "interaction"), &OrbitSolver::set_body_acceleration);
	ClassDB::bind_method(D_METHOD("register_body", "body", "initial_velocity", "uid", "property_mask", "available_interactions"), &OrbitSolver::register_body);
	ClassDB::bind_method(D_METHOD("remove_body", "body"), &OrbitSolver::remove_body);
	ClassDB::bind_method(D_METHOD("get_body_future_state_range", "body", "start", "end"), &OrbitSolver::get_body_future_state_range);
	ClassDB::bind_method(D_METHOD("get_body_future_state", "body", "delta"), &OrbitSolver::get_body_future_state);
}



OrbitSolver::OrbitSolver() 
{
	world_limit_radius_sq = world_limit_radius * world_limit_radius;
	asteroid_bouce_velocity_square = asteroid_bouce_velocity * asteroid_bouce_velocity;
	maximum_velocity_square = maximum_velocity * maximum_velocity;

	all_interactions.resize(32768);
	actual_interactions.resize(1024);
	possible_interactions.resize(2048);
	per_step_interaction_count.resize(ceil(compute_ahead_time / step_duration));
}



OrbitSolver::~OrbitSolver() 
{
}



bool OrbitSolver::does_interaction_reacts_to_body(OrbitalInteractionResource const* interaction, SimulatedBody const& body)
{
	// Make sure we don't interact with self
	if (interaction->sim_body == &body)
		return false;

	// Ignore interactions we don't care about
	// UID check;
	if ((interaction->interaction_uid >= 0) && (interaction->interaction_uid != body.uid))
		return false;

	// Optional interaction mask check
	if ((interaction->interaction_mask_opt != 0) && ((interaction->interaction_mask_opt & body.property_mask) == 0))
		return false;

	// Required interaction mask check
	if ((interaction->interaction_mask_req != 0 && (interaction->interaction_mask_req & body.property_mask) == interaction->interaction_mask_req))
		return false;

	return true;
}



Array OrbitSolver::get_all_reacting_bodies(OrbitalInteractionResource const* interaction)
{
	// Resolve the interactions for the frame
	Array reacting_bodies;
	for (int i = 0; i < bodies.size(); i++)
	{
		if (does_interaction_reacts_to_body(interaction, *bodies[i].ptr()))
			reacting_bodies.push_back(bodies[i]->body);
	}
	return reacting_bodies;
}



void OrbitSolver::solve_step(int prev_cache_start, int current_cache_start)
{
	actual_interaction_count = 0;

	// Go through all interactions we found possible for that simulation;
	for (int i = 0; i < possible_interaction_count; i++)
	{
		FoundInteraction const& possible_interaction 	= possible_interactions[i];
		BodyState const& source_state 					= cache_state[prev_cache_start + possible_interaction.body_a_id];
		BodyState const& dest_state						= cache_state[prev_cache_start + possible_interaction.body_b_id];
		
		// Now check the distance
		float distance = source_state.position.distance_to(dest_state.position);
		if (possible_interaction.interaction->outside_trigger == false)
		{
			if (distance > possible_interaction.interaction->distance)
				continue;
		}
		else
		{
			if (distance <= possible_interaction.interaction->distance)
				continue;
		}

		// We have too many interactions, resize
		if (total_interaction_count >= all_interactions.size())
			all_interactions.resize(all_interactions.size() * 2);

		// Interaction active, compute the properties
		all_interactions[total_interaction_count] = possible_interaction;
		total_interaction_count += 1;
		
		if (possible_interaction.interaction->strength > 0.0)
		{
			actual_interactions[actual_interaction_count] = possible_interaction;
			actual_interaction_count += 1;
		}
		
	}
	
	for (Ref<SimulatedBody> const& body : bodies)
	{
		BodyState const& 	prev_sim_state 	= cache_state[prev_cache_start + body->id];
		BodyState& 			sim_state 		= cache_state[current_cache_start + body->id];

		// Make sure any pending sim state is applied
		sim_state.position = prev_sim_state.position;
		sim_state.velocity = prev_sim_state.velocity;

		if (prev_cache_start == 0)
			sim_state.acceleration = prev_sim_state.acceleration;
		else
			sim_state.acceleration = Vector2(0, 0);
	}


	// Simulate;
	float substep_dt = step_duration / substep_frequency;
	for (int substep = 0; substep < substep_frequency; substep++)
	{
		// Solve forces;
		for (int i = 0; i < actual_interaction_count; i++)
		{
			FoundInteraction const& found_interaction 	= actual_interactions[i];
			BodyState const& body_a_state 				= cache_state[current_cache_start + found_interaction.body_a_id];
			BodyState const& body_b_state				= cache_state[current_cache_start + found_interaction.body_b_id];

			BodyState& new_state_a 						= cache_state[current_cache_start + found_interaction.body_a_id];
			
			Vector2 dir = (body_b_state.position - body_a_state.position).normalized();
			
			if (account_radius)
			{
				int strength_mult = 500 * 500;
				float dist_sq = body_a_state.position.distance_squared_to(body_b_state.position);
				new_state_a.acceleration += dir * ((cGravPull * found_interaction.interaction->strength * strength_mult) / dist_sq);
			}
			else
				new_state_a.acceleration += dir * ((cGravPull * found_interaction.interaction->strength));
			
			if (found_interaction.interaction->collision)
			{
				float distance_sq = body_b_state.position.distance_squared_to(body_a_state.position);
				float collision_distance = found_interaction.interaction->distance * found_interaction.interaction->collision_distance_percent;
				float penetration_sq = collision_distance * collision_distance - distance_sq;
				if (penetration_sq > 0)
				{
					BodyState& new_state_b = cache_state[current_cache_start + found_interaction.body_b_id];					
					float velocity_a = dir.dot(new_state_b.velocity) * found_interaction.interaction->bounce_percent;
					float velocity_b = dir.dot(new_state_a.velocity) * found_interaction.interaction->bounce_percent;
					new_state_a.velocity += dir * velocity_a;
					new_state_b.velocity -= dir * velocity_b;
					
					// resolve_penetration
					new_state_a.position -= dir * Math::sqrt(penetration_sq) / 2;
					new_state_b.position += dir * Math::sqrt(penetration_sq) / 2;
				}
			}
		}

		// Per body update;
		for (Ref<SimulatedBody> const& body : bodies)
		{
			BodyState& sim_state = cache_state[current_cache_start + body->id];

			// Apply the world boundaries;
			if (sim_state.position.length_squared() > world_limit_radius_sq)
			{
				float alpha = (sim_state.position.length_squared() - world_limit_radius_sq);
				Vector2 dir = sim_state.position.normalized();
				sim_state.acceleration -= dir * Math::lerp(world_limits_strength.x, world_limits_strength.y, Math::clamp(0.f, 1.f, alpha)) * substep_dt;

				// Apply a velocity damp to avoid things going crazy fast;
				sim_state.velocity = sim_state.velocity.normalized() * Math::min(sim_state.velocity.length(), asteroid_bouce_velocity);
			}
			
			// Integrate;
			sim_state.velocity += sim_state.acceleration * substep_dt;
			sim_state.velocity = sim_state.velocity.normalized() * Math::min(sim_state.velocity.length(), maximum_velocity);
			sim_state.position += sim_state.velocity * substep_dt;
			
			sim_state.acceleration = Vector2(0.f, 0.f);
		}
	}
}

SimulatedBody* OrbitSolver::find_body(Node2D const* body)
{
	int id = find_body_id(body);
	if (id < 0)
		return nullptr;

	return bodies[id].ptr();
}

int OrbitSolver::find_body_id(Node2D const* body)
{
	for (int i = 0; i < bodies.size(); i++)
		if (bodies[i]->body == body)
			return i;

	return -1;
}

void OrbitSolver::set_body_acceleration(Node2D const* body, Vector2 const& acceleration)
{
	SimulatedBody* sim_body = bodies[find_body_id(body)].ptr();
	BodyState& new_state = state_change[sim_body];

	new_state.position = Vector2(FLT_MAX, FLT_MAX);
	new_state.velocity = Vector2(FLT_MAX, FLT_MAX);
	new_state.acceleration += acceleration;
}

void OrbitSolver::register_body(Node2D* body, Vector2 const& initial_velocity, int uid, int property_mask, Array available_interactions)
{
	Ref<SimulatedBody> sim_body = Ref<SimulatedBody>(memnew(SimulatedBody));
	sim_body->id		= bodies.size();
	sim_body->cache_id 	= -1;
	sim_body->uid 		= uid;
	sim_body->body 		= body;

	BodyState& new_state = state_change[sim_body.ptr()];
	new_state.position = body->get_global_position();
	new_state.velocity = initial_velocity;

	sim_body->property_mask = property_mask;
	bodies.push_back(sim_body);

	interactions.reserve(available_interactions.size());
	for (Variant const& interaction : available_interactions)
	{
		OrbitalInteractionResource* resource = Object::cast_to<OrbitalInteractionResource>(interaction);
		resource->sim_body = sim_body.ptr();
		interactions.push_back(resource);
	}
}

void OrbitSolver::remove_body(Node2D const* body)
{
	int id = find_body_id(body);
	ERR_FAIL_COND_MSG(id < 0, "Celestial body removed but was never added!");

	bodies.remove_at(id);
	LocalVector<int> interactions_to_remove;

	for (int i = 0; i < interactions.size(); i++)
		if (interactions[i]->sim_body->body == body)
			interactions_to_remove.push_back(i);

	for (int i : interactions_to_remove)
		interactions.remove_at(i);
}

BodyState& OrbitSolver::get_cache_value(int body_id, int iteration)
{
	int total_iterations = Math::ceil(compute_ahead_time / step_duration);
	return cache_state[body_id + Math::clamp(iteration, 0, total_iterations) * cache_body_size];
}

BodyState OrbitSolver::get_cache_value_interp(int body_id, float value)
{
	float float_iteration_count = value / step_duration;
	float interp = float_iteration_count - floor(float_iteration_count);
	int iteration_end = ceil(float_iteration_count);

	BodyState const& state_a = get_cache_value(body_id, iteration_end - 1);
	BodyState const* state_b = nullptr;

	// We are close enough to the delta passed, no need to interpolate
	if (Math::is_zero_approx(interp))
		state_b = &state_a;
	else // Otherwise get the previous tick and interpolate
		state_b = &get_cache_value(body_id, iteration_end);

	BodyState state;
	state.position		= state_a.position.lerp(state_b->position, interp);
	state.velocity		= state_a.velocity.lerp(state_b->velocity, interp);
	state.acceleration	= state_a.acceleration.lerp(state_b->acceleration, interp);
	return state;
}

PackedVector2Array OrbitSolver::get_body_future_state_range(Node2D const* body, float start, float end)
{
	PackedVector2Array res;
	int body_id 	= find_body_id(body);

	int istart 		= floor(start / step_duration);
	int iend 		= ceil(end / step_duration);

	res.resize(iend - istart);
	for (int i = istart; i < iend; i++)
		res[i] = get_cache_value(bodies[body_id]->cache_id, i).position;

	return res;
}

Vector2 OrbitSolver::get_body_future_state(Node2D const* body, float delta)
{
	int body_id = find_body_id(body);
	return get_cache_value_interp(bodies[body_id]->cache_id, delta).position;
}

PackedVector2Array OrbitSolver::get_future_state(float delta)
{
	PackedVector2Array res;
	for (Ref<SimulatedBody> const& body : bodies)
	{
		if (body->cache_id < 0)
			res.push_back(Vector2(0.f, 0.f));
		else
			res.push_back(get_cache_value_interp(body->cache_id, delta).position);
	}

	return res;
}

void OrbitSolver::compute_future_state(float start, float delta)
{
	// Computing no iteration is not supported
	ERR_FAIL_COND_MSG(delta <= 0, vformat("Invalid delta"));

	// No new state to compute, ignore for now
	if (state_change.size() == 0 && start < step_duration && cache_state.size() > 0)
		return;

	total_interaction_count = 0;

	int iteration_count = ceil(delta / step_duration);
	int prev_size 		= cache_state.size();
	int new_size 		= (iteration_count + 1) * bodies.size();

	// Start exactly on the new delta
	for (Ref<SimulatedBody> const& body : bodies)
	{
		// If we don't have a cache yet, ignore, it will be set when we apply the state changes
		if (body->cache_id < 0)
			continue;

		int i_start = Math::floor(start / step_duration);
		BodyState const& state = get_cache_value(body->cache_id, i_start);
		cache_state[body->id].position = state.position;
		cache_state[body->id].velocity = state.velocity;
		cache_state[body->id].acceleration = Vector2(0.0, 0.0);
	}

	// Only grow, keep the memory
	if (new_size > prev_size)
		cache_state.resize((iteration_count + 1) * bodies.size());

	// Update the count of bodies we have in our cache
	cache_body_size = bodies.size();

	// Update the body index of all bodies to have a quick packed lookup
	for (int i = 0; i < bodies.size(); i++)
		bodies[i]->cache_id = i;

	// Apply new states
	for (KeyValue<SimulatedBody*, BodyState> const& state : state_change)
	{
		BodyState const& new_state = state.value;
		if (new_state.position != Vector2(FLT_MAX, FLT_MAX))
			cache_state[state.key->cache_id].position = new_state.position;

		if (new_state.velocity != Vector2(FLT_MAX, FLT_MAX))
			cache_state[state.key->cache_id].velocity = new_state.velocity;

		if (new_state.acceleration != Vector2(FLT_MAX, FLT_MAX))
			cache_state[state.key->cache_id].acceleration = new_state.acceleration;

	}

	state_change.clear();
	possible_interaction_count = 0;

	// Resolve the interactions for the whole computation
	for (Ref<OrbitalInteractionResource>& possible_interaction : interactions)
	{
		SimulatedBody const& source_body = *possible_interaction->sim_body;
		for (int i = 0; i < bodies.size(); i++)
		{
			SimulatedBody const& dest_body = *bodies[i].ptr();
			if (!does_interaction_reacts_to_body(possible_interaction.ptr(), dest_body))
				continue;

			possible_interactions[possible_interaction_count].body_a_id = source_body.id;
			possible_interactions[possible_interaction_count].body_b_id = dest_body.id;
			possible_interactions[possible_interaction_count].interaction = possible_interaction.ptr();
			possible_interaction_count += 1;
		}
	}

	for (int i = 0; i < iteration_count; i++)
	{
		int start_interation_count = total_interaction_count;

		solve_step(i * bodies.size(), (i + 1) * bodies.size());
		per_step_interaction_count[i] = total_interaction_count - start_interation_count;
	}
}

void OrbitSolver::_process(double delta)
{
	accum_delta += delta * dt_mult;

	// Fist compute the state of the sim for n frames
	compute_future_state(accum_delta, compute_ahead_time);

	accum_delta = fmod(accum_delta, step_duration);

	// Apply the state on each body
	PackedVector2Array frame_state = get_future_state(delta);

	for (int i = 0; i < bodies.size(); i++)
	{
		bodies[i]->body->set_global_position(frame_state[i]);

		int tot = 0;
		for (int step = 0; step < ceil(delta / step_duration); step++)
		{
			for (int i = 0; i < per_step_interaction_count[step]; i++)
			{
				all_interactions[tot].interaction->emit_signal("on_interaction", bodies[all_interactions[tot].body_a_id]->body, bodies[all_interactions[tot].body_b_id]->body);
				tot += 1;
			}
		}
	}
}

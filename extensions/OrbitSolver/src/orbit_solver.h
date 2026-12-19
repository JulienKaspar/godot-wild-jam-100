#ifndef GDEXAMPLE_H
#define GDEXAMPLE_H

#include <godot_cpp/classes/node2d.hpp>
#include <godot_cpp/math/vector2.hpp>

namespace godot {

	class OrbitSolver : public Node2D
	{
		GDCLASS(OrbitSolver, Node2D)

	public:

	class BodyState :
		Vector2 position = { 0.f, 0.f }
		Vector2 velocity = { 0.f, 0.f }
		Vector2 acceleration = { 0.f, 0.f }

	class SimulatedBody :
		int id = 0						// The id of that body resource.Can change when we add or remove bodies
		int cache_id = 0				// The id of that body resource in the state cache
		int property_mask = 0			// Property mask of the interaction
		int uid = 0						// The unique id of that body resource
		int body : CelestialBody		// TODO

	class InteractionResource
	{
		SimulatedBody sim_body;					// The source body of this interaction
		int interaction_mask_opt = -1;			// The mask of the interaction
		int interaction_mask_req = 0;			// The mask of the interaction
		int interaction_uid = -1;				// The unique id of a body target of the interaction
		float strength = 1.0;  					// The strength of the interaction.Negative means push
		float distance = 400.0; 				// The distance to start the interaction

		bool outside_trigger = false;  			// Trigger only when outside the radius

		bool collision = false;   				// Should we collide on impact
		float friction = 0.8;		   			// TODO Friction applied on collision(speed reduction in the collision tangent)
		float bounce_percent = 0.2;   			// How much should the bodies bounce from interaction
	}

	struct FoundInteraction
	{
		int body_a_id;
		int body_b_id;
		InteractionResource interaction;
	}

private:
	double time_passed;

	static float constexpr cGravPull = 10;
	static float constexpr cStep = 0.033;

	float dt_mult = 1.0;
	float compute_ahead_time = 20;
	float world_limit_radius = 1300;

	float world_limit_radius_sq = 0;
	float asteroid_bouce_velocity_square = 0;
	float maximum_velocity_square = 0;

	float world_limits_transition_depth = 300;
	Vector2 world_limits_strength = Vector2(10000.f, 100000.f);
	float asteroid_bouce_velocity = 50;
	float maximum_velocity = 150;

	bool account_radius = false;
	int accum_delta = 0;

	// Non-export
	int total_interaction_count = 0;
	Array<int> per_step_interaction_count;
	Array<FoundInteraction> all_interactions;
	Array<FoundInteraction> possible_interactions;
	Array<FoundInteraction> actual_interactions;
	int actual_interaction_count = 0;
	int possible_interaction_count = 0;

	Array<String> name_cache;
	Array<Vector2> current_state;

	Array<BodyState> cache_state;
	int cache_body_size = 0;
	Array<InteractionResource> interactions;

	Array<SimulatedBody> bodies;
	Dictionary<SimulatedBody, BodyState> state_change;

protected:
	static void _bind_methods();

public:
	OrbitSolver();
	~OrbitSolver();

	void _on_ready() override;
	void _process(double delta) override;

public:
	float	get_substep_frequency() const											{ return substep_frequency; }
	void	set_substep_frequency(float _substep_frequency)							{ substep_frequency = _substep_frequency; }

	float	get_dt_mult() const														{ return dt_mult; }
	void	set_dt_mult(float _dt_mult)												{ dt_mult = _dt_mult; }

	float	get_compute_ahead_time() const											{ return compute_ahead_time; }
	void	set_compute_ahead_time(float _compute_ahead_time)						{ compute_ahead_time = _compute_ahead_time; }

	float	get_world_limit_radius() const											{ return world_limit_radius; }
	void	set_world_limit_radius(float _world_limit_radius)						{ world_limit_radius = _world_limit_radius; }

	float	get_world_limits_transition_depth() const								{ return world_limits_transition_depth; }
	void	set_world_limits_transition_depth(float _world_limits_transition_depth) { world_limits_transition_depth = _world_limits_transition_depth; }

	float	get_world_limits_strength() const										{ return world_limits_strength; }
	void	set_world_limits_strength(float _world_limits_strength)					{ world_limits_strength = _world_limits_strength; }

	float	get_asteroid_bouce_velocity() const										{ return asteroid_bouce_velocity; }
	void	set_asteroid_bouce_velocity(float _asteroid_bouce_velocity)				{ asteroid_bouce_velocity = _asteroid_bouce_velocity; }

	float	get_maximum_velocity() const											{ return maximum_velocity; }
	void	set_maximum_velocity(float _maximum_velocity)							{ maximum_velocity = _maximum_velocity; }
};

}

#endif
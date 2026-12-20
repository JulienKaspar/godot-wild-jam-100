#ifndef GDEXAMPLE_H
#define GDEXAMPLE_H

#include <godot_cpp/classes/node2d.hpp>
#include <godot_cpp/variant/vector2.hpp>

namespace godot {
	
struct BodyState
{
	Vector2 position 		= { 0.f, 0.f };
	Vector2 velocity 		= { 0.f, 0.f };
	Vector2 acceleration 	= { 0.f, 0.f };
};

struct SimulatedBody : public RefCounted
{
	int id = 0;						// The id of that body resource.Can change when we add or remove bodies
	int cache_id = -1;				// The id of that body resource in the state cache
	int property_mask = 0;			// Property mask of the interaction
	int uid = 0;					// The unique id of that body resource
	Node2D* body;			 		// The Node2D linked to this simulation
};

struct OrbitalInteractionResource : public RefCounted
{
	GDCLASS(OrbitalInteractionResource, Object);

public:
	SimulatedBody* sim_body;				// The source body of this interaction
	int interaction_mask_opt = -1;			// The mask of the interaction
	int interaction_mask_req = 0;			// The mask of the interaction
	int interaction_uid = -1;				// The unique id of a body target of the interaction
	float strength = 1.0;  					// The strength of the interaction.Negative means push
	float distance = 400.0; 				// The distance to start the interaction

	bool outside_trigger = false;  			// Trigger only when outside the radius

	bool collision = false;   				// Should we collide on impact
	float collision_distance_percent = 0.5;	// The percentage at which the collision triggers
	float bounce_percent = 2.0;   			// How much should the bodies bounce from interaction

protected:
	static 	void 	_bind_methods();

public:
	SimulatedBody*	get_sim_body() const											{ return sim_body; }
	void			set_sim_body(SimulatedBody* _sim_body)							{ sim_body = _sim_body; }
	
	int				get_interaction_mask_opt() const								{ return interaction_mask_opt; }
	void			set_interaction_mask_opt(int _interaction_mask_opt)				{ interaction_mask_opt = _interaction_mask_opt; }
	
	int				get_interaction_mask_req() const								{ return interaction_mask_req; }
	void			set_interaction_mask_req(int _interaction_mask_req)				{ interaction_mask_req = _interaction_mask_req; }

	int				get_interaction_uid() const										{ return interaction_uid; }
	void			set_interaction_uid(int _interaction_uid)						{ interaction_uid = _interaction_uid; }

	float			get_strength() const											{ return strength; }
	void			set_strength(float _strength)									{ strength = _strength; }

	float			get_distance() const											{ return distance; }
	void			set_distance(float _distance)									{ distance = _distance; }

	bool			get_outside_trigger() const										{ return outside_trigger; }
	void			set_outside_trigger(bool _outside_trigger)						{ outside_trigger = _outside_trigger; }
	
	bool			get_collision() const											{ return collision; }
	void			set_collision(bool _collision)									{ collision = _collision; }

	float			get_collision_distance_percent() const								{ return collision_distance_percent; }
	void			set_collision_distance_percent(float _collision_distance_percent)	{ collision_distance_percent = _collision_distance_percent; }

	float			get_bounce_percent() const										{ return bounce_percent; }
	void			set_bounce_percent(float _bounce_percent)						{ bounce_percent = _bounce_percent; }
};

struct FoundInteraction
{
	int body_a_id;
	int body_b_id;
	OrbitalInteractionResource* interaction;
};

class OrbitSolver : public Node2D
{
	GDCLASS(OrbitSolver, Node2D)

private:
	double time_passed;

	static float constexpr cGravPull = 10;
	static float constexpr step_duration = 0.033;
	int substep_frequency = 2;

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
	float accum_delta = 0.f;

	// Non-export
	int total_interaction_count = 0;
	LocalVector<int> per_step_interaction_count;
	LocalVector<FoundInteraction>		 	all_interactions;
	LocalVector<FoundInteraction> 			possible_interactions;
	LocalVector<FoundInteraction>			actual_interactions;
	int actual_interaction_count = 0;
	int possible_interaction_count = 0;

	LocalVector<String> name_cache;
	LocalVector<Vector2> current_state;

	LocalVector<BodyState> cache_state;
	int cache_body_size = 0;
	LocalVector<Ref<OrbitalInteractionResource>> interactions;

	LocalVector<Ref<SimulatedBody>> bodies;
	HashMap<SimulatedBody*, BodyState> state_change;

protected:
	static void 			_bind_methods();

public:
							OrbitSolver();
							~OrbitSolver();

	void 					_process(double delta) override;

	bool 					does_interaction_reacts_to_body(OrbitalInteractionResource const* interaction, SimulatedBody const& body);
	Array 					get_all_reacting_bodies(OrbitalInteractionResource const* interaction);

	void 					solve_step(int prev_cache_start, int current_cache_start);
	SimulatedBody* 			find_body(Node2D const* body);

	int 					find_body_id(Node2D const* body);
	void 					set_body_acceleration(Node2D const* body, Vector2 const& acceleration);
	void 					register_body(Node2D* body, Vector2 const& initial_velocity, int uid, int property_mask, Array available_interactions);
	void 					remove_body(Node2D const* body);
	
	BodyState&		 		get_cache_value(int body_id, int iteration);
	BodyState		 		get_cache_value_interp(int body_id, float value);

	PackedVector2Array		get_body_future_state_range(Node2D const* body, float start, float end);
	Vector2 				get_body_future_state(Node2D const* body, float delta);
	PackedVector2Array 		get_future_state(float delta);
	void 					compute_future_state(float start, float delta);

public:
	int		get_step_duration() const												{ return step_duration; }

	int		get_substep_frequency() const											{ return substep_frequency; }
	void	set_substep_frequency(int _substep_frequency)							{ substep_frequency = _substep_frequency; }

	float	get_dt_mult() const														{ return dt_mult; }
	void	set_dt_mult(float _dt_mult)												{ dt_mult = _dt_mult; }

	float	get_compute_ahead_time() const											{ return compute_ahead_time; }
	void	set_compute_ahead_time(float _compute_ahead_time)						{ compute_ahead_time = _compute_ahead_time; }

	float	get_world_limit_radius() const											{ return world_limit_radius; }
	void	set_world_limit_radius(float _world_limit_radius)						{ world_limit_radius = _world_limit_radius; }

	float	get_world_limits_transition_depth() const								{ return world_limits_transition_depth; }
	void	set_world_limits_transition_depth(float _world_limits_transition_depth) { world_limits_transition_depth = _world_limits_transition_depth; }

	Vector2	get_world_limits_strength() const										{ return world_limits_strength; }
	void	set_world_limits_strength(Vector2 _world_limits_strength)				{ world_limits_strength = _world_limits_strength; }

	float	get_asteroid_bouce_velocity() const										{ return asteroid_bouce_velocity; }
	void	set_asteroid_bouce_velocity(float _asteroid_bouce_velocity)				{ asteroid_bouce_velocity = _asteroid_bouce_velocity; }

	float	get_maximum_velocity() const											{ return maximum_velocity; }
	void	set_maximum_velocity(float _maximum_velocity)							{ maximum_velocity = _maximum_velocity; }
};

}

#endif
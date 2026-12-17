extends Line2D

class_name OrbitLine

@export var prediction_sprite:AnimatedSprite2D	# Sprite of the animation
@export var repeat_timer:float = 0.01			# Time we take before repeating the animation
@export var velocity:float = 2					# Number of pixels we move per seconds

var point_id:int = 0
var next_animation_time:float = repeat_timer
var distance_from_point:float = 0.0

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
		
	if points.size() == 0:
		return
		
	# Max out our point id in case the line was changed
	point_id = min(point_id, points.size())
	
	# remove the time scale so it doesn't scale with game speed control
	var scaled_delta := delta / Engine.time_scale
	
	# Decrease timer for next animation
	if next_animation_time > 0:
		next_animation_time -= scaled_delta
		
		# We are not ready for animation, return now
		if next_animation_time > 0:
			return
			
		# Otherwise only spawn the sprite
		prediction_sprite.visible = true
		
		# Set the initial position and return
		prediction_sprite.position = points[0]
		
	compute_step_index_based(scaled_delta)
	#compute_step_distance_based(scaled_delta)
	
func compute_step_index_based(delta:float):
	var distance := velocity * delta
	var point_count = (distance + distance_from_point) / Game.orbit_solver.cStep
	distance_from_point = fmod(distance, Game.orbit_solver.cStep)
	var new_id = min(point_id + point_count, points.size()-1)
	
	# We're finished with this animation, remove the sprite and stop now
	if new_id == points.size() - 1:
		prediction_sprite.visible = false
		distance_from_point = 0.0
		next_animation_time = repeat_timer
		point_id = 0
		return
		
	prediction_sprite.position = points[new_id]
	point_id = new_id 
	
func compute_step_distance_based(delta:float):
	# We are animating. Compute the distance to go
	var distance := velocity * delta
	var next_point_id := point_id
	
	# follow the line
	while distance > 0 :
		point_id = min(point_id, points.size() - 1)
		
		# We're finished with this animation, remove the sprite and stop now
		if point_id == points.size() - 1:
			prediction_sprite.visible = false
			distance_from_point = 0.0
			next_animation_time = repeat_timer
			point_id = 0
			return
			
		next_point_id = point_id + 1
		distance -= points[point_id].distance_to(points[next_point_id])
		
		# If we are past the distance, the negative value is the distance we yet have to travel before the next point
		distance_from_point = -distance
		point_id += 1
		
	prediction_sprite.position = points[point_id] + distance_from_point * points[point_id].direction_to(points[next_point_id])

extends AnimatedSprite2D

class_name FollowLineSprite

var line:Line2D
var velocity:float = 2					# Number of pixels we move per seconds

var point_id:int = 0
var distance_from_point:float = 0.0

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
		
	if line.points.size() == 0:
		return
		
	# Max out our point id in case the line was changed
	point_id = min(point_id, line.points.size())
	
	# remove the time scale so it doesn't scale with game speed control
	var scaled_delta := delta / Engine.time_scale
	
	compute_step_index_based(scaled_delta)
	#compute_step_distance_based(scaled_delta)
	
func compute_step_index_based(delta:float):
	var distance := velocity * delta
	var point_count = (distance + distance_from_point) / Game.level.orbit_solver.get_step_duration()
	distance_from_point = fmod(distance, Game.level.orbit_solver.get_step_duration())
	var new_id = min(point_id + point_count, line.points.size()-1)
	
	# We're finished with this animation, remove the sprite and stop now
	if new_id == line.points.size() - 1:
		queue_free()
		return
		
	position = line.points[new_id]
	point_id = new_id 
	
func compute_step_distance_based(delta:float):
	# We are animating. Compute the distance to go
	var distance := velocity * delta
	var next_point_id := point_id
	
	# follow the line
	while distance > 0 :
		point_id = min(point_id, line.points.size() - 1)
		
		# We're finished with this animation, remove the sprite and stop now
		if point_id == line.points.size() - 1:
			queue_free()
			return
			
		next_point_id = point_id + 1
		distance -= line.points[point_id].distance_to(line.points[next_point_id])
		
		# If we are past the distance, the negative value is the distance we yet have to travel before the next point
		distance_from_point = -distance
		point_id += 1
		
	position = line.points[point_id] + distance_from_point * line.points[point_id].direction_to(line.points[next_point_id])

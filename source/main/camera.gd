extends Camera2D

const ZOOM_MIN := 1.0
const ZOOM_MAX := 2.0

# How much to zoom on mouse scroll.
const ZOOM_INCREMENT := 0.2

const ZOOM_SPEED_MIN := 0.1
const ZOOM_SPEED_MAX := 15.0

# How much of the screen's edge should result in edge scrolling, as a ratio.
const EDGE_SIZE := 0.04
const EDGE_SPEED_MIN := 50
const EDGE_SPEED_MAX := 1500

# We smoothly zoom towards this in _process
var goal_zoom_level := 1.0:
	set(value):
		goal_zoom_level = clampf(value, ZOOM_MIN, ZOOM_MAX)

var last_zoom_position := Vector2.ZERO


func _unhandled_input(event: InputEvent) -> void:
	var zoom_command = Input.get_axis("zoom_out", "zoom_in")
	if zoom_command != 0.0:
		goal_zoom_level += zoom_command * ZOOM_INCREMENT
		last_zoom_position = get_mouse_as_ratio()

func _process(delta: float) -> void:
	var screen_size: Vector2 = get_viewport().get_visible_rect().size
	var mouse_ratio := get_mouse_as_ratio()

	### ZOOMIES
	if abs(zoom.x - goal_zoom_level) > 0.01:
		var flip_sign := 1
		if zoom.x > goal_zoom_level:
			flip_sign = -1
	
		# How much zoom needs to change still, before it can come to rest.
		var zoom_delta: float = abs(zoom.x - goal_zoom_level)
		# If we have to zoom a lot, do it faster.
		var zoom_hurry: float = zoom_delta / (ZOOM_MAX / ZOOM_MIN)
		var zoom_speed: float = lerp(ZOOM_SPEED_MIN, ZOOM_SPEED_MAX, zoom_hurry) * delta * flip_sign

		var new_zoom: float = clamp(zoom.x + zoom_speed, ZOOM_MIN, ZOOM_MAX)
		var prev_zoom = zoom.x
		zoom = Vector2(new_zoom, new_zoom)

		offset += last_zoom_position * screen_size / 2.0 * (1.0 / prev_zoom - 1.0 / zoom.x)

	### EDGE SCROLL
	var speed_factor := 0.0
	if mouse_ratio.x < -1.0 + EDGE_SIZE:
		speed_factor = inverse_lerp(-1.0 + EDGE_SIZE, -1.0, mouse_ratio.x)
	elif mouse_ratio.x > 1.0 - EDGE_SIZE:
		speed_factor = inverse_lerp(1.0 - EDGE_SIZE, 1.0, mouse_ratio.x)
	elif mouse_ratio.y < -1.0 + EDGE_SIZE:
		speed_factor = inverse_lerp(-1.0 + EDGE_SIZE, -1.0, mouse_ratio.y)
	elif mouse_ratio.y > 1.0 - EDGE_SIZE:
		speed_factor = inverse_lerp(1.0 - EDGE_SIZE, 1.0, mouse_ratio.y)

	if speed_factor > 0.0:
		speed_factor = clamp(speed_factor, 0.0, 1.0)
		offset += mouse_ratio * lerp(EDGE_SPEED_MIN, EDGE_SPEED_MAX, pow(speed_factor, 2)) * delta

	var offset_limit: Vector2 = screen_size / 2.0 * (1.0 / ZOOM_MIN - 1.0 / zoom.x)

	offset = offset.clamp(-offset_limit, offset_limit)

func get_mouse_as_ratio() -> Vector2:
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	return to_screenspace_relative(mouse_pos)

func to_screenspace_relative(vec: Vector2) -> Vector2:
	"""Return a screenspace absolute coordinate as -1 to +1 range."""
	var screen_size: Vector2 = get_viewport().get_visible_rect().size
	return vec / screen_size * 2.0 - Vector2.ONE

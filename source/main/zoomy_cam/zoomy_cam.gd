extends Camera2D

const ZOOM_MIN := 0.4
const ZOOM_MAX := 2.0

# How much to zoom on mouse scroll.
const ZOOM_INCREMENT := 0.2

const ZOOM_SPEED_MIN := 0.1
const ZOOM_SPEED_MAX := 15.0

# How much of the screen's edge should result in edge scrolling, as a ratio.
const EDGE_SIZE := 0.02
const EDGE_SPEED_MIN := 50
const EDGE_SPEED_MAX := 1000
var edge_scroll_enabled = false

# Width of the right side of the screen that is covered by the SideColumn UI.
const UI_WIDTH := 480.0

const WASD_SPEED = 1000
const WASD_MULT = 3

const DRAG_MICE = [MouseButton.MOUSE_BUTTON_RIGHT, MouseButton.MOUSE_BUTTON_MIDDLE]
var prev_mouse_pos: Vector2

# We smoothly zoom towards this in _process
var goal_zoom_level := 1.0:
	set(value):
		goal_zoom_level = clampf(value, ZOOM_MIN, ZOOM_MAX)

var goal_offset := Vector2.ZERO

var last_zoom_position := Vector2.ZERO

func _unhandled_input(event: InputEvent) -> void:
	var zoom_command = Input.get_axis("zoom_out", "zoom_in")
	if zoom_command != 0.0:
		goal_zoom_level += zoom_command * ZOOM_INCREMENT
		last_zoom_position = get_mouse_as_ratio()

	# Start of a mouse drag.
	if event is InputEventMouseButton and event.button_index in DRAG_MICE and event.is_pressed():
		prev_mouse_pos = event.position

func _process(delta: float) -> void:
	var screen_size: Vector2 = get_free_screen_size()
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
		EventBus.zoom_changed.emit(new_zoom)

		goal_offset += last_zoom_position * screen_size / 2.0 * (1.0 / prev_zoom - 1.0 / zoom.x)

	### WASD
	var move_x = Input.get_axis("move_cam_left", "move_cam_right")
	var move_y = Input.get_axis("move_cam_up", "move_cam_down")
	
	var wasd_speed = WASD_SPEED
	var is_controller_input = fmod(move_x, 1.0) != 0.0
	if Input.is_action_pressed("faster") or is_controller_input:
		wasd_speed *= WASD_MULT
	goal_offset += Vector2(move_x, move_y) * wasd_speed * delta

	var offset_limit: Vector2 = screen_size / 2.0 * (1.0 / ZOOM_MIN - 1.0 / zoom.x)
	goal_offset = goal_offset.clamp(-offset_limit, offset_limit)

	var any_mouse_drag = false
	for mouse in DRAG_MICE:
		if Input.is_mouse_button_pressed(mouse):
			any_mouse_drag = true

	if any_mouse_drag:
		### MOUSE DRAG
		goal_offset -= get_mouse_delta()
		prev_mouse_pos = get_viewport().get_mouse_position()
	elif edge_scroll_enabled:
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
			goal_offset += mouse_ratio * lerp(EDGE_SPEED_MIN, EDGE_SPEED_MAX, pow(speed_factor, 2)) * delta


	### Apply Smoothed offset
	var offset_delta: Vector2 = goal_offset-offset
	var MAX_SPEED = 2000.0
	var offset_hurry: float = lerp(0.1, MAX_SPEED, inverse_lerp(0, 300, offset_delta.length()))

	offset += offset_delta.normalized() * offset_hurry * delta	

	# Center the view in the part of the screen that isn't covered by the SideColumn.
	position.x = UI_WIDTH / 2.0 / zoom.x

func get_free_screen_size() -> Vector2:
	# Size of the part of the screen that isn't covered by the SideColumn.
	return get_viewport().get_visible_rect().size - Vector2(UI_WIDTH, 0)

func get_mouse_as_ratio() -> Vector2:
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	return to_screenspace_relative(mouse_pos)

func get_mouse_delta() -> Vector2:
	# Return how much the mouse moved since previous frame.
	if not prev_mouse_pos:
		return Vector2.ZERO
	return (get_viewport().get_mouse_position() - prev_mouse_pos) / zoom.x

func to_screenspace_relative(vec: Vector2) -> Vector2:
	# Return a screenspace absolute coordinate as -1 to +1 range.
	var screen_size: Vector2 = get_free_screen_size()
	return vec / screen_size * 2.0 - Vector2.ONE

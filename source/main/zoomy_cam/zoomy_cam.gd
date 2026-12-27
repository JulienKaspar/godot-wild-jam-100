extends Camera2D

class_name ZoomyCam

const ZOOM_ALL := 0.4
const ZOOM_FAR_CAP := 0.6
const ZOOM_FAR := 0.75
const ZOOM_CLOSE := 2.0

# How much to zoom on mouse scroll.
const ZOOM_INCREMENT := 0.06

const ZOOM_SPEED_MIN := 0.1
const ZOOM_SPEED_MAX := 15.0

# How much of the screen's edge should result in edge scrolling, as a ratio.
const EDGE_SIZE := 0.02
const EDGE_SPEED_MIN := 50
const EDGE_SPEED_MAX := 1000

const CAMERA_FOLLOW_TIMEOUT := 1.0
var follow_target: CelestialBody
var follow_offset: Vector2

var edge_scroll_enabled = false

# Width of the right side of the screen that is covered by the SideColumn UI.
const UI_WIDTH := 480.0

const WASD_SPEED = 1000
const WASD_MULT = 3
var timestamp_last_camera_input:= 0.0
var player_controled := true

const DRAG_MICE = [MouseButton.MOUSE_BUTTON_RIGHT, MouseButton.MOUSE_BUTTON_MIDDLE]
var prev_mouse_pos: Vector2

# We smoothly zoom towards this in _process
var goal_zoom_level := 1.0:
	set(value):
		goal_zoom_level = clampf(value, ZOOM_FAR_CAP, ZOOM_CLOSE)

var goal_offset := Vector2.ZERO

var last_zoom_position := Vector2.ZERO

func _ready():
	# Make sure camera evaluates last, so it can follow positions without jitter.
	process_priority = 100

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
	var whiplash_speed := 3.0
	if goal_zoom_level < ZOOM_FAR:
		goal_zoom_level = lerp(goal_zoom_level, ZOOM_FAR, whiplash_speed * delta)
	
	if abs(zoom.x - goal_zoom_level) > 0.01:
		var flip_sign := 1
		if zoom.x > goal_zoom_level:
			flip_sign = -1
	
		# How much zoom needs to change still, before it can come to rest.
		var zoom_delta: float = abs(zoom.x - goal_zoom_level)
		# If we have to zoom a lot, do it faster.
		var zoom_hurry: float = zoom_delta / (ZOOM_CLOSE / ZOOM_ALL)
		var zoom_speed: float = lerp(ZOOM_SPEED_MIN, ZOOM_SPEED_MAX, zoom_hurry) * delta * flip_sign

		var new_zoom: float = clamp(zoom.x + zoom_speed, ZOOM_ALL, ZOOM_CLOSE)
		var prev_zoom = zoom.x
		zoom = Vector2(new_zoom, new_zoom)
		EventBus.zoom_changed.emit(new_zoom)
		update_input_timestamp()

		goal_offset += last_zoom_position * screen_size / 2.0 * (1.0 / prev_zoom - 1.0 / zoom.x)

	if player_controled:
		### WASD
		var move_x = Input.get_axis("move_cam_left", "move_cam_right")
		var move_y = Input.get_axis("move_cam_up", "move_cam_down")
		
		var wasd_speed = WASD_SPEED
		var is_controller_input = fmod(move_x, 1.0) != 0.0
		if Input.is_action_pressed("faster") or is_controller_input:
			wasd_speed *= WASD_MULT
		if absf(move_x + move_y) > 0.1:
			update_input_timestamp()
		goal_offset += Vector2(move_x, move_y) * wasd_speed * delta

		var offset_limit: Vector2 = screen_size / 2.0 * (1.0 / ZOOM_ALL - 1.0 / zoom.x)
		goal_offset = goal_offset.clamp(-offset_limit, offset_limit)

		var any_mouse_drag = false
		for mouse in DRAG_MICE:
			if Input.is_mouse_button_pressed(mouse):
				any_mouse_drag = true
				update_input_timestamp()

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

	# Center the view in the part of the screen that isn't covered by the SideColumn.
	position.x = UI_WIDTH / 2.0 / zoom.x

	### FOLLOW
	var idle_seconds := (Time.get_ticks_msec() - timestamp_last_camera_input) / 1000.0
	var target_planet = Game.level.selected_body
	var following := idle_seconds > CAMERA_FOLLOW_TIMEOUT
	if following and target_planet and Game.debug_enable_follow_cam:
		var rect := Rect2(target_planet.line.points[0], Vector2.ZERO)
		for p in target_planet.line.points:
			rect = rect.expand(p)
		var first_point:Vector2 = target_planet.position + target_planet.line.points[0]
		var last_point:Vector2 = target_planet.position + target_planet.line.points[400]
		var center = first_point.lerp(last_point, 0.5)
		goal_offset = center

	### Apply Smoothed offset
	var offset_delta: Vector2 = goal_offset-offset
	var MAX_SPEED = 2000.0
	var offset_hurry: float = lerp(0.1, MAX_SPEED, inverse_lerp(0, 300, offset_delta.length()))

	offset += offset_delta.normalized() * offset_hurry * delta

func pan_to(dest:Vector2, acceptable_radius:float):
	# Set the goal
	goal_offset = dest
	
	# Wait that we reach the goal
	while (goal_offset.distance_to(offset) > acceptable_radius):
		await get_tree().create_timer(0.1).timeout

func update_input_timestamp():
	timestamp_last_camera_input = Time.get_ticks_msec()
	follow_target = null
	follow_offset = Vector2.ZERO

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

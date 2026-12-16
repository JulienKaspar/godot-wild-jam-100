@tool
class_name AnimatedMouseCursor
extends ImportableSprite2D

const CURSOR_TYPES := [Input.CURSOR_ARROW, Input.CURSOR_POINTING_HAND]

# Hardware cursor might be limited on web, so let's make sure it works without it.
var enable_hardware_mouse := true

var mouse_inside_window := true
@export var pointing_texture: Texture2D

func _ready():
	if Engine.is_editor_hint():
		hide()
		return
	show_cursor()
	EventBus.hide_cursor_request.connect(hide_cursor)
	EventBus.show_cursor_request.connect(show_cursor)
	frame_changed.connect(update_cursor)
	animation_changed.connect(update_cursor, CONNECT_DEFERRED)
	get_tree().root.size_changed.connect(update_cursor)
	get_window().mouse_entered.connect(_on_mouse_entered)
	get_window().mouse_exited.connect(_on_mouse_exited)
	update_cursor()


func hide_cursor(mode=Input.MOUSE_MODE_CONFINED_HIDDEN):
	if enable_hardware_mouse:
		Input.mouse_mode = mode
	else:
		visible = false

func show_cursor():
	if enable_hardware_mouse:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		visible = true

func _on_mouse_entered():
	mouse_inside_window = true
	update_cursor()

func _on_mouse_exited():
	# Stop touching the cursor while outside, so we don't fight the OS or other windows.
	mouse_inside_window = false
	if enable_hardware_mouse:
		for cursor_type in CURSOR_TYPES:
			Input.set_custom_mouse_cursor(null, cursor_type)

func update_cursor():
	if not mouse_inside_window:
		return

	if enable_hardware_mouse:
		var texture := sprite_frames.get_frame_texture(animation, frame)
		set_cursor_image(texture, Input.CURSOR_ARROW)
		if pointing_texture:
			texture = pointing_texture
		set_cursor_image(texture, Input.CURSOR_POINTING_HAND)

func set_cursor_image(texture: Texture2D, cursor_type: Input.CursorShape):
	var image: Image = texture.get_image()

	var window_scale: float = get_tree().root.get_final_transform().get_scale().x
	var size: Vector2 = texture.get_size() * scale * window_scale
	var position_offset: Vector2 = size / 2 - offset * scale * window_scale

	image.resize(roundi(size.x), roundi(size.y), Image.INTERPOLATE_LANCZOS)
	Input.set_custom_mouse_cursor(image, cursor_type, position_offset)

func _process(_delta: float):
	if Engine.is_editor_hint() or enable_hardware_mouse:
		return
	position = get_global_mouse_position()

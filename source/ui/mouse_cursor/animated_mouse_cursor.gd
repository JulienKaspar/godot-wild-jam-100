@tool
class_name AnimatedMouseCursor
extends ImportableSprite2D

const CURSOR_SHAPES := [Input.CURSOR_ARROW, Input.CURSOR_POINTING_HAND]

var mouse_inside := true
@export var pointing_texture: Texture2D

func _ready():
	if Engine.is_editor_hint():
		return
	hide()
	EventBus.hide_cursor_request.connect(hide_cursor)
	EventBus.show_cursor_request.connect(show_cursor)
	frame_changed.connect(update_cursor)
	animation_changed.connect(update_cursor, CONNECT_DEFERRED)
	get_tree().root.size_changed.connect(update_cursor)
	get_window().mouse_entered.connect(_on_mouse_entered)
	get_window().mouse_exited.connect(_on_mouse_exited)
	update_cursor()

func hide_cursor():
	hide()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

func show_cursor():
	show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _on_mouse_entered():
	mouse_inside = true
	update_cursor()

func _on_mouse_exited():
	# Stop touching the cursor while outside, so we don't fight the OS or other windows.
	mouse_inside = false
	for shape in CURSOR_SHAPES:
		Input.set_custom_mouse_cursor(null, shape)

func update_cursor():
	if not mouse_inside:
		return

	var texture := sprite_frames.get_frame_texture(animation, frame)
	set_transformed_cursor(texture, Input.CURSOR_ARROW)

	if pointing_texture:
		set_transformed_cursor(pointing_texture, Input.CURSOR_POINTING_HAND)

func set_transformed_cursor(texture: Texture2D, shape: Input.CursorShape):
	var image: Image = texture.get_image()

	var window_scale: float = get_tree().root.get_final_transform().get_scale().x
	var size: Vector2 = texture.get_size() * scale * window_scale
	var position_offset: Vector2 = size / 2 - position * window_scale

	image.resize(roundi(size.x), roundi(size.y), Image.INTERPOLATE_LANCZOS)
	Input.set_custom_mouse_cursor(image, shape, position_offset)

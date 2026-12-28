# NOTE: This node is currently purely visual! The actual interaction logic is in celestial_body.gd.
extends Node2D

var start_pos: Vector2
var end_pos: Vector2
var dots: Array[Sprite2D]

@onready var dot: Sprite2D = %Dot
@onready var arrow: AnimatedSprite2D = %Arrow
const MAX_DOTS = 17
const DOTS_DISTANCE = 40.0

func _ready():
	hide()
	EventBus.body_grab_start.connect(init_drag)
	EventBus.body_grab_end.connect(end_drag)

func init_drag(planet: CelestialBody):
	if not dots:
		dots.append(dot)
		for i in MAX_DOTS-1:
			var dot_clone = dot.duplicate()
			add_child(dot_clone)
			dots.append(dot_clone)
	visible = true
	start_pos = planet.position
	var hide_mode = Input.MOUSE_MODE_HIDDEN
	if Game.use_relative_drag:
		hide_mode = Input.MOUSE_MODE_CAPTURED
	EventBus.hide_cursor_request.emit(hide_mode)

func end_drag(planet: CelestialBody):
	visible = false
	if planet:
		planet.drag_highlight.visible = false
	EventBus.show_cursor_request.emit()

func _process(_delta: float):
	if not (is_node_ready() and visible and dots and Game.level.grabbed_body):
		return
	start_pos = Game.level.grabbed_body.position
	if Game.use_relative_drag:
		end_pos = start_pos + Game.level.grabbed_body.drag_offset_accumulate
	else:
		end_pos = get_global_mouse_position()
	var vector: Vector2 = end_pos - start_pos
	var angle: float = atan2(vector.y, vector.x)
	var needed_dots = vector.length() / DOTS_DISTANCE

	for i: int in MAX_DOTS:
		var current_dot = dots[i]
		current_dot.visible = i <= needed_dots
		current_dot.rotation = angle
		var factor: float = float(i)/needed_dots
		if needed_dots >= MAX_DOTS:
			factor = vector.length()/MAX_DOTS*i / vector.length()
		current_dot.position = lerp(start_pos, end_pos, factor)

	arrow.position = end_pos
	arrow.rotation = angle

extends Line2D

class_name OrbitLine

@export var velocity:float = 2					# Number of pixels we move per seconds
@export var sprite_scale:float = 0.08			# Scale of the animated sprite
@export var sprite_opacity := 0.5

var body:CelestialBody

@onready var initial_delta_offset := Time.get_ticks_msec() / 1000.0

var point_id:int = 0
var distance_from_point:float = 0.0

func _ready() -> void:
	Game.on_pulse.connect(_on_pulse)

func _on_pulse():
	var follow_line := FollowLineSprite.new()
	follow_line.line = self
	follow_line.velocity 		= velocity
	follow_line.scale 			= Vector2(sprite_scale, sprite_scale)
	follow_line.sprite_frames 	= body._body_parts.body.sprite_frames
	follow_line.animation 		= body._body_parts.body.animation
	follow_line.position 		= Vector2.ZERO
	follow_line.modulate.a		= 0.3
	add_child(follow_line)

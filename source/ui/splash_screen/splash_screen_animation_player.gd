extends AnimationPlayer

@export var importable_sprite_2d:ImportableSprite2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	importable_sprite_2d.sprite_frames = animation
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

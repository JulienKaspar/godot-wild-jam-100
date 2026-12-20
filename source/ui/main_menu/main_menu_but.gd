extends Button

var tween: Tween

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	tween = create_tween()
	mouse_entered.connect(on_mouse_hover)
	mouse_exited.connect(on_mouse_unhover)

func on_mouse_hover():
	tween.kill()
	tween = create_tween()
	tween.tween_property(self, "offset_transform_scale", Vector2(1.1, 1.1), 0.1)

func on_mouse_unhover():
	tween.kill()
	tween = create_tween()
	tween.tween_property(self, "offset_transform_scale", Vector2(1.0, 1.0), 0.1)

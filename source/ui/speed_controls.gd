extends HBoxContainer

func on_clicked(button: TextureButton):
	var tween: Tween = create_tween()
	tween.tween_property(button, "offset_transform_scale", Vector2(1.2, 0.8), 0.1)
	tween.tween_property(button, "offset_transform_scale", Vector2(1.0, 1.0), 0.1)

func _ready():
	for child: TextureButton in get_children():
		child.pressed.connect(on_clicked.bind(child))

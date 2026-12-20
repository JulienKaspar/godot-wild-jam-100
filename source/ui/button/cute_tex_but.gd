class_name CuteButt
extends TextureButton

@export var click_scale := Vector2(1.2, 0.8)
@export var hover_scale := Vector2(1.1, 1.1)

func anim_click():
	var tween: Tween = create_tween()
	tween.tween_property(self, "offset_transform_scale", click_scale, 0.1)
	tween.tween_property(self, "offset_transform_scale", Vector2.ONE, 0.1)

func anim_hover():
	var tween: Tween = create_tween()
	tween.tween_property(self, "offset_transform_scale", hover_scale, 0.1)

func anim_unhover():
	var tween: Tween = create_tween()
	tween.tween_property(self, "offset_transform_scale", Vector2.ONE, 0.1)

func _ready():
	pressed.connect(anim_click)
	pressed.connect(func(): EventBus.button_clicked.emit(self))
	mouse_entered.connect(anim_hover)
	mouse_exited.connect(anim_unhover)

extends Control

@onready var submenu_butts := %Submenus_HBox
@onready var submenus := %Menus

func _ready() -> void:
	var all_butts: Array[Control]
	all_butts.assign(submenu_butts.get_children())
	for submenu_but: CuteButt in all_butts:
		submenu_but.pressed.connect(toggle_butt_group.bind(all_butts, submenu_but))
		submenu_but.pressed.connect(button_pressed.bind(submenu_but))
	all_butts[0].press()

func toggle_butt_group(all_butts: Array[Control], butt: Control):
	for other_butt in all_butts:
		var tween = create_tween()
		var offset = 0
		if butt == other_butt:
			offset = 100
		else:
			other_butt.button_pressed = false
		tween.tween_property(other_butt, "offset_transform_position:y", offset, 0.1)\
			.set_trans(Tween.TRANS_CUBIC)\
			.set_ease(Tween.EASE_OUT)

func button_pressed(button: CuteButt):
	for child in submenus.get_children():
		child.visible = false

	match button.name:
		"Button_Audio":
			%AudioSliders_VBox.visible = true
		"Button_Controls":
			%Controls_VBox.visible = true
		"Button_Visuals":
			%Visuals_VBox.visible = true
		"Button_Accessibility":
			%Accessibility_VBox.visible = true

@tool
class_name UI_PreferenceItem
extends HBoxContainer

@onready var exclamation = %Exclamation
@onready var sad_heart = %SadHeart
@onready var happy_heart = %HappyHeart
@onready var title_label = %Title
@onready var preference_label = %Complaint

@export var title: String:
	set(value):
		title = value
		update()

@export var is_positive := false:
	set(value):
		is_positive = value
		update()

@export var preference_text: String:
	set(value):
		preference_text = value
		update()

@export var preference_active: bool:
	set(value):
		preference_active = value
		update()

@export var title_color := Color("fe19b2"):
	set(value):
		title_color = value
		if title_label:
			title_label.modulate = value

func _ready():
	update()

func update():
	if not is_node_ready():
		return
	title_label.text = title
	preference_label.text = preference_text
	preference_label.visible = preference_active
	exclamation.modulate.a = float(preference_active)
	happy_heart.visible = is_positive
	sad_heart.visible = not is_positive

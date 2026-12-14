@tool
class_name UI_PreferenceItem
extends HBoxContainer

@onready var exclamation = %Exclamation
@onready var sad_heart = %SadHeart
@onready var happy_heart = %HappyHeart
@onready var title_label = %Title
@onready var preference_label = %Complaint

@export var title: String:
	get:
		return title_label.text
	set(value):
		if not title_label:
			return
		title_label.text = value

@export var is_positive := false:
	set(value):
		is_positive = value
		update()

@export var preference_text: String:
	get:
		return preference_label.text
	set(value):
		if not preference_label:
			return
		preference_label.text = value

@export var preference_active: bool:
	set(value):
		preference_active = value
		exclamation.modulate.a = float(value)
		preference_label.visible = value
		update()

func _ready():
	preference_active = preference_active

func update():
	if preference_active:
		happy_heart.visible = is_positive
		sad_heart.visible = not is_positive

@tool
class_name UI_PreferenceItem
extends HBoxContainer

@onready var exclamation = %Exclamation
@onready var title_label = %Title
@onready var complaint_label = %Complaint

@export var title: String:
	get:
		return title_label.text
	set(value):
		if not title_label:
			return
		title_label.text = value

@export var complaint: String:
	get:
		return complaint_label.text
	set(value):
		if not complaint_label:
			return
		complaint_label.text = value

@export var complaint_visible: bool:
	get: return float(complaint_visible)
	set(value):
		complaint_visible = value
		if not (exclamation and complaint_label):
			return
		exclamation.modulate.a = float(value)
		complaint_label.visible = value

func _ready():
	complaint_visible = complaint_visible

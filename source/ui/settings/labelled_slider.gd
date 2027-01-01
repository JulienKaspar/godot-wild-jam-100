@tool
class_name LabelledSlider
extends VBoxContainer

@onready var label_ui: Label = %Label
@onready var slider_ui: HSlider = %Slider

@export var text:String:
	set(value):
		text = value
		if is_node_ready():
			label_ui.text=value

func _ready() -> void:
	text = text

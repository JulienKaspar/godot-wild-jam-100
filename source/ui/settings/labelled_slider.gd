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

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	text = text

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

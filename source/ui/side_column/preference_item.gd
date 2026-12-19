@tool
class_name UI_PreferenceItem
extends HBoxContainer

@onready var exclamation = %Exclamation
@onready var emote_sprite: AnimatedSprite2D = %Emote
@onready var title_label = %Title
@onready var preference_label = %Complaint

@export var title: String:
	set(value):
		title = value
		update()

@export var is_positive := false:
	set(value):
		is_positive = value
		if title_label:
			if is_positive:
				title_label.modulate = Color("10a319")
			else:
				title_label.modulate = Color("fe19b2")
		update()

@export var preference_text: String:
	set(value):
		preference_text = value
		update()

@export var preference_active: bool:
	set(value):
		preference_active = value
		update()

@export var emote: BodyParts.EmoteTypes:
	set(value):
		emote = value
		if emote_sprite:
			var sprite_name := BodyParts.get_emote_name(value)
			if emote_sprite and emote_sprite.sprite_frames.has_animation(sprite_name):
				emote_sprite.play(sprite_name)

func _ready():
	update()

func update():
	if not is_node_ready():
		return
	title_label.text = title
	preference_label.text = preference_text
	preference_label.visible = preference_active
	exclamation.modulate.a = float(preference_active)

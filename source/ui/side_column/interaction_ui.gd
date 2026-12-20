@tool
class_name UI_Interaction
extends HBoxContainer

@onready var exclamation = %Exclamation
@onready var emote_sprite: AnimatedSprite2D = %Emote
@onready var title_label = %Title
@onready var description_label = %Description
@onready var highlight = %Highlight
var is_highlighted:bool:
	set(value):
		is_highlighted = value
		if is_highlighted:
			highlight.border_color.a = 1.0
		else:
			highlight.border_color.a = 0.0
var interaction: BodyInteraction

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
	description_label.text = preference_text

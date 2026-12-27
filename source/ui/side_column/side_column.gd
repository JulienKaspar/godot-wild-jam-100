@tool
class_name UISideColumn
extends TextureRect

enum ColumnMode {
	LORE,
	PREFERENCES,
}

const INTERACTION_UI_SCENE: PackedScene = preload("res://source/ui/side_column/interaction_ui.tscn")

@onready var name_ui = %Name
@onready var description_ui = %Description
@onready var interactions_ui = %Interactions

@onready var portrait_cam = %PortraitCamera
@onready var mood_bar = %MoodBar
const COLOR_MOOD_BAD = Color(0.931, 0.258, 0.774, 1.0)
const COLOR_MOOD_GOOD = Color(0.267, 0.691, 0.222, 1.0)

@onready var bark_bubble = %BarkBubble
@onready var bark_label = %BarkLabel
@onready var bark_area = %BarkBubbleArea
var bark_alpha_tween: Tween

func _ready():
	if Engine.is_editor_hint():
		return
	EventBus.planet_selected.connect(show_planet_in_ui)
	EventBus.bark_changed.connect(on_planet_bark_updated)
	EventBus.interaction_discovered.connect(on_interaction_discovered)
	update_bark_label()
	bark_area.mouse_entered.connect(bark_fade.bind(0.2))
	bark_area.mouse_exited.connect(bark_fade.bind(0.8))

func on_interaction_discovered(planet: CelestialBody, _interaction: BodyInteraction):
	if planet != Game.level.selected_body:
		return

	update_interactions(planet)

func on_planet_bark_updated(planet: CelestialBody):
	if planet != Game.level.selected_body:
		return

	update_bark_label()

func _process(_delta: float):
	update_mood_bar()
	update_highlight()

func update_mood_bar():
	if Engine.is_editor_hint() or not (Game.level and Game.level.selected_body):
		return
	var mood_as_factor = (Game.level.selected_body.state.mood_meter+1.0)/2.0
	mood_bar.position.x = lerp(-420.0, 0.0, mood_as_factor)
	mood_bar.modulate = COLOR_MOOD_BAD.lerp(COLOR_MOOD_GOOD, mood_as_factor)

func update_highlight():
	if Engine.is_editor_hint() or not (Game.level and Game.level.selected_body):
		return
	var body: CelestialBody = Game.level.selected_body
	var active_inter: BodyInteraction = body.state.active_interaction
	if active_inter and active_inter.emote and not body._body_parts.emotes.visible:
		# The emote is hidden (e.g. mood already full), so don't highlight it either.
		active_inter = null
	for item: UI_Interaction in interactions_ui.get_children():
		item.is_highlighted = item.interaction == active_inter

func show_planet_in_ui(planet: CelestialBody):
	portrait_cam.set_planet_in_portrait(planet)
	_update_info_display(planet)

func update_bark_label():
	if not (Game.level and Game.level.selected_body):
		bark_label.visible = false
		return
	bark_label.visible = true
	bark_label.text = Game.level.selected_body.current_bark
	var tween = create_tween()
	bark_label.visible_ratio = 0
	tween.tween_property(bark_label, "visible_ratio", 1.0, 0.5)

	tween = create_tween()
	tween.tween_property(bark_bubble, "scale", Vector2(0.6, 0.6), 0.1)\
		.set_trans(Tween.TRANS_CUBIC)\
		.set_ease(Tween.EASE_IN)
	tween.tween_property(bark_bubble, "scale", Vector2(0.5, 0.5), 0.1)\
		.set_trans(Tween.TRANS_CUBIC)\
		.set_ease(Tween.EASE_OUT)

func bark_fade(alpha: float):
	if bark_alpha_tween:
		bark_alpha_tween.kill()
	bark_alpha_tween = create_tween()
	bark_alpha_tween.tween_property(bark_bubble, "modulate:a", alpha, 0.2)

func _update_info_display(planet: CelestialBody):
	name_ui.text = planet.name
	if planet.lore:
		description_ui.text = "[i]"+planet.lore
	else:
		description_ui.text = "I NEED A DESCRIPTION"

	update_bark_label()
	update_interactions(planet)

func update_interactions(planet: CelestialBody):
	# Update Interactions display
	for child in interactions_ui.get_children():
		interactions_ui.remove_child(child)
		child.queue_free()

	for interaction: BodyInteraction in planet.interactions:
		if interaction.planet_name == "Sun":
			continue
		if interaction.hidden_from_ui:
			continue
		var pref_item_ui: UI_Interaction = INTERACTION_UI_SCENE.instantiate()
		interactions_ui.add_child(pref_item_ui)
		pref_item_ui.interaction = interaction
		pref_item_ui.is_positive = interaction.resource_path.rsplit("/")[-1].begins_with("likes")
		if not interaction.has_triggered:
			pref_item_ui.title = "Undiscovered"
			if pref_item_ui.is_positive:
				pref_item_ui.emote = BodyParts.EmoteTypes.LIKE_UNKNOWN
			else:
				pref_item_ui.emote = BodyParts.EmoteTypes.DISLIKE_UNKNOWN
			pref_item_ui.description_label.visible = false
			continue

		pref_item_ui.description_label.visible = true
		if interaction.title:
			pref_item_ui.title = interaction.title
		else:
			pref_item_ui.title = "I NEED A TITLE!"
		if interaction.description:
			pref_item_ui.preference_text = interaction.description
		else:
			pref_item_ui.preference_text = "i need a description :)"
		
		pref_item_ui.emote = interaction.emote

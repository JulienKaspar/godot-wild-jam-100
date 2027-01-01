@tool
class_name UISideColumn
extends TextureRect

enum ColumnMode {
	LORE,
	PREFERENCES,
}

const INTERACTION_UI_SCENE: PackedScene = preload("res://source/ui/side_column/interaction_ui.tscn")
const TRAIT_UI_SCENE: PackedScene = preload("res://source/ui/side_column/trait_ui.tscn")

@onready var name_ui = %Name
@onready var description_ui = %Description
@onready var interactions_ui = %Interactions

@onready var portrait_cam = %PortraitCamera
@onready var mood_bar = %MoodBar
const COLOR_MOOD_BAD = Color(0.931, 0.258, 0.774, 1.0)
const COLOR_MOOD_GOOD = Color(0.267, 0.691, 0.222, 1.0)

@onready var bark_bubble: Control = %BarkBubble
@onready var bark_label: RichTextLabel = %BarkLabel
@onready var bark_area: Area2D = %BarkBubbleArea
var bark_alpha_tween: Tween

@onready var traits_ui = %Traits

func _ready():
	if Engine.is_editor_hint():
		return
	EventBus.planet_selected.connect(show_planet_in_ui)
	EventBus.bark_changed.connect(_on_planet_bark_updated)
	EventBus.interaction_discovered.connect(_on_interaction_discovered)
	_update_bark_label()
	bark_area.mouse_entered.connect(_bark_fade.bind(0.2))
	bark_area.mouse_exited.connect(_bark_fade.bind(0.8))

func _process(_delta: float):
	_update_mood_bar()
	_update_highlight()

func _on_interaction_discovered(planet: CelestialBody, _interaction: BodyInteraction):
	if planet != Game.level.selected_body:
		return

	_update_interactions(planet)

func _on_planet_bark_updated(planet: CelestialBody):
	if planet != Game.level.selected_body:
		return

	_update_bark_label()

func _update_mood_bar():
	if Engine.is_editor_hint() or not (Game.level and Game.level.selected_body):
		return
	var mood_as_factor = (Game.level.selected_body.state.mood_meter+1.0)/2.0
	mood_bar.position.x = lerp(-420.0, 0.0, mood_as_factor)
	mood_bar.modulate = COLOR_MOOD_BAD.lerp(COLOR_MOOD_GOOD, mood_as_factor)

func _update_highlight():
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

func _update_bark_label():
	if not (Game.level and Game.level.selected_body):
		bark_label.visible = false
		return
	bark_label.visible = true
	bark_label.text = Game.level.selected_body.current_barks.pick_random()
	var tween = create_tween()
	bark_label.visible_ratio = 0
	tween.tween_property(bark_label, "visible_ratio", 1.0, 0.5)

	tween = create_tween()
	tween.tween_property(bark_bubble, "scale", Vector2(1.2, 1.2), 0.1)\
		.set_trans(Tween.TRANS_CUBIC)\
		.set_ease(Tween.EASE_IN)
	tween.tween_property(bark_bubble, "scale", Vector2(1.0, 1.0), 0.1)\
		.set_trans(Tween.TRANS_CUBIC)\
		.set_ease(Tween.EASE_OUT)

func _bark_fade(alpha: float):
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

	_update_bark_label()
	_update_interactions(planet)
	_update_traits(planet)

func _update_interactions(planet: CelestialBody):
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

func _update_traits(planet: CelestialBody):
	for child in traits_ui.get_children():
		traits_ui.remove_child(child)
		child.queue_free()

	if planet.state._is_sun():
		return

	var body_type: String = CelestialBody.BodyTypes.find_key(planet.body_type)
	var element_name = body_type.split("_")[0].to_lower()
	_make_tag("res://assets/ui/tags/{element_name}.png".format({"element_name": element_name}))

	var size_name = body_type.split("_")[-1].to_lower()
	_make_tag("res://assets/ui/tags/{size_name}.png".format({"size_name": size_name}))

	if planet.ring_type != CelestialBody.RingTypes.None:
		_make_tag("res://assets/ui/tags/rings.png")

	if planet.moons.get_children().size() > 0:
		_make_tag("res://assets/ui/tags/moons.png")

func _make_tag(tex_path: String) -> TextureRect:
	var tag_ui: TextureRect = TRAIT_UI_SCENE.instantiate()
	tag_ui.texture = load(tex_path)
	traits_ui.add_child(tag_ui)
	return tag_ui

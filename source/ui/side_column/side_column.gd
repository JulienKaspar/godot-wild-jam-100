@tool
class_name UISideColumn
extends TextureRect

enum ColumnMode {
	LORE,
	PREFERENCES,
}

const PREF_ITEM_UI: PackedScene = preload("res://source/ui/side_column/preference_item.tscn")

@onready var preferences_ui = %Preferences
@onready var description_ui = %Description
@onready var name_ui = %Name
@onready var but_info = %InfoButton
@onready var but_prefs = %PreferencesButton
@onready var portrait_cam = %PortraitCamera
@onready var bark_label = %BarkLabel

@export var column_mode: ColumnMode:
	set = set_column_mode

var selected_body: CelestialBody = null

func _ready():
	EventBus.planet_selected.connect(show_planet_in_ui)
	update_bark_label(null)

func set_column_mode(mode: ColumnMode):
	column_mode = mode
	if not (preferences_ui and description_ui):
		return
	match mode:
		ColumnMode.LORE:
			preferences_ui.visible = false
			description_ui.visible = true
		ColumnMode.PREFERENCES:
			preferences_ui.visible = true
			description_ui.visible = false

func show_planet_in_ui(planet: CelestialBody):
	if is_instance_valid(planet):
		portrait_cam.set_planet_in_portrait(planet, false)

	portrait_cam.set_planet_in_portrait(planet, true)
	_update_info_display(planet)

func update_bark_label(interaction: BodyInteraction):
	# TODO: implement barks on interactions!
	#bark_label.text = interaction.barks.pick_random()
	var tween = create_tween()
	bark_label.visible_ratio = 0
	tween.tween_property(bark_label, "visible_ratio", 1.0, 1.2)

func _update_info_display(planet: CelestialBody):
	name_ui.text = planet.name
	if planet.lore:
		description_ui.text = "[i]"+planet.lore
	else:
		description_ui.text = "I NEED A DESCRIPTION"

	# Update Preferences display
	for child in preferences_ui.get_children():
		preferences_ui.remove_child(child)
		child.queue_free()

	for interaction: BodyInteraction in planet.interactions:
		if interaction.planet_name == "Sun":
			continue
		var pref_item_ui: UI_PreferenceItem = PREF_ITEM_UI.instantiate()
		preferences_ui.add_child(pref_item_ui)
		pref_item_ui.is_positive = interaction.resource_path.rsplit("/")[-1].begins_with("likes")
		if not interaction.has_triggered:
			pref_item_ui.title = "Undiscovered"
			if pref_item_ui.is_positive:
				pref_item_ui.emote = BodyParts.EmoteTypes.LIKE_UNKNOWN
			else:
				pref_item_ui.emote = BodyParts.EmoteTypes.DISLIKE_UNKNOWN
			pref_item_ui.preference_label.visible = false
			continue

		pref_item_ui.preference_label.visible = true
		if interaction.title:
			pref_item_ui.title = interaction.title
		else:
			pref_item_ui.title = "I NEED A TITLE!"
		if interaction.description:
			pref_item_ui.preference_text = interaction.description
		else:
			pref_item_ui.preference_text = "i need a description :)"
		
		pref_item_ui.emote = interaction.emote

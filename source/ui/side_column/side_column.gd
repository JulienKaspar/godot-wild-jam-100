@tool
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

@export var column_mode: ColumnMode:
	set = set_column_mode

var active_body: CelestialBody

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

func _ready():
	EventBus.body_clicked.connect(active_body_set)
	
func active_body_set(body: CelestialBody, _event: InputEventMouseButton):
	active_body = body
	name_ui.text = body.name
	if body.lore:
		description_ui.text = "[i]"+body.lore
	else:
		description_ui.text = "I NEED A DESCRIPTION"

	# Update Preferences display
	for child in preferences_ui.get_children():
		preferences_ui.remove_child(child)
		child.queue_free()

	for interaction: BodyInteraction in body.interactions:
		if interaction.planet_name == "Sun":
			continue
		var pref_item_ui: UI_PreferenceItem = PREF_ITEM_UI.instantiate()
		preferences_ui.add_child(pref_item_ui)
		pref_item_ui.is_positive = interaction.resource_path.rsplit("/")[-1].begins_with("likes")
		if interaction.title:
			pref_item_ui.title = interaction.title
		else:
			pref_item_ui.title = "I NEED A TITLE!"
		if interaction.description:
			pref_item_ui.preference_text = interaction.description
		else:
			pref_item_ui.preference_text = "i need a description :)"
		
		pref_item_ui.emote = interaction.emote

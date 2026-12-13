@tool
extends TextureRect

enum ColumnMode {
	LORE,
	PREFERENCES,
}

@onready var preferences_ui = %Preferences
@onready var lore_ui = %Lore
@onready var but_info = %InfoButton
@onready var but_prefs = %PreferencesButton

@export var column_mode: ColumnMode:
	set = set_column_mode

var active_body: CelestialBody

func set_column_mode(mode: ColumnMode):
	column_mode = mode
	if not (preferences_ui and lore_ui):
		return
	match mode:
		ColumnMode.LORE:
			but_prefs.button_pressed = false
			but_info.button_pressed = true
			preferences_ui.visible = false
			lore_ui.visible = true
		ColumnMode.PREFERENCES:
			but_info.button_pressed = false
			but_prefs.button_pressed = true
			preferences_ui.visible = true
			lore_ui.visible = false

func _ready():
	but_prefs.press()
	EventBus.active_body_changed.connect(active_body_set)
	
func active_body_set(body: CelestialBody):
	active_body = body

	# Just to test the signal hookup, set this random string to the node's name.
	(preferences_ui.get_children()[0] as UI_PreferenceItem).title = body.name

	# Update Preferences display
	#for child in preferences_ui.get_children():
	#	preferences_ui.remove_child(child)

	
	
	

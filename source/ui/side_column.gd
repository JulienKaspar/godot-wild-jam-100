@tool
extends VSplitContainer

enum ColumnMode {
	LORE,
	PREFERENCES,
}

@onready var preferences_ui = %Preferences
@onready var lore_ui = %Lore

@export var column_mode: ColumnMode:
	set = set_column_mode

func set_column_mode(mode: ColumnMode):
	column_mode = mode
	if not (preferences_ui and lore_ui):
		return
	match mode:
		ColumnMode.LORE:
			preferences_ui.visible = false
			lore_ui.visible = true
		ColumnMode.PREFERENCES:
			preferences_ui.visible = true
			lore_ui.visible = false

func _ready():
	column_mode = column_mode

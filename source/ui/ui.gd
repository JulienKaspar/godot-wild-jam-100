extends Control
class_name GameplayUI

@onready var side_column: UISideColumn = %SideColumn
@onready var failure_menu: FailureMenu = %Failure

func _ready() -> void:
	Game.ui = self
	if not Engine.is_editor_hint():
		position = Vector2.ZERO
	# GameLevel comes before the UI in main.tscn, so the sun is ready by now.
	side_column.show_planet_in_ui(Game.level.sun)

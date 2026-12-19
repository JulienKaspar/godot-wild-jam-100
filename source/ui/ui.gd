extends Control
class_name GameplayUI

@onready var side_column: UISideColumn = %SideColumn
@onready var failure_menu: FailureMenu = %Failure

func _ready() -> void:
	Game.ui = self
	if not Engine.is_editor_hint():
		position = Vector2.ZERO

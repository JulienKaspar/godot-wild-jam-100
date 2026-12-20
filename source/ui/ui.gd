extends Control
class_name GameplayUI

@onready var side_column: UISideColumn = %SideColumn
@onready var failure_menu: FailureMenu = %Failure
@onready var pause_menu: PauseMenu = %PauseMenu

@onready var help_butt: CuteButt = %HelpButt
@onready var help_menu: HelpMenu = %HelpMenu

func _ready() -> void:
	Game.ui = self
	if not Engine.is_editor_hint():
		position = Vector2.ZERO

	help_menu.visible = false
	help_butt.pressed.connect(help_menu.set_enabled.bind(true))

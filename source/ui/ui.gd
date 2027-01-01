extends Control
class_name GameplayUI

@onready var side_column: UISideColumn = %SideColumn
@onready var failure_menu: FailureMenu = %Failure
@onready var pause_menu: PauseMenu = %PauseMenu

@onready var help_butt: CuteButt = %HelpButt
@onready var help_menu: HelpMenu = %HelpMenu

@onready var menu_butt: CuteButt = %MenuButt

func _ready() -> void:
	Game.ui = self
	if not Engine.is_editor_hint():
		position = Vector2.ZERO

	help_butt.pressed.connect(func():
		help_menu.set_enabled(true)
		help_menu.butt_party.press()
	)
	help_butt.press()
	help_menu.butt_control.press()

	menu_butt.pressed.connect(pause_menu.toggle)

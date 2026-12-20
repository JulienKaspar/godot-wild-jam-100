class_name HelpMenu
extends TextureRect

@onready var sheet: TextureRect = %Sheet

@onready var butt_party: CuteButt = %HowToPartyButt
@onready var butt_control: CuteButt = %ControlButt
@onready var butt_close: CuteButt = %CloseButt

@onready var how_to_party: TextureRect = %HowToParty
@onready var how_to_control: AnimatedSprite2D = %HowToControl

const HIDE_POS := Vector2(0, 1080)

var is_enabled: bool:
	set = set_enabled

func _ready():
	butt_close.pressed.connect(set_enabled.bind(false))
	butt_party.pressed.connect(func():
		how_to_party.visible = true
		how_to_control.visible = false
	)
	butt_control.pressed.connect(func():
		how_to_party.visible = false
		how_to_control.visible = true
	)

func set_enabled(enabled: bool):
	is_enabled = enabled
	if enabled:
		Game.set_paused(true)
		Audio.play_ui_audio(Audio.UI_SOUNDS.HELP_OPEN, 1.0)
		_animate_appearing()
	else:
		if not (Game.ui and Game.ui.pause_menu and Game.ui.pause_menu.visible):
			Game.set_paused(false)
		Audio.play_ui_audio(Audio.UI_SOUNDS.HELP_CLOSE, 1.0)
		_animate_disappearing()

func _animate_appearing():
	visible = true
	modulate.a = 0.0
	sheet.offset_transform_position = HIDE_POS

	var tween = create_tween().set_parallel(true)
	tween.tween_property(self, "modulate:a", 1.0, 0.2)
	tween.tween_property(sheet, "offset_transform_position:y", 0.0, 0.2)\
		.set_trans(Tween.TRANS_LINEAR)\
		.set_ease(Tween.EASE_IN)

func _animate_disappearing():
	var tween = create_tween().set_parallel(true)
	tween.tween_property(self, "modulate:a", 0.0, 0.2)
	tween.tween_property(sheet, "offset_transform_position", HIDE_POS, 0.2)\
		.set_trans(Tween.TRANS_LINEAR)\
		.set_ease(Tween.EASE_IN)
	await tween.finished
	visible = false

func _unhandled_input(event: InputEvent) -> void:
	if is_enabled and event.is_action_pressed("escape") and not event.is_echo():
		set_enabled(false)
		get_viewport().set_input_as_handled()

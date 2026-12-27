extends Control

const GAME_SCENE := preload("res://source/main/main.tscn")

@onready var but_start = %Button_Start
@onready var but_settings = %Button_Settings
@onready var but_credits = %Button_Credits
@onready var but_quit = %Button_Quit

@onready var but_gustav = %GustavButt
@onready var help_menu: HelpMenu = %HelpMenu
@onready var settings_ui: Control = %SettingsUI
@onready var credits_ui: Control = %CreditsUI

@onready var curtain_left = %Curtain_Left
@onready var curtain_right = %Curtain_Right
@onready var sun_ray: SunRay = %SunRay

@onready var intro_sequence: IntroSequence = %IntroSequence
@onready var main_buttons_v_box: VBoxContainer = %MainButtons_VBox

var is_curtain_open := false

func _ready():
	but_quit.pressed.connect(Game.quit)
	but_start.pressed.connect(start_intro)
	but_settings.pressed.connect(toggle_settings)
	but_credits.pressed.connect(toggle_credits)
	Audio.play_sfx_gustav_writes(true)
	but_gustav.pressed.connect(help_menu.set_enabled.bind(true))
	
	settings_ui.hide()
	credits_ui.hide()

func toggle_curtain_open():
	if is_curtain_open:
		curtains_close()
	else:
		open_curtain_a_bit()

func open_curtain_a_bit():
	if is_curtain_open:
		return
	is_curtain_open = true
	
	Audio.play_ui_audio(Audio.UI_SOUNDS.CURTAIN_OPEN, 1.0)
	
	var tween = create_tween()
	tween.tween_method(func(value):
		curtain_left.material.set_shader_parameter("offset_x", value)
		,0.0, 0.8, 0.6
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)

	var tween_wobble = create_tween()
	tween_wobble.tween_method(func(value):
		curtain_left.material.set_shader_parameter("wobble_x", value)
		,0.0, -0.1, 0.3
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_LINEAR)
	tween_wobble.tween_method(func(value):
		curtain_left.material.set_shader_parameter("wobble_x", value)
		,-0.1, 0.03, 0.25
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_LINEAR)
	tween_wobble.tween_method(func(value):
		curtain_left.material.set_shader_parameter("wobble_x", value)
		,0.03, 0.0, 0.2
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_LINEAR)


func curtains_open_right() -> void:
	var tween2 = create_tween()
	tween2.tween_method(func(value):
		curtain_right.material.set_shader_parameter("offset_x", value)
		,0.0, -0.8, 0.6
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween2.set_parallel(true)
	tween2.tween_property(main_buttons_v_box, "offset_transform_position:x", 1000 ,0.6)

	var tween_wobble2 = create_tween()
	tween_wobble2.tween_method(func(value):
		curtain_right.material.set_shader_parameter("wobble_x", value)
		,0.0, 0.1, 0.3
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_LINEAR)
	tween_wobble2.tween_method(func(value):
		curtain_right.material.set_shader_parameter("wobble_x", value)
		,0.1, -0.03, 0.25
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_LINEAR)
	tween_wobble2.tween_method(func(value):
		curtain_right.material.set_shader_parameter("wobble_x", value)
		,-0.03, 0.0, 0.2
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_LINEAR)
	
	sun_ray.disabled = true
	var tween_curtain := create_tween()
	tween_curtain.tween_property(sun_ray, "offset_transform_position:x", 1000, 0.6)
	tween_curtain.set_parallel(true)
	tween_curtain.tween_property(sun_ray, "modulate:a", 0.0, 0.3)


func curtains_close():
	if not is_curtain_open:
		return
	is_curtain_open = false

	Audio.play_ui_audio(Audio.UI_SOUNDS.CURTAIN_CLOSE, 1.0)
	
	var tween = create_tween()
	tween.tween_method(func(value):
		curtain_left.material.set_shader_parameter("offset_x", value)
		,0.8, 0.0, 0.6
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)

	var tween_wobble = create_tween()
	tween_wobble.tween_method(func(value):
		curtain_left.material.set_shader_parameter("wobble_x", -value)
		,0.0, -0.1, 0.3
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_LINEAR)
	tween_wobble.tween_method(func(value):
		curtain_left.material.set_shader_parameter("wobble_x", -value)
		,-0.1, 0.03, 0.2
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_LINEAR)
	tween_wobble.tween_method(func(value):
		curtain_left.material.set_shader_parameter("wobble_x", -value)
		,0.03, 0.0, 0.3
	).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	
	await tween_wobble.finished
	settings_ui.hide()
	credits_ui.hide()

func start_intro() -> void:
	await curtains_close()
	
	toggle_curtain_open()
	curtains_open_right()
	
	Game.game_state = Game.GameState.INTRO
	intro_sequence.init_intro_sequence()
	

func toggle_credits() -> void:
	var was_open = credits_ui.visible

	if is_curtain_open:
		await curtains_close()

	if was_open:
		return

	credits_ui.show()
	toggle_curtain_open()

func toggle_settings() -> void:
	var was_open = settings_ui.visible

	if is_curtain_open:
		await curtains_close()

	if was_open:
		return

	settings_ui.show()
	toggle_curtain_open()

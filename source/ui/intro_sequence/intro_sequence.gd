extends Node2D
class_name IntroSequence

const default_wait_time_to_progress := 1.0


# Node reference variables
@onready var main_menu: MainMenu = owner
@onready var gustav_butt: TextureButton = %GustavButt
@onready var button_start: Button = %Button_Start
@onready var button_settings: Button = %Button_Settings
@onready var button_credits: Button = %Button_Credits
@onready var button_quit: Button = %Button_Quit
@onready var settings_ui: Control = %SettingsUI
@onready var credits_ui: Control = %CreditsUI

@onready var gustave: ImportableSprite2D = %Gustave
@onready var majesty_front: ImportableSprite2D = %MajestyFront
@onready var majesty_back: ImportableSprite2D = %MajestyBack
@onready var gustave_player: AnimationPlayer = %GustavePlayer
@onready var majesty_player: AnimationPlayer = $MajestyPlayer
@onready var radial_glow_pivot: Marker2D = %RadialGlowPivot

@onready var sun_speech_bubble: Sprite2D = %SunSpeechBubble
@onready var dialogue_label: RichTextLabel = %DialogueLabel
@onready var next_slide_button: CuteButt = %NextSlideButton
@onready var skip_button: CuteButt = %SkipButton


@onready var current_slide: IntroSlide
var next_slide_callback: Callable


func _ready() -> void:
	hide()
	gustave.play("gustave_idle_writing")
	gustave.animation_finished.connect(
		func():gustave.play("gustave_idle_on_ground")
	)
	gustave_player.play("RESET")
	majesty_player.play("RESET")
	
	radial_glow_pivot.hide()
	
	next_slide_button.pressed.connect(progress_to_next_slide)
	skip_button.pressed.connect(_intro_conclude)
	majesty_back.animation_finished.connect(progress_sun_animation)


func _process(delta: float) -> void:
	
	if current_slide:
		process_inputs(delta)
		current_slide.process(delta)


func process_inputs(_delta: float) -> void:
	var allowed_to_progress := next_slide_button.visible and not next_slide_button.disabled
	
	if Input.is_action_just_released("progress_intro") and allowed_to_progress:
		progress_to_next_slide()


func init_intro_sequence() -> void:
	
	# Disable all buttons
	gustav_butt.disabled = true
	button_start.disabled = true
	button_start.hide()
	button_settings.disabled = true
	button_settings.hide()
	button_credits.disabled = true
	button_credits.hide()
	button_quit.disabled = true
	button_quit.hide()
	
	# Just to be sure, if not already hidden
	settings_ui.hide()
	credits_ui.hide()
	
	show()
	progress_to_next_slide()


func progress_to_next_slide() -> void:
	next_slide_button.disabled = true
	next_slide_button.hide()
	if current_slide:
		current_slide.end_callback.call()
		return
	
	_intro_gustave_hopping_start()


func enable_progress_button() -> void:
	next_slide_button.disabled = false
	next_slide_button.show()


func play_sun_animation(animation_name: String) -> void:
	majesty_back.show()
	majesty_front.show()
	
	if not majesty_back.sprite_frames.has_animation(animation_name)\
	 	and not majesty_back.sprite_frames.has_animation(animation_name + "_below"):
		animation_name = animation_name.replace("_in", "_loop")
	
	if majesty_back.sprite_frames.has_animation(animation_name + "_below"):
		majesty_front.play(animation_name + "_above")
		majesty_back.play(animation_name + "_below")
	else:
		majesty_back.play(animation_name)
		majesty_front.hide()


func progress_sun_animation() -> void:
	var majesty_animations: Array[ImportableSprite2D] = [majesty_front, majesty_back]
	for majesty_anim in majesty_animations:
		if majesty_anim.animation.contains("_in"):
			var next_animation := majesty_anim.animation.replace("_in", "_loop")
			majesty_anim.play(next_animation)


func _intro_gustave_hopping_start() -> void:
	var time_until_sun_reveal := 8.1667
	current_slide = IntroSlide.new(
		time_until_sun_reveal, 
		func(): pass, 
		_intro_sun_welcome
	)
	current_slide.wait_time_ended.connect(progress_to_next_slide)
	gustave_player.play("gustave_hopping")
	gustave.play("gustave_anim_intro")
	
	majesty_front.hide()
	majesty_back.hide()
	sun_speech_bubble.hide()


func _intro_sun_welcome() -> void:
	current_slide = IntroSlide.new(
		default_wait_time_to_progress, 
		func(): pass, 
		_intro_sun_dialogue_1
	)
	sun_speech_bubble.show()
	main_menu.toggle_curtain_open()
	main_menu.curtains_open_right()
	
	play_sun_animation("sun_1_in")
	majesty_player.play("sun_welcome")
	dialogue_label.text = "WELCOM-"
	current_slide.wait_time_ended.connect(progress_to_next_slide)


func _intro_sun_dialogue_1() -> void:
	current_slide = IntroSlide.new(
		default_wait_time_to_progress, 
		func(): pass, 
		_intro_sun_dialogue_2
	)
	play_sun_animation("sun_2_in")
	majesty_player.play("sun_dialogue_1")
	current_slide.wait_time_ended.connect(enable_progress_button)
	dialogue_label.text = "Ah Gustave! I thought it was a guest ..."


func _intro_sun_dialogue_2() -> void:
	current_slide = IntroSlide.new(
		default_wait_time_to_progress, 
		func(): pass, 
		_intro_sun_dialogue_3
	)
	play_sun_animation("sun_3_in")
	majesty_player.play("sun_dialogue_2")
	current_slide.wait_time_ended.connect(enable_progress_button)
	dialogue_label.text = "Well! Soon enough planets will arrive for the ball!"


func _intro_sun_dialogue_3() -> void:
	current_slide = IntroSlide.new(
		default_wait_time_to_progress, 
		func(): pass, 
		_intro_sun_dialogue_4
	)
	play_sun_animation("sun_4_in")
	majesty_player.play("sun_dialogue_3")
	current_slide.wait_time_ended.connect(enable_progress_button)
	dialogue_label.text = "     It shall be [wave amp=50.0 freq=5.0 connected=1]your duty[/wave] to set them on satisfying orbits!"


func _intro_sun_dialogue_4() -> void:
	current_slide = IntroSlide.new(
		default_wait_time_to_progress, 
		func(): pass, 
		_intro_sun_dialogue_5
	)
	play_sun_animation("sun_5_in")
	majesty_player.play("sun_dialogue_4")
	current_slide.wait_time_ended.connect(enable_progress_button)
	dialogue_label.text = "Cater to their silly [color={FUCHSIA}]LIKES[/color] and [color={LIME_GREEN}]DISLIKES[/color]."


func _intro_sun_dialogue_5() -> void:
	current_slide = IntroSlide.new(
		default_wait_time_to_progress, 
		func(): pass, 
		_intro_sun_dialogue_6
	)
	play_sun_animation("sun_6_in")
	majesty_player.play("sun_dialogue_5")
	current_slide.wait_time_ended.connect(enable_progress_button)
	dialogue_label.text = "As the mightiest MOON in MY star system."


func _intro_sun_dialogue_6() -> void:
	current_slide = IntroSlide.new(
		default_wait_time_to_progress, 
		func(): pass, 
		_intro_sun_dialogue_7
	)
	play_sun_animation("sun_7_in")
	majesty_player.play("sun_dialogue_6")
	current_slide.wait_time_ended.connect(enable_progress_button)
	dialogue_label.text = "     That should be well within your powers."


func _intro_sun_dialogue_7() -> void:
	current_slide = IntroSlide.new(
		default_wait_time_to_progress, 
		func(): pass, 
		_intro_sun_dialogue_8
	)
	play_sun_animation("sun_8_in")
	majesty_player.play("sun_dialogue_7")
	current_slide.wait_time_ended.connect(enable_progress_button)
	dialogue_label.text = "Anyways! Don't forget it is all about [u]ME[/u] actually!"


func _intro_sun_dialogue_8() -> void:
	current_slide = IntroSlide.new(
		default_wait_time_to_progress, 
		func(): pass, 
		_intro_sun_dialogue_9
	)
	play_sun_animation("sun_9_in")
	majesty_player.play("sun_dialogue_8")
	current_slide.wait_time_ended.connect(enable_progress_button)
	dialogue_label.text = "It is my [wave amp=50.0 freq=5.0 connected=1]16 Billionth[/wave] birthday after all!!"
	
	radial_glow_pivot.show()

func _intro_sun_dialogue_9() -> void:
	current_slide = IntroSlide.new(
		default_wait_time_to_progress, 
		func(): pass, 
		_intro_conclude
	)
	play_sun_animation("sun_10_in")
	majesty_player.play("sun_dialogue_9")
	next_slide_button.hide()
	next_slide_button.disabled = true
	current_slide.wait_time_ended.connect(progress_to_next_slide)
	dialogue_label.text = "La-di-daa! <3 <3"
	
	radial_glow_pivot.hide()


func _intro_conclude() -> void:
	Game.start_game()


class IntroSlide:
	signal wait_time_ended
	
	var minimum_wait_time := 3.0:
		set(value):
			minimum_wait_time = maxf(value, 0.0)
	
	var process_callback: Callable
	var end_callback: Callable
	
	func _init(
			_minimum_wait_time: float, 
			_process_callback: Callable,
			_end_callback: Callable
	) -> void:
		minimum_wait_time = _minimum_wait_time
		process_callback = _process_callback
		end_callback = _end_callback
	
	func process(delta: float) -> void:
		var already_waited := minimum_wait_time == 0.0
		minimum_wait_time -= delta
		
		if not already_waited and minimum_wait_time <= 0.0:
			wait_time_ended.emit()

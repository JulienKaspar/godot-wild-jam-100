extends Node2D
class_name IntroSequence


enum IntroSlides {
	GUSTAVE_HOPPING = 0,
	SUN_ENTERS = 1,
	SUN_DIALOGUE_1 = 2,
	SUN_DIALOGUE_2 = 3,
	SUN_DIALOGUE_3 = 4,
	SUN_DIALOGUE_4 = 5,
	SUN_DIALOGUE_5 = 6,
	SUN_DIALOGUE_6 = 7,
	SUN_DIALOGUE_7 = 8,
	SUN_DIALOGUE_8 = 9,
	SUN_DIALOGUE_9 = 10,
	CONCLUDE = 11
}
var current_slide := IntroSlides.GUSTAVE_HOPPING

var intro_slide_calls: Dictionary[IntroSlides, Callable] = {
	IntroSlides.GUSTAVE_HOPPING : _intro_gustave_hopping_start,
	IntroSlides.CONCLUDE : _intro_conclude
}

var current_minimum_wait_time := 3.0
var current_time_until_looping := 5.0

# Node reference variables
@onready var gustav_butt: TextureButton = %GustavButt
@onready var button_start: Button = %Button_Start
@onready var button_settings: Button = %Button_Settings
@onready var button_credits: Button = %Button_Credits
@onready var button_quit: Button = %Button_Quit
@onready var settings_ui: Control = %SettingsUI
@onready var credits_ui: Control = %CreditsUI


func _ready() -> void:
	hide()


func init_intro_sequence() -> void:
	
	# Disable all buttons
	gustav_butt.disabled = true
	button_start.disabled = true
	button_settings.disabled = true
	button_credits.disabled = true
	button_quit.disabled = true
	
	# Just to be sure, if not already hidden
	settings_ui.hide()
	credits_ui.hide()
	
	show()


func progress_to_next_slide() -> void:
	var current_slide_idx: int = current_slide
	var next_slide := current_slide_idx + 1
	
	current_slide = next_slide as IntroSlides
	intro_slide_calls[next_slide].call()


func _intro_gustave_hopping_start() -> void:
	current_minimum_wait_time = 15.0
	current_time_until_looping = 10.0


func _intro_conclude() -> void:
	Game.start_game()

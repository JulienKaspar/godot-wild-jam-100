extends Control

const GAME_SCENE := preload("res://source/main/main.tscn")

@onready var but_start = %Button_Start
@onready var but_settings = %Button_Settings
@onready var but_credits = %Button_Credits
@onready var but_quit = %Button_Quit

func _ready():
	but_quit.pressed.connect(Game.quit)
	but_start.pressed.connect(start_game)

func start_game():
	get_tree().change_scene_to_packed(GAME_SCENE)
	Game.game_state = Game.GameState.PLAYING

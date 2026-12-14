extends Node

@export_group("SFX")
enum SFX_SOUNDS {
	PLANET_ENTER = 0,
	BONK,
	SWISH, 
	SLAP,
	NOTI_GOOD,
	NOTI_BAD, 
	GAME_FAIL, 
	GAME_WIN
}
@export var sfx_sound_selector: Dictionary[SFX_SOUNDS, AudioStream]

@export_group("Emotes")
enum EMOTE_SOUNDS {
	REACT_JOY = 0, 
	REACT_ANGER, 
	REACT_CROWD,
	REACT_GIGGLE,
	REACT_CHUCKLE, 
	REACT_SMOOTCH
}
@export var emote_sound_selector: Dictionary[EMOTE_SOUNDS, AudioStream]

@export_group("UI")
enum UI_SOUNDS {
	BUTTON_PRESSED = 0,
	BUTTON_FOCUS,
	MENU_MAIN_ENTER, 
	MENU_PAUSE_ENTER,
	MENU_MAIN_EXIT, 
	MENU_PAUSE_EXIT
}
@export var ui_sound_selector: Dictionary[UI_SOUNDS, AudioStream]

@export_group("Music")
enum MUSIC_TRACKS {
	LOOP_MENU_MAIN = 0,
	LOOP_NEUTRAL, 
	LOOP_MOOD_PLUS,
	LOOP_MOOD_PLUSPLUS,
	LOOP_MOOD_PLUSPLUSPLUS,
	LOOP_MOOD_MINUS,
	LOOP_MOOD_MINUSMINUS,
	LOOP_MOOD_MINUSMINUSMINUS,
	EVENT_GAME_LOSE, 
	EVENT_GAME_WIN
}

@export var music_tracks: MUSIC_TRACKS

@onready var ui: AudioStreamPlayer = $UI
@onready var sfx: AudioStreamPlayer = $SFX
@onready var music: AudioStreamPlayer = $Music

@onready var BUS_SFX = AudioServer.get_bus_index("SFX")
@onready var BUS_MUSIC = AudioServer.get_bus_index("Music")
@onready var BUS_UI = AudioServer.get_bus_index("UI")

@onready var ui_audio_player: AudioStreamPlaybackPolyphonic
@onready var music_player: AudioStreamPlaybackInteractive

@onready var current_track: int = 0
@onready var music_tweens: Array[Tween]

@onready var music_fade_duration: int

func _ready() -> void:
	ui.play()
	ui_audio_player = ui.get_stream_playback()
	
	start_music_player()

#region UI Audio
func play_ui_audio(index: UI_SOUNDS) -> void:
	if ui_audio_player:
		ui.pitch_scale = randf_range(0.8, 1.6)
		ui_audio_player.play_stream(ui_sound_selector[index])

func play_ui_focus():
	play_ui_audio(UI_SOUNDS.BUTTON_PRESSED)
	pass

		
func setup_ui_audio(node: Node) -> void:
	for n in node.find_children("*", "Button"):
		n.connect("button_pressed", play_ui_audio.bind(UI_SOUNDS.BUTTON_FOCUS))
#endregion

#region Emotes
func play_emote(audio: EMOTE_SOUNDS, position: Vector2) -> void:
	var audio_player = AudioStreamPlayer2D.new()
	add_child(audio_player)
	audio_player.bus = "SFX"
	audio_player.global_position = position
	audio_player.stream = emote_sound_selector[audio]
	audio_player.finished.connect(audio_player.queue_free)
	audio_player.play()
#endregion

#region SFX Stuff
func play_sfx(audio: SFX_SOUNDS, position: Vector2) -> void:
	var audio_player = AudioStreamPlayer2D.new()
	add_child(audio_player)
	audio_player.bus = "SFX"
	audio_player.global_position = position
	audio_player.stream = sfx_sound_selector[audio]
	audio_player.finished.connect(audio_player.queue_free)
	audio_player.play()
#endregion
	
#region Music Track Management
func cue_music_track(track_index: MUSIC_TRACKS) -> void:
	if music_player:
		music_player.switch_to_clip(track_index)
		
func start_music_player() -> void:
	music.play()
	music_player = music.get_stream_playback()
	
func stop_music_player() -> void:
	music.stop()
#endregion

#region Audio Bus Shenanigans
func pause_menu_dim(enabled: bool) -> void:
	# Set amplify and low pass effect on both, music and sfx
	AudioServer.set_bus_effect_enabled(BUS_SFX, 0, enabled)
	AudioServer.set_bus_effect_enabled(BUS_SFX, 1, enabled)
	AudioServer.set_bus_effect_enabled(BUS_MUSIC, 0, enabled)
	AudioServer.set_bus_effect_enabled(BUS_MUSIC, 1, enabled)

func set_music_volume(value: float) -> void:
	AudioServer.set_bus_volume_db(BUS_MUSIC, linear_to_db(value))
	AudioServer.set_bus_mute(BUS_MUSIC, value < 0.05)
	
func set_ui_volume(value: float) -> void:
	AudioServer.set_bus_volume_db(BUS_UI, linear_to_db(value))
	AudioServer.set_bus_mute(BUS_UI, value < 0.05)
	
func set_sfx_volume(value: float) -> void:
	AudioServer.set_bus_volume_db(BUS_SFX, linear_to_db(value))
	AudioServer.set_bus_mute(BUS_SFX, value < 0.05)
#endregion

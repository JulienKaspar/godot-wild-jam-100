extends Node

@export_group("SFX")
@export var sfx_collide: AudioStream

@export_group("UI Sounds")
@export var ui_main_menu_enter: AudioStream
@export var ui_main_menu_exit: AudioStream

@export var ui_pause_menu_enter: AudioStream
@export var ui_pause_menu_exit: AudioStream

@export var ui_audio_select: AudioStream
@export var ui_audio_focus: AudioStream


@export_group("Music")
@export var music_track_day: AudioStream
@export var music_track_night: AudioStream
@export var music_track_main_menu: AudioStream

@onready var ui: AudioStreamPlayer = $UI
@onready var sfx: AudioStreamPlayer = $SFX
@onready var music_1: AudioStreamPlayer = $Music1
@onready var music_2: AudioStreamPlayer = $Music2

@onready var BUS_SFX = AudioServer.get_bus_index("SFX")
@onready var BUS_MUSIC = AudioServer.get_bus_index("Music")
@onready var BUS_UI = AudioServer.get_bus_index("UI")

@onready var ui_audio_player: AudioStreamPlaybackPolyphonic

@onready var current_track: int = 0
@onready var music_tweens: Array[Tween]

@onready var music_fade_duration: int

func _ready() -> void:
	ui.play()
	ui_audio_player = ui.get_stream_playback()
	

#region UI Audio
func play_ui_audio(audio: AudioStream) -> void:
	if ui_audio_player:
		ui.pitch_scale = randf_range(0.8, 1.6)
		ui_audio_player.play_stream(audio)

func play_ui_focus():
	play_ui_audio(ui_audio_focus)
	
func play_ui_select():
	play_ui_audio(ui_audio_select)
	
func setup_ui_audio(node: Node) -> void:
	for n in node.find_children("*", "Control"):
		if n is Button:
			n.pressed.connect(play_ui_select)
			n.mouse_entered.connect(play_ui_focus)
#endregion

#region SFX Stuff
func play_spacial_sfx(audio: AudioStream, position: Vector2) -> void:
	var audio_player = AudioStreamPlayer2D.new()
	add_child(audio_player)
	audio_player.bus = BUS_SFX
	audio_player.global_position = position
	audio_player.stream = audio
	audio_player.finished.connect(audio_player.queue_free)
	audio_player.play()
#endregion
	
#region Music Track Management
func play_music_day() -> void:
	play_music(music_track_day)

func play_music(audio: AudioStream) -> void:
	var current_audio_player: AudioStreamPlayer = get_music_player(current_track)
	
	if current_audio_player.stream == audio:
		return
	
	var next_track: int = wrapi(current_track + 1, 0, 2)
	var next_audio_player: AudioStreamPlayer = get_music_player(next_track)
	
	next_audio_player.stream = audio
	next_audio_player.play()
	
	for tween in music_tweens:
		tween.kill()
	music_tweens.clear()
	fade_track_out(current_audio_player)
	fade_track_in(next_audio_player)
	
	current_track = next_track
	pass
	
func get_music_player(index: int) -> AudioStreamPlayer:
	if index == 0:
		return music_1
	else:
		return music_2
		
func fade_track_in(player: AudioStreamPlayer) -> void:
	var tween: Tween = create_tween()
	music_tweens.append(tween)
	tween.tween_property(player, "volume_linear", 1, music_fade_duration)
	
func fade_track_out(player: AudioStreamPlayer) -> void:
	var tween: Tween = create_tween()
	music_tweens.append(tween)
	tween.tween_property(player, "volume_linear", 0, music_fade_duration)
	tween.tween_callback(player.stop)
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

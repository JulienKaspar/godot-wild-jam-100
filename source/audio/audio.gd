extends Node

@export_group("SFX")
enum SFX_SOUNDS {
	SPAWNER_APPEAR = 0,
	SPAWNER_SPAWN = 1,
	SWISH = 2, 
	SLAP = 3,
	GUSTAV_WRITES = 4
}
@export var sfx_sound_selector: Dictionary[SFX_SOUNDS, AudioStream]

@export_group("Emotes")
enum EMOTE_SOUNDS {
	REACT_CROWD_GASP = 0,
	
	REACT_FEM_TEEN_POSITIVE = 1, 
	REACT_FEM_TEEN_NEGATIVE = 2,
	REACT_FEM_TEEN_KERFUFFLE = 3,
	
	REACT_FEM_ADULT_POSITIVE = 4, 
	REACT_FEM_ADULT_NEGATIVE = 5,
	REACT_FEM_ADULT_KERFUFFLE = 6,
	
	REACT_FEM_SENIOR_POSITIVE = 7, 
	REACT_FEM_SENIOR_NEGATIVE = 8,
	REACT_FEM_SENIOR_KERFUFFLE = 9,
	
	REACT_MAL_TEEN_POSITIVE = 10, 
	REACT_MAL_TEEN_NEGATIVE = 11,
	REACT_MAL_TEEN_KERFUFFLE = 12,
	
	REACT_MAL_ADULT_POSITIVE = 13, 
	REACT_MAL_ADULT_NEGATIVE = 14,
	REACT_MAL_ADULT_KERFUFFLE = 15,
	
	REACT_MAL_SENIOR_POSITIVE = 16, 
	REACT_MAL_SENIOR_NEGATIVE = 17,
	REACT_MAL_SENIOR_KERFUFFLE = 18,
	
	REACT_BABY_POSITIVE = 19, 
	REACT_BABY_NEGATIVE = 20,
	REACT_BABY_KERFUFFLE = 21,
	SUN_EXPLODE = 22
}
@export var emote_sound_selector: Dictionary[EMOTE_SOUNDS, AudioStream]

@export_group("UI")
enum UI_SOUNDS {
	BUTTON_PRESSED = 0,
	BUTTON_FOCUS,
	PLANET_PICKUP, 
	PLANET_PUTDOWN,
	PLANET_DRAG,
	SPEED_INCREASE,
	SPEED_DECREASE, 
	SPEED_PAUSE, 
	SPEED_UNPAUSE,
	CURTAIN_OPEN, 
	CURTAIN_CLOSE,
	HELP_OPEN,
	HELP_CLOSE
}
@export var ui_sound_selector: Dictionary[UI_SOUNDS, AudioStream]

@export_group("Music")
enum MUSIC_TRACKS {
	EVENT_LOGO_INTRO = 0,
	LOOP_MENU_MAIN,
	LOOP_NEUTRAL, 
	LOOP_MOOD_PLUS,
	LOOP_MOOD_PLUSPLUS,
	LOOP_MOOD_PLUSPLUSPLUS,
	LOOP_MOOD_MINUS,
	LOOP_MOOD_MINUSMINUS,
	LOOP_MOOD_MINUSMINUSMINUS,
	EVENT_GAME_LOSE, 
	EVENT_GAME_WIN, 
	EVENT_CREDITS,
}

@export var music_tracks: MUSIC_TRACKS

@onready var ui: AudioStreamPlayer = $UI
@onready var sfx: AudioStreamPlayer = $SFX
@onready var music: AudioStreamPlayer = $Music
@onready var gustav: AudioStreamPlayer = $Gustav

@onready var BUS_SFX = AudioServer.get_bus_index("SFX")
@onready var BUS_MUSIC = AudioServer.get_bus_index("Music")
@onready var BUS_UI = AudioServer.get_bus_index("UI")

@onready var ui_audio_player: AudioStreamPlaybackPolyphonic
@onready var music_player: AudioStreamPlaybackInteractive

@onready var current_track: MUSIC_TRACKS = MUSIC_TRACKS.LOOP_NEUTRAL

@onready var emote_cooldown: Timer = $EmoteCooldown


func _ready() -> void:
	ui.play()
	ui_audio_player = ui.get_stream_playback()
	start_music_player()
	
	EventBus.body_grab_start.connect(init_planet_drag)
	EventBus.body_grab_end.connect(end_planet_drag)
	EventBus.planet_selected.connect(play_planet_emote)
	EventBus.planet_spawner_appears.connect(play_sfx_spawner_appear)
	EventBus.planet_spawner_activates.connect(play_sfx_spawner_activate)
	EventBus.button_clicked.connect(ui_button_sounds)
	
	emote_cooldown.start()
	
	
func _process(delta: float) -> void:
	if Game.grabbed_body:
		ui.pitch_scale = remap(Game.grabbed_body.drag_length, 0, 2000, 0.8, 1.2)
		ui.volume_linear = remap(Game.grabbed_body.drag_length, 0, 200, 0, 0.5)
	
#region UI Audio
func play_ui_audio(index: UI_SOUNDS, pitch: float) -> void:
	if ui_audio_player:
		ui.pitch_scale = pitch
		ui_audio_player.play_stream(ui_sound_selector[index])

func play_ui_focus():
	play_ui_audio(UI_SOUNDS.BUTTON_PRESSED, randf_range(0.8, 1.6))
	
var drag_stream: int = 0
var last_game_speed: float = 1.0

func init_planet_drag(planet: CelestialBody):
	play_ui_audio(UI_SOUNDS.PLANET_PICKUP, 1.0)
	if ui_audio_player:
		drag_stream = ui_audio_player.play_stream(ui_sound_selector[UI_SOUNDS.PLANET_DRAG])

func end_planet_drag(planet: CelestialBody):
	ui_audio_player.stop_stream(drag_stream)
	play_ui_audio(UI_SOUNDS.PLANET_PUTDOWN, 1.0)
	
func ui_button_sounds(button: TextureButton):
	if not Game.level:
		return
	var is_pause_button: bool = (button.name == 'Pause')
	var is_play_button: bool = (button.name == 'Speed1')
	var is_faster_button: bool = (button.name == 'Speed2')
	var is_fastest_button: bool = (button.name == 'Speed3')

	var paused: float = 0.0
	var normal: float = Game.level.game_speed_default
	var faster: float = Game.level.game_speed_fast
	var fastest: float = Game.level.game_speed_max

	# Pause State
	var game_speed = Game.level.game_speed
	if game_speed <= paused:
		if is_pause_button:
			#print("No sound")
			pass
		elif is_play_button:
			#print("Unpause Sound")
			play_ui_audio(UI_SOUNDS.SPEED_UNPAUSE, 1.0)
		elif is_faster_button:
			#print("Increase Sound")
			play_ui_audio(UI_SOUNDS.SPEED_INCREASE, 1.0)
		elif is_fastest_button:
			#print("Increase Pitched Up Sound")
			play_ui_audio(UI_SOUNDS.SPEED_INCREASE, 1.5)
		
	# Normal State
	if game_speed < faster && game_speed >= normal:
		if is_pause_button:
			#print("Pause Sound")
			play_ui_audio(UI_SOUNDS.SPEED_PAUSE, 1.0)
		elif is_play_button:
			#print("No Sound")
			pass
		elif is_faster_button:
			#print("Increase Sound")
			play_ui_audio(UI_SOUNDS.SPEED_INCREASE, 1.0)
		elif is_fastest_button:
			#print("Increase Pitched Up Sound")
			play_ui_audio(UI_SOUNDS.SPEED_INCREASE, 1.5)
			
	# Faster State
	if game_speed < fastest && game_speed >= faster:
		if is_pause_button:
			#print("Pause Sound")
			play_ui_audio(UI_SOUNDS.SPEED_PAUSE, 0.75)
		elif is_play_button:
			#print("Decrease Sound")
			play_ui_audio(UI_SOUNDS.SPEED_DECREASE, 1.0)
		elif is_faster_button:
			#print("No Sound")
			pass
		elif is_fastest_button:
			#print("Increase Sound")
			play_ui_audio(UI_SOUNDS.SPEED_INCREASE, 1.5)

	#Fastest State
	if game_speed >= fastest:
		if is_pause_button:
			#print("Pause Sound")
			play_ui_audio(UI_SOUNDS.SPEED_PAUSE, 0.75)
		elif is_play_button:
			#print("Decrease Pitched Down Sound")
			play_ui_audio(UI_SOUNDS.SPEED_DECREASE, .75)
		elif is_faster_button:
			#print("Decrease Sound")
			play_ui_audio(UI_SOUNDS.SPEED_DECREASE, 1.0)
		elif is_fastest_button:
			#print("No Sound")
			pass

#endregion

#region Emotes
func play_emote(audio: EMOTE_SOUNDS, position: Vector2) -> void:
	if !emote_cooldown.is_stopped():
		return
	var audio_player = AudioStreamPlayer2D.new()
	add_child(audio_player)
	audio_player.bus = "SFX"
	audio_player.global_position = position
	audio_player.stream = emote_sound_selector[audio]
	audio_player.finished.connect(audio_player.queue_free)
	audio_player.play()
	emote_cooldown.start()


func play_planet_emote(planet: CelestialBody) -> void:
	var body_type = planet.BodyTypes.find_key(planet.body_type)
	var senior: bool = ('SENIOR' in body_type)
	var adult: bool = ('ADULT' in body_type)
	var baby: bool = ('TINY' in body_type)
	
	var mood: float = planet.state.mood_meter
	var emote_to_play: EMOTE_SOUNDS

	if !emote_cooldown.is_stopped():
		return

	if 'SUN' in body_type:
		return
	
	if planet.gender == 'Male':
		# Negative Mood
		if mood < 0.0:
			if adult:
				emote_to_play = EMOTE_SOUNDS.REACT_MAL_ADULT_NEGATIVE
			elif senior:
				emote_to_play = EMOTE_SOUNDS.REACT_MAL_SENIOR_NEGATIVE
			elif baby:
				emote_to_play = EMOTE_SOUNDS.REACT_BABY_NEGATIVE
		# Positive Mood
		if mood >= 0.0:
			if adult:
				emote_to_play = EMOTE_SOUNDS.REACT_MAL_ADULT_POSITIVE
			elif senior:
				emote_to_play = EMOTE_SOUNDS.REACT_MAL_SENIOR_POSITIVE
			elif baby:
				emote_to_play = EMOTE_SOUNDS.REACT_BABY_POSITIVE
	if planet.gender == 'Female':
		# Negative Mood
		if mood < 0.0:
			if adult:
				emote_to_play = EMOTE_SOUNDS.REACT_FEM_ADULT_NEGATIVE
			elif senior:
				emote_to_play = EMOTE_SOUNDS.REACT_FEM_SENIOR_NEGATIVE
			elif baby:
				emote_to_play = EMOTE_SOUNDS.REACT_BABY_NEGATIVE
		# Positive Mood
		if mood >= 0.0:
			if adult:
				emote_to_play = EMOTE_SOUNDS.REACT_FEM_ADULT_POSITIVE
			elif senior:
				emote_to_play = EMOTE_SOUNDS.REACT_FEM_SENIOR_POSITIVE
			elif baby:
				emote_to_play = EMOTE_SOUNDS.REACT_BABY_POSITIVE
	play_emote(emote_to_play, planet.global_position)
	emote_cooldown.start()

func play_planet_reaction(planet: CelestialBody, reaction: PlanetState.Reactions) -> void:
	var sounds := _get_reaction_sounds(planet)

	match reaction:
		PlanetState.Reactions.JOLLIFIED:
			play_emote(sounds[0], planet.global_position)
		PlanetState.Reactions.AGGRAVATED:
			play_emote(sounds[1], planet.global_position)
		PlanetState.Reactions.KERFUFFLING, PlanetState.Reactions.KERFUFFLED:
			play_emote(sounds[2], planet.global_position)

func _get_reaction_sounds(planet: CelestialBody) -> Array[EMOTE_SOUNDS]:
	# Return [positive, negative, kerfuffle] sounds, based on planet age & gender.
	var body_type: String = CelestialBody.BodyTypes.find_key(planet.body_type)
	var is_female := planet.gender == "Female"

		
	if "TINY" in body_type:
		return [EMOTE_SOUNDS.REACT_BABY_POSITIVE, EMOTE_SOUNDS.REACT_BABY_NEGATIVE, EMOTE_SOUNDS.REACT_BABY_KERFUFFLE]
	if "SENIOR" in body_type:
		if is_female:
			return [EMOTE_SOUNDS.REACT_FEM_SENIOR_POSITIVE, EMOTE_SOUNDS.REACT_FEM_SENIOR_NEGATIVE, EMOTE_SOUNDS.REACT_FEM_SENIOR_KERFUFFLE]
		return [EMOTE_SOUNDS.REACT_MAL_SENIOR_POSITIVE, EMOTE_SOUNDS.REACT_MAL_SENIOR_NEGATIVE, EMOTE_SOUNDS.REACT_MAL_SENIOR_KERFUFFLE]
	if is_female:
		return [EMOTE_SOUNDS.REACT_FEM_ADULT_POSITIVE, EMOTE_SOUNDS.REACT_FEM_ADULT_NEGATIVE, EMOTE_SOUNDS.REACT_FEM_ADULT_KERFUFFLE]
	return [EMOTE_SOUNDS.REACT_MAL_ADULT_POSITIVE, EMOTE_SOUNDS.REACT_MAL_ADULT_NEGATIVE, EMOTE_SOUNDS.REACT_MAL_ADULT_KERFUFFLE]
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
	
func play_sfx_sun_slap(planet: CelestialBody) -> void:
	play_sfx(SFX_SOUNDS.SLAP, planet.global_position)
	play_emote(EMOTE_SOUNDS.REACT_CROWD_GASP, planet.global_position)

func play_sfx_spawner_appear(spawner: PlanetSpawner) -> void:
	play_sfx(SFX_SOUNDS.SPAWNER_APPEAR, spawner.global_position)
	
func play_sfx_spawner_activate(spawner: PlanetSpawner, _spawned_planet: CelestialBody) -> void:
	play_sfx(SFX_SOUNDS.SPAWNER_SPAWN, spawner.global_position)

func play_sfx_gustav_writes(enabled: bool) -> void:
	gustav.playing = enabled
		
#endregion
	
#region Music Track Management
func cue_music_track(track: MUSIC_TRACKS) -> void:
	if music_player:
		if track != current_track:
			#print("Cue Track: " + str(track))
			music_player.switch_to_clip(track)
			current_track = track
		
func start_music_player() -> void:
	music.play()
	music_player = music.get_stream_playback()
	
func stop_music_player() -> void:
	music.stop()
	
func update_music() -> void:
	var main_menu: bool = (Game.game_state == Game.GameState.MAIN_MENU) 
	var game_playing: bool = (Game.game_state == Game.GameState.PLAYING) 
	var game_win: bool  = false
	var game_lose:bool  = (Game.game_state == Game.GameState.GAME_OVER)
	var credits: bool = true
	
	var sun_happyness: float
	
	if Game.level:
		sun_happyness = Game.level.sun.state.mood_meter
	else:
		sun_happyness = 0.0
	 
	var cue_track: MUSIC_TRACKS = current_track

	if game_playing:
		if sun_happyness <= 0.25 && sun_happyness > -0.25:
			cue_track = MUSIC_TRACKS.LOOP_NEUTRAL
		if sun_happyness >= 0.25 && sun_happyness < 0.4:
			cue_track = MUSIC_TRACKS.LOOP_MOOD_PLUS
		if sun_happyness >= 0.4 && sun_happyness < 0.6:
			cue_track = MUSIC_TRACKS.LOOP_MOOD_PLUSPLUS
		if sun_happyness >= 0.6 && sun_happyness < 1:
			cue_track = MUSIC_TRACKS.LOOP_MOOD_PLUSPLUSPLUS
		if sun_happyness <= -0.1 && sun_happyness > -0.3:
			cue_track = MUSIC_TRACKS.LOOP_MOOD_MINUS
		if sun_happyness <= -0.3 && sun_happyness > -0.6:
			cue_track = MUSIC_TRACKS.LOOP_MOOD_MINUSMINUS
		if sun_happyness <= -0.6 && sun_happyness > -1:
			cue_track = MUSIC_TRACKS.LOOP_MOOD_MINUSMINUSMINUS
	elif main_menu:
		cue_track = MUSIC_TRACKS.LOOP_MENU_MAIN
	elif game_lose:
		cue_track = MUSIC_TRACKS.EVENT_GAME_LOSE
	elif game_win:
		cue_track = MUSIC_TRACKS.EVENT_GAME_WIN
	elif credits:
		cue_track = MUSIC_TRACKS.EVENT_CREDITS

	if cue_track != current_track:
		print("Track to cue: " + str(cue_track))
		cue_music_track(cue_track)
	else:
		return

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
	
func get_volume(bus_name: StringName) -> float:
	return AudioServer.get_bus_volume_linear(AudioServer.get_bus_index(bus_name))
#endregion

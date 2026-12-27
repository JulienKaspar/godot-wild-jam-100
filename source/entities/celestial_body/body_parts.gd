@tool
extends Node2D
class_name BodyParts

signal sun_slap_impacted

enum EmoteTypes {
	NONE = 0,
	EXCLAMATION = 1,
	DARKNESS = 2,
	BABIES_ARE_CUTE = 4,
	BABIES_ARE_THE_DEVIL = 5,
	COLD_IS_BAD = 6,
	COLD_IS_GOOD = 7,
	FIRE_IS_BAD = 8,
	FIRE_IS_GOOD = 9,
	HEART_DOWN = 10,
	HEART_UP = 11,
	LIFE_IS_BAD = 12,
	LIFE_IS_GOOD = 13,
	RINGS_COOL = 14,
	RINGS_NOT_COOL = 15,
	SOCIAL_DISTANCE_IS_BAD = 16,
	SOCIAL_DISTANCE_IS_GOOD = 17,
	RADIOACTIVE_BAD = 18,
	RADIOACTIVE_GOOD = 19,
	SENIORS_ARE_COOL = 20,
	SENIORS_ARE_THE_DEVIL = 21,
	SUN_IS_BAD_ALT = 22,
	SUN_IS_GOOD = 23,
	SUN_IS_GOOD_ALT = 24,
	SUN_IS_THE_DEVIL = 25,
	GAS_PLANETS_ARE_BAD = 26,
	GAS_PLANETS_ARE_SEXY_AF = 27,
	MOON_HATER = 28,
	MOON_LOVER = 29,
	LIKE_UNKNOWN = 30,
	DISLIKE_UNKNOWN = 31,
	FIGHT = 32,
	FIGHTS_ARE_EPIC = 33,
	SPACE_TATERS_LOVER = 34,
	SPACE_TATERS_HATER = 35,
}

# Reference variables
@onready var planet: CelestialBody = owner
@onready var body: ImportableSprite2D = %Body
@onready var face: ImportableSprite2D = %Face
@onready var emotes: ImportableSprite2D = %Emotes
@onready var emotes_pivot: Node2D = %EmotesPivot
@onready var sun_slap: ImportableSprite2D = %SunSlap
@onready var kerfuffle: ImportableSprite2D = %Kerfuffle
@onready var rings: ImportableSprite2D = %Rings
@onready var atmospheres: ImportableSprite2D = %Atmospheres
@onready var clickable_area: Area2D = %ClickableArea
@onready var mood_maxed: ImportableSprite2D = %MoodMaxed

@onready var body_prefix: String
@onready var face_prefix: String
@onready var ring_prefix: String
@onready var atmosphere_prefix: String

@onready var original_scale := self.scale

var permanently_flipped_face := false

var current_animation_priority = 0

func _ready() -> void:
	if Engine.is_editor_hint(): return
	
	emotes.hide()
	sun_slap.hide()
	kerfuffle.hide()
	mood_maxed.hide()
	
	sun_slap.frame_changed.connect(wait_for_slap_impact)
	clickable_area.mouse_entered.connect(_hover_over_start)
	clickable_area.mouse_exited.connect(_hover_over_end)


func wait_for_slap_impact() -> void:
	if not sun_slap.visible: return
	if sun_slap.frame == 6:
		sun_slap_impacted.emit()


## Set a default body animation based on the set type. 
## As long as the animation name matches the enum key name it all works automagically.
func init_body_type(type: CelestialBody.BodyTypes) -> void:
	var enum_name : String = CelestialBody.BodyTypes.find_key(type)
	body_prefix = enum_name.to_lower()
	play_animation("neutral")


## Set a default face animation based on the set type.
## As long as the animation name matches the enum key name it all works automagically.
func init_face_type(type: CelestialBody.FaceTypes) -> void:
	var enum_name : String = CelestialBody.FaceTypes.find_key(type)
	face_prefix = enum_name.to_lower()
	play_animation("neutral")
	
	if face_prefix == "hugo":
		permanently_flipped_face = true


## Set a default face animation based on the set type.
## As long as the animation name matches the enum key name it all works automagically.
func init_ring_type(type: CelestialBody.RingTypes) -> void:
	var enum_name : String = CelestialBody.RingTypes.find_key(type)
	ring_prefix = enum_name.to_lower()
	if ring_prefix == "none":
		rings.hide()
	else:
		rings.show()
		play_animation("neutral")


## Set a default face animation based on the set type.
## As long as the animation name matches the enum key name it all works automagically.
func init_atmpshere_type(type: CelestialBody.Atmospheres) -> void:
	var enum_name : String = CelestialBody.Atmospheres.find_key(type)
	atmosphere_prefix = enum_name.to_lower()
	if atmosphere_prefix == "none":
		atmospheres.hide()
	else:
		atmospheres.show()
		play_animation("neutral")


func _play_if_exists(sprite: AnimatedSprite2D, animation_name: String, must_exist=false) -> void:
	var exists = sprite.sprite_frames.has_animation(animation_name)
	if must_exist and not exists:
		assert(false, "Animation missing: " + animation_name)
	if sprite.sprite_frames and exists:
		sprite.play(animation_name)
		if sprite.sprite_frames.get_animation_loop_mode(animation_name) == sprite.sprite_frames.LoopMode.LOOP_NONE:
			await sprite.animation_finished
			current_animation_priority = 0
			
	#else:
	#	push_warning("%s has no animation '%s'" % [name, animation_name])

## Uses to set the animation prio to something else. Usefull for looping animations
func set_current_animation_priority(_animation_priority:int) -> void:
	current_animation_priority = _animation_priority

## Uses the configured body and face types to choose the matching animation.
func play_animation(animation_name: String, _animation_priority = 0) -> void:
	# We have a more important animation running, ignore this one
	if  _animation_priority < current_animation_priority:
		return
	current_animation_priority = _animation_priority
	
	# This special reaction can be easily overruled if it is not allowed to finish
	if face.animation.contains("slapped") and face.is_playing():
		return
	
	if body_prefix:
		await _play_if_exists(body, body_prefix + "_" + animation_name)
	if face_prefix:
		await _play_if_exists(face, face_prefix + "_" + animation_name)
	if ring_prefix:
		await _play_if_exists(rings, ring_prefix)
	if atmosphere_prefix:
		await _play_if_exists(atmospheres, atmosphere_prefix)

var _emote_tween: Tween

var _kerfuffle_time_left := 0.0

func kerfuffle_contact() -> void:
	_kerfuffle_time_left = 0.5
	if not kerfuffle.visible:
		play_kerfuffle_smoke()

func _process(delta: float) -> void:
	
	if planet.body_type == CelestialBody.BodyTypes.SUN:
		var time := Time.get_ticks_msec() * 0.001
		var size := 0.5
		var sine := sin(size + time)
		var scale_sine := remap(sine, -1.0, 1.0, 0.45, 0.52)
		var alpha_sime := remap(sine, -1.0, 1.0, 0.6, 0.85)
		atmospheres.scale = (Vector2.ONE * scale_sine)
		atmospheres.modulate.a = alpha_sime
		
	
	if Engine.is_editor_hint() or _kerfuffle_time_left <= 0.0:
		return

	_kerfuffle_time_left -= delta * Game.level.game_speed
	if _kerfuffle_time_left <= 0.0:
		kerfuffle.hide()

func play_kerfuffle_smoke() -> void:
	var kerfuffle_animations := ["kerfuffle_fx_1", "kerfuffle_fx_2"]

	kerfuffle.show()
	kerfuffle.play(kerfuffle_animations.pick_random())
	kerfuffle.flip_h = bool(randi_range(0, 1))

func play_emote(animation_name: String) -> void:
	if _emote_tween:
		_emote_tween.kill()

	if emotes.visible and emotes.animation == animation_name:
		emotes_pivot.scale = Vector2.ONE
	else:
		_emote_tween = create_tween()
		emotes.show()
		emotes_pivot.scale = Vector2.ZERO
		_emote_tween.tween_property(emotes_pivot, "scale", Vector2(1.2, 1.2), 0.1)\
			.set_ease(Tween.EASE_IN)
		_emote_tween.tween_property(emotes_pivot, "scale", Vector2(1.0, 1.0), 0.1)\
			.set_ease(Tween.EASE_OUT)
	_play_if_exists(emotes, animation_name, true)
	
	# Actually player the max mood heart instead
	if planet.state.mood_meter >= PlanetState.happy_threshold:
		emotes.hide()
		mood_maxed.show()
		if mood_maxed.animation != "mood_perfect_heart_2":
			mood_maxed.play("mood_perfect_heart_2")
	elif planet.state.mood_meter <= PlanetState.sad_threshold:
		emotes.hide()
		mood_maxed.show()
		if mood_maxed.animation != "mood_sad_heart_1":
			mood_maxed.play("mood_sad_heart_1")
	else:
		mood_maxed.hide()

func stop_emotes() -> void:
	if _emote_tween:
		_emote_tween.kill()
	_emote_tween = create_tween()
	_emote_tween.tween_property(emotes_pivot, "scale", Vector2.ZERO, 0.1)\
		.set_ease(Tween.EASE_IN)\
		.set_trans(Tween.TRANS_BOUNCE)
	_emote_tween.tween_callback(func():
		emotes.stop()
		emotes.hide()
	)
	mood_maxed.hide()

static func get_emote_name(emote: EmoteTypes) -> String:
	return EmoteTypes.find_key(emote).to_lower()

func play_sun_slap() -> void:
	Audio.play_sfx_sun_slap(get_parent())
	sun_slap.show()
	sun_slap.play("slap_anim")
	await sun_slap.animation_finished
	sun_slap.hide()

func _hover_over_start() -> void:
	if planet.state._is_sun(): return
	
	var tween: Tween
	tween = get_tree().create_tween()
	tween.tween_property(self, "scale", original_scale * 1.2, 0.1)
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_BOUNCE)


func _hover_over_end() -> void:
	if planet.state._is_sun(): return
	
	var tween: Tween
	tween = get_tree().create_tween()
	tween.tween_property(self, "scale", original_scale, 0.1)
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_BOUNCE)

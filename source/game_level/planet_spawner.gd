class_name PlanetSpawner
extends Node2D

const PLANET_DIR := "res://resources/planets/"
static var planets: Dictionary[String, PackedScene] = _load_planets()


@onready var clickable_area: Area2D = %Clickable
@onready var curtains: AnimatedSprite2D = %Curtains

var planet_to_spawn: CelestialBody

# Spawns are based on real life time, not physics time, likely a temp solution.
var last_spawn := 0.0
const SPAWNER_COOLDOWN := 15.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	clickable_area.input_event.connect(input_event)
	hide()
	EventBus.debug_spawn_planet.connect(prepare_random_spawn)


func input_event(viewport: Node, event: InputEvent, shape_idx: int):
	if event is InputEventMouseButton:
		var e = event as InputEventMouseButton
		if e.button_index == MOUSE_BUTTON_LEFT and e.is_pressed():
			spawn_planet(Vector2(50, 50))

func ready_to_spawn() -> bool:
	var seconds_since_spawn = (Time.get_ticks_msec() - last_spawn) / 1000.0
	
	if seconds_since_spawn > SPAWNER_COOLDOWN:
		last_spawn = Time.get_ticks_msec()
		return true
	return false 

func prepare_random_spawn():
	prepare_spawn(
		PlanetSpawner.random_point_in_ring(600, 1200, Game.level.sun.position), 
		PlanetSpawner.random_planet_name()
	)

func prepare_spawn(pos: Vector2, planet_name: String):
	position = pos
	_set_planet_by_name(planet_name)

	# Fade in.
	EventBus.planet_spawner_appears.emit(self)
	self.modulate.a = 0.0
	visible = true
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 1.0)


static func random_point_in_ring(min_radius: float, max_radius: float, center=Vector2.ZERO) -> Vector2:
	var length := sqrt(randf_range(min_radius * min_radius, max_radius * max_radius))
	return center + Vector2.from_angle(randf() * TAU) * length

static func random_planet_name() -> String:
	return planets.keys().pick_random()


func spawn_planet(initial_vel: Vector2) -> void:
	if not planet_to_spawn:
		push_warning("No planet to spawn!")                       
		return
	if curtains.animation == "curtain_opening_anim":
		return

	EventBus.planet_spawner_activates.emit(self, planet_to_spawn)
	curtains.animation = "curtain_opening_anim"
	await curtains.animation_looped
	planet_to_spawn.reparent(Game.level.planets)
	# TODO: Maybe initial velocity should just be a float where positive means clockwise, its direction always tangential to the sun.
	planet_to_spawn.initial_velocity = initial_vel
	planet_to_spawn._register_in_orbit_solver()
	last_spawn = Time.get_ticks_msec()

	curtains.animation = "curtain_anim"

	visible = false
	planet_to_spawn = null

func _set_planet_by_name(planet_name: String) -> CelestialBody:
	var planet_scene: PackedScene = planets.get(planet_name)
	if not planet_scene:
		push_warning("No planet named ", planet_name)
		return planet_to_spawn
	if planet_to_spawn:
		planet_to_spawn.queue_free()
	planet_to_spawn = planet_scene.instantiate()
	add_child(planet_to_spawn)
	curtains.modulate.a = 1.0
	return planet_to_spawn


static func _load_planets() -> Dictionary[String, PackedScene]:
	var result: Dictionary[String, PackedScene] = {}
	for file in ResourceLoader.list_directory(PLANET_DIR):
		if file.ends_with(".tscn"):
			result[file.get_basename().capitalize()] = load(PLANET_DIR + file)
	return result

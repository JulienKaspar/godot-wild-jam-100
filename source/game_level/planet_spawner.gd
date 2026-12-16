extends Node2D


const CHLOE := preload("res://resources/planets/chloe.tscn")
const CORENTIN := preload("res://resources/planets/corentin.tscn")
const GAJUS := preload("res://resources/planets/gajus.tscn")
const KEPLERETTE := preload("res://resources/planets/keplerette.tscn")
const HENRI := preload("res://resources/planets/sir_chamaeleontis.tscn")
const TOITOI := preload("res://resources/planets/toitoi.tscn")

static var planets: Dictionary[String, PackedScene] = {
	"Chloe": CHLOE,
	"Corentin": CORENTIN,
	"Gajus": GAJUS,
	"Keplerette": KEPLERETTE,
	"Henri": HENRI,
	"Toitoi": TOITOI
}
@onready var clickable_area: Area2D = %Clickable
@onready var curtains: AnimatedSprite2D = %Curtains

var planet_to_spawn: CelestialBody

# Spawns are based on real life time, not physics time, likely a temp solution.
var last_spawn := 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	clickable_area.input_event.connect(input_event)
	_set_planet_by_name("Chloe")

func input_event(viewport: Node, event: InputEvent, shape_idx: int):
	if event is InputEventMouseButton:
		var e = event as InputEventMouseButton
		if e.button_index == MOUSE_BUTTON_LEFT and e.is_pressed():
			spawn_the_planet(Vector2(50, 50))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if planet_to_spawn:
		return
	var seconds_since_spawn = (Time.get_ticks_msec() - last_spawn) / 1000.0
	if seconds_since_spawn > 5:
		
		prepare_spawn(random_point_in_ring(200, 500, Game.level.sun.position), random_planet_name())

func prepare_spawn(pos: Vector2, planet_name: String):
	position = pos
	_set_planet_by_name(planet_name)

	# Fade in.
	self.modulate.a = 0.0
	visible = true
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 1.0)


static func random_point_in_ring(min_radius: float, max_radius: float, center=Vector2.ZERO) -> Vector2:
	var length := sqrt(randf_range(min_radius * min_radius, max_radius * max_radius))
	return center + Vector2.from_angle(randf() * TAU) * length

static func random_planet_name() -> String:
	return planets.keys().pick_random()


func spawn_the_planet(initial_vel: Vector2) -> void:
	if not planet_to_spawn:
		push_warning("No planet to spawn!")
	planet_to_spawn.reparent(Game.level.planets)
	# TODO: Maybe initial velocity should just be a float where positive means clockwise, its direction always tangential to the sun.
	planet_to_spawn.initial_velocity = initial_vel
	planet_to_spawn._register_in_orbit_solver()
	planet_to_spawn = null
	last_spawn = Time.get_ticks_msec()
	
	# Curtain lift & fade out.
	var orig_pos = curtains.position
	var tween = create_tween().set_parallel(true)
	tween.tween_property(curtains, "position:y", -300, 1.0)
	tween.tween_property(self, "modulate:a", 0.0, 0.5).set_delay(0.5)
	await tween.finished
	curtains.position = orig_pos
	visible = false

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

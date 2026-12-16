extends Node2D


const CHLOE := preload("res://resources/planets/chloe.tscn")

var planets: Dictionary[String, PackedScene] = {
	"Chloe": CHLOE
}
@onready var clickable_area: Area2D = %Clickable
@onready var curtains: AnimatedSprite2D = %Curtains

var planet_to_spawn: CelestialBody

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	clickable_area.input_event.connect(input_event)
	pass # Replace with function body.

func input_event(viewport: Node, event: InputEvent, shape_idx: int):
	if event is InputEventMouseButton:
		var e = event as InputEventMouseButton
		if event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			if not planet_to_spawn:
				set_planet_by_name("Chloe")
			else:
				spawn_the_planet(Vector2(50, 50))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func spawn_the_planet(initial_vel: Vector2) -> void:
	if not planet_to_spawn:
		push_warning("No planet to spawn!")
	planet_to_spawn.reparent(Game.level.planets)
	planet_to_spawn.initial_velocity = initial_vel
	planet_to_spawn._register_in_orbit_solver()
	planet_to_spawn = null
	var orig_pos = curtains.position
	var tween = create_tween().set_parallel(true)
	tween.tween_property(curtains, "position:y", -300, 1.0)
	tween.tween_property(curtains, "modulate:a", 0.0, 0.5).set_delay(0.5)
	await tween.finished
	curtains.position = orig_pos

func set_planet_by_name(planet_name: String) -> CelestialBody:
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

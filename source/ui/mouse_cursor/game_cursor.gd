@tool
extends AnimatedMouseCursor

# How long cursor needs to idle for idle anim to play.
const IDLE_TRIGGER_TIME = 3

# When cursor last changed anim.
var last_switch: float

func _ready():
	if Engine.is_editor_hint():
		return
	super()
	set_anim("basic")

	visible = not enable_hardware_mouse

	EventBus.body_hovered.connect(on_planet_hover)
	EventBus.body_unhovered.connect(on_planet_unhover)

	EventBus.planet_selected.connect(on_planet_grab)
	EventBus.body_grab_end.connect(on_planet_release)

func set_anim(anim_name: String):
	animation = anim_name
	last_switch = Time.get_ticks_msec()

func on_planet_grab(_planet: CelestialBody, event: InputEventMouseButton):
	if event.is_action_pressed("grab"):
		set_anim("holding_planet")
	else:
		set_anim("above_planet")

func on_planet_release(_planet: CelestialBody):
	set_anim("basic")

func on_planet_hover(_planet: CelestialBody):
	if Game.level.game_speed > 0.0:
		set_anim("above_planet")

func on_planet_unhover(_planet: CelestialBody):
	set_anim("basic")

func wiggle():
	set_anim("basic_idle")
	await animation_looped
	set_anim("basic")

func _process(_delta: float):
	super(_delta)
	if Engine.is_editor_hint():
		return
	if animation == "basic" and (Time.get_ticks_msec() - last_switch) / 1000 > IDLE_TRIGGER_TIME:
		wiggle()

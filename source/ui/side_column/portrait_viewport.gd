extends Camera2D

# Visibility layer 3 ("Portrait"). Bits count from 0, layers in the inspector from 1.
const PORTRAIT_LAYER_BIT := 2

var target: Node2D:
	set(value):
		target = value
		if target is CelestialBody:
			var body = target as CelestialBody
			var body_type: String = CelestialBody.BodyTypes.find_key(body.body_type)
			if body_type.contains("SUN"):
				zoom = Vector2(1.5, 1.5)
			elif body_type.contains("SENIOR"):
				zoom = Vector2(2.4, 2.4)
			elif body_type.contains("ADULT"):
				zoom = Vector2(2.4, 2.4)
			elif body_type.contains("TINY"):
				zoom = Vector2(2.7, 2.7)
			else:
				zoom = Vector2(2.5, 2.5)

func _ready() -> void:
	get_viewport().world_2d = get_tree().root.world_2d

func _process(_delta: float) -> void:
	if target:
		global_position = target.global_position

func set_planet_visible_to_viewport(planet: CelestialBody, new_visible: bool) -> void:
	# Set the visibility layers such that this planet shows up in the portrait viewport.
	planet.set_visibility_layer_bit(PORTRAIT_LAYER_BIT, new_visible)
	set_visibility_layer_bit_recursive(planet._body_parts, PORTRAIT_LAYER_BIT, new_visible)
	set_visibility_layer_bit_recursive(planet.moons, PORTRAIT_LAYER_BIT, new_visible)

	# We don't want the emote in the portrait.
	set_visibility_layer_bit_recursive(planet._body_parts.emotes, PORTRAIT_LAYER_BIT, false)
	
func set_planet_in_portrait(planet: CelestialBody) -> void:
	
	# Already in portrait, nothign to do
	if target == planet:
		return
	
	# If we have something in view already, hide it
	if is_instance_valid(target):
		set_planet_visible_to_viewport(target, false)
		
	# Apply the new status to the passed planet
	set_planet_visible_to_viewport(planet, true)
	
	# Move to the planet
	if planet:
		global_position = planet.global_position
		
	target = planet

	
static func set_visibility_layer_bit_recursive(node: Node, bit: int, visible_in_view: bool) -> void:
	# Toggle a visibility layer on a node and everything below it.
	if node is CanvasItem:
		node.set_visibility_layer_bit(bit, visible_in_view)
	for child in node.get_children():
		set_visibility_layer_bit_recursive(child, bit, visible_in_view)

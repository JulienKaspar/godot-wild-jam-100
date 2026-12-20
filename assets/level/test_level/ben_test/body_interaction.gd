extends Resource

class_name BodyInteraction

@export var trait_all:Array[BodyTraits]	## The traits taht will trigger the interaction if all are present
@export var trait_any:Array[BodyTraits]	## The traits that will trigger the interaction if any is present
@export var planet_name:String		 			= ""		## The name of the other planet
@export var strength:float						= 1.0   	## The strength of the interaction. Negative means push
@export var distance:float						= 400.0 	## The distance to start the interaction
@export var outside_trigger := false  						## Trigger only when outside the radius 
	
@export	var collision:bool						= false   	## Should we collide on impact
@export	var bounce_percent:float				= 0.2   	## How much should the bodies bounce from interaction
@export	var collision_distance_percent:float	= 0.8   	## How much should the bodies bounce from interaction

@export var reaction: PlanetState.Reactions 				## The mood effect and animation this interaction causes.
@export var emote: BodyParts.EmoteTypes 					## An emote icon that is spawned when the interaction triggers.
@export var hidden_from_ui := false							## Skip it from the list of items in the player facing UI.
@export var title: String
@export var description: String
@export var barks: Array[Bark]
var has_triggered := false

func trait_list_to_mask(traits:Array[BodyTraits]) -> int:
	var res:int = 0
	for t:BodyTraits in traits:
		res |= t.trait_to_mask()
		
	return res

func to_solver_resource(body:CelestialBody) -> OrbitSolver.InteractionResource:
	var solver_iteraction:OrbitSolver.InteractionResource = OrbitSolver.InteractionResource.new()
	solver_iteraction.interaction_mask_req = trait_list_to_mask(trait_all)
	solver_iteraction.interaction_mask_opt = trait_list_to_mask(trait_any)
	solver_iteraction.on_interaction.connect(body.interaction_found.bind(self))
	if planet_name != "":
		solver_iteraction.interaction_uid = planet_name.hash()
	solver_iteraction.distance 			= distance
	solver_iteraction.strength			= strength
	solver_iteraction.outside_trigger 	= outside_trigger
	solver_iteraction.collision			= collision
	solver_iteraction.collision_distance_percent = collision_distance_percent
	solver_iteraction.bounce_percent	= bounce_percent
	return solver_iteraction

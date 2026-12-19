extends Resource
class_name Bark

@export var line: String
@export var trait_all:Array[BodyTraits]	## The traits taht will trigger the interaction if all are present
@export var trait_any:Array[BodyTraits]	## The traits that will trigger the interaction if any is present
@export var planet_name:String = ""		## The name of the other planet

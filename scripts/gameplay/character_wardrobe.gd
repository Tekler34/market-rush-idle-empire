class_name CharacterWardrobe
extends Resource

## Keys are people/<personality or role> and outfits/<outfit ID>.
@export var stride_order: PackedStringArray
@export var look_paths: Dictionary[String,String] = {}

func lookup(id: String) -> MarketCharacterLook:
	if not look_paths.has(id):
		return null
	return load(look_paths[id]) as MarketCharacterLook

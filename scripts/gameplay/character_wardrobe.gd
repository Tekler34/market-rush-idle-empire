class_name CharacterWardrobe
extends Resource

## Keys are people/<personality or role> and outfits/<outfit ID>.
@export var stride_order: PackedStringArray
@export var packs: Dictionary[String,MarketCharacterLook] = {}

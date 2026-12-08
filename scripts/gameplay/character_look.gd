class_name MarketCharacterLook
extends Resource

## Optional external pack. Clip names use action_direction, action or idle.
@export var frames: SpriteFrames
@export var feet_pivot := Vector2(0.5,0.94)
@export_range(16.0,1024.0) var source_height := 224.0

func clip(action: String, direction: String) -> StringName:
	var family := action
	if action in ["scan","fill","pickup","browse","catch"]: family = "work"
	elif action == "run": family = "walk"
	for name: String in [action+"_"+direction,action,family+"_"+direction,family,"idle_"+direction,"idle"]:
		if frames.has_animation(name) and frames.get_frame_count(name)>0: return name
	return &""

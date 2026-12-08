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
	# The pack only supplies front work. A live product stack uses the nearest
	# unencumbered travel pose whenever an authored carry clip is unavailable.
	var names: Array[String] = [action+"_"+direction,action,family+"_"+direction,family]
	if family == "work":
		names.append("work_front")
	if action == "carry":
		names.append("walk_"+direction)
	names.append_array(["idle_"+direction,"idle","idle_front"])
	for name: String in names:
		if frames.has_animation(name) and frames.get_frame_count(name)>0: return name
	return &""

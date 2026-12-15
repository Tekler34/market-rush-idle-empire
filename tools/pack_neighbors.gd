extends SceneTree
## Build the journal's thumbnail sheet once from the original packed poses.
## No character animation resources are loaded by the journal at runtime.

func _initialize() -> void:
	var wardrobe := load("res://resources/characters/cast.tres") as CharacterWardrobe
	var sheet := Image.create(560, 176, false, Image.FORMAT_RGBA8)
	var index := 0
	for id: String in NeighborhoodPanel.CAST:
		var look := wardrobe.lookup("people/" + id)
		var pose := look.frames.get_frame_texture(&"idle_front", 0) as AtlasTexture
		var frame := pose.atlas.get_image()
		frame.convert(Image.FORMAT_RGBA8)
		var source := Rect2i(pose.region)
		assert(source.size.x <= 110 and source.size.y >= 86)
		source.size.y = 86
		var at := Vector2i(index % 5 * 112 + floori((112 - source.size.x) * 0.5), floori(index / 5.0) * 88 + 1)
		sheet.blit_rect(frame, source, at)
		index += 1
	assert(index == 10)
	quit(sheet.save_png("res://assets/premium/hud/neighbors.png"))

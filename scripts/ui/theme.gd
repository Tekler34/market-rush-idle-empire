class_name ShopTheme
extends RefCounted

static func box(color: String, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(color)
	style.set_corner_radius_all(radius)
	return style

static var speech_style: StyleBoxFlat

static func speech() -> StyleBoxFlat:
	if not speech_style: speech_style = box("#fff5d9",10)
	return speech_style

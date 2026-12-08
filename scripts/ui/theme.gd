class_name ShopTheme
extends RefCounted

static func box(color: String, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(color)
	style.set_corner_radius_all(radius)
	if radius >= 10:
		style.border_color = style.bg_color.darkened(0.12)
		style.set_border_width_all(1)
		style.border_width_bottom = 3
		style.shadow_color = Color("#173e3222")
		style.shadow_size = 3
		style.shadow_offset = Vector2(0,2)
	return style

static var speech_style: StyleBoxFlat

static func speech() -> StyleBoxFlat:
	if not speech_style: speech_style = box("#fff5d9",10)
	return speech_style

static func canopy(parent: Control, bottom: float) -> void:
	var valance := TextureRect.new()
	valance.texture = preload("res://assets/brand/awning.svg")
	valance.position = Vector2(6,bottom-13)
	valance.size = Vector2(668,22)
	valance.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	valance.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(valance)

static func emblem(parent: Control, rect: Rect2) -> TextureRect:
	var pin := TextureRect.new()
	pin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pin.position = rect.position
	pin.size = rect.size
	parent.add_child(pin)
	return pin

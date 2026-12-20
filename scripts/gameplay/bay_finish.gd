class_name BayFinish
extends RefCounted

## One lazily shared texture, with gutters around each inlay and sign.
enum Style { BAKERY, DAIRY, PRODUCE, SWEETS, DRINKS, ROAST, FROST, TECH, DOCK, LANE }
const PRODUCTS := {
	"bread": Style.BAKERY, "milk": Style.DAIRY, "eggs": Style.DAIRY,
	"fruit": Style.PRODUCE, "vegetables": Style.PRODUCE, "water": Style.DRINKS,
	"juice": Style.DRINKS, "chocolate": Style.SWEETS, "coffee": Style.ROAST,
	"frozen": Style.FROST, "electronics": Style.TECH
}
const SHEET := "res://assets/premium/interior/bays.png"
const TILE := Vector2(208,110)
const FRIDGES := ["milk","eggs","water","juice"]

static func piece(style: Style, sign := false) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load(SHEET) as Texture2D
	var corner := Vector2(style%5*208, floori(style/5.0)*172)
	sprite.region_enabled = true
	sprite.region_filter_clip_enabled = true
	sprite.region_rect = Rect2(corner+Vector2(2,114),Vector2(204,54)) if sign else Rect2(corner,TILE)
	return sprite

static func inlay(style: Style) -> Sprite2D:
	var mat := piece(style)
	# The parent is upright for the cabinet. Put just the inset back on the ground.
	var size := Vector2(208,132)
	if style==Style.DOCK: size = Vector2(186,107)
	if style==Style.LANE: size = Vector2(202,105)
	if style==Style.SWEETS: size.y = 106
	var plane := Transform2D.IDENTITY.scaled(size/TILE)
	plane.origin = Vector2(0,-18)
	mat.modulate.a = 0.86 if style==Style.DOCK else 0.94
	mat.transform = PremiumRoom.VIEW*plane
	mat.z_as_relative = false
	mat.z_index = -27
	return mat

static func fitting(row: Style, x: int, width: int, at: Vector2, ratio: float) -> Sprite2D:
	var badge := piece(row,true)
	badge.region_rect.position.x += x
	badge.region_rect.size.x = width
	badge.position = at
	badge.scale = Vector2.ONE*ratio
	return badge

static func crown(id: String) -> Sprite2D:
	# In the cooler's source pixels, above the highest facing.
	return fitting(Style.DOCK,51*FRIDGES.find(id),51,Vector2(11,-259),1.56)

static func nameplate(style: Style, icon_path: String) -> Label:
	var label := Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font",ManagementSheet.heavy_font())
	label.add_theme_color_override("font_outline_color",Color("#2a1c22"))
	label.add_theme_constant_override("outline_size",3)
	label.position = Vector2(-21,-27)
	label.rotation = -0.22
	label.scale = Vector2.ONE*0.56
	label.size = Vector2(138,54)
	var strip := piece(style,true)
	strip.position = Vector2(58,27)
	strip.show_behind_parent = true
	label.add_child(strip)
	var crest := Sprite2D.new()
	crest.texture = load(icon_path) as Texture2D
	var size := crest.texture.get_size()
	crest.scale = Vector2.ONE*44/maxf(size.x,size.y)
	crest.position = Vector2(-22,26)
	label.add_child(crest)
	return label

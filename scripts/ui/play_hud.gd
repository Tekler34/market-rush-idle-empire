class_name PlayHud
extends RefCounted

## All nine transparent illustrations use the same GPU upload, including the world marker.
enum Motif { GUIDE, STAR, GEAR, BAG, LINE, MAP, GIFT, ARROW, SCAN }
const ATLAS := "res://assets/premium/hud/symbols.png"
const CELL := 120
const EVENT_ART := {
	"friday":"sales", "spree":"millionaire", "social":"influencer",
	"chicken":"chicken", "cart":"cart", "night":"profit",
	"robot":"robot", "mystery":"mischief"
}

static func event_icon(id: String,ledger: StoreLedger) -> String:
	if id == "delivery": return ledger.catalog.products.fruit.crate
	if id == "outage": return ledger.catalog.products.electronics.icon
	if not EVENT_ART.has(id): return ""
	return "res://assets/premium/hud/"+EVENT_ART[id]+".png"

static func icon(id: Motif) -> AtlasTexture:
	var part := AtlasTexture.new()
	part.atlas = load(ATLAS)
	part.region = Rect2((id%3)*CELL,floori(id/3.0)*CELL,CELL,CELL)
	part.filter_clip = true
	return part

static func picture(parent: Control,id: Motif,rect: Rect2) -> TextureRect:
	var art := ShopTheme.emblem(parent,rect)
	art.texture = icon(id)
	return art

static func plate(surface: Panel,fill: String,edge: String,radius := 24) -> void:
	var style := PremiumUI.enamel(fill,edge,radius)
	style.shadow_color = Color("#14204155")
	style.shadow_size = 3
	style.shadow_offset = Vector2(0,4)
	surface.add_theme_stylebox_override("panel",style)

static func control(button: Button,text_size: int,shade := "team",mixed := false) -> void:
	button.add_theme_font_override("font",ManagementSheet.heavy_font())
	button.add_theme_font_size_override("font_size",text_size)
	button.expand_icon = true
	button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT if mixed else HORIZONTAL_ALIGNMENT_CENTER
	for down: bool in [false,true]:
		var image := PremiumUI.skin("buttons/"+shade+("_pressed" if down else "_normal"),39).duplicate() as StyleBoxTexture
		image.texture_margin_top = 29
		image.texture_margin_bottom = 29
		if mixed:
			image.content_margin_left = 13
			image.content_margin_right = 12
		image.content_margin_bottom = 4 if not down else 0
		for state: String in (["pressed","hover_pressed"] if down else ["normal","hover","disabled"]):
			button.add_theme_stylebox_override(state,image)
	for key: String in ["font_color","font_hover_color","font_pressed_color","font_hover_pressed_color"]:
		button.add_theme_color_override(key,Color.WHITE)
	button.add_theme_constant_override("outline_size",5)
	button.add_theme_color_override("font_outline_color",Color({"team":"#163571","market":"#0a502d","upgrade":"#863710","missions":"#442072"}[shade]))

static func gauge(bar: ProgressBar,fill: String) -> void:
	bar.show_percentage = false
	bar.add_theme_stylebox_override("background",ManagementSheet.slab("#112448","#49669d",10,2))
	bar.add_theme_stylebox_override("fill",ManagementSheet.slab(fill,Color(fill).darkened(0.20).to_html(),10,4))

static func quiet(button: Button) -> void:
	for key: String in ["normal","hover","pressed","hover_pressed","focus"]:
		button.add_theme_stylebox_override(key,StyleBoxEmpty.new())

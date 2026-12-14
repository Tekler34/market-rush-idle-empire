class_name MarketFront
extends Control

signal play
signal settings
signal language_changed

var poster := TextureRect.new()
var mark := TextureRect.new()
var enter := Button.new()
var preferences := Button.new()
var locale := Button.new()
var dock := Panel.new()
var version := Label.new()
var clock := 0.0
var calm := false
var origin := Vector2(-10,-12)

func _ready() -> void:
	size = Vector2(720,1250)
	poster.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	poster.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	poster.size = size+Vector2(20,24)
	poster.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(poster)
	mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mark.position = Vector2(75,15)
	mark.size = Vector2(570,330)
	mark.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(mark)
	dock.position = Vector2(45,998)
	dock.size = Vector2(630,219)
	dock.add_theme_stylebox_override("panel",PremiumUI.enamel("#fff6e3","#ffdc95",34))
	add_child(dock)
	make_button(dock,enter,Rect2(22,15,586,89),"#22734f",Color.WHITE,36)
	make_button(dock,preferences,Rect2(22,116,367,78),"#e9d7ad",Color("#243f34"),26)
	make_button(dock,locale,Rect2(401,116,207,78),"#e9d7ad",Color("#243f34"),26)
	PremiumUI.button(enter,"market")
	enter.icon = preload("res://assets/premium/district/market.webp")
	preferences.icon = preload("res://assets/premium/ui/icons/settings.png")
	for b: Button in [enter,preferences,locale]:
		b.add_theme_font_override("font",ManagementSheet.heavy_font())
		b.add_theme_constant_override("h_separation",14)
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width",67 if b == enter else 45)
	enter.add_theme_font_size_override("font_size",35)
	enter.pressed.connect(play.emit)
	preferences.pressed.connect(settings.emit)
	locale.pressed.connect(language_changed.emit)
	version.position = Vector2(40,1217)
	version.size = Vector2(640,32)
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	version.text = "v%s-beta" % ProjectSettings.get_setting("application/config/version")
	version.add_theme_color_override("font_color",Color.WHITE)
	version.add_theme_color_override("font_outline_color",Color("#203c30"))
	version.add_theme_constant_override("outline_size",4)
	add_child(version)
	visibility_changed.connect(_update_art)
	_update_art()

func behind_settings(active: bool) -> void:
	mark.visible = not active
	dock.visible = not active
	version.visible = not active
	poster.modulate = Color("#6677a5") if active else Color.WHITE
	set_process(not active)

func _update_art() -> void:
	var shown := is_visible_in_tree()
	poster.texture = load("res://assets/brand/front.webp") if shown else null
	mark.texture = load("res://assets/brand/wordmark.webp") if shown else null
	set_process(shown)

static func make_button(parent: Control,b: Button,rect: Rect2,fill: String,ink: Color,point: int) -> void:
	parent.add_child(b)
	b.position = rect.position
	b.size = rect.size
	b.add_theme_font_size_override("font_size",point)
	for state: String in ["normal","hover","pressed"]:
		var color := Color(fill)
		if state == "hover": color = color.lightened(0.07)
		if state == "pressed": color = color.darkened(0.07)
		b.add_theme_stylebox_override(state,ShopTheme.box(color.to_html(),20))
	for key: String in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		b.add_theme_color_override(key,ink)

func localize(returning: bool) -> void:
	enter.text = tr("front_continue" if returning else "front_play")
	preferences.text = tr("tab_settings")
	locale.text = "English" if TranslationServer.get_locale().begins_with("tr") else "Türkçe"

func _process(delta: float) -> void:
	if not is_visible_in_tree(): return
	clock = fmod(clock+delta*0.30,TAU)
	poster.position = origin if calm else origin+Vector2(6*sin(clock),5*cos(clock))

func frame_background(view_size: Vector2) -> void:
	if not is_node_ready(): return
	origin = -position/scale-Vector2(10,12)
	poster.size = view_size/scale+Vector2(20,24)
	poster.position = origin

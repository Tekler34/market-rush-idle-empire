class_name PremiumUI
extends RefCounted

const ROOT := "res://assets/premium/ui/"
const GAP := 12
const NAV_KEYS := ["market","team","upgrade","missions"]
const DISTRICT := "res://assets/premium/district/"

static func enamel(tint: String, rim: String, radius := 25) -> StyleBoxFlat:
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(tint)
	panel.set_corner_radius_all(radius)
	panel.border_color = Color(rim)
	panel.set_border_width_all(3)
	panel.shadow_color = Color("#38231840")
	panel.shadow_size = 5
	panel.shadow_offset = Vector2(0,4)
	return panel

static var skins: Dictionary[String, StyleBoxTexture] = {}

static func skin(id: String, margin := 33) -> StyleBoxTexture:
	var key := "%s/%d" % [id,margin]
	if skins.has(key): return skins[key]
	var box := StyleBoxTexture.new()
	# Button columns between both 39px borders are identical. Load only the narrow strip.
	var path := "res://assets/premium/hud/"+id.get_file() if id.begins_with("buttons/") else ROOT+id
	box.texture = load(path+".png") as Texture2D
	for side: Side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
		box.set_texture_margin(side,margin)
		box.set_content_margin(side,0)
	skins[key] = box
	return box

static func meter(bar: ProgressBar) -> void:
	for state: String in ["background","fill"]:
		var id := "bars/track" if state == "background" else "bars/fill"
		var surface := skin(id,17).duplicate() as StyleBoxTexture
		surface.texture_margin_top = 0
		surface.texture_margin_bottom = 0
		bar.add_theme_stylebox_override(state,surface)

static func button(node: Button, id: String, raised_icon := false) -> void:
	for state: String in ["normal","hover","pressed","disabled","hover_pressed"]:
		var frame := "pressed" if state in ["pressed","hover_pressed"] else ("disabled" if state=="disabled" else "normal")
		var surface := skin("buttons/"+id+"_"+frame,39).duplicate() as StyleBoxTexture
		surface.content_margin_top = 73 if raised_icon else 0
		surface.content_margin_bottom = 5
		if state == "disabled": surface.modulate_color = Color("#495e68")
		node.add_theme_stylebox_override(state,surface)
	for state: String in ["font_color","font_disabled_color","font_pressed_color","font_hover_color","font_hover_pressed_color"]:
		node.add_theme_color_override(state,Color.WHITE)
	node.add_theme_color_override("font_disabled_color",Color("#fff5db"))
	node.add_theme_color_override("font_outline_color",Color("#293f35"))
	node.add_theme_constant_override("outline_size",4)
	node.add_theme_font_size_override("font_size",24)

static func enter(panel: Control, calm: bool) -> void:
	if panel.has_meta("entrance"):
		var last: Tween = panel.get_meta("entrance")
		if last: last.kill()
	var rest := float(panel.get_meta("rest_y", panel.position.y))
	panel.set_meta("rest_y",rest)
	panel.position.y = rest
	panel.modulate.a = 1.0
	if calm: return
	panel.position.y += 45
	panel.modulate.a = 0.55
	var motion := panel.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	panel.set_meta("entrance",motion)
	motion.tween_property(panel,"position:y",rest,0.21)
	motion.tween_property(panel,"modulate:a",1.0,0.16)

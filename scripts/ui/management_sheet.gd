class_name ManagementSheet
extends Panel

const ART := "res://assets/premium/management/"
const INK := Color("#192f54")
const SECONDARY := Color("#435474")
const BANNERS := {"blue":"crew","gold":"workshop","green":"store","teal":"crew","purple":"prizes"}
const TYPEFACE := preload("res://assets/fonts/Nunito.ttf")
static var bold: FontVariation
static var body: FontVariation

static func weighted(weight: int) -> FontVariation:
	var face := FontVariation.new()
	face.base_font = TYPEFACE
	face.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("weight"): weight}
	return face

static func heavy_font() -> Font:
	if not bold: bold = weighted(1000)
	return bold

static func body_font() -> Font:
	if not body: body = weighted(740)
	return body

static func slab(tint: String,edge: String,radius: int,depth := 5,pad := 0) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(tint)
	box.set_corner_radius_all(radius)
	box.border_color = Color(edge)
	box.set_border_width_all(2)
	box.border_width_bottom = depth
	for side: Side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
		box.set_content_margin(side,pad)
	box.content_margin_bottom += depth-2
	return box

static func letter(node: Label,px: int,ink: Color,strong := true) -> void:
	label_style(node,px,ink)
	node.add_theme_font_override("font",heavy_font() if strong else body_font())
	node.add_theme_constant_override("line_spacing",-3)

static func meter(bar: ProgressBar, tint: String) -> void:
	bar.add_theme_stylebox_override("background",slab("#cfdbef","#bccce6",8,2))
	bar.add_theme_stylebox_override("fill",slab(tint,Color(tint).darkened(0.18).to_html(),8,3))

static func shadow(label: Label,tint: Color,size_px := 6) -> void:
	label.add_theme_constant_override("outline_size",size_px)
	label.add_theme_color_override("font_outline_color",tint)
	label.add_theme_color_override("font_shadow_color",tint)
	label.add_theme_constant_override("shadow_offset_y",3)

var notice_motion: Tween
var available_height := 990.0
var fascia := Panel.new()
var pin := TextureRect.new()
var title := Label.new()
var subtitle := Label.new()
var close := Button.new()
var buttons := HBoxContainer.new()
var scroll := ScrollContainer.new()
var rows := VBoxContainer.new()
var feedback := Label.new()
var closing: Tween
var reduced_motion := false

static func surface(id: String,margin := 14) -> StyleBoxTexture:
	return PremiumUI.skin("../management/"+id,margin)

static func label_style(label: Label,px: int,tint: Color) -> void:
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size",px)
	label.add_theme_color_override("font_color",tint)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE

static func illustration(node: TextureRect) -> void:
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE

# Shared button textures. Inactive buttons are blue slate, pending confirmations amber.
static var action_surfaces: Dictionary[String, StyleBoxTexture] = {}

static func release_card_art() -> void:
	# Page switches reuse these. Once play resumes, keep only the textures
	# actually referenced by live controls and the separate HUD skin cache.
	action_surfaces.clear()
	for key: String in PremiumUI.skins.keys():
		if key.begins_with("../management/"):
			PremiumUI.skins.erase(key)

static func action_surface(state: String,skin_id := "market") -> StyleBoxTexture:
	var variant := "pressed" if state in ["pressed","hover_pressed"] else ("disabled" if state=="disabled" else "normal")
	var key := skin_id+variant
	if not action_surfaces.has(key):
		var asset := "tab_selected" if skin_id=="upgrade" else ("header_blue" if skin_id=="team" else "action_green")
		var box := surface(asset,20).duplicate() as StyleBoxTexture
		if variant=="disabled": box.modulate_color = Color("#3a536e")
		if variant=="pressed": box.modulate_color = Color("#c5e8fa")
		box.content_margin_left = 6
		box.content_margin_right = 6
		box.content_margin_bottom = 5
		action_surfaces[key] = box
	return action_surfaces[key]

static func action_color(b: Button,skin_id: String) -> void:
	if b.get_meta("skin","")==skin_id: return
	b.set_meta("skin",skin_id)
	for state: String in ["normal","hover","pressed","disabled","hover_pressed"]:
		b.add_theme_stylebox_override(state,action_surface(state,skin_id))
	b.add_theme_color_override("font_outline_color",Color({"team":"#12468a","market":"#145421","upgrade":"#873507","missions":"#452786"}[skin_id]))

static func action_style(b: Button) -> void:
	bind_press(b)
	b.add_theme_font_override("font",heavy_font())
	b.custom_minimum_size = Vector2(126,70)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	action_color(b,"market")
	for key: String in ["font_color","font_hover_color","font_disabled_color","font_pressed_color","font_hover_pressed_color"]:
		b.add_theme_color_override(key,Color.WHITE)
	b.add_theme_constant_override("outline_size",5)
	b.add_theme_font_size_override("font_size",22)

func build_shell(on_close: Callable) -> void:
	theme = Theme.new()
	theme.default_font = body_font()
	add_theme_stylebox_override("panel",slab("#163766","#86d8ff",37,6))
	mouse_filter = Control.MOUSE_FILTER_STOP
	size = Vector2(688,990)
	var column := VBoxContainer.new()
	add_child(column)
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.offset_left = 12
	column.offset_right = -12
	column.offset_top = 9
	column.offset_bottom = -14
	column.add_theme_constant_override("separation",10)
	column.add_child(fascia)
	fascia.custom_minimum_size.y = 162
	fascia.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	fascia.add_child(pin)
	illustration(pin)
	pin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fascia.add_child(title)
	title.position = Vector2(23,23)
	title.size = Vector2(430,68)
	letter(title,48,Color.WHITE)
	shadow(title,Color("#16294c"),9)
	fascia.add_child(subtitle)
	subtitle.position = Vector2(25,91)
	subtitle.size = Vector2(366,51)
	letter(subtitle,22,Color("#ffe586"))
	shadow(subtitle,Color("#1c2a4d"))
	fascia.add_child(close)
	close.position = Vector2(584,7)
	close.size = Vector2(76,76)
	for state: String in ["normal","hover","pressed","hover_pressed"]:
		close.add_theme_stylebox_override(state,StyleBoxEmpty.new())
	close.icon = load("res://assets/premium/management/close.png")
	close.expand_icon = true
	close.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bind_press(close)
	close.pressed.connect(on_close)
	column.add_child(buttons)
	buttons.add_theme_constant_override("separation",7)
	column.add_child(scroll)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.scroll_deadzone = 10
	scroll.follow_focus = true
	scroll.add_child(rows)
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.minimum_size_changed.connect(fit_height)
	rows.add_theme_constant_override("separation",12)
	fascia.add_child(feedback)
	letter(feedback,22,Color.WHITE)
	feedback.add_theme_stylebox_override("normal",slab("#0c675d","#9cffc8",21,4,7))
	feedback.position = Vector2(14,89)
	feedback.size = Vector2(491,58)
	feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback.hide()
	hide()

func fit_height() -> void:
	if not visible or not rows.get_child_count(): return
	var tabs_height := 76 if buttons.visible else 0
	var needed := 195.0+tabs_height+rows.get_combined_minimum_size().y
	size.y = minf(available_height,maxf(needed+5,650))


func header(color: String,heading: String,detail: String) -> void:
	pin.texture = load("res://assets/premium/counter/"+BANNERS[color]+".webp")
	title.text = heading
	title.add_theme_font_size_override("font_size",clampi(int(412.0/heavy_font().get_string_size(heading,HORIZONTAL_ALIGNMENT_LEFT,-1,48).x*48),32,48))
	subtitle.text = detail
	close.tooltip_text = tr("j_back")
	close.accessibility_name = tr("j_back")

func clear_tabs() -> void:
	for b in buttons.get_children():
		buttons.remove_child(b)
		b.queue_free()

func add_tab(caption: String,selected: bool,callback: Callable) -> void:
	var b := Button.new()
	b.add_theme_font_override("font",heavy_font())
	b.text = caption
	b.toggle_mode = true
	b.button_pressed = selected
	b.custom_minimum_size.y = 66
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.add_theme_font_size_override("font_size",22)
	for key: String in ["normal","hover","pressed","hover_pressed"]:
		var active := selected or key in ["pressed","hover_pressed"]
		b.add_theme_stylebox_override(key,surface("tab_selected",19) if active else slab("#2c538b","#102950",23,5,4))
		b.add_theme_color_override("font_"+("" if key=="normal" else key+"_")+"color",Color("#593511") if active else Color("#e2f5ff"))
	buttons.add_child(b)
	bind_press(b)
	bind_navigation(b,callback)

static func bind_navigation(b: Button, callback: Callable) -> void:
	# Let the viewport finish dispatching the touch before replacing its
	# target. Ignore an old tap if another navigation already won this frame.
	var selected := b.button_pressed
	b.pressed.connect(func() -> void:
		if not is_instance_valid(b) or not b.is_visible_in_tree() or b.is_queued_for_deletion(): return
		if b.toggle_mode: b.set_pressed_no_signal(selected)
		callback.call(), CONNECT_DEFERRED)

static func bind_press(button: Button) -> void:
	button.button_down.connect(_press_scale.bind(button,0.96))
	button.button_up.connect(_press_scale.bind(button,1.0))

static func _press_scale(button: Button,target: float) -> void:
	var node := button.get_parent()
	while node and not node is ManagementSheet:
		node=node.get_parent()
	if not node: return
	if button.has_meta("press_motion"):
		var previous: Tween=button.get_meta("press_motion")
		previous.kill()
	if (node as ManagementSheet).reduced_motion:
		button.scale=Vector2.ONE
		return
	button.pivot_offset=button.size*0.5
	var motion:=button.create_tween()
	button.set_meta("press_motion",motion)
	motion.tween_property(button,"scale",Vector2.ONE*target,0.08)

func reveal_cards() -> void:
	if reduced_motion or not rows.get_child_count(): return
	var holder: Control = rows
	if rows.get_child(0) is GridContainer: holder = rows.get_child(0)
	# Animate only the first screenful. Never offset the actual touch hit boxes.
	for i in range(mini(6,holder.get_child_count())):
		var item := holder.get_child(i) as Control
		item.modulate.a = 0.36
		var show_card := item.create_tween()
		show_card.tween_property(item,"modulate:a",1.0,0.13).set_delay(i*0.022)

func pulse(button: Button) -> void:
	if reduced_motion: return
	button.pivot_offset = button.size*0.5
	var tween := button.create_tween()
	tween.tween_property(button,"scale",Vector2.ONE,0.32).from(Vector2.ONE*0.84).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)

func begin_page() -> void:
	if closing: closing.kill()
	modulate.a = 1
	show()
	scroll.scroll_vertical = 0
	feedback.hide()

func dismiss_animated(calm: bool,finish: Callable) -> void:
	if closing and closing.is_running(): return
	if has_meta("entrance"):
		var entrance: Tween = get_meta("entrance")
		if entrance: entrance.kill()
	if calm:
		finish.call()
		return
	closing = create_tween()
	closing.tween_property(self,"modulate:a",0.0,0.10)
	closing.tween_callback(finish)

func celebrate(calm: bool) -> void:
	if notice_motion: notice_motion.kill()
	feedback.show()
	feedback.modulate.a = 1.0
	notice_motion = create_tween()
	if not calm:
		feedback.pivot_offset = feedback.size*0.5
		notice_motion.tween_property(feedback,"scale",Vector2.ONE,0.24).from(Vector2.ONE*0.85).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		feedback.scale = Vector2.ONE
	notice_motion.tween_interval(1.6)
	if not calm: notice_motion.tween_property(feedback,"modulate:a",0.0,0.16)
	notice_motion.tween_callback(feedback.hide)

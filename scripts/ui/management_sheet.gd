class_name ManagementSheet
extends Panel

const ART := "res://assets/premium/management/"
const INK := Color("#292c39")
const SECONDARY := Color("#504738")
static var bold: SystemFont

static func heavy_font() -> Font:
	if not bold:
		bold=SystemFont.new()
		bold.font_names=PackedStringArray(["Nunito","Segoe UI","Roboto","Avenir Next"])
		bold.font_weight=800
	return bold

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

# These three immutable styles serve every action in the achievement collection.
static var action_surfaces: Dictionary[String, StyleBoxTexture] = {}

static func action_surface(state: String) -> StyleBoxTexture:
	var variant := "pressed" if state in ["pressed","hover_pressed"] else ("disabled" if state=="disabled" else "normal")
	if not action_surfaces.has(variant):
		var box := surface("action_green",17).duplicate() as StyleBoxTexture
		if variant=="disabled": box.modulate_color = Color("#435861")
		if variant=="pressed": box.modulate_color = Color("#c6d3b5")
		box.content_margin_left = 8
		box.content_margin_right = 8
		action_surfaces[variant] = box
	return action_surfaces[variant]

static func action_style(b: Button) -> void:
	bind_press(b)
	b.add_theme_font_override("font",heavy_font())
	b.custom_minimum_size = Vector2(124,61)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for state: String in ["normal","hover","pressed","disabled","hover_pressed"]:
		b.add_theme_stylebox_override(state,action_surface(state))
	for key: String in ["font_color","font_hover_color","font_disabled_color","font_pressed_color"]:
		b.add_theme_color_override(key,Color("#fffbea"))
	b.add_theme_constant_override("outline_size",4)
	b.add_theme_color_override("font_outline_color",Color("#34442a"))
	b.add_theme_font_size_override("font_size",21)

func build_shell(on_close: Callable) -> void:
	add_theme_stylebox_override("panel",surface("sheet",10))
	mouse_filter = Control.MOUSE_FILTER_STOP
	size = Vector2(688,990)
	var column := VBoxContainer.new()
	add_child(column)
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.offset_left = 9
	column.offset_right = -9
	column.offset_top = 8
	column.offset_bottom = -13
	column.add_theme_constant_override("separation",8)
	column.add_child(fascia)
	fascia.custom_minimum_size.y = 114
	fascia.add_child(pin)
	illustration(pin)
	pin.position = Vector2(11,6)
	pin.size = Vector2(104,103)
	fascia.add_child(title)
	title.position = Vector2(126,8)
	title.size = Vector2(453,53)
	label_style(title,39,Color.WHITE)
	title.add_theme_font_override("font",heavy_font())
	title.add_theme_color_override("font_shadow_color",Color("#253c50"))
	title.add_theme_constant_override("shadow_offset_y",2)
	fascia.add_child(subtitle)
	subtitle.position = Vector2(128,61)
	subtitle.size = Vector2(447,44)
	label_style(subtitle,20,Color("#fff6da"))
	fascia.add_child(close)
	close.position = Vector2(585,18)
	close.size = Vector2(69,70)
	close.flat = true
	close.icon = preload("res://assets/premium/management/close.png")
	close.expand_icon = true
	close.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bind_press(close)
	close.pressed.connect(on_close)
	column.add_child(buttons)
	buttons.add_theme_constant_override("separation",8)
	column.add_child(feedback)
	label_style(feedback,18,SECONDARY)
	feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback.hide()
	column.add_child(scroll)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.scroll_deadzone = 10
	scroll.add_child(rows)
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation",8)
	hide()

func header(color: String,art: String,heading: String,detail: String) -> void:
	fascia.add_theme_stylebox_override("panel",surface("header_"+color,16))
	var emblem: String = {"blue":"team","gold":"upgrade","green":"market","purple":"missions"}.get(color,"")
	pin.texture = load("res://assets/premium/district/"+emblem+".webp" if not emblem.is_empty() and (not art.contains("art/badges/") or art.ends_with("/sales.tres")) else art)
	title.text = heading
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
	b.custom_minimum_size.y = 65
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.add_theme_font_size_override("font_size",20)
	for key: String in ["normal","hover","pressed","hover_pressed"]:
		b.add_theme_stylebox_override(key,surface("tab_selected" if selected or key in ["pressed","hover_pressed"] else "tab_normal",18))
		b.add_theme_color_override("font_"+("" if key=="normal" else key+"_")+"color",INK)
	buttons.add_child(b)
	bind_press(b)
	b.pressed.connect(callback)
	b.pressed.connect(func() -> void:
		if is_instance_valid(b) and not b.is_queued_for_deletion(): b.button_pressed = selected)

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

func begin_page() -> void:
	if closing: closing.kill()
	modulate.a = 1
	show()
	scroll.scroll_vertical = 0
	feedback.hide()

func dismiss_animated(calm: bool,finish: Callable) -> void:
	if closing and closing.is_running(): return
	if calm:
		finish.call()
		return
	closing = create_tween()
	closing.tween_property(self,"modulate:a",0.0,0.10)
	closing.tween_callback(finish)

func celebrate(calm: bool) -> void:
	feedback.show()
	if calm: return
	feedback.modulate = Color("#edaa3b")
	create_tween().tween_property(feedback,"modulate",Color.WHITE,0.36)

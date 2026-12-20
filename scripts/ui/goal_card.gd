class_name GoalCard
extends Panel

## All distances are in the safe-area sheet's 720 logical units.
const WIDTH := 506.0
const GIFT_SPACE := 116.0
const HEIGHT := 74.0
const TUTORIAL_HEIGHT := 110.0
const GAP := 9.0
const TIMER := 6.0

var portrait: TextureRect
var title: Label
var caption: Label
var fraction: Label
var gauge := ProgressBar.new()
var toggle := Button.new()
var drawer := Button.new()
var description: Label
var reward: Label
var avatar := Panel.new()
var open := false
var remaining := 0.0
var intro := false
var face := ManagementSheet.heavy_font()
var fade: Tween
var last_id := ""
var last_locale := ""
var last_count := ""

func _label(parent: Control, ink: String, pixels: int) -> Label:
	var label := Label.new()
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font",face)
	label.add_theme_font_size_override("font_size",pixels)
	label.add_theme_color_override("font_color",Color(ink))
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	parent.add_child(label)
	return label

func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	PlayHud.plate(self,"#fffbef","#ffa946",25)
	avatar.mouse_filter = MOUSE_FILTER_IGNORE
	avatar.add_theme_stylebox_override("panel",ManagementSheet.slab("#bdefff","#81c5ef",20,3))
	add_child(avatar)
	portrait = PlayHud.picture(avatar,PlayHud.Motif.GUIDE,Rect2(0,0,68,68))
	title = _label(self,"#86430b",19)
	caption = _label(self,"#193562",21)
	caption.clip_text = true # Prevent a provisional one-character wrap from growing the card.
	caption.add_theme_constant_override("line_spacing",-3)
	fraction = _label(self,"#ffffff",18)
	fraction.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fraction.add_theme_stylebox_override("normal",ManagementSheet.slab("#254c85","#193664",14,2))
	ManagementSheet.meter(gauge,"#12c393")
	gauge.mouse_filter = MOUSE_FILTER_IGNORE
	gauge.show_percentage = false
	add_child(gauge)
	for button: Button in [toggle,drawer]:
		PlayHud.quiet(button)
		button.add_theme_stylebox_override("focus",ManagementSheet.slab("#00000000","#40c6fa",23,3))
		add_child(button)
	drawer.add_theme_stylebox_override("normal",ManagementSheet.slab("#183962","#82d4fb",23,3))
	for state: String in ["hover","pressed"]:
		drawer.add_theme_stylebox_override(state,ManagementSheet.slab("#245184","#ffdb76",23,3))
	drawer.size = Vector2(WIDTH,108)
	description = _label(drawer,"#ffffff",20)
	description.clip_text = true
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.position = Vector2(17,3)
	description.size = Vector2(472,57)
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reward = _label(drawer,"#60330c",20)
	reward.add_theme_stylebox_override("normal",ManagementSheet.slab("#ffdb69","#e69730",15,2))
	reward.position = Vector2(18,61)
	reward.size = Vector2(470,37)
	reward.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	drawer.hide()
	set_process(false)

func _draw() -> void:
	var center := Vector2(size.x-24,23 if not intro else 52)
	var offset := 4 if not open else -4
	draw_polyline(PackedVector2Array([center+Vector2(-8,-offset),center+Vector2(0,offset),center+Vector2(8,-offset)]),Color("#8c470e"),4,true)

func present(id: String, first_steps: bool, gifts: bool) -> void:
	var w := WIDTH-GIFT_SPACE if gifts else WIDTH
	var locale := TranslationServer.get_locale()
	if last_locale==locale and last_id==id and last_count==fraction.text and intro==first_steps and size.x==w:
		return
	last_locale = locale
	last_id = id
	last_count = fraction.text
	intro = first_steps
	size = Vector2(w,TUTORIAL_HEIGHT if intro else HEIGHT)
	toggle.size = size
	var side := 78.0 if intro else 58.0
	avatar.position = Vector2(9,(size.y-side)*0.5)
	avatar.size = Vector2.ONE*side
	portrait.position = Vector2(-4,-8)
	portrait.size = Vector2.ONE*(side+8)
	portrait.pivot_offset = portrait.size*0.5
	var x := side+20.0
	title.visible = intro
	title.position = Vector2(x,4)
	title.size = Vector2(w-x-131,27)
	fraction.visible = not id.is_empty()
	fraction.position = Vector2(w-120,7 if intro else 36)
	fraction.size = Vector2(106,28)
	var need := face.get_string_size(fraction.text,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
	fraction.add_theme_font_size_override("font_size",clampi(floori(18*98/maxf(need,1)),14,18))
	var full := tr("collected") if id.is_empty() else tr("m_"+id)
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if intro else TextServer.AUTOWRAP_OFF
	caption.text = full if intro or id.is_empty() else tr("goal_"+id)
	var available := w-x-43
	var pixels := 19 if intro else 22
	while pixels>16:
		var measured := face.get_multiline_string_size(caption.text,HORIZONTAL_ALIGNMENT_LEFT,available,pixels) if intro else face.get_string_size(caption.text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels)
		if (measured.y<=56 if intro else measured.x<=available): break
		pixels -= 1
	caption.add_theme_font_size_override("font_size",pixels)
	caption.position = Vector2(x,32 if intro else 3)
	caption.size = Vector2(available,56 if intro else 34)
	gauge.position = Vector2(x,90 if intro else 43)
	gauge.size = Vector2(w-x-(17 if intro or id.is_empty() else 129),13)
	description.text = full
	toggle.accessibility_name = full+" "+fraction.text
	toggle.accessibility_description = tr("goal_hide" if open else "goal_show")
	drawer.accessibility_name = full+" · "+reward.text
	queue_redraw()

func expand(enabled: bool, calm := true) -> void:
	if enabled==open: return
	open = enabled
	remaining = TIMER if open else 0.0
	drawer.visible = open
	set_process(open)
	toggle.accessibility_description = tr("goal_hide" if open else "goal_show")
	if fade: fade.kill()
	drawer.modulate.a = 1.0
	if enabled and not calm:
		fade = create_tween()
		fade.tween_property(drawer,"modulate:a",1.0,0.14).from(0.4)
	queue_redraw()

func _process(delta: float) -> void:
	if drawer.button_pressed or drawer.has_focus(): return
	remaining -= delta
	if remaining<=0: expand(false)

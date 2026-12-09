class_name PremiumRoom
extends Node2D

## Maps the navigation plane to the screen. Upright art counteracts this basis at its feet.
const VIEW := Transform2D(Vector2(0.72,-0.35),Vector2(0.37,0.62),Vector2.ZERO)
const FLOOR_THEMES := {"classic":"cream","garden":"wood","luxury":"cream","neon":"stone"}
var basis := VIEW
var offset := Vector2.ZERO
var initialized := false
var finish := ""
var district := MarketDistrict.new()
var pavement := preload("res://assets/premium/floors/surface_stone.png")
var boards := preload("res://assets/premium/floors/surface_wood.png")
var ceramic: Texture2D
const DEPARTMENT_TINTS := [Color("#fbefdc"),Color("#d7ecd9"),Color("#f4dfc3"),Color("#d8e9ed"),Color("#e2dcf0")]
const TRIMS := ["#32654c","#417858","#ac6335","#366e86","#635680"]
var projected_area := Rect2()
var sections := 0
var reveal_index := -1
var reveal_progress := 1.0
var revealing: Tween
var overview := false
var magnification := 1.0
var zoom_now := 1.0
const PENUMBRA := preload("res://assets/premium/floors/penumbra.png")
var floor_labels: Array[Panel] = []
var last_overview := false
var map_pins: Array[Node2D] = []
var walkers: Array[Node2D] = []

func set_finish(id: String) -> void:
	if finish == id: return
	finish = id
	ceramic = load("res://assets/premium/floors/surface_%s.png" % FLOOR_THEMES.get(id,"cream")) as Texture2D
	queue_redraw()

func _draw() -> void:
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	if ceramic == null: return
	for i in range(sections):
		var start := DepartmentLayout.origin(i)
		draw_set_transform(start)
		var tint: Color = DEPARTMENT_TINTS[i]
		if finish == "garden": tint *= Color("#edf6e0")
		if finish == "luxury": tint *= Color("#fff2d0")
		draw_texture_rect(ceramic,Rect2(Vector2.ZERO,DepartmentLayout.CELL),true,tint)
		# An inset wood band connects receiving stations. The colored tile strip marks the tills.
		draw_texture_rect(boards,Rect2(30,82,192,390),true,Color("#f3e2c7"))
		draw_line(Vector2(227,81),Vector2(227,474),Color("#aa916c"),3,true)
		draw_line(Vector2(232,81),Vector2(232,474),Color("#ecdbc2"),3,true)
		draw_texture_rect(ceramic,Rect2(391,100,235,370),true,tint.darkened(0.06))
		draw_texture_rect(ceramic,Rect2(0,577,680,65),true,tint.darkened(0.08))
		draw_texture_rect(boards,Rect2(135,662,107,34),true)
		if i == reveal_index and reveal_progress < 1.0:
			var covered := Rect2(Vector2(0,DepartmentLayout.CELL.y*reveal_progress),DepartmentLayout.CELL*Vector2(1,1.0-reveal_progress))
			draw_texture_rect(pavement,covered,true)
			draw_line(covered.position,covered.position+Vector2(covered.size.x,0),Color("#ffc759"),7,true)
		for j in range(5):
			var place := ShopRules.queue_spot(i,j) - start
			draw_line(place+Vector2(0,-8),place+Vector2(0,8),Color("#958464"),2.0,true)
		for pane in [1,3,6]:
			draw_texture_rect(PENUMBRA,Rect2(pane*85-49,76,197,205),false,Color(1.0,0.94,0.77,0.36))

func reveal(index: int) -> void:
	if revealing: revealing.kill()
	reveal_index = index
	revealing = create_tween().set_trans(Tween.TRANS_SINE)
	revealing.tween_method(_reveal_fraction,0.0,1.0,0.47)

func _reveal_fraction(value: float) -> void:
	reveal_progress = value
	queue_redraw()

func ground_shadow(feet: Vector2, width: float, depth_size: float) -> void:
	var shadow := Sprite2D.new()
	shadow.texture = PENUMBRA
	shadow.position = feet + Vector2(6,-21)
	shadow.scale = Vector2(width,depth_size)/PENUMBRA.get_size()
	shadow.modulate = Color(0.19,0.12,0.07,0.36)
	shadow.z_as_relative = false
	shadow.z_index = -25
	add_child(shadow)

func furnish(actors: Node2D, wing := 0) -> void:
	sections = wing + 1
	projected_area = DepartmentLayout.projected_bounds(sections,VIEW)
	if wing == 0:
		add_child(district)
		district.z_index = -1
	district.rebuild(actors,sections)
	_add_map_pin(actors,wing)
	queue_redraw()

func _add_map_pin(actors: Node2D,index: int) -> void:
	var pin := Node2D.new()
	pin.visible = overview
	pin.position = DepartmentLayout.origin(index) + DepartmentLayout.CELL * 0.5
	pin.z_index = 2000
	actors.add_child(pin)
	map_pins.append(pin)
	var number := Label.new()
	number.text = str(index+1)
	number.position = Vector2(-13,-24)
	number.size = Vector2(26,24)
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number.add_theme_stylebox_override("normal",ShopTheme.box(TRIMS[index],12))
	number.add_theme_color_override("font_color",Color.WHITE)
	pin.add_child(number)

func mount(visual: Node2D, ground: Node2D, moving := false) -> void:
	visual.transform = VIEW.affine_inverse() * visual.transform
	ground.z_index = depth(ground.position)
	if moving: walkers.append(ground)

func depth(feet: Vector2) -> int:
	return 1400 + roundi((VIEW * feet).y)

func zoom_by(factor: float) -> void:
	overview = false
	magnification = clampf(magnification*factor,0.65,1.55)

func track(view: Viewport, feet: Vector2, delta: float, calm: bool) -> void:
	district.update_sensors(walkers,delta,calm)
	if overview != last_overview:
		last_overview = overview
		for pin in map_pins: pin.visible = overview
	var display := view.get_visible_rect().size
	var center := display * Vector2(0.50,0.52)
	var focus := VIEW * feet
	var zoom_target := clampf(display.x/575.0,1.0,1.65)*magnification
	# Limit drift over the exterior while keeping edge fixtures safely inside the HUD.
	var inset := (display*Vector2(0.23,0.18)/zoom_target).min(projected_area.size*0.42)
	focus = focus.clamp(projected_area.position+inset,projected_area.end-inset)
	if overview:
		focus = projected_area.get_center()
		zoom_target = minf((display.x-48.0)/projected_area.size.x,display.y*0.65/projected_area.size.y)
	var blend := 1.0 if calm or not initialized else 1.0-exp(-delta*8.0)
	zoom_now = lerpf(zoom_now,zoom_target,blend)
	var desired := center - focus*zoom_now
	offset = offset.lerp(desired,blend)
	initialized = true
	view.canvas_transform = Transform2D(VIEW.x*zoom_now,VIEW.y*zoom_now,offset)
	if overview:
		var inverse := VIEW.affine_inverse().scaled_local(Vector2.ONE/zoom_now)
		for pin in map_pins:
			pin.transform = Transform2D(inverse.x,inverse.y,pin.position)
	for label in floor_labels:
		var fixture := label.get_meta("fixture") as ShopFixture
		label.visible = not overview and (fixture.highlighted or feet.distance_squared_to(fixture.position)<215*215)
	for actor in walkers:
		if actor.visible: actor.z_index = depth(actor.position)

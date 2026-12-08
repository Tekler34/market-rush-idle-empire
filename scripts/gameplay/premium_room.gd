class_name PremiumRoom
extends Node2D

## Maps the navigation plane to the screen. Upright art counteracts this basis at its feet.
const VIEW := Transform2D(Vector2(0.72,-0.35),Vector2(0.37,0.62),Vector2.ZERO)
const FLOOR_THEMES := {"classic":"cream","garden":"wood","luxury":"cream","neon":"stone"}
var basis := VIEW
var offset := Vector2.ZERO
var initialized := false
var finish := ""
var end_props := Node2D.new()
var pavement := preload("res://assets/premium/floors/surface_stone.png")
var boards := preload("res://assets/premium/floors/surface_wood.png")
var ceramic: Texture2D
const DEPARTMENT_TINTS := [Color("#fbefdc"),Color("#d7ecd9"),Color("#f4dfc3"),Color("#d8e9ed"),Color("#e2dcf0")]
const TRIMS := ["#32654c","#417858","#ac6335","#366e86","#635680"]
var sections := 0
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
	draw_texture_rect(pavement,Rect2(-4400,-4800,12800,10300),true,Color("#c4d3cc"))
	var width := sections*680
	draw_texture_rect(pavement,Rect2(-50,36,width+100,730),true,Color("#f5e4cb"))
	draw_texture_rect(pavement,Rect2(-80,735,width+160,54),true,Color("#abb0ac"))
	draw_texture_rect(boards,Rect2(0,65,width,618),true)
	for i in range(sections):
		var x := i*680
		var tint: Color = DEPARTMENT_TINTS[i]
		if finish == "garden": tint *= Color("#edf6e0")
		if finish == "luxury": tint *= Color("#fff2d0")
		draw_texture_rect(ceramic,Rect2(x,76,680,595),true,tint)
		# An inset wood band connects receiving stations. The colored tile strip marks the tills.
		draw_texture_rect(boards,Rect2(x+30,82,192,390),true,Color("#f3e2c7"))
		draw_texture_rect(ceramic,Rect2(x,577,680,65),true,tint.darkened(0.08))
		draw_texture_rect(boards,Rect2(x+135,662,107,34),true)
		for j in range(5):
			var place := ShopRules.queue_spot(i,j)
			draw_line(place+Vector2(0,-8),place+Vector2(0,8),Color("#958464"),2.0,true)
		for pane in [1,3,6]:
			draw_texture_rect(PENUMBRA,Rect2(x+pane*85-49,76,197,205),false,Color(1.0,0.94,0.77,0.36))

func ground_shadow(feet: Vector2, width: float, depth_size: float) -> void:
	var shadow := Sprite2D.new()
	shadow.texture = PENUMBRA
	shadow.position = feet + Vector2(6,-21)
	shadow.scale = Vector2(width,depth_size)/PENUMBRA.get_size()
	shadow.modulate = Color(0.19,0.12,0.07,0.36)
	shadow.z_as_relative = false
	shadow.z_index = -25
	add_child(shadow)

func _prop(parent: Node2D, path: String, feet: Vector2, width: float, flip := false) -> void:
	var anchor := Node2D.new()
	anchor.position = feet
	parent.add_child(anchor)
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/premium/"+path+".png") as Texture2D
	sprite.centered = false
	sprite.offset = Vector2(-sprite.texture.get_width()*0.5,-sprite.texture.get_height()+4)
	sprite.flip_h = flip
	sprite.scale = Vector2.ONE * width / sprite.texture.get_width()
	anchor.add_child(sprite)
	mount(sprite, anchor)
	if width >= 30: ground_shadow(feet,width*1.3,width*0.55)

func _wall_panel(parent: Node2D, id: String, start: Vector2, span: Vector2, thickness: Vector2) -> void:
	# Sample the front and coping separately so adjacent modules share the same sill and roof line.
	var texture := load("res://assets/premium/walls/"+id+".png") as Texture2D
	var upright := VIEW.affine_inverse()*Vector2(0,-78)
	var front := PackedVector2Array([start,start+span,start+span+upright,start+upright])
	var cap := PackedVector2Array([start+upright,start+span+upright,start+span+upright+thickness,start+upright+thickness])
	var face_uv := PackedVector2Array([Vector2(0.22,0.956),Vector2(0.953,0.684),Vector2(0.953,0.113),Vector2(0.22,0.355)])
	if id == "wall_window":
		face_uv = PackedVector2Array([Vector2(0.20,0.957),Vector2(0.95,0.672),Vector2(0.95,0.111),Vector2(0.20,0.39)])
	_wall_face(parent,texture,front,face_uv)
	_wall_face(parent,texture,cap,PackedVector2Array([Vector2(0.22,0.347),Vector2(0.94,0.102),Vector2(0.81,0.04),Vector2(0.08,0.295)]))

func _wall_face(parent: Node2D, texture: Texture2D, points: PackedVector2Array, uv: PackedVector2Array) -> void:
	var face := Polygon2D.new()
	face.texture = texture
	face.polygon = points
	for i in range(uv.size()): uv[i] *= texture.get_size()
	face.uv = uv
	face.z_index = -10
	parent.add_child(face)

func furnish(actors: Node2D, wing := 0) -> void:
	var start := Vector2(wing*680,0)
	sections = wing + 1
	if wing == 0:
		actors.add_child(end_props)
		for i in range(8):
			var id := "wall_window" if i in [1,4,6] else "wall_straight"
			_wall_panel(end_props,id,Vector2(669,70+76*i),Vector2(0,76),Vector2(12,0))
	end_props.position.x = start.x
	for i in range(8):
		var id := "wall_window" if i in [1,3,6] else ("wall_vent" if i == 5 else "wall_straight")
		_wall_panel(actors,id,start+Vector2(i*85,70),Vector2(85,0),Vector2(0,-12))
	_prop(actors,"decorations/porch_light",start+Vector2(160,48),17)
	_prop(actors,"decorations/porch_light",start+Vector2(492,48),17)
	_department_sign(actors,wing,start+Vector2(327,68))
	_prop(actors,"decorations/door_loading",start+Vector2(87,66),67)
	_prop(actors,"delivery/cartons_stacked",start+Vector2(166,83),42)
	_prop(actors,"decorations/basket_hand",start+Vector2(121,665),33)
	_prop(actors,"decorations/cart_shopping",start+Vector2(72,655),50)
	_prop(actors,"decorations/planter_flowers",start+Vector2(263,710),47)
	_prop(actors,"decorations/flag_market",start+Vector2(123,713),34)
	_prop(actors,"decorations/tree_round",start+Vector2(-9,760),77)
	_prop(actors,"decorations/lamp_street",start+Vector2(441,743),30)
	if wing == 0:
		_prop(actors,"decorations/storefront_market_rush",start+Vector2(183,746),142)
		_prop(actors,"decorations/window_awning",start+Vector2(45,714),63)
		_prop(actors,"decorations/sign_discount",start+Vector2(281,730),36)
		_prop(actors,"decorations/plant_hanging",start+Vector2(225,70),30)
		_prop(actors,"decorations/bench_wood",start+Vector2(390,709),77)
		_prop(actors,"decorations/plant_broadleaf",start+Vector2(24,473),44)
	else:
		_prop(actors,"walls/door_glass_double",start+Vector2(186,718),87)
		_prop(actors,"decorations/bench_wood",start+Vector2(401,714),77)
	match wing:
		1:
			_prop(actors,"decorations/sign_produce",start+Vector2(263,96),34)
			_prop(actors,"decorations/planter_flowers",start+Vector2(581,78),53)
		2:
			_prop(actors,"decorations/bin_sort_green",start+Vector2(42,91),25)
			_prop(actors,"decorations/bin_sort_yellow",start+Vector2(79,91),25)
			_prop(actors,"delivery/pallet_loaded",start+Vector2(218,77),51)
		3:
			_prop(actors,"decorations/air_conditioner",start+Vector2(579,68),49)
			_prop(actors,"decorations/plant_small_palm",start+Vector2(258,88),38)
		4:
			_prop(actors,"decorations/air_conditioner",start+Vector2(581,65),51)
			_prop(actors,"decorations/barrier_rope",start+Vector2(510,659),74)
			_prop(actors,"decorations/bollard_safety",start+Vector2(69,90),17)
	queue_redraw()

func _department_sign(actors: Node2D, index: int, feet: Vector2) -> void:
	var anchor := Node2D.new()
	anchor.position = feet
	actors.add_child(anchor)
	var frame := Node2D.new()
	anchor.add_child(frame)
	mount(frame,anchor)
	var label := Label.new()
	label.position = Vector2(-93,-84)
	label.size = Vector2(186,37)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_stylebox_override("normal",ShopTheme.box(TRIMS[index],8))
	label.add_theme_color_override("font_color",Color("#fff9df"))
	label.add_theme_font_size_override("font_size",17)
	label.text = "dept_%d" % index
	frame.add_child(label)

	var pin := Node2D.new()
	pin.visible = overview
	pin.position = feet + Vector2(0,280)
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
	if overview != last_overview:
		last_overview = overview
		for label in floor_labels: label.visible = not overview
		for pin in map_pins: pin.visible = overview
	var width := 680.0*sections
	var focus := Vector2(clampf(feet.x,330,width-330),365).lerp(feet,0.25)
	var zoom_target := (1.0 - 0.035*(sections-1))*magnification
	var center := Vector2(335,401)
	if overview:
		focus = Vector2(width/2,345)
		zoom_target = minf(635.0/(width*VIEW.x.x+740*VIEW.y.x),680.0/(width*absf(VIEW.x.y)+740*VIEW.y.y+100))
		center = Vector2(340,389)
	var blend := 1.0 if calm or not initialized else 1.0-exp(-delta*8.0)
	zoom_now = lerpf(zoom_now,zoom_target,blend)
	var desired := center - (VIEW*focus)*zoom_now
	offset = offset.lerp(desired,blend)
	initialized = true
	view.canvas_transform = Transform2D(VIEW.x*zoom_now,VIEW.y*zoom_now,offset)
	if overview:
		var inverse := VIEW.affine_inverse().scaled_local(Vector2.ONE/zoom_now)
		for pin in map_pins:
			pin.transform = Transform2D(inverse.x,inverse.y,pin.position)
	for actor in walkers:
		if actor.visible: actor.z_index = depth(actor.position)

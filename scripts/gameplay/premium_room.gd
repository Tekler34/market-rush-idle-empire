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
var mounted: Array[Node2D] = []
var mounts: Array[Transform2D] = []
var depth_nodes: Array[Node2D] = []
var walkers: Array[Node2D] = []

func set_finish(id: String) -> void:
	if finish == id: return
	finish = id
	ceramic = load("res://assets/premium/floors/surface_%s.png" % FLOOR_THEMES.get(id,"cream")) as Texture2D
	queue_redraw()

func _draw() -> void:
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	if ceramic == null: return
	# Pixel-aligned texture repeats share an edge. The exterior terminates at the wing seam.
	draw_texture_rect(pavement,Rect2(-1500,-1500,5600,4000),true,Color("#d0d8d3"))
	draw_texture_rect(boards,Rect2(0,65,680,618),true)
	var tone := Color.WHITE
	if finish == "garden": tone = Color("#ecf5dd")
	if finish == "luxury": tone = Color("#ffedc8")
	draw_texture_rect(ceramic,Rect2(12,76,656,595),true,tone)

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

func furnish(actors: Node2D) -> void:
	# Only perimeter props. Stocked promotional fixtures stay outside the active shelf lanes.
	actors.add_child(end_props)
	for i in range(7):
		var panel := "wall_window" if i in [1,3,5] else ("wall_vent" if i == 4 else "wall_straight")
		_wall_panel(actors, panel, Vector2(i*95,70), Vector2(95,0), Vector2(0,-12))
	for i in range(8):
		var panel := "wall_window" if i in [1,4,6] else "wall_straight"
		_wall_panel(end_props,panel,Vector2(665,70+76*i),Vector2(0,76),Vector2(12,0))
	_prop(actors,"decorations/plant_hanging",Vector2(45,100),33)
	_prop(actors,"decorations/plant_broadleaf",Vector2(65,605),49)
	_prop(actors,"decorations/cart_shopping",Vector2(65,649),55)
	_prop(actors,"decorations/basket_hand",Vector2(104,657),38)
	_prop(actors,"decorations/planter_flowers",Vector2(411,104),41)
	_prop(actors,"walls/door_glass_double",Vector2(185,714),98)
	_prop(actors,"decorations/window_awning",Vector2(84,712),85)
	_prop(actors,"decorations/planter_flowers",Vector2(123,726),44)
	_prop(actors,"decorations/bollard_safety",Vector2(241,731),19)
	_prop(actors,"decorations/flag_market",Vector2(101,741),42)
	_prop(actors,"decorations/tree_round",Vector2(-23,745),88)
	_prop(actors,"decorations/bench_wood",Vector2(12,831),106)
	_prop(actors,"decorations/planter_flowers",Vector2(320,738),67)
	_prop(actors,"decorations/sign_discount",Vector2(279,728),44)
	_prop(actors,"decorations/lamp_street",Vector2(442,755),37)
	_prop(actors,"decorations/plant_small_palm",Vector2(607,655),40)
	_prop(actors,"decorations/door_loading",Vector2(120,-57),115)
	_prop(actors,"delivery/pallet_loaded",Vector2(53,-65),68)
	_prop(actors,"decorations/tree_round",Vector2(-46,240),85)
	_prop(actors,"refrigerators/freezer_chest_blue",Vector2(605,112),73)
	_prop(actors,"shelves/shelf_produce",Vector2(300,106),60)

func mount(visual: Node2D, ground: Node2D, moving := false) -> void:
	mounted.append(visual)
	mounts.append(visual.transform)
	depth_nodes.append(ground)
	if moving: walkers.append(ground)
	visual.transform = basis.affine_inverse() * mounts.back()
	ground.z_index = depth(ground.position)

func depth(feet: Vector2) -> int:
	return 800 + roundi((basis * feet).y)

func track(view: Viewport, feet: Vector2, scroll_x: float, delta: float, calm: bool, wings: int) -> void:
	# Returning to the existing wing uses its original orthographic framing.
	end_props.visible = wings == 1
	var mix_amount := smoothstep(555.0,837.0,feet.x) if wings > 1 else 0.0
	var next := Transform2D(VIEW.x.lerp(Vector2.RIGHT,mix_amount),VIEW.y.lerp(Vector2.DOWN,mix_amount),Vector2.ZERO)
	if not basis.is_equal_approx(next):
		basis = next
		var inverse := basis.affine_inverse()
		for i in range(mounted.size()):
			mounted[i].transform = inverse * mounts[i]
			depth_nodes[i].z_index = depth(depth_nodes[i].position)
	var focus := Vector2(340,365).lerp(feet.clamp(Vector2(75,135),Vector2(700,655)),0.25)
	var framed := Vector2(335,401) - VIEW * focus
	var desired := framed.lerp(Vector2(-scroll_x,0),mix_amount)
	offset = desired if calm or not initialized else offset.lerp(desired,1.0-exp(-delta*8))
	initialized = true
	view.canvas_transform = Transform2D(basis.x,basis.y,offset)
	for actor in walkers:
		actor.z_index = depth(actor.position)

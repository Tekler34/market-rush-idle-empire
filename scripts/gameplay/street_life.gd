class_name StreetLife
extends Node2D

## Decorative traffic on the ring roads. No ShopWorld actors, collision or random draws.
## Ground is projected once. Vehicles and passers-by draw upright, like the store cast.
const ROAD_ART := "res://assets/premium/district/traffic.png"
const WEST := -251.0
const SOUTH := DepartmentLayout.CELL.y+418
const PERIOD := 9.0
const SIDE := 192
const SIZES := [112.0,127.0,98.0,111.0]
const HEADS := [
	Vector2(0.075,0.60),Vector2(0.32,0.74),
	Vector2(0.049,0.64),Vector2(0.35,0.80),
	Vector2(0.54,0.91),Vector2(0.80,0.78),
	Vector2(0.467,0.82),Vector2(0.924,0.63)]
const PATHS := [
	"res://assets/premium/district/walk_regular.png",
	"res://assets/premium/district/walk_bargain.png"]
const STRIDE := [1,2,3,2]
class Walker extends Node2D:
	var frames: Texture2D
	var feet := Vector2.ZERO
	var frame := -1
	var row := -1
	var dormant := 0.0

	func retire(delta: float) -> void:
		hide()
		if not frames: return
		dormant += delta
		if dormant >= 2.0:
			frames = null
			queue_redraw()

	func _draw() -> void:
		if not frames: return
		draw_texture_rect(PremiumRoom.penumbra,Rect2(-18,-9,37,14),false,Color(0.13,0.10,0.19,0.55))
		draw_texture_rect_region(frames,Rect2(-20.4,-51.14,40.8,54.4),Rect2(frame*96,row*128,96,128))

var north: float
var east: float
var routes: Array[Walker] = []
var positions := PackedVector2Array()
var vehicles := PackedInt32Array()
var fleet: Texture2D
var falloff: Texture2D
var night := 0.0
var car_count := 0
var resting := 0.0
var interval := 0.0

func configure(count: int, dock: Vector2, light: Texture2D) -> void:
	north = dock.y-506
	east = DepartmentLayout.bounds(count).end.x+770
	falloff = light
	if not routes.is_empty(): return
	transform = PremiumRoom.VIEW.affine_inverse()
	z_index = -43
	# Up to four instances of each lane fit in the longest supported portrait view.
	positions.resize(32)
	vehicles.resize(32)
	for i in 3:
		var person := Walker.new()
		person.z_as_relative = false
		add_child(person)
		routes.append(person)
		person.hide()

func trim() -> void:
	for person in routes:
		if not person.visible: person.retire(3.0)
	if car_count == 0:
		fleet = null
		queue_redraw()

func clear_motion() -> void:
	for person in routes: person.retire(3.0)
	car_count = 0
	if fleet: trim()
	interval = 0.0

func update_view(view: Viewport, seconds: float, delta: float, low: bool, light: float) -> void:
	interval += delta
	if delta>0 and interval < (0.0332 if low else 0.0165): return
	var step := interval
	interval = 0.0
	var camera := view.canvas_transform
	var scale := camera.x.length()/PremiumRoom.VIEW.x.length()
	var region := Rect2(-camera.origin/scale,view.get_visible_rect().size/scale)
	var old_count := car_count
	car_count = 0
	night = light
	var padding := region.grow(114)
	var road := PremiumRoom.VIEW.affine_inverse()*padding
	# Opposing lanes cross each junction on the same nine-second schedule.
	# Horizontal traffic clears before the north/south phase reaches either junction.
	_lane(padding,road,seconds,0,north-46)
	_lane(padding,road,seconds,1,north+46)
	_lane(padding,road,seconds,0,SOUTH-57)
	_lane(padding,road,seconds,1,SOUTH+57)
	_lane(padding,road,seconds,2,WEST-39)
	_lane(padding,road,seconds,3,WEST+42)
	_lane(padding,road,seconds,2,east-50)
	_lane(padding,road,seconds,3,east+50)
	if car_count>0:
		resting = 0
		if not fleet: fleet = load(ROAD_ART)
	elif fleet:
		resting += step
		if resting>=2.0: trim()
	if car_count>0 or old_count>0: queue_redraw()
	_walk(0,Vector2(-43,north+558),Vector2(-43,DepartmentLayout.CELL.y-43),seconds+6.4,step,region)
	_walk(1,Vector2(277,north+268),Vector2(703,north+268),seconds+1.7,step,region)
	_walk(2,Vector2(-100,SOUTH+160),Vector2(east-164,SOUTH+160),seconds+3.8,step,region)

func _walk(index: int, start: Vector2, end: Vector2, time: float, dt: float, visible_area: Rect2) -> void:
	var person := routes[index]
	var length := start.distance_to(end)
	var distance := fposmod(time*(69+index*4),2.0*(length+65))
	var going_back := distance>=length+65
	var travel := distance-length-65 if going_back else distance
	var t := minf(1,travel/length)
	person.feet = start.lerp(end,1.0-t if going_back else t)
	var point := PremiumRoom.VIEW*person.feet
	if not visible_area.grow(55).has_point(point):
		person.retire(dt)
		return
	person.dormant = 0.0
	var frame := 0 if t>=1.0 else int(STRIDE[floori(travel/11.0)%4])
	var row := int(going_back)
	if not person.frames:
		person.frames = load(PATHS[mini(index,1)])
		person.queue_redraw()
	if person.frame!=frame or person.row!=row:
		person.frame = frame
		person.row = row
		person.queue_redraw()
	person.position = point
	person.z_index = 1400+roundi(point.y)
	person.show()

func _lane(screen: Rect2, boundary: Rect2, seconds: float, kind: int, lateral: float) -> void:
	var along_x := kind<2
	var axis := 0 if along_x else 1
	if lateral<boundary.position[1-axis] or lateral>boundary.end[1-axis]: return
	var origin := WEST if along_x else north
	var span := east-WEST if along_x else SOUTH-north
	var sign_dir := 1.0 if (kind==1 or kind==2) else -1.0
	var cross_time := (1.0 if along_x else 5.5)+float(kind%2)*0.68
	var lead := origin + fposmod((seconds-cross_time)*sign_dir,PERIOD)/PERIOD*span
	var cursor := lead + ceilf((boundary.position[axis]-lead)/span)*span
	while cursor<=boundary.end[axis] and car_count<positions.size():
		var at := Vector2(cursor,lateral) if along_x else Vector2(lateral,cursor)
		var point := PremiumRoom.VIEW*at
		if screen.has_point(point):
			positions[car_count] = point
			vehicles[car_count] = kind
			car_count += 1
		cursor += span

func _draw() -> void:
	if not fleet: return
	var paint := Color.WHITE.lerp(Color("#c9d6ff"),night)
	for i in car_count:
		var kind := vehicles[i]
		var side: float = SIZES[kind]
		var foot := positions[i]
		var rect := Rect2(foot-Vector2(0.5,0.65)*side,Vector2.ONE*side)
		draw_texture_rect(PremiumRoom.penumbra,Rect2(foot-Vector2(0.56,0.35)*side,Vector2(1.13,0.77)*side),false,Color(0.08,0.06,0.12,0.72))
		if night>0.01:
			var direction := PremiumRoom.VIEW.x if kind<2 else PremiumRoom.VIEW.y
			if kind==0 or kind==3: direction = -direction
			draw_texture_rect(falloff,Rect2(foot+direction*side*0.91-Vector2(58,40),Vector2(116,80)),false,Color(1,1,0.86,night*0.46))
		draw_texture_rect_region(fleet,rect,Rect2(kind%2*SIDE,floori(kind/2.0)*SIDE,SIDE,SIDE),paint)
		if night>0.01:
			var tint := Color(1,0.24,0.09,night) if kind%2==1 else Color(1,1,0.91,night)
			for j in 2:
				var dot: Vector2 = rect.position+HEADS[kind*2+j]*side
				draw_texture_rect(falloff,Rect2(dot-Vector2(13,13),Vector2(26,26)),false,tint)

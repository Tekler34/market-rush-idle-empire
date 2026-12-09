class_name MarketDistrict
extends Node2D

const ROAD := preload("res://assets/premium/environment/asphalt.png")
const PAVERS := preload("res://assets/premium/environment/pavers.png")
const GRASS := preload("res://assets/premium/environment/lawn.png")
const MARK := Color("#f6e7bd")
var count := 0
var outside := Node2D.new()
var placements: Array[Vector2] = []
var bays: Array[MarketFacadeBay] = []
var beds: Array[Rect2] = []
var entry: MarketFacadeBay
var dock: Vector2
var sensor_time := 0.0

func rebuild(actors: Node2D, sections: int) -> void:
	count = sections
	if outside.get_parent() == null: actors.add_child(outside)
	for child in outside.get_children():
		outside.remove_child(child)
		child.queue_free()
	bays.clear()
	placements.clear()
	beds.clear()
	for index in range(count):
		var p := DepartmentLayout.origin(index)
		for side: Vector2i in [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]:
			if DepartmentLayout.adjacent(index,side,count): continue
			var along := Vector2.RIGHT if side.y != 0 else Vector2.DOWN
			var start := p
			if side == Vector2i.DOWN: start.y += DepartmentLayout.CELL.y
			if side == Vector2i.RIGHT: start.x += DepartmentLayout.CELL.x
			var length := DepartmentLayout.CELL.x if side.y != 0 else DepartmentLayout.CELL.y
			var cuts := PackedFloat32Array([0,length*0.25,length*0.5,length*0.75,length])
			if side == Vector2i.DOWN and index == 0: cuts = PackedFloat32Array([0,109,265,407,545,680])
			for i in range(cuts.size()-1):
				var kind := "shopfront" if side==Vector2i.DOWN else "bay"
				if index==0 and side==Vector2i.DOWN and i==1: kind="entry"
				if index==(2 if count>=3 else 0) and side==Vector2i.UP and i==0: kind="dock"
				var bay := MarketFacadeBay.new()
				outside.add_child(bay)
				bay.build(start+along*cuts[i],start+along*cuts[i+1],kind,side==Vector2i.DOWN or side==Vector2i.LEFT,index if side==Vector2i.UP and i==2 else -1)
				bays.append(bay)
				if kind=="entry": entry=bay
				if kind=="dock": dock=start+along*85
			if side==Vector2i.DOWN:
				_prop("decorations/planter_flowers",start+Vector2(29,48),34)
				_prop("decorations/bench_wood",start+Vector2(443,52),63)
				_prop("decorations/lamp_street",start+Vector2(596,66),24)
			if side==Vector2i.DOWN:
				beds.append(Rect2(start+Vector2(497,84),Vector2(152,52)))
				_prop("decorations/tree_round",start+Vector2(615,121),85)
				_prop("decorations/planter_flowers",start+Vector2(549,116),52)
			if side==Vector2i.LEFT:
				beds.append(Rect2(start+Vector2(-147,90),Vector2(79,577)))
				for y in [119,225,313,411,509,617]:
					_prop("decorations/shrub_tall",start+Vector2(-116,y),30)
				for y in [250,454]:
					_prop("decorations/planter_flowers",start+Vector2(-89,y),39)
				_prop("decorations/tree_round",start+Vector2(-114,185),85)
				_prop("decorations/planter_flowers",start+Vector2(-89,204),38)
				_prop("decorations/tree_round",start+Vector2(-114,617),78)
	# Opposite the public curb, planted islands frame the parking court.
	for x in [-145,690]:
		beds.append(Rect2(x-44,972,83,147))
		_prop("decorations/tree_round",Vector2(x,1039),81)
		_prop("decorations/plant_broadleaf",Vector2(x+8,1097),38)
	for x in [130,390,650]:
		_prop("decorations/tree_round",dock+Vector2(x,-273),86)
		_prop("decorations/shrub_tall",dock+Vector2(x-36,-260),35)
	_prop("environment/blue_car",Vector2(26,1079),109)
	_prop("environment/yellow_car",Vector2(490,1080),101)
	_prop("environment/delivery_truck",dock+Vector2(0,-107),162)
	_prop("delivery/pallet_loaded",dock+Vector2(137,-44),55)
	_prop("delivery/cartons_stacked",dock+Vector2(190,-42),46)
	for x in [317,342,367]: _prop("decorations/cart_shopping",Vector2(x,870),41)
	for x in [82,284]: _prop("decorations/bollard_safety",Vector2(x,892),14)
	queue_redraw()

func _prop(id: String, feet: Vector2, width: float) -> void:
	var index := DepartmentLayout.department(feet)
	if index>=0 and index<count: return
	placements.append(feet)
	var sprite := Sprite2D.new()
	var ext := ".tres" if id.begins_with("environment/") else ".png"
	sprite.texture = load("res://assets/premium/"+id+ext)
	sprite.centered = false
	sprite.offset = Vector2(-sprite.texture.get_width()*0.5,-sprite.texture.get_height())
	var inverse := PremiumRoom.VIEW.affine_inverse().scaled_local(Vector2.ONE*width/sprite.texture.get_width())
	sprite.transform = Transform2D(inverse.x,inverse.y,feet)
	if width >= 40:
		var shadow := Sprite2D.new()
		shadow.texture = PremiumRoom.PENUMBRA
		shadow.position = feet + Vector2(5,-10)
		shadow.scale = Vector2(width*1.18,width*0.52)/shadow.texture.get_size()
		shadow.modulate = Color(0.14,0.16,0.11,0.38)
		shadow.z_index = -20
		outside.add_child(shadow)
	sprite.z_index = 1400+roundi((PremiumRoom.VIEW*feet).y)
	outside.add_child(sprite)

func update_sensors(walkers: Array[Node2D],delta: float,calm: bool) -> void:
	sensor_time += delta
	if sensor_time < 0.055 and not calm: return
	for bay in bays: bay.update_view(walkers,calm,sensor_time)
	sensor_time = 0.0

func _draw() -> void:
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	draw_texture_rect(GRASS,Rect2(-4500,-4800,12800,10300),true)
	var front := DepartmentLayout.bounds(count).end.x if count>0 else 680.0
	draw_texture_rect(ROAD,Rect2(-4800,1120,14500,242),true)
	draw_texture_rect(ROAD,Rect2(-330,-3000,163,4500),true)
	draw_texture_rect(ROAD,Rect2(-255,901,front+330,279),true)
	draw_texture_rect(ROAD,Rect2(-250,dock.y-224,dock.x+580,225),true)
	for i in range(-26,50):
		draw_line(Vector2(i*148,1242),Vector2(i*148+70,1242),MARK,4,true)
	for i in range(count):
		var r := Rect2(DepartmentLayout.origin(i),DepartmentLayout.CELL)
		draw_texture_rect(PAVERS,r.grow(78),true)
		for side: Vector2i in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			if DepartmentLayout.adjacent(i,side,count): continue
			var normal := Vector2(side)
			var mid := r.get_center()+normal*(r.size*0.5+Vector2.ONE*77)
			var half := Vector2(0,r.size.y*0.5) if side.x!=0 else Vector2(r.size.x*0.5,0)
			draw_line(mid-half,mid+half,Color("#b0a292"),6,true)
			draw_line(mid-half-normal*3,mid+half-normal*3,Color("#f1e4ce"),3,true)
	for i in range(-1,ceili(front/114.0)):
		var x := i*114.0
		if x>100 and x<265: continue
		draw_line(Vector2(x,920),Vector2(x,1100),MARK,3,true)
		draw_line(Vector2(x-35,932),Vector2(x-8,932),Color("#d9b36c"),7,true)
	for bed in beds:
		draw_texture_rect(PAVERS,bed.grow(6),true)
		draw_texture_rect(GRASS,bed,true,Color("#b5cd94"))
	for y in range(912,1158,31):
		draw_rect(Rect2(138,y,99,15),MARK)
	# Cart-corral rails and the clear transfer aisle are attached to the forecourt.
	for y in [846,885]:
		draw_line(Vector2(298,y),Vector2(392,y),Color("#657977"),5,true)
		draw_line(Vector2(298,y-2),Vector2(392,y-2),Color("#c4d2ca"),2,true)
	draw_line(Vector2(392,846),Vector2(392,885),Color("#657977"),4,true)
	for i in range(7):
		var y := 926+i*23
		draw_line(Vector2(259,y),Vector2(285,y-12),MARK,3,true)
	for j in range(5):
		var at := dock+Vector2(207+j*18,-87)
		draw_line(at,at+Vector2(15,-38),Color("#e4be63"),5,true)

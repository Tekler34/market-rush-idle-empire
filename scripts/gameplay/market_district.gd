class_name MarketDistrict
extends Node2D

var road_tile: Texture2D = load("res://assets/premium/environment/asphalt.png")
var pavers_tile: Texture2D = load("res://assets/premium/environment/pavers.png")
var grass_tile: Texture2D = load("res://assets/premium/environment/lawn.png")
const MARK := Color("#f6e7bd")
# Keep three extra intervals beyond the visible ground. Godot culls a CanvasItem
# as a whole, so the grass spanning the district otherwise keeps every dash live.
const DASH_SPACING := 148
const ROAD_MARGIN := 3.0 * DASH_SPACING
var road_region := Rect2()
var count := 0
var layout := ShopLayout.new()
var outside := Node2D.new()
var placements: Array[Vector2] = []
var bays: Array[MarketFacadeBay] = []
var beds: Array[Rect2] = []
var entry: MarketFacadeBay
var loading_bay: MarketFacadeBay
var receiving := false
var trees: Array[Sprite2D] = []
var tree_scale := PackedFloat32Array()
var breeze := 0.0
var wind_time := 0.0
var dock: Vector2
var sensor_time := 0.0
var evening := false
var lights := Node2D.new()
var glow: GradientTexture2D
## A four-minute day follows cumulative open-store play time. All values are cosmetic.
const DAY := float(TradeDay.LENGTH)
const TIMES := [0.0,45.0,97.0,132.0,158.0,181.0,209.0,228.0,240.0]
const GROUND := [
	Color("#ffecd3"),Color.WHITE,Color.WHITE,Color("#ffbb8e"),Color("#8470a7"),
	Color("#495893"),Color("#495893"),Color("#c995a4"),Color("#ffecd3")]
const SHOP := [
	Color("#fff4e6"),Color.WHITE,Color.WHITE,Color("#ffddba"),Color("#edc7c6"),
	Color("#bdc9ed"),Color("#bdc9ed"),Color("#ead8e6"),Color("#fff4e6")]
const LAMPS := [0.0,0.0,0.0,0.15,0.87,1.0,1.0,0.45,0.0]
var night := 0.0
var discount := 0.0
var blackout := false
var seconds := 0.0
var sky_age := 0.0
var traffic := StreetLife.new()
var features := Node2D.new()
var reflected := Node2D.new()
var wall_lights := Node2D.new()
var sun := Node2D.new()
var fixtures: Array[ShopFixture] = []
var ambient := Color.WHITE
var cast := Vector2.ZERO
var daylight := 0.0
var steady := false
var beam_texture: Texture2D
var pane_count := 0
var bulbs: Array[Sprite2D] = []

func attach_fixture(fixture: ShopFixture) -> void:
	fixtures.append(fixture)
	fixture.illuminate(ambient,cast,night,daylight,blackout)

func set_evening(enabled: bool, calm: bool) -> void:
	evening = enabled
	if calm:
		discount = float(evening)
		_light_at(seconds)

func advance(view: Viewport, play: float, delta: float, calm: bool, low: bool) -> void:
	seconds = fposmod(play,DAY)
	_sway(view,delta,calm,low)
	if loading_bay: loading_bay.set_loading(receiving,calm,delta)
	steady = calm
	sky_age += delta
	if sky_age>=0.10 or delta==0:
		discount = move_toward(discount,float(evening),sky_age*1.45) if not calm and delta>0 else float(evening)
		_light_at(seconds)
		sky_age = 0.0
	if calm:
		if traffic.visible:
			traffic.clear_motion()
			traffic.hide()
		return
	traffic.show()
	traffic.update_view(view,play,delta,low,night)

func _sway(view: Viewport, delta: float, calm: bool, low: bool) -> void:
	if calm and breeze==0: return
	wind_time += delta
	if not calm and wind_time<(0.10 if low else 0.05): return
	breeze = 0.0 if calm else fposmod(breeze+wind_time,TAU*2)
	wind_time = 0.0
	var area := view.canvas_transform.affine_inverse()*view.get_visible_rect().grow(180)
	for i in trees.size():
		var tree := trees[i]
		if not calm and not area.has_point(tree.position): continue
		var phase := tree.position.x*0.011+tree.position.y*0.009
		var angle := 0.0 if calm else 0.018*sin(breeze*1.5+phase)+0.006*sin(breeze*3-phase)
		# Rotate in screen space about the trunk, keeping the contact shadow fixed.
		var size := tree_scale[i]
		var basis := PremiumRoom.VIEW.affine_inverse()*Transform2D(angle,Vector2.ZERO)
		tree.transform = Transform2D(basis.x*size,basis.y*size,tree.position)

func _light_at(time: float) -> void:
	var i := 0
	while i<TIMES.size()-2 and time>TIMES[i+1]: i+=1
	var mix := smoothstep(TIMES[i],TIMES[i+1],time)
	night = lerpf(lerpf(LAMPS[i],LAMPS[i+1],mix),1.0,discount)
	var light := (GROUND[i] as Color).lerp(GROUND[i+1],mix).lerp(GROUND[5],discount)
	var floor_tint := (SHOP[i] as Color).lerp(SHOP[i+1],mix).lerp(SHOP[5],discount)
	self_modulate = light
	features.modulate = Color.WHITE.lerp(light,0.77)
	for bay in bays:
		bay.self_modulate = Color.WHITE.lerp(light,0.37 if bay.near_side else 0.52)
	traffic.modulate = Color.WHITE.lerp(light,0.22)
	ambient = floor_tint*Color("#abb4c6") if blackout else floor_tint
	get_parent().self_modulate = ambient
	lights.modulate.a = night
	wall_lights.modulate.a = 0.0 if blackout else night
	reflected.modulate.a = 0.0 if blackout else night
	var sunset := smoothstep(78.0,132.0,time)*(1.0-smoothstep(181.0,228.0,time))
	var morning := 1.0-smoothstep(0,57,time)+smoothstep(210,240,time)
	var low_sun := maxf(sunset,morning)
	daylight = (1.0-night)*(0.58+0.42*low_sun)
	sun.modulate = Color("#fffce2").lerp(Color("#fff1ad"),sunset)
	sun.modulate.a = daylight
	cast = Vector2(-8,10) if steady else Vector2(-9-18*morning,8+20*sunset+6*morning)*daylight
	for bulb in bulbs:
		bulb.get_parent().self_modulate = Color("#6b6b83") if blackout else Color.WHITE
		bulb.visible = wall_lights.modulate.a>0.01
		bulb.modulate.a = wall_lights.modulate.a
	for fixture in fixtures:
		fixture.illuminate(ambient,cast,night,daylight,blackout)
	sun.visible = sun.modulate.a>0.01
	lights.visible = night>0.01
	reflected.visible = reflected.modulate.a>0.01
	wall_lights.visible = wall_lights.modulate.a>0.01

func hang(lamp: Sprite2D) -> void:
	_ensure_glow()
	var bulb := Sprite2D.new()
	bulbs.append(bulb)
	bulb.texture = glow
	bulb.position.y = 47
	bulb.scale = Vector2(1.65,1.25)
	bulb.modulate.a = wall_lights.modulate.a
	bulb.visible = bulb.modulate.a>0.01
	lamp.add_child(bulb)

static func _beam_mask() -> Texture2D:
	# One 4 KiB luminance/alpha ramp per store. The two edges diffuse as
	# light travels away from the sill. Only runs after entering gameplay.
	var ramp := Image.create(32,64,false,Image.FORMAT_LA8)
	for y in range(64):
		var t := y/63.0
		var fade := (1.0-smoothstep(0.02,1.0,t))*smoothstep(0,0.08,t)
		for x in range(32):
			var edge := minf(x,31-x)/31.0
			ramp.set_pixel(x,y,Color(1,1,1,0.48*fade*smoothstep(0,0.075+0.32*t,edge)))
	return ImageTexture.create_from_image(ramp)

func _sunlight() -> void:
	# The two panes occupy source x=34..72 and 80..120 on the 160 px wall.
	# Trace only actual outside windows. End the rays before the opposite wall.
	if not beam_texture: beam_texture = _beam_mask()
	pane_count = 0
	for bay in bays:
		if bay.near_side or bay.kind=="dock": continue
		var edge := bay.ground_end-bay.ground_start
		var side := edge.y>0
		var ray := Vector2(-362,103) if side else Vector2(-134,376)
		for fraction: float in [0.215,0.505]:
			var a := bay.ground_start+edge*fraction
			var b := a+edge*0.243
			var reach := ray
			if side:
				reach.y = minf(reach.y,DepartmentLayout.CELL.y-fposmod(b.y,DepartmentLayout.CELL.y)-4)
			else:
				reach.x = maxf(reach.x,-fposmod(a.x,DepartmentLayout.CELL.x)+4)
			sun.draw_set_transform_matrix(Transform2D(b-a,reach,a))
			sun.draw_texture_rect(beam_texture,Rect2(0,0,1,1),false)
			pane_count += 1

func _pools() -> void:
	for wing in count:
		var start := DepartmentLayout.origin(wing)
		if not DepartmentLayout.adjacent(wing,Vector2i.UP,count):
			reflected.draw_texture_rect(glow,Rect2(start+Vector2(88,-12),Vector2(345,298)),false,Color(1,0.90,0.77,0.58))
			for offset in [156,606]:
				reflected.draw_texture_rect(glow,Rect2(start+Vector2(offset-145,-475),Vector2(290,285)),false,Color(1,0.78,0.44,0.65))
		var lane := layout.head(wing)
		reflected.draw_texture_rect(glow,Rect2(lane-Vector2(176,202),Vector2(340,290)),false,Color(1,0.97,0.80,0.5))
	for x in range(0,mini(2,count)):
		var root := DepartmentLayout.origin(x)+Vector2(0,DepartmentLayout.CELL.y)
		reflected.draw_texture_rect(glow,Rect2(root+Vector2(-34,502),Vector2(258,241)),false,Color(1,0.84,0.59,0.65))
		for offset in [187,548]:
			reflected.draw_texture_rect(glow,Rect2(root+Vector2(offset-113,-39),Vector2(226,204)),false,Color(1,0.84,0.58,0.77))

func _warm_windows() -> void:
	var inv := PremiumRoom.VIEW.affine_inverse()
	for bay in bays:
		if bay.near_side or bay.kind=="dock": continue
		# Window glass is drawn in the wall's sloped basis. Leave the muntin,
		# department name and sill free of additive light.
		wall_lights.draw_set_transform_matrix(bay.transform)
		for fraction: float in [0.215,0.505]:
			var x: float = bay.span*fraction
			wall_lights.draw_rect(Rect2(x,-73,bay.span*0.235,14),Color("#ffdc77c0"))
			wall_lights.draw_line(Vector2(x+4,-61),Vector2(x+14,-72),Color("#fffce9bd"),3,true)
		var point := bay.transform*Vector2(14,-56)
		wall_lights.draw_set_transform_matrix(Transform2D(inv.x,inv.y,point))
		wall_lights.draw_texture_rect(glow,Rect2(-33,-45,66,90),false,Color(1,0.96,0.72,0.98))
		if bay.ground_start.x==bay.ground_end.x or bay.dept<0: continue
		var center := bay.ground_start+Vector2(-120,45)
		wall_lights.draw_set_transform_matrix(Transform2D(inv.x,inv.y,center))
		wall_lights.draw_texture_rect(glow,Rect2(-55,-130,110,104),false,Color(1,0.97,0.82,0.64))

func _ensure_glow() -> void:
	if not glow:
		glow = GradientTexture2D.new()
		glow.width = 96
		glow.height = 96
		glow.fill = GradientTexture2D.FILL_RADIAL
		glow.fill_from = Vector2(0.5,0.5)
		glow.fill_to = Vector2(1,0.5)
		glow.gradient = Gradient.new()
		glow.gradient.offsets = PackedFloat32Array([0,0.18,0.55,1])
		glow.gradient.colors = PackedColorArray([Color("#fffcd8ed"),Color("#ffe478ae"),Color("#ffa8283d"),Color("#ff9c1600")])

func _lamp(feet: Vector2, height: float, width: float) -> void:
	_ensure_glow()
	var halo := Sprite2D.new()
	halo.texture = glow
	var transform_back := PremiumRoom.VIEW.affine_inverse()
	halo.transform = Transform2D(transform_back.x,transform_back.y,feet+transform_back*Vector2(0,-height)).scaled_local(Vector2.ONE*width/96.0)
	lights.add_child(halo)

func rebuild(actors: Node2D, sections: int) -> void:
	count = sections
	if outside.get_parent() == null:
		actors.add_child(traffic)
		actors.add_child(features)
		actors.add_child(outside)
		actors.add_child(sun)
		actors.add_child(reflected)
		actors.add_child(wall_lights)
		sun.z_index = -53
		reflected.z_index = -52
		wall_lights.z_index = -9
		sun.draw.connect(_sunlight)
		reflected.draw.connect(_pools)
		wall_lights.draw.connect(_warm_windows)
		actors.add_child(lights)
		lights.z_index = 2750
		lights.modulate.a = 0.0
	for halo in lights.get_children(): halo.free()
	for group: Node2D in [outside,features]:
		for child in group.get_children():
			group.remove_child(child)
			child.queue_free()
	bays.clear()
	trees.clear()
	tree_scale.clear()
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
			if side == Vector2i.DOWN and index == 0: cuts = PackedFloat32Array([0,109,265,429,593,length])
			for i in range(cuts.size()-1):
				var kind := "shopfront" if side==Vector2i.DOWN else "bay"
				if index==0 and side==Vector2i.DOWN and i==1: kind="entry"
				if index==(2 if count>=3 else 0) and side==Vector2i.UP and i==0: kind="dock"
				var bay := MarketFacadeBay.new()
				outside.add_child(bay)
				bay.build(start+along*cuts[i],start+along*cuts[i+1],kind,side==Vector2i.DOWN or side==Vector2i.LEFT,index if side==Vector2i.UP and i==2 else -1)
				bays.append(bay)
				if kind=="entry": entry=bay
				if kind=="dock":
					dock=start+along*length*0.125
					loading_bay = bay
			if side == Vector2i.DOWN:
				# Keep a clear path through the entrance and the crosswalk.
				_prop("district/flowers",start+Vector2(37,56),55)
				_prop("decorations/bench_wood",start+Vector2(458,55),67)
				_prop("decorations/lamp_street",start+Vector2(548,53),30)
				_lamp(start+Vector2(548,53),78,127)
				for x in [37,301,660]: _lamp(start+Vector2(x,3),56,112)
				_prop("district/bicycle",start+Vector2(646,63),81)
				if index != 0:
					_prop("district/flowers",start+Vector2(311,56),53)
					_prop("decorations/tree_round",start+Vector2(107,80),95)
			if side == Vector2i.RIGHT:
				beds.append(Rect2(start+Vector2(81,0),Vector2(115,DepartmentLayout.CELL.y)))
				for k in range(5):
					var gap := Vector2(141,102+178*k)
					_prop("district/cherry" if k%2==0 else "decorations/tree_round",start+gap,122)
					_prop("decorations/shrub_tall",start+gap+Vector2(-26,36),43)
					_prop("district/flowers",start+gap+Vector2(-34,91),59)
			if side == Vector2i.UP:
				# Separate the service lane from a planted northern avenue.
				beds.append(Rect2(start+Vector2(0,-398),Vector2(DepartmentLayout.CELL.x,136)))
				for k in range(5):
					_prop("district/cherry" if k%3==0 else "decorations/tree_round",start+Vector2(70+150*k,-300),120)
					_prop("decorations/shrub_tall",start+Vector2(25+150*k,-267),43)
				if index != (2 if count >= 3 else 0):
					_prop("district/flowers",start+Vector2(472,-30),72)
			if side==Vector2i.LEFT:
				beds.append(Rect2(start+Vector2(-147,90),Vector2(79,755)))
				for y in [119,225,313,411,509,617,704,800]:
					_prop("decorations/shrub_tall",start+Vector2(-116,y),30)
				for y in [250,454]:
					_prop("decorations/planter_flowers",start+Vector2(-89,y),39)
				_prop("district/cherry",start+Vector2(-114,185),115)
				_prop("decorations/planter_flowers",start+Vector2(-89,204),38)
				_prop("district/cherry",start+Vector2(-114,667),118)
	# Opposite the public curb, planted islands frame the parking court.
	var front := DepartmentLayout.CELL.y
	for x in [-108,727]:
		beds.append(Rect2(x-44,front+147,88,148))
		_prop("district/cherry",Vector2(x,front+238),129)
		_prop("district/flowers",Vector2(x+8,front+284),63)
	_prop("environment/blue_car",Vector2(40,front+256),109)
	_prop("environment/yellow_car",Vector2(502,front+256),101)
	if count >= 2:
		_prop("environment/blue_car",Vector2(957,front+254),108)
		_prop("environment/yellow_car",Vector2(1200,front+254),102)
	# Permanent pedestrian garden beside the easternmost ground-floor wall.
	var garden := Vector2(DepartmentLayout.CELL.x*mini(2,count)+318,338)
	for i in range(3):
		var spot := garden + Vector2(0,220*i)
		_prop("district/terrace",spot,125)
		_prop("district/flowers",spot+Vector2(87,34),61)
		_prop("decorations/lamp_street",spot+Vector2(128,-83),32)
		_lamp(spot+Vector2(128,-83),84,151)
		_prop("district/cherry",spot+Vector2(225,-15),133)
	_prop("district/bicycle",garden+Vector2(28,576),85)
	# A continuous planted verge on the opposite side of the road.
	for i in range(-2,ceili(DepartmentLayout.bounds(count).end.x/230.0)+3):
		var x := 230*i
		if x > 42 and x < 276: continue
		_prop("decorations/tree_round",Vector2(x,front+690),124)
		_prop("district/flowers",Vector2(x+86,front+676),73)
	# Keep the truck and its freight on the far side of the wall silhouette.
	_prop("environment/delivery_truck",dock+Vector2(10,-147),162)
	_prop("delivery/pallet_loaded",dock+Vector2(144,-143),55)
	_prop("delivery/cartons_stacked",dock+Vector2(205,-142),46)
	# Lamps sit on the planted verge, separate from the dock walkway.
	for i in count:
		if DepartmentLayout.adjacent(i,Vector2i.UP,count): continue
		var at := DepartmentLayout.origin(i)
		for offset in [156,606]:
			var post := at+Vector2(offset,-315)
			_prop("decorations/lamp_street",post,35)
			_lamp(post,86,150)
	for i in range(0,mini(count,2)):
		var corner := DepartmentLayout.origin(i)+Vector2(95,front+651)
		_prop("decorations/lamp_street",corner,34)
		_lamp(corner,84,150)
	for x in [317,342,367]: _prop("decorations/cart_shopping",Vector2(x,front+46),41)
	for x in [82,284]: _prop("decorations/bollard_safety",Vector2(x,front+68),14)
	traffic.configure(count,dock,glow)
	_light_at(seconds)
	sun.queue_redraw()
	reflected.queue_redraw()
	wall_lights.queue_redraw()
	queue_redraw()

func _prop(id: String, feet: Vector2, width: float) -> void:
	var index := DepartmentLayout.department(feet)
	if index>=0 and index<count: return
	placements.append(feet)
	var sprite := Sprite2D.new()
	var ext := ".tres" if id.begins_with("environment/") else (".webp" if id.begins_with("district/") else ".png")
	sprite.texture = load("res://assets/premium/"+id+ext)
	sprite.centered = false
	sprite.offset = Vector2(-sprite.texture.get_width()*0.5,-sprite.texture.get_height())
	var inverse := PremiumRoom.VIEW.affine_inverse().scaled_local(Vector2.ONE*width/sprite.texture.get_width())
	sprite.transform = Transform2D(inverse.x,inverse.y,feet)
	if id=="district/cherry" or id=="decorations/tree_round":
		trees.append(sprite)
		tree_scale.append(width/sprite.texture.get_width())
	if width >= 40:
		var shadow := Sprite2D.new()
		shadow.texture = PremiumRoom.penumbra
		shadow.position = feet + Vector2(5,-10)
		shadow.scale = Vector2(width*1.18,width*0.52)/shadow.texture.get_size()
		shadow.modulate = Color(0.14,0.16,0.11,0.38)
		shadow.z_index = -20
		features.add_child(shadow)
	sprite.z_index = 1400+roundi((PremiumRoom.VIEW*feet).y)
	features.add_child(sprite)

func update_sensors(walkers: Array[Node2D],delta: float,calm: bool) -> void:
	sensor_time += delta
	if sensor_time < 0.055 and not calm: return
	for bay in bays: bay.update_view(walkers,calm,sensor_time)
	sensor_time = 0.0

func update_road_view(view: Viewport) -> void:
	# Inverse projection includes all four corners, also in the floor editor.
	# Reuse the same draw list between camera moves. Shrink it after overview.
	var ground := view.canvas_transform.affine_inverse() * view.get_visible_rect()
	if road_region.encloses(ground) and road_region.get_area() <= ground.grow(ROAD_MARGIN).get_area() * 2.0:
		return
	road_region = ground.grow(ROAD_MARGIN)
	queue_redraw()

func _draw() -> void:
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	draw_texture_rect(grass_tile,Rect2(-4500,-4800,12800,10300),true)
	var front := DepartmentLayout.CELL.x*mini(2,count)
	var street := DepartmentLayout.CELL.y
	draw_texture_rect(pavers_tile,Rect2(front+156,168,350,768),true,Color("#fee5c2"))
	draw_texture_rect(road_tile,Rect2(-4800,dock.y-600,14500,191),true)
	var ring := DepartmentLayout.bounds(count).end.x+667
	draw_texture_rect(road_tile,Rect2(ring,-4200,205,8500),true)
	draw_texture_rect(pavers_tile,Rect2(front+75,street-60,ring-front-76,180),true)
	draw_texture_rect(pavers_tile,Rect2(-4800,street+538,14500,101),true)
	draw_texture_rect(pavers_tile,Rect2(137,street+538,100,2000),true)
	draw_texture_rect(road_tile,Rect2(-4800,street+296,14500,242),true)
	draw_texture_rect(road_tile,Rect2(-330,-4200,163,8500),true)
	draw_texture_rect(road_tile,Rect2(-255,street+77,front+330,279),true)
	draw_texture_rect(road_tile,Rect2(-250,dock.y-224,DepartmentLayout.CELL.x+250,225),true)
	draw_texture_rect(pavers_tile,Rect2(0,dock.y-270,DepartmentLayout.CELL.x,48),true)
	# Test the start point with room for the entire 72-unit stripe and AA edge.
	var painted := road_region.grow(80.0)
	var lanes := [-251,ring+103]
	for i in range(-26,50):
		var x := i*DASH_SPACING
		if (x < 102 or x > 296) and painted.has_point(Vector2(x,street+418)):
			draw_line(Vector2(x,street+418),Vector2(x+70,street+418),MARK,4,true)
		if painted.has_point(Vector2(x,dock.y-506)):
			draw_line(Vector2(x,dock.y-506),Vector2(x+70,dock.y-506),MARK,4,true)
		if x > street+535 or x+72 < street+296:
			for lane_x in lanes:
				if not painted.has_point(Vector2(lane_x,x)): continue
				draw_line(Vector2(lane_x,x),Vector2(lane_x,x+72),MARK,4,true)
	for i in range(count):
		var r := Rect2(DepartmentLayout.origin(i),DepartmentLayout.CELL)
		draw_texture_rect(pavers_tile,r.grow(78),true)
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
		draw_line(Vector2(x,street+96),Vector2(x,street+276),MARK,3,true)
		draw_line(Vector2(x-35,street+108),Vector2(x-8,street+108),Color("#d9b36c"),7,true)
	for bed in beds:
		draw_texture_rect(pavers_tile,bed.grow(6),true)
		draw_texture_rect(grass_tile,bed,true,Color("#b5cd94"))
	for y in range(int(street)+88,int(street)+530,31):
		draw_rect(Rect2(138,y,99,15),MARK)
	# Cart-corral rails and the clear transfer aisle are attached to the forecourt.
	for y in [street+22,street+61]:
		draw_line(Vector2(298,y),Vector2(392,y),Color("#657977"),5,true)
		draw_line(Vector2(298,y-2),Vector2(392,y-2),Color("#c4d2ca"),2,true)
	draw_line(Vector2(392,street+22),Vector2(392,street+61),Color("#657977"),4,true)
	for i in range(7):
		var y := street+102+i*23
		draw_line(Vector2(259,y),Vector2(285,y-12),MARK,3,true)
	for j in range(5):
		var at := dock+Vector2(207+j*18,-87)
		draw_line(at,at+Vector2(15,-38),Color("#e4be63"),5,true)

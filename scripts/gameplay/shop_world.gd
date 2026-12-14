class_name ShopWorld
extends Node2D

const FIXTURE := preload("res://scenes/objects/fixture.tscn")
const SHOPPER := preload("res://scenes/customers/shopper.tscn")
const REACH := 68.0
@export_range(1, 6) var customer_limit := 5
@onready var actors: Node2D = $Actors
@onready var keeper: ShopKeeper = $Actors/Keeper
var ledger := StoreLedger.new()
var aisles := ShopAisles.new()
var fixtures: Array[ShopFixture] = []
var pool: Array[MarketShopper] = []
var shelf_points: Dictionary[String, Vector2] = {}
var till: ShopFixture
var tasks := StaffTasks.new()
var delivery_points: Dictionary[String, Vector2] = {}
var workers: Dictionary[String, MarketEmployee] = {}
var base_customer_limit := 5
var room := PremiumRoom.new()
signal sound_cue(id: String)
var last_cluck := -10
var floor_displays: Array[Sprite2D] = []
var decoration: Sprite2D
var decor_id := ""
var interior := ""
var built_wings := 0
var staged_objects: Array[CanvasItem] = []
var walls_for_stage := 0
var boundary_walls: Array[StaticBody2D] = []
var served_frames: Dictionary[int, int] = {}
var target: ShopFixture
var work_delay := 0.0
var manual_enabled := true
var next_spawn := 0.0
var planning := 0.0
var planning_index := 0
var seed_override := -1
var first_spawn := true
var guide := "pickup"
var event_clock := 0.0
var event_rng := RandomNumberGenerator.new()
var event_art: MarketMoment
var defer_floor := false
var initial_position := Vector2.ZERO

func _ready() -> void:
	base_customer_limit = customer_limit
	room.z_index = -3000
	add_child(room)
	keeper.route.z_index = -2
	add_child(keeper.route)
	ledger.changed.connect(_update_guide)
	if not defer_floor: open_floor()

## Restoring the ledger and visiting the title screen require no actors or scenery.
func open_floor() -> void:
	if built_wings != 0: return
	room.furnish(actors,0,ledger.wings)
	keeper.avatar.setup(0)
	keeper.avatar.scale = Vector2.ONE * 0.74
	room.mount(keeper.avatar,keeper,true)
	initial_position = keeper.position
	event_art = MarketMoment.new()
	actors.add_child(event_art)
	event_art.transform = PremiumRoom.VIEW.affine_inverse()
	if seed_override >= 0: event_rng.seed = seed_override
	for i in range(2):
		_product_pair(ShopRules.WINGS[0][i],0,i)
	till = _fixture(ShopFixture.Kind.TILL, "", ShopRules.lane_head(0)-ShopFixture.APPROACH)
	decoration = Sprite2D.new()
	decoration.position = Vector2(618,692)
	decoration.scale = Vector2.ONE*0.42
	actors.add_child(decoration)
	floor_displays.append(decoration)
	var ornament_ground := Node2D.new()
	ornament_ground.position = Vector2(689,743)
	actors.add_child(ornament_ground)
	decoration.reparent(ornament_ground,false)
	decoration.position = Vector2(0,-20)
	decoration.scale = Vector2.ONE*0.27
	room.mount(decoration,ornament_ground)
	built_wings = 1
	_apply_investment("", "")
	_new_shopper()
	ledger.investment.connect(_apply_investment)
	ledger.receipt.connect(_show_payment)
	_update_guide()
	room.track(get_viewport(),keeper.position,0.0,true)

func _fixture(kind: ShopFixture.Kind, id: String, at: Vector2) -> ShopFixture:
	var fixture := FIXTURE.instantiate() as ShopFixture
	actors.add_child(fixture)
	fixture.configure(kind, id, at, ledger)
	room.mount(fixture.visual,fixture)
	room.ground_shadow(at,185,90)
	fixture.plate.set_meta("fixture",fixture)
	room.floor_labels.append(fixture.plate)
	fixture.plate.visible = not room.overview
	fixtures.append(fixture)
	if kind == ShopFixture.Kind.SHELF:
		shelf_points[id] = at + ShopFixture.APPROACH
	elif kind == ShopFixture.Kind.DELIVERY:
		delivery_points[id] = at + ShopFixture.APPROACH
	return fixture

func _wall(bounds: Rect2) -> StaticBody2D:
	var wall := StaticBody2D.new()
	var collision := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = bounds.size
	collision.shape = rectangle
	wall.position = bounds.get_center()
	wall.add_child(collision)
	add_child(wall)
	return wall

func _place_product(fixture: ShopFixture, carrier: ShopAvatar) -> void:
	var unit := Sprite2D.new()
	unit.texture = load(ledger.catalog.products[fixture.product].carry) as Texture2D
	unit.position = carrier.to_global(Vector2(14,-34))
	unit.transform = Transform2D(room.basis.affine_inverse().x,room.basis.affine_inverse().y,unit.position).scaled_local(Vector2.ONE*21.0/unit.texture.get_height())
	unit.z_index = 3060
	add_child(unit)
	var flight := create_tween().set_trans(Tween.TRANS_SINE)
	var landing := fixture.display.slot_in_world(ledger.stock[fixture.product]-1) if fixture.display else fixture.position+Vector2(0,-60)
	flight.tween_property(unit,"position",landing,0.20)
	flight.tween_callback(unit.queue_free)

func _update_guide() -> void:
	if built_wings == 0: return
	var style := ledger.style.values
	keeper.avatar.dress(String(style.outfit),"outfits")
	if interior != style.theme:
		interior = style.theme
		room.set_finish(interior)
	var event: String = ledger.book.event.get("id","")
	var tint := Color.WHITE
	if event == "outage": tint = Color("#bdc5d1")
	if event == "night": tint = Color("#dce0ef")
	room.self_modulate = tint
	room.district.set_evening(event == "night",ledger.reduced_motion)
	if decor_id != style.decor:
		decor_id = style.decor
		var ornament := load("res://assets/art/decor/%s.tres" % decor_id) as Texture2D
		for display in floor_displays: display.texture = ornament

	keeper.avatar.calm = ledger.reduced_motion
	for shopper in pool: shopper.avatar.calm = ledger.reduced_motion
	for employee: MarketEmployee in workers.values(): employee.avatar.calm = ledger.reduced_motion
	keeper.avatar.display_goods(ledger.carried)
	if target:
		target.highlighted = false
		target.queue_redraw()
	target = null
	if ledger.sales == 0:
		if not ledger.carried.is_empty() and (ledger.carried.has("bread") or ledger.carried.size() >= ledger.carry_limit()) and ledger.line.is_empty():
			guide = "restock"
			var item: String = "bread" if ledger.carried.has("bread") else ledger.carried[0]
			target = station_for(ShopFixture.Kind.SHELF,item)
		elif ledger.stock.bread > 0 or not ledger.line.is_empty() or _has_basket():
			guide = "serve"
			target = till
		else:
			guide = "pickup"
			target = fixtures[0]
	else:
		guide = "ten" if ledger.sales < 10 else "more"
	if target and not ledger.book.skip:
		target.highlighted = true
		target.set_process(not ledger.reduced_motion)
		target.queue_redraw()

func station_for(kind: ShopFixture.Kind, product_id := "", lane_id := -1) -> ShopFixture:
	for f in fixtures:
		if f.kind == kind and f.product == product_id and (lane_id < 0 or f.lane == lane_id):
			return f
	return null

# Suggest a real station only. This never buys, spends, collects or changes a task.
func next_stop() -> ShopFixture:
	if target and not ledger.book.skip: return target
	if not ledger.line.is_empty():
		var buyer := ledger.tickets[ledger.line[0]] as StoreLedger.Ticket
		return station_for(ShopFixture.Kind.TILL,"",buyer.lane)
	for id: String in ledger.carried:
		if ledger.stock[id] < ledger.capacity[id]: return station_for(ShopFixture.Kind.SHELF,id)
	if ledger.carried.size() >= ledger.carry_limit(): return null
	var best: ShopFixture
	var lowest := 1.0
	for id: String in ledger.stock:
		if ledger.returns[id]+ledger.depot[id] == 0 and ledger.money < int(ledger.catalog.products[id].purchase): continue
		var fill := float(ledger.stock[id]+ledger.staff_bag.count(id))/ledger.capacity[id]
		if fill < lowest:
			lowest = fill
			best = station_for(ShopFixture.Kind.DELIVERY,id)
	return best

func _has_basket() -> bool:
	for ticket: StoreLedger.Ticket in ledger.tickets.values():
		if not ticket.basket.is_empty():
			return true
	return false

func _physics_process(delta: float) -> void:
	if ledger.book.counts.move == 0 and keeper.position.distance_squared_to(initial_position) > 64: ledger.book.add("move")
	event_clock += delta
	if event_clock >= 1.0:
		event_clock -= 1.0
		ledger.book.add("playtime")
		for shopper in pool:
			shopper.trim_idle_costume()
		if int(ledger.book.counts.playtime) % 30 == 0: ledger.book.rotate_day(Time.get_date_string_from_system())
		ShiftEvents.tick(ledger,event_rng,maxi(0,DepartmentLayout.department(keeper.position)))
		if ledger.book.event.get("id","") == "chicken" and int(ledger.book.counts.playtime)-last_cluck >= 5:
			last_cluck = int(ledger.book.counts.playtime)
			sound_cue.emit("cluck")
		ledger.changed.emit()
	event_art.update_moment(ledger,keeper.position,event_clock)
	ledger.boost_time = maxf(0.0, ledger.boost_time - delta)
	room.track(get_viewport(),keeper.position,delta,ledger.reduced_motion)
	event_art.z_index = room.depth(event_art.position)
	next_spawn -= delta
	if next_spawn <= 0:
		var rush := String(ledger.book.event.get("id",""))
		var demand := 1.45 if rush in ["friday","social","night"] else 1.0
		next_spawn = 4.8 / ((1.0 + 0.2 * ledger.upgrades.get("traffic", 0)) * demand * (1.0+maxf(0,ledger.book.reputation-70)/200.0))
		if first_spawn or ledger.sales > 0 or ledger.tickets.is_empty():
			if pool.size() < customer_limit and pool.all(func(c: MarketShopper) -> bool: return c.active):
				_new_shopper()
			for shopper in pool:
				if not shopper.active:
					var visitor := ""
					var e := ledger.book.event
					if not e.is_empty() and not e.sent and ShiftEvents.GUEST.has(e.id):
						visitor = ShiftEvents.GUEST[e.id]
						e.sent = true
					shopper.enter(ledger.sales == 0,visitor)
					first_spawn = false
					break
	planning += delta
	if planning >= 0.12 / pool.size():
		var elapsed := planning
		planning = 0.0
		pool[planning_index].think(elapsed * pool.size())
		planning_index = (planning_index + 1) % pool.size()
	if not manual_enabled: return
	work_delay = maxf(0, work_delay - delta)
	for fixture in fixtures:
		# Don't buy from an unrelated crate when passing it on a cross-store route.
		if keeper.route.active() and fixture != keeper.route.station: continue
		if not fixture.in_reach(keeper.position, REACH):
			continue
		if fixture.kind == ShopFixture.Kind.TILL:
			_ring_up(delta, fixture.lane)
		elif work_delay <= 0:
			var moved := false
			if fixture.kind == ShopFixture.Kind.DELIVERY:
				moved = ledger.pickup(fixture.product)
			else:
				moved = ledger.restock(fixture.product)
			if moved:
				var action := "pickup" if fixture.kind == ShopFixture.Kind.DELIVERY else "fill"
				keeper.avatar.gesture(action)
				sound_cue.emit(action)
				if action == "fill" and not ledger.reduced_motion: _place_product(fixture,keeper.avatar)
				work_delay = float(ledger.catalog.products[fixture.product].restock_time)
				keeper.work_time = work_delay
		break

# Pick by painted silhouettes in screen space. The endpoint is always a walkable
# ground position, even when the user touches the sign at the top of a cabinet.
func walk_from_screen(pixel: Vector2) -> bool:
	var camera := get_viewport().canvas_transform
	var ground := camera.affine_inverse()*pixel
	var choice: ShopFixture
	var top := -10000
	for fixture in fixtures:
		var sprite := fixture.display.rack if fixture.display else fixture.art
		var local := sprite.get_global_transform_with_canvas().affine_inverse()*pixel
		if sprite.get_rect().has_point(local) and fixture.z_index > top:
			choice = fixture
			top = fixture.z_index
	if choice: return walk_to_station(choice)
	var wing := DepartmentLayout.department(ground)
	if wing < 0 or wing >= ledger.wings: return false
	return _send(aisles.clear_position(ground),null)

func walk_to_station(fixture: ShopFixture) -> bool:
	if not fixture or fixture not in fixtures: return false
	return _send(fixture.position+fixture.work_point(),fixture)

func _send(goal: Vector2, fixture: ShopFixture) -> bool:
	var start := aisles.clear_position(keeper.position)
	var path := aisles.route(start,goal)
	if path.is_empty(): return false
	if start != keeper.position: path.insert(0,start)
	keeper.route.begin(path,fixture)
	return true

func _ring_up(delta: float, lane: int) -> void:
	for ticket_id in ledger.line:
		if ledger.tickets[ticket_id].lane == lane:
			var shopper := find_customer(ticket_id)
			if shopper and serve(shopper, delta):
				keeper.work_time = 0.25
				keeper.avatar.gesture("scan",0.28)
			return

func find_customer(ticket_id: int) -> MarketShopper:
	for shopper in pool:
		if shopper.active and shopper.ticket_id == ticket_id:
			return shopper
	return null

func serve(shopper: MarketShopper, delta: float, automatic := false) -> bool:
	if ledger.book.event.get("id","") == "outage": return false
	shopper.start_payment()
	if shopper.state != MarketShopper.State.PAYING:
		return false
	var lane := shopper.home
	var tick := Engine.get_physics_frames()
	if served_frames.get(lane, -1) != tick:
		served_frames[lane] = tick
		receipt_location = shopper.checkout_head()
		ledger.tickets[shopper.ticket_id].automated = automatic
		shopper.service(delta * (1.0 + 0.25 * ledger.upgrades.get("scan", 0)))
	return true

var receipt_location := Vector2.ZERO

func _new_shopper() -> void:
	var shopper := SHOPPER.instantiate() as MarketShopper
	actors.add_child(shopper)
	shopper.setup(pool.size(), ledger, aisles, shelf_points)
	shopper.avatar.scale = Vector2.ONE*0.74
	room.mount(shopper.avatar,shopper,true)
	shopper.reacted.connect(sound_cue.emit.bind("reaction"))
	if seed_override >= 0:
		shopper.rng.seed = seed_override + pool.size()
	shopper.avatar.calm = ledger.reduced_motion
	pool.append(shopper)

func _apply_investment(kind: String, _id: String) -> void:
	if kind == "staff" and workers.has(_id): workers[_id].avatar.gesture("celebrate",0.75)
	if kind == "wing" and is_node_ready(): welcome(ledger.wings-1)
	keeper.walk_speed = 268 * (1.0 + 0.12 * ledger.upgrades.get("stride", 0))
	customer_limit = base_customer_limit + (ledger.wings - 1) * 2
	if kind in ["", "wing", "product"]:
		keeper.route.stop()
		_build_floor()
		aisles.bake(fixtures, ledger.wings)
		if kind == "wing" and not ledger.reduced_motion:
			room.reveal(ledger.wings-1)
			for item in staged_objects:
				item.modulate.a = 0.15
				create_tween().tween_property(item,"modulate:a",1.0,0.42)
		staged_objects.clear()
		if not kind.is_empty():
			keeper.position = aisles.clear_position(keeper.position)
			for shopper in pool:
				if shopper.active:
					shopper.repath()
			for worker: MarketEmployee in workers.values():
				worker.repath()
	for role: String in ledger.staff:
		if not workers.has(role):
			var employee := MarketEmployee.new()
			actors.add_child(employee)
			employee.setup(role, self)
			employee.avatar.scale = Vector2.ONE*0.74
			room.mount(employee.avatar,employee,true)
			workers[role] = employee

func _build_floor() -> void:
	while built_wings < ledger.wings:
		var start := DepartmentLayout.origin(built_wings)
		var start_index := actors.get_child_count()
		room.furnish(actors,built_wings,ledger.wings)
		var ground := Node2D.new()
		ground.position = start + Vector2(695,816)
		actors.add_child(ground)
		var ornament := Sprite2D.new()
		ornament.texture = decoration.texture
		ornament.position = Vector2(0,-20)
		ornament.scale = Vector2.ONE*0.27
		ground.add_child(ornament)
		room.mount(ornament,ground)
		floor_displays.append(ornament)
		_fixture(ShopFixture.Kind.TILL, "", ShopRules.lane_head(built_wings)-ShopFixture.APPROACH)
		for i in range(start_index,actors.get_child_count()):
			staged_objects.append(actors.get_child(i) as CanvasItem)
		built_wings += 1
	if boundary_walls.is_empty() or walls_for_stage != built_wings:
		for wall in boundary_walls:
			remove_child(wall)
			wall.queue_free()
		boundary_walls.clear()
		for bounds in DepartmentLayout.walls(built_wings):
			boundary_walls.append(_wall(bounds))
		walls_for_stage = built_wings
	for id: String in ledger.stock:
		if shelf_points.has(id):
			continue
		var wing := ShopRules.wing_for(id)
		var slot: int = ShopRules.WINGS[wing].find(id)
		_product_pair(id,wing,slot)

func _product_pair(id: String, wing: int, slot: int) -> void:
	_fixture(ShopFixture.Kind.DELIVERY, id, DepartmentLayout.anchor(wing,slot,true))
	_fixture(ShopFixture.Kind.SHELF, id, DepartmentLayout.anchor(wing,slot))

func welcome(index: int) -> void:
	var ribbon := Node2D.new()
	var upright := PremiumRoom.VIEW.affine_inverse()
	ribbon.transform = Transform2D(upright.x,upright.y,DepartmentLayout.origin(index) + Vector2(332,217))
	ribbon.z_index = 3000
	add_child(ribbon)
	if not ledger.reduced_motion:
		var count := 3 if ledger.style.values.quality == "low" else 7
		for i in range(count):
			var leaf := Sprite2D.new()
			leaf.texture = load("res://assets/art/badges/expansions.tres")
			leaf.position = Vector2(-80+32*i,-35)
			leaf.scale = Vector2.ONE*0.12
			leaf.z_index = 2
			ribbon.add_child(leaf)
			var fall := create_tween().set_parallel()
			fall.tween_property(leaf,"position",leaf.position+Vector2((i-count/2)*16,74+9*(i%3)),0.63)
			fall.tween_property(leaf,"rotation",(i%3-1)*0.7,0.6)
			fall.tween_property(leaf,"modulate:a",0,0.28).set_delay(0.35)
			fall.chain().tween_callback(leaf.queue_free)
	var tag := Label.new()
	tag.text = tr("stage_%d" % index)
	tag.position = Vector2(-145,-75)
	tag.size = Vector2(290,43)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tag.z_index = 3
	tag.add_theme_font_size_override("font_size", 24)
	tag.add_theme_stylebox_override("normal", ShopTheme.box("#356554", 18))
	tag.add_theme_color_override("font_color", Color("#fff1d2"))
	ribbon.add_child(tag)
	var tween := create_tween()
	tween.tween_interval(1.1)
	if not ledger.reduced_motion:
		tween.tween_property(tag, "modulate:a", 0.0, 0.28)
	tween.tween_callback(ribbon.queue_free)

func _show_payment(amount: int) -> void:
	sound_cue.emit("register")
	var chime := create_tween()
	chime.tween_interval(0.13)
	chime.tween_callback(sound_cue.emit.bind("coin"))
	var effect := Node2D.new()
	var upright := room.basis.affine_inverse()
	effect.transform = Transform2D(upright.x,upright.y,receipt_location)
	effect.z_index = 3000
	add_child(effect)
	var origin := Vector2(9,-92)
	var tag := Label.new()
	tag.text = "+%d" % amount
	if not ledger.reduced_motion:
		var receipt := Sprite2D.new()
		receipt.texture = load("res://assets/art/decor/receipt.tres")
		receipt.z_index = 5
		receipt.position = origin + Vector2(30,8)
		receipt.scale = Vector2.ONE*0.19
		effect.add_child(receipt)
		var flutter := create_tween()
		flutter.tween_property(receipt,"position:y",receipt.position.y-19,0.22)
		flutter.tween_property(receipt,"modulate:a",0.0,0.18)
		flutter.tween_callback(receipt.queue_free)
	tag.add_theme_color_override("font_color", Color("#ffe4a0"))
	tag.add_theme_constant_override("outline_size", 7)
	tag.add_theme_color_override("font_outline_color", Color("#386754"))
	tag.add_theme_font_size_override("font_size", 31)
	tag.position = origin
	tag.z_index = 8
	effect.add_child(tag)
	var tween := create_tween().set_parallel()
	if not ledger.reduced_motion:
		for i in range(1 if ledger.style.values.quality == "low" else (5 if ledger.style.values.quality == "high" else 3)):
			var coin := Sprite2D.new()
			coin.texture = preload("res://assets/premium/district/coin.webp")
			coin.scale = Vector2.ONE*0.12
			coin.position = origin+Vector2(12,8)
			coin.z_index = 7
			effect.add_child(coin)
			var spark := create_tween().set_parallel()
			spark.tween_property(coin,"position",coin.position+Vector2((i-1)*27,-25-i*5),0.4)
			spark.tween_property(coin,"modulate:a",0.0,0.25).set_delay(0.15)
			spark.chain().tween_callback(coin.queue_free)
		tag.scale = Vector2.ONE * 0.68
		tween.tween_property(tag, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(tag, "position:y", tag.position.y - 37, 0.85)
	tween.tween_property(tag, "modulate:a", 0.0, 0.35).set_delay(0.55)
	tween.chain().tween_callback(effect.queue_free)

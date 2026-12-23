class_name ShopWorld
extends Node2D

signal closed_day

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
var registers: Array[ShopFixture] = []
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
	room.layout = ledger.layout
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
		_product_pair(ShopRules.WINGS[0][i])
	till = _fixture(ShopFixture.Kind.TILL, "", ledger.layout.head(0)-ShopFixture.APPROACH)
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
	_animate_street(0.0)

func _fixture(kind: ShopFixture.Kind, id: String, at: Vector2) -> ShopFixture:
	var fixture := FIXTURE.instantiate() as ShopFixture
	actors.add_child(fixture)
	fixture.configure(kind, id, at, ledger)
	room.mount(fixture.visual,fixture)
	fixture.ground_shade = room.ground_shadow(at,185,90)
	room.district.attach_fixture(fixture)
	fixture.plate.set_meta("fixture",fixture)
	room.floor_labels.append(fixture.plate)
	fixture.plate.visible = not room.overview
	fixtures.append(fixture)
	if kind == ShopFixture.Kind.SHELF:
		shelf_points[id] = at + ShopFixture.APPROACH
	elif kind == ShopFixture.Kind.DELIVERY:
		delivery_points[id] = at + ShopFixture.APPROACH
	else:
		assert(fixture.lane == registers.size())
		registers.append(fixture)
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

func _stock_one(fixture: ShopFixture) -> bool:
	var id := fixture.product
	var index := ledger.carried.find(id)
	if index < 0: return false
	if ledger.reduced_motion: return ledger.restock(id)
	# changed emits synchronously and reflows the other carried products.
	# Read the parcel before committing, then address the newly occupied slot.
	var avatar := keeper.avatar
	if index >= avatar.parcel_sprites.size() or avatar.shown != ledger.carried:
		avatar.display_goods(ledger.carried)
	var item := avatar.parcel_sprites[index]
	var origin := item.global_position
	var picture := item.texture
	var diameter := avatar.unit_diameter(item)
	if not ledger.restock(id): return false
	fixture.display.place(ledger.stock[id]-1,origin,picture,diameter,0)
	return true

func _picked(shopper: MarketShopper, product: String) -> void:
	if ledger.reduced_motion: return
	var rack := station_for(ShopFixture.Kind.SHELF,product)
	shopper.avatar.receive_from(rack.display.departure,shopper.avatar.shown.size()-1)

func _update_guide() -> void:
	if built_wings == 0: return
	var style := ledger.style.values
	keeper.avatar.dress(String(style.outfit),"outfits")
	if interior != style.theme:
		interior = style.theme
		room.set_finish(interior)
	var event: String = ledger.book.event.get("id","")
	room.district.blackout = event=="outage"
	room.district.receiving = event=="delivery"
	room.district.set_evening(event == "night",ledger.reduced_motion)
	if decor_id != style.decor:
		decor_id = style.decor
		var ornament := load("res://assets/art/decor/%s.tres" % decor_id) as Texture2D
		for display in floor_displays: display.texture = ornament

	keeper.avatar.calm = ledger.reduced_motion
	for shopper in pool: shopper.avatar.calm = ledger.reduced_motion
	for employee: MarketEmployee in workers.values(): employee.avatar.calm = ledger.reduced_motion
	keeper.avatar.display_goods(ledger.carried)
	var old_target := target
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
	if old_target and old_target!=target: old_target.point_to(false,ledger.reduced_motion)
	if target: target.point_to(not ledger.book.skip,ledger.reduced_motion)

func station_for(kind: ShopFixture.Kind, product_id := "", lane_id := -1) -> ShopFixture:
	for f in fixtures:
		if f.kind == kind and f.product == product_id and (lane_id < 0 or f.lane == lane_id):
			return f
	return null

# Suggest a real station only. This never buys, spends, collects or changes a task.
## Only pick a destination. All stock and money still move through StoreLedger.
func next_stop() -> ShopFixture:
	requests.clear()
	if target and not ledger.book.skip: return target
	if not ledger.line.is_empty():
		var buyer := ledger.tickets[ledger.line[0]] as StoreLedger.Ticket
		return station_for(ShopFixture.Kind.TILL,"",buyer.lane)
	for shopper in pool:
		var id := shopper.waiting_for()
		if id!="": requests[id] = requests.get(id,0)+1
	var best: ShopFixture
	var most := -1
	for id: String in ledger.carried:
		var demand := int(requests.get(id,0))
		if ledger.stock[id] < ledger.capacity[id] and demand>most:
			best = station_for(ShopFixture.Kind.SHELF,id)
			most = demand
	if best or ledger.carried.size() >= ledger.carry_limit(): return best
	var lowest := 1.0
	for id: String in ledger.stock:
		var incoming := ledger.staff_bag.count(id)
		if ledger.stock[id]+incoming >= ledger.capacity[id]: continue
		if ledger.returns[id]+ledger.depot[id] == 0 and ledger.money < int(ledger.catalog.products[id].purchase): continue
		var demand := maxi(0,int(requests.get(id,0))-incoming)
		if incoming>0 and requests.has(id) and demand==0: continue
		var fill := float(ledger.available(id)+incoming)/ledger.capacity[id]
		if demand>most or (demand==most and fill<lowest):
			lowest = fill
			most = demand
			best = station_for(ShopFixture.Kind.DELIVERY,id)
	return best

## The order shortcut only suggests a station. Queue order, stock and budget
## still belong to the same checkout and interaction code as manual walking.
func order_stop(guest: MarketShopper) -> ShopFixture:
	var id := ledger.trade.requested
	if not guest or not guest.active or guest.ticket_id!=ledger.trade.featured: return null
	var ticket := ledger.tickets.get(guest.ticket_id) as StoreLedger.Ticket
	if not ticket or not ledger.stock.has(id): return null
	if not ticket.basket.is_empty() or ticket.hold!="" or ledger.available(id)>0:
		return station_for(ShopFixture.Kind.TILL,"",guest.home)
	if id in ledger.carried: return station_for(ShopFixture.Kind.SHELF,id)
	if ledger.carried.size()>=ledger.carry_limit() or ledger.stock[id]>=ledger.capacity[id]:
		return next_stop()
	if ledger.depot[id]+ledger.returns[id]==0 and ledger.money<int(ledger.catalog.products[id].purchase):
		return next_stop()
	return station_for(ShopFixture.Kind.DELIVERY,id)

func _has_basket() -> bool:
	for ticket: StoreLedger.Ticket in ledger.tickets.values():
		if not ticket.basket.is_empty():
			return true
	return false

func _animate_street(delta: float) -> void:
	var time := float(ledger.book.counts.playtime)+event_clock
	room.district.advance(get_viewport(),time,delta,ledger.reduced_motion,ledger.style.values.quality=="low")

func _physics_process(delta: float) -> void:
	if ledger.book.counts.move == 0 and keeper.position.distance_squared_to(initial_position) > 64: ledger.book.add("move")
	if chime_in>0:
		chime_in -= delta
		if chime_in<=0: sound_cue.emit("coin")
	event_clock += delta
	if event_clock >= 1.0:
		event_clock -= 1.0
		ledger.book.add("playtime")
		if ledger.trade.advance(int(ledger.book.counts.playtime)): closed_day.emit()
		for shopper in pool:
			shopper.trim_idle_costume()
		if int(ledger.book.counts.playtime) % 30 == 0: ledger.book.rotate_day(Time.get_date_string_from_system())
		ShiftEvents.tick(ledger,event_rng,maxi(0,DepartmentLayout.department(keeper.position)))
		if ledger.book.event.get("id","") == "chicken" and int(ledger.book.counts.playtime)-last_cluck >= 5:
			last_cluck = int(ledger.book.counts.playtime)
			sound_cue.emit("cluck")
		ledger.changed.emit()
	event_art.update_moment(ledger,keeper.position,event_clock,delta)
	ledger.boost_time = maxf(0.0, ledger.boost_time - delta)
	room.track(get_viewport(),keeper.position,delta,ledger.reduced_motion)
	if manual_enabled: _animate_street(delta)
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
				if moved:
					keeper.avatar.receive_from(fixture.receiving_tray.global_position,ledger.carried.size()-1)
			else:
				moved = _stock_one(fixture)
			if moved:
				var action := "pickup" if fixture.kind == ShopFixture.Kind.DELIVERY else "fill"
				keeper.avatar.gesture(action)
				sound_cue.emit(action)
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
				if shopper.state == MarketShopper.State.LEAVING:
					keeper.avatar.gesture("thanks",0.38)
				else:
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
		if shopper.state == MarketShopper.State.PAYING:
			registers[lane].belt.present(shopper)
	return true

var receipt_location := Vector2.ZERO
var chime_in := 0.0
var requests: Dictionary[String,int] = {}

func _new_shopper() -> void:
	var shopper := SHOPPER.instantiate() as MarketShopper
	actors.add_child(shopper)
	shopper.setup(pool.size(), ledger, aisles, shelf_points)
	shopper.avatar.scale = Vector2.ONE*0.74
	room.mount(shopper.avatar,shopper,true)
	shopper.reacted.connect(sound_cue.emit.bind("reaction"))
	shopper.picked.connect(_picked)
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
		if kind=="" and not ledger.layout.changes.is_empty():
			keeper.position = aisles.clear_position(keeper.position)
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
			employee.avatar.calm = ledger.reduced_motion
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
		_fixture(ShopFixture.Kind.TILL, "", ledger.layout.head(built_wings)-ShopFixture.APPROACH)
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
		_product_pair(id)

func _product_pair(id: String) -> void:
	_fixture(ShopFixture.Kind.DELIVERY, id, ledger.layout.at(ShopLayout.DOCK+id))
	_fixture(ShopFixture.Kind.SHELF, id, ledger.layout.at(ShopLayout.RACK+id))

## Test the candidate in the same A* allocation, before moving a physics
## body or a visitor. Reject a failed write without disturbing any live job.
func commit_layout(draft: ShopLayout, saves: ShopSave) -> String:
	var candidate := ShopLayout.decode(draft.changes,ledger.stock,ledger.wings)
	if not candidate: return "plan_space"
	if ledger.layout.changes==candidate.changes: return ""
	aisles.bake(fixtures,ledger.wings,candidate)
	if not routes_open(candidate):
		aisles.bake(fixtures,ledger.wings)
		return "plan_access"
	var old := ledger.layout
	ledger.layout = candidate
	if saves and not saves.save(ledger):
		ledger.layout = old
		aisles.bake(fixtures,ledger.wings)
		return "plan_failed"
	for item in fixtures:
		if item.display: item.display.settle()
		item.position = candidate.at(ShopLayout.key_for(item))
		item.ground_shade.position = item.position+Vector2(6,-21)
		item.z_index = room.depth(item.position)
		if item.kind==ShopFixture.Kind.SHELF: shelf_points[item.product] = item.position+ShopFixture.APPROACH
		if item.kind==ShopFixture.Kind.DELIVERY: delivery_points[item.product] = item.position+ShopFixture.APPROACH
	room.layout = candidate
	room.district.layout = candidate
	room.district.reflected.queue_redraw()
	room.queue_redraw()
	keeper.route.stop()
	keeper.position = aisles.clear_position(keeper.position)
	for guest in pool:
		if guest.active: guest.relocate()
	for worker: MarketEmployee in workers.values(): worker.relocate()
	ledger.changed.emit()
	return ""

func routes_open(plan: ShopLayout) -> bool:
	var door := DepartmentLayout.ENTRY
	for item in fixtures:
		var point := plan.at(ShopLayout.key_for(item))
		if aisles.route(door,point+item.work_point()).is_empty(): return false
		if item.kind==ShopFixture.Kind.TILL:
			if aisles.route(door,plan.cashier(item.lane)).is_empty(): return false
			for slot in 13:
				if aisles.route(door,plan.queue(item.lane,slot)).is_empty(): return false
		elif item.kind==ShopFixture.Kind.SHELF:
			for x in [-31,31]:
				if aisles.route(door,point+ShopFixture.APPROACH+Vector2(x,0)).is_empty(): return false
	return true

func welcome(index: int) -> void:
	var ribbon := Node2D.new()
	var upright := PremiumRoom.VIEW.affine_inverse()
	ribbon.transform = Transform2D(upright.x,upright.y,DepartmentLayout.origin(index) + Vector2(332,217))
	ribbon.z_index = 3000
	ribbon.set_meta("floor_effect",true)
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

func _show_payment(_amount: int) -> void:
	sound_cue.emit("register")
	if chime_in<=0: chime_in = 0.13

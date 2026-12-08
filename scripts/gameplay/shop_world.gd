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
var camera_offset := 0.0
var floor_displays: Array[Sprite2D] = []
var decoration := Sprite2D.new()
var decor_id := ""
var interior := ""
var built_wings := 0
var end_wall: StaticBody2D
var back_wall: StaticBody2D
var front_wall: StaticBody2D
var served_frames: Dictionary[int, int] = {}
var wing_tiles: Array[Sprite2D] = []
var target: ShopFixture
var work_delay := 0.0
var next_spawn := 0.0
var planning := 0.0
var planning_index := 0
var seed_override := -1
var first_spawn := true
var guide := "pickup"
var event_clock := 0.0
var event_rng := RandomNumberGenerator.new()
var event_art := MarketMoment.new()
var initial_position := Vector2.ZERO

func _ready() -> void:
	base_customer_limit = customer_limit
	room.z_index = -3000
	add_child(room)
	room.furnish(actors)
	keeper.avatar.scale = Vector2.ONE * 0.68
	room.mount(keeper.avatar,keeper,true)
	$Floor.hide()
	initial_position = keeper.position
	actors.add_child(event_art)
	if seed_override >= 0: event_rng.seed = seed_override
	_fixture(ShopFixture.Kind.DELIVERY, "bread", Vector2(123, 206))
	_fixture(ShopFixture.Kind.SHELF, "bread", Vector2(522, 206))
	_fixture(ShopFixture.Kind.DELIVERY, "milk", Vector2(123, 404))
	_fixture(ShopFixture.Kind.SHELF, "milk", Vector2(522, 404))
	till = _fixture(ShopFixture.Kind.TILL, "", Vector2(510, 564))
	decoration.position = Vector2(618,692)
	decoration.scale = Vector2.ONE*0.42
	actors.add_child(decoration)
	floor_displays.append(decoration)
	var ornament_ground := Node2D.new()
	ornament_ground.position = Vector2(589,640)
	actors.add_child(ornament_ground)
	decoration.reparent(ornament_ground,false)
	decoration.position = Vector2(0,-20)
	decoration.scale = Vector2.ONE*0.27
	room.mount(decoration,ornament_ground)
	built_wings = 1
	_wall(Rect2(0, 80, 26, 596))
	end_wall = _wall(Rect2(654, 80, 26, 596))
	back_wall = _wall(Rect2(0, 0, 680, 80))
	front_wall = _wall(Rect2(0, 676, 680, 64))
	_apply_investment("", "")
	_new_shopper()
	ledger.investment.connect(_apply_investment)
	ledger.changed.connect(_update_guide)
	ledger.receipt.connect(_show_payment)
	_update_guide()
	room.track(get_viewport(),keeper.position,camera_offset,0.0,true,ledger.wings)

func _wall_art(wing: int) -> void:
	var props := ["baskets","trolley","desk","flowerstall","citrus"]
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/art/decor/%s.tres" % props[wing]) as Texture2D
	sprite.position = Vector2(wing*680+61,674)
	sprite.scale = Vector2.ONE*0.45
	actors.add_child(sprite)
	var lamps := Sprite2D.new()
	lamps.texture = preload("res://assets/art/decor/lamps.tres")
	lamps.position = Vector2(wing*680+339,38)
	lamps.scale = Vector2.ONE*0.36
	actors.add_child(lamps)

func _fixture(kind: ShopFixture.Kind, id: String, at: Vector2) -> ShopFixture:
	var fixture := FIXTURE.instantiate() as ShopFixture
	actors.add_child(fixture)
	fixture.configure(kind, id, at, ledger)
	room.mount(fixture.visual,fixture)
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

func _place_product(fixture: ShopFixture) -> void:
	var unit := Sprite2D.new()
	unit.texture = load(ledger.catalog.products[fixture.product].carry) as Texture2D
	unit.position = keeper.avatar.to_global(Vector2(14,-34))
	unit.transform = Transform2D(room.basis.affine_inverse().x,room.basis.affine_inverse().y,unit.position).scaled_local(Vector2.ONE*21.0/unit.texture.get_height())
	unit.z_index = 3060
	add_child(unit)
	var flight := create_tween().set_trans(Tween.TRANS_SINE)
	var landing := fixture.display.slot_in_world(ledger.stock[fixture.product]-1) if fixture.display else fixture.position+Vector2(0,-60)
	flight.tween_property(unit,"position",landing,0.20)
	flight.tween_callback(unit.queue_free)

func _update_guide() -> void:
	var style := ledger.style.values
	keeper.avatar.dress(String(style.outfit),"outfits")
	if interior != style.theme:
		interior = style.theme
		room.set_finish(interior)
		for i in range(wing_tiles.size()): wing_tiles[i].texture = _floor_finish(i+1)
	var event: String = ledger.book.event.get("id","")
	var tint := Color.WHITE
	if event == "outage": tint = Color("#bdc5d1")
	if event == "night": tint = Color("#dce0ef")
	room.self_modulate = tint
	for tile in wing_tiles: tile.self_modulate = tint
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
		if ledger.stock.bread > 0 or not ledger.line.is_empty() or _has_basket():
			guide = "serve"
			target = till
		elif ledger.carried.has("bread"):
			guide = "restock"
			target = fixtures[1]
		else:
			guide = "pickup"
			target = fixtures[0]
	else:
		guide = "ten" if ledger.sales < 10 else "more"
	if target and not ledger.book.skip:
		target.highlighted = true
		target.set_process(not ledger.reduced_motion)
		target.queue_redraw()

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
		if int(ledger.book.counts.playtime) % 30 == 0: ledger.book.rotate_day(Time.get_date_string_from_system())
		ShiftEvents.tick(ledger,event_rng,floori(keeper.position.x/680.0))
		if ledger.book.event.get("id","") == "chicken" and int(ledger.book.counts.playtime)-last_cluck >= 5:
			last_cluck = int(ledger.book.counts.playtime)
			sound_cue.emit("cluck")
		ledger.changed.emit()
	event_art.update_moment(ledger,keeper.position,event_clock)
	ledger.boost_time = maxf(0.0, ledger.boost_time - delta)
	var camera_x := clampf(keeper.position.x - 340, 0, 680 * (ledger.wings - 1))
	camera_offset = camera_x if ledger.reduced_motion else lerpf(camera_offset,camera_x,1.0-exp(-delta*11))
	room.track(get_viewport(),keeper.position,camera_offset,delta,ledger.reduced_motion,ledger.wings)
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
	work_delay = maxf(0, work_delay - delta)
	for fixture in fixtures:
		if not fixture.in_reach(keeper.position, REACH):
			continue
		if fixture.kind == ShopFixture.Kind.TILL:
			_ring_up(delta, floori(fixture.position.x / 680.0))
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
				if action == "fill" and not ledger.reduced_motion: _place_product(fixture)
				work_delay = float(ledger.catalog.products[fixture.product].restock_time)
				keeper.work_time = work_delay
		break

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
	shopper.avatar.scale = Vector2.ONE*0.68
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
		_build_floor()
		aisles.bake(fixtures, ledger.wings)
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
			employee.avatar.scale = Vector2.ONE*0.68
			room.mount(employee.avatar,employee,true)
			workers[role] = employee

func _floor_finish(wing: int) -> Texture2D:
	var chosen: String = ledger.style.values.theme
	var dir := "" if chosen == "classic" else "interiors/%s/" % chosen
	return load("res://assets/art/%sfloor_%d.webp" % [dir,wing]) as Texture2D

func _build_floor() -> void:
	while built_wings < ledger.wings:
		var east := 680 * built_wings
		var tile := Sprite2D.new()
		tile.texture = _floor_finish(built_wings)
		tile.centered = false
		tile.position.x = east
		tile.z_index = -1
		_wall_art(built_wings)
		var display := Sprite2D.new()
		display.position = Vector2(east+618,692)
		display.scale = Vector2.ONE*0.42
		display.texture = decoration.texture
		actors.add_child(display)
		floor_displays.append(display)
		add_child(tile)
		wing_tiles.append(tile)
		var aisle := Polygon2D.new()
		aisle.position = Vector2(east, 300)
		aisle.polygon = PackedVector2Array([Vector2(-36,0), Vector2(36,0), Vector2(36,101), Vector2(-36,101)])
		aisle.color = Color("#e6d6b6")
		add_child(aisle)
		move_child(aisle, actors.get_index())
		var arrow := Polygon2D.new()
		arrow.polygon = PackedVector2Array([Vector2(-14,42), Vector2(3,42), Vector2(3,33), Vector2(18,50), Vector2(3,67), Vector2(3,58), Vector2(-14,58)])
		arrow.color = Color("#719982")
		aisle.add_child(arrow)
		if not ledger.reduced_motion:
			tile.modulate = Color("#ffe1a1")
			create_tween().tween_property(tile, "modulate", Color.WHITE, 0.9)
		_fixture(ShopFixture.Kind.TILL, "", Vector2(east + 510, 564))
		built_wings += 1
	var width := 680 * built_wings
	end_wall.position.x = width - 13
	for wall in [back_wall, front_wall]:
		wall.position.x = width * 0.5
		var collider := wall.get_child(0) as CollisionShape2D
		var rect := collider.shape as RectangleShape2D
		rect.size.x = width
	for id: String in ledger.stock:
		if shelf_points.has(id):
			continue
		var wing := ShopRules.wing_for(id)
		var y: int = 160 + 138 * ShopRules.WINGS[wing].find(id)
		_fixture(ShopFixture.Kind.DELIVERY, id, Vector2(680 * wing + 123, y))
		_fixture(ShopFixture.Kind.SHELF, id, Vector2(680 * wing + 522, y))

func welcome(index: int) -> void:
	if not ledger.reduced_motion:
		var count := 3 if ledger.style.values.quality == "low" else 7
		for i in range(count):
			var leaf := Sprite2D.new()
			leaf.texture = preload("res://assets/art/badges/expansions.tres")
			leaf.position = Vector2(index*680+247+32*i,87)
			leaf.scale = Vector2.ONE*0.12
			leaf.z_index = 3080
			add_child(leaf)
			var fall := create_tween().set_parallel()
			fall.tween_property(leaf,"position",leaf.position+Vector2((i-count/2)*16,74+9*(i%3)),0.63)
			fall.tween_property(leaf,"rotation",(i%3-1)*0.7,0.6)
			fall.tween_property(leaf,"modulate:a",0,0.28).set_delay(0.35)
			fall.chain().tween_callback(leaf.queue_free)
	var tag := Label.new()
	tag.text = tr("stage_%d" % index)
	tag.position = Vector2(680 * index + 112, 68)
	tag.size = Vector2(456, 54)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tag.z_index = 3090
	tag.add_theme_font_size_override("font_size", 30)
	tag.add_theme_stylebox_override("normal", ShopTheme.box("#356554", 18))
	tag.add_theme_color_override("font_color", Color("#fff1d2"))
	add_child(tag)
	var tween := create_tween()
	tween.tween_interval(1.1)
	if not ledger.reduced_motion:
		tween.tween_property(tag, "modulate:a", 0.0, 0.28)
	tween.tween_callback(tag.queue_free)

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
		receipt.texture = preload("res://assets/art/decor/receipt.tres")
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
			coin.texture = preload("res://assets/ui/coin.svg")
			coin.scale = Vector2.ONE*0.32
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

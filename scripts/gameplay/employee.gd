class_name MarketEmployee
extends Node2D

enum Job { IDLE, RECEIVE, FILL, SCAN, DELIVER, INSPECT }
const TASK_POSES := ["idle","pickup","fill","scan","pickup","work"]
var job := Job.IDLE
var role := ""
var world: ShopWorld
var store: StoreLedger
var avatar := ShopAvatar.new()
var path := PackedVector2Array()
var waypoint := 0
var wait := 0.0
var key := ""
var product := ""
var buyer: MarketShopper
var turn := 0
var round_wing := 0

func setup(id: String, shop: ShopWorld) -> void:
	role = id
	world = shop
	store = shop.ledger
	position = world.aisles.clear_position(Vector2(277 + ShopRules.ROLES.keys().find(id) * 35, 630))
	add_child(avatar)
	avatar.setup(1, id)
	wait = 0.1

func _physics_process(delta: float) -> void:
	if job == Job.IDLE:
		avatar.animate(delta,Vector2.ZERO)
		wait -= delta
		if wait <= 0:
			wait = 0.5
			_choose()
		return
	if job == Job.SCAN and (not is_instance_valid(buyer) or not buyer.active or not store.tickets.has(buyer.ticket_id) or key != "scan:%d" % buyer.ticket_id):
		_finish()
		return
	var pace: float = 1.0 + 0.2 * (store.staff[role] - 1) + 0.18 * store.upgrades.get("staff_stride", 0)
	if waypoint < path.size():
		var previous := position
		position = position.move_toward(path[waypoint], 174 * pace * delta)
		if position.is_equal_approx(path[waypoint]):
			waypoint += 1
		avatar.animate(delta, (position - previous) / delta)
		return
	var efficiency: float = 1.0 + 0.24 * (store.staff[role] - 1) + 0.18 * store.upgrades.get("efficiency", 0)
	if store.book.event.get("id","") == "robot": efficiency *= 1.4
	if store.boost_time > 0:
		efficiency *= 1.3
	# Animate the time already spent at the station. Never wait for a pose
	# to finish before committing a transaction or assigning the next job.
	avatar.animate(delta, Vector2.ZERO, true, TASK_POSES[job])
	wait -= delta * efficiency
	if wait > 0:
		return
	match job:
		Job.RECEIVE:
			var limit: int = 3 + store.staff[role] + store.upgrades.get("efficiency", 0)
			while store.take_unit(product, store.staff_bag, limit):
				pass
			avatar.display_goods(store.staff_bag)
			avatar.gesture("pickup")
			if store.staff_bag.is_empty():
				_finish()
			else:
				var dock := world.station_for(ShopFixture.Kind.DELIVERY,product)
				avatar.receive_from(dock.receiving_tray.global_position,0)
				_walk(Job.FILL, world.shelf_points[product])
		Job.FILL:
			avatar.gesture("fill")
			var shelf := world.station_for(ShopFixture.Kind.SHELF,product)
			var placed := 0
			while store.put_unit(product, store.staff_bag):
				if not store.reduced_motion and placed < avatar.shown.size():
					var unit := avatar.parcel_sprites[placed]
					shelf.display.place(store.stock[product]-1,unit.global_position,
						unit.texture,avatar.unit_diameter(unit),placed)
				placed += 1
			_finish()
		Job.DELIVER:
			avatar.gesture("pickup")
			store.bulk_delivery(product, 2 + store.staff[role] + store.upgrades.get("efficiency", 0))
			_finish()
		Job.INSPECT:
			store.boost_time = 3.0 + 3.0 * store.staff[role]
			_finish()
		Job.SCAN:
			avatar.gesture("scan",0.18)
			if not world.serve(buyer, delta * efficiency,true):
				_finish()
			elif buyer.state == MarketShopper.State.LEAVING:
				avatar.gesture("thanks",0.38)

func _choose() -> void:
	match role:
		"cashier":
			for ticket_id in store.line:
				if store.slot(ticket_id) != 0:
					continue
				var shopper := world.find_customer(ticket_id)
				if shopper and shopper.state in [MarketShopper.State.QUEUEING, MarketShopper.State.PAYING]:
					buyer = shopper
					_assign("scan:%d" % ticket_id, Job.SCAN, store.layout.cashier(shopper.home))
					return
		"stocker", "warehouse":
			var lowest := 1.0
			product = ""
			for id: String in store.stock:
				var ratio: float
				if role == "stocker":
					var occupied := store.stock[id] + store.carried.count(id)
					ratio = float(occupied) / store.capacity[id]
					if store.returns[id] + store.depot[id] == 0 and store.money < int(store.catalog.products[id].purchase):
						continue
				else:
					ratio = float(store.depot[id]) / store.depot_limit()
					if store.money < ShopRules.FLOAT_CASH + int(store.catalog.products[id].purchase):
						continue
				if ratio < lowest:
					lowest = ratio
					product = id
			if not product.is_empty():
				var next := Job.RECEIVE if role == "stocker" else Job.DELIVER
				_assign(role + ":" + product, next, world.delivery_points[product])
		"manager":
			turn = (turn + 1) % 2
			if turn == 0: round_wing = (round_wing+1) % store.wings
			var stop := DepartmentLayout.origin(round_wing) + Vector2(322,130 if turn==0 else 585)
			_assign("inspection", Job.INSPECT, world.aisles.clear_position(stop))

func _assign(task: String, next: Job, destination: Vector2) -> void:
	if world.tasks.reserve(task, role):
		key = task
		_walk(next, destination)

func _walk(next: Job, goal: Vector2) -> void:
	job = next
	path = world.aisles.route(position, goal)
	waypoint = 0
	wait = 0.45
	if path.is_empty():
		_finish()

func relocate() -> void:
	position = world.aisles.clear_position(position)
	match job:
		Job.RECEIVE,Job.DELIVER: _walk(job,world.delivery_points[product])
		Job.FILL: _walk(job,world.shelf_points[product])
		Job.SCAN:
			if is_instance_valid(buyer): _walk(job,store.layout.cashier(buyer.home))
			else: _finish()
		Job.INSPECT:
			if not path.is_empty(): _walk(job,world.aisles.clear_position(path[-1]))

func repath() -> void:
	position = world.aisles.clear_position(position)
	if waypoint < path.size():
		_walk(job, path[-1])

func _finish() -> void:
	if role == "stocker" and not store.staff_bag.is_empty():
		for id in store.staff_bag:
			store.returns[id] += 1
		store.staff_bag.clear()
		store.changed.emit()
	avatar.display_goods([])
	world.tasks.release(key, role)
	key = ""
	job = Job.IDLE
	wait = 0.3
	avatar.animate(0.0, Vector2.ZERO)

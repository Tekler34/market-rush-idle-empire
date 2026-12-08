extends SceneTree

# Run with --fixed-fps 60. The driver uses the same keeper, shopper, staffing
# and purchasing code as the mobile game. Parameters are supplied after --.
var world: ShopWorld
var elapsed := 0
var duration := 1500
var pace := 1.0
var seed_value := 17
var claim_rewards := false
var times := {"sale": -1.0, "upgrade": -1.0, "cashier": -1.0, "stocker": -1.0, "wing": -1.0}
var route := PackedVector2Array()
var waypoint := 0
var destination := Vector2.INF
var mode := "receive"
var item := "bread"
var linger := 0
var checkout_start := 0
var world_scene := preload("res://scenes/main/shop.tscn")

func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg == "--rewards": claim_rewards = true
		if arg.begins_with("--seconds="): duration = maxi(1, arg.get_slice("=", 1).to_int())
		if arg.begins_with("--pace="): pace = clampf(arg.get_slice("=", 1).to_float(), 0.2, 1.0)
		if arg.begins_with("--seed="): seed_value = arg.get_slice("=", 1).to_int()
	run.call_deferred()

func run() -> void:
	var scene := world_scene.instantiate()
	scene.save_prefix = ""
	world = scene.get_node("ShopView/Store")
	world.seed_override = seed_value
	root.add_child(scene)
	while elapsed < duration * 60 and times.wing < 0:
		await physics_frame
		elapsed += 1
		var s := world.ledger
		if claim_rewards and elapsed % 600 == 0:
			for id: String in ShiftBook.MISSIONS: s.claim(id,s.book.day,null)
			for id: String in s.book.badges: s.claim(id,s.book.day,null)
		if s.sales > 0 and times.sale < 0:
			times.sale = elapsed / 60.0
		if times.upgrade < 0:
			_buy("upgrade", "carry", "upgrade")
		elif times.cashier < 0:
			_buy("staff", "cashier", "cashier")
		elif times.stocker < 0:
			_buy("staff", "stocker", "stocker")
		else:
			_buy("wing", "east", "wing")
		if times.stocker < 0:
			_drive(s)
		else:
			world.keeper.stick = Vector2.ZERO
	print("rewards=%s claims=%d seed=%d pace=%.2f seconds=%s sales=%d wallet=%d" % [claim_rewards,int(world.ledger.book.counts.claims),seed_value, pace, JSON.stringify(times), world.ledger.sales, world.ledger.money])
	quit(0 if times.wing >= 0 else 1)

func _buy(kind: String, id: String, event: String) -> void:
	var s := world.ledger
	if s.can_buy(kind, id, s.rank_of(kind, id)):
		if s.buy(kind, id, s.rank_of(kind, id)):
			times[event] = elapsed / 60.0

func _drive(s: StoreLedger) -> void:
	var goal: Vector2
	match mode:
		"receive": goal = world.delivery_points[item]
		"fill": goal = world.shelf_points[item]
		_: goal = world.till.position + world.till.work_point()
	if destination != goal:
		destination = goal
		route = world.aisles.route(world.keeper.position, goal)
		waypoint = 0
		linger = 0
	# Follow the grid using the actual CharacterBody, skipping redundant
	# waypoints on straight aisle segments.
	while waypoint < route.size() and world.keeper.position.distance_to(route[waypoint]) < 12:
		waypoint += 1
	if waypoint < route.size():
		world.keeper.stick = world.keeper.position.direction_to(route[waypoint]) * pace
		return
	world.keeper.stick = Vector2.ZERO
	linger += 1
	match mode:
		"receive":
			if s.carried.size() == s.carry_limit() or linger > 140:
				mode = "fill"
		"fill":
			if s.carried.is_empty() or linger > 160:
				mode = "checkout"
				checkout_start = s.sales
		"checkout":
			if s.staff.has("cashier") or linger > 840 or (s.sales > checkout_start and s.stock[item] == 0 and s.line.is_empty()):
				mode = "receive"
				item = "milk" if item == "bread" else "bread"

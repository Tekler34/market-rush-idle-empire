extends SceneTree

const MAIN := preload("res://scenes/main/shop.tscn")
var passed := 0
var failures := 0
var prefix := "user://qa-management-%d" % OS.get_process_id()

func _initialize() -> void:
	run.call_deferred()

func verify(ok: bool, description: String) -> void:
	if ok:
		passed += 1
	else:
		failures += 1
		printerr("FAIL ", description)

func run() -> void:
	if "--android-fixture" in OS.get_cmdline_user_args():
		var fixture := StoreLedger.new()
		fixture.money = 1450
		fixture.sales = 63
		fixture.units_sold = 88
		fixture.xp = 63
		fixture.language = "en"
		var dest := ShopSave.new(OS.get_environment("TEMP").path_join("market-m2-qa"))
		quit(0 if dest.save(fixture) else 1)
		return
	_model()
	_localization()
	_saves()
	await _world()
	for suffix: String in [".0", ".1", ".0.tmp", ".1.tmp"]:
		if FileAccess.file_exists(prefix + suffix):
			DirAccess.remove_absolute(prefix + suffix)
	print("Management: %d passed, %d failed" % [passed, failures])
	quit(1 if failures else 0)

func _model() -> void:
	var s := StoreLedger.new()
	verify(not s.buy("staff", "cashier", 0), "XP gate")
	s.xp = 500
	s.money = 100000
	for kind: String in ["staff", "upgrade"]:
		var keys := ShopRules.ROLES.keys() if kind == "staff" else ShopRules.UPGRADES.keys()
		for id: String in keys:
			var before := s.money
			var price := s.price(kind, id)
			verify(s.buy(kind, id, 0) and s.money == before - price, kind + " " + id)
			verify(not s.buy(kind, id, 0), "stale purchase " + id)
			verify(s.buy(kind, id, 1), "rank two " + id)
	verify(s.carry_limit() == 8 and s.capacity.bread == 16 and s.depot_limit() == 12, "capacity benefits")
	for i in range(1, ShopRules.WINGS.size()):
		var extra: String = ShopRules.WINGS[i][1]
		verify(not s.buy("product", extra, 0), "future wing product")
		verify(s.buy("wing", "east", i) and not s.buy("wing", "east", i), "expand exactly once")
		for id: String in ShopRules.WINGS[i]:
			if not s.stock.has(id):
				verify(s.buy("product", id, 0) and not s.buy("product", id, 0), "unlock " + id)
	verify(s.stock.size() == 11 and s.wings == 5, "all products and stages reachable")
	s.money = s.price("upgrade", "carry") + ShopRules.FLOAT_CASH - 1
	verify(not s.buy("upgrade", "carry", 2), "operating float prevents bankruptcy")
	var tasks := StaffTasks.new()
	verify(tasks.reserve("lane1", "cashier") and not tasks.reserve("lane1", "manager"), "exclusive task owner")
	verify(not tasks.reserve("lane2", "cashier"), "single task per employee")
	tasks.release("lane1", "manager")
	verify(not tasks.reserve("lane1", "manager"), "foreign release ignored")
	tasks.release("lane1", "cashier")
	verify(tasks.reserve("lane1", "manager"), "released task reusable")
	var ids: Array[int] = []
	for i in range(3):
		s.pickup("bread")
		s.restock("bread")
		var ticket := s.open_ticket(10)
		s.reserve(ticket, "bread")
		s.collect(ticket)
		s.enqueue(ticket, 1 if i == 2 else 0)
		ids.append(ticket)
	verify(s.checkout(ids[1]) == 0 and s.checkout(ids[2]) == 5, "parallel checkouts preserve per-lane FIFO")

func _localization() -> void:
	var keys: Array[String] = ["budget_hint", "rank_change", "coin_cost", "save_failed",
		"wing_open", "office_level", "visit", "hire_cost", "language", "desc_language", "reduce_motion", "desc_reduce_motion"]
	for role: String in ShopRules.ROLES:
		keys.append("item_" + role)
		keys.append("desc_" + role)
	for id: String in ShopRules.UPGRADES:
		keys.append("item_" + id)
		keys.append("benefit_" + id)
	for page: String in MarketOffice.TABS:
		keys.append("tab_" + page)
	for i in range(ShopRules.WINGS.size()):
		keys.append("stage_%d" % i)
	var pattern := RegEx.new()
	pattern.compile('tr\\\\("([a-z_]+)"\\\\)')
	for path: String in ["res://scripts/ui/shop.gd", "res://scripts/ui/office.gd", "res://scripts/gameplay/fixture.gd"]:
		for match_result in pattern.search_all(FileAccess.get_file_as_string(path)):
			keys.append(match_result.get_string(1))
	for locale: String in ["en", "tr"]:
		TranslationServer.set_locale(locale)
		for key in keys:
			verify(String(TranslationServer.translate(key)) != key, "UI key " + locale + "/" + key)

func _write(path: String, value: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(value)
	f.close()

func _envelope(data: Dictionary, generation: int) -> String:
	var body := JSON.stringify(data)
	return JSON.stringify({"generation": generation, "body": body, "digest": ("%d|" % generation + body).sha256_text()})

func _saves() -> void:
	var s := StoreLedger.new()
	s.sales = 55
	s.xp = 55
	s.units_sold = 60
	s.money = 2000
	s.buy("staff", "cashier", 0)
	s.buy("wing", "east", 1)
	s.buy("product", "eggs", 0)
	s.buy("upgrade", "shelf", 0)
	s.language = "tr"
	s.reduced_motion = true
	s.bulk_delivery("eggs", 3)
	s.pickup("bread")
	s.restock("bread")
	var ticket := s.open_ticket(10)
	s.reserve(ticket, "bread")
	s.collect(ticket)
	s.take_unit("milk", s.staff_bag, 4)
	s.pickup("fruit")
	var files := ShopSave.new(prefix)
	verify(files.save(s), "first generation")
	var old_money := s.money
	s.bulk_delivery("fruit", 2)
	verify(files.save(s) and files.generation == 2, "alternate slot")
	var recovered := StoreLedger.new()
	verify(ShopSave.new(prefix).restore(recovered), "restore latest")
	verify(recovered.money == s.money and recovered.returns.bread == 1 and recovered.returns.milk == 1, "reconcile in-flight goods once")
	verify(recovered.staff == s.staff and recovered.upgrades == s.upgrades and recovered.carried == s.carried, "staff upgrades and basket round trip")
	verify(recovered.stock == s.stock and recovered.depot == s.depot and recovered.wings == 2 and recovered.capacity.eggs == 12, "physical expansion round trip")
	verify(recovered.language == "tr" and recovered.reduced_motion and recovered.last_active_utc > 0, "settings and UTC")
	_write(prefix + ".1", "{")
	_write(prefix + ".0.tmp", "interrupted write")
	var backup := ShopSave.new(prefix)
	verify(backup.restore(recovered) and recovered.money == old_money, "corruption fallback and incomplete temp ignored")
	verify(backup.save(recovered), "replace corrupted inactive slot")
	var data := files.snapshot(s)
	data.money = -15
	_write(prefix + ".1", _envelope(data, 20))
	verify(ShopSave.new(prefix).restore(recovered) and recovered.money == old_money, "invalid signed values rejected")
	var legacy := {"version": 1, "money": 319, "sales": 2, "units": 2, "stock": {"bread": 3, "milk": 2},
		"returns": {"bread": 1, "milk": 0}, "carried": ["milk"], "utc": 12345}
	_write(prefix + ".1", _envelope(legacy, 25))
	var migrated := StoreLedger.new()
	verify(ShopSave.new(prefix).restore(migrated) and migrated.xp == 2 and migrated.money == 319 and migrated.stock.bread == 3, "schema 1 migration")
	_write(prefix + ".0", "x")
	_write(prefix + ".1", "y")
	verify(not ShopSave.new(prefix).restore(StoreLedger.new()), "both slots corrupt opens fresh")

func _world() -> void:
	var scene := MAIN.instantiate()
	scene.save_prefix = prefix
	var world: ShopWorld = scene.get_node("ShopView/Store")
	world.seed_override = 41
	root.add_child(scene)
	var s := world.ledger
	s.xp = 115
	s.sales = 115
	s.units_sold = 120
	s.money = 5500
	for role: String in ShopRules.ROLES:
		verify(s.buy("staff", role, 0), "hire visible " + role)
	verify(s.buy("upgrade", "stride", 0) and world.keeper.walk_speed > 268, "player shoes applied")
	verify(s.buy("wing", "east", 1) and s.buy("product", "eggs", 0), "build wing and egg department")
	verify(world.delivery_points.has("eggs") and world.shelf_points.has("fruit") and world.customer_limit == 7, "new fixtures and pool ceiling")
	var paid_at_east := false
	var cashier_moved := false
	var had_goods := false
	var had_delivery := false
	var boosted := false
	for i in range(60 * 155):
		await physics_frame
		for shopper in world.pool:
			if shopper.home == 1 and shopper.state == MarketShopper.State.LEAVING:
				paid_at_east = true
		cashier_moved = cashier_moved or world.workers.cashier.position.x > 430
		had_goods = had_goods or not s.staff_bag.is_empty()
		had_delivery = had_delivery or s.depot.milk > 0
		boosted = boosted or s.boost_time > 0
	verify(s.sales > 118 and cashier_moved and had_goods, "unattended stocker and cashier produce sales")
	verify(paid_at_east and had_delivery and boosted, "east checkout, warehouse and manager operate")
	verify(world.pool.size() <= world.customer_limit, "bounded pool after expansion")
	scene.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	scene.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	var snapshot_money := s.money
	var snapshot_sales := s.sales
	root.remove_child(scene)
	scene.free()
	var next := MAIN.instantiate()
	next.save_prefix = prefix
	root.add_child(next)
	var restarted: ShopWorld = next.get_node("ShopView/Store")
	verify(restarted.ledger.money == snapshot_money and restarted.ledger.sales == snapshot_sales, "fresh app scene restores exact wallet")
	verify(restarted.workers.size() == 4 and restarted.shelf_points.has("eggs"), "rebuild employees and floor on restart")
	restarted.ledger.xp = 500
	restarted.ledger.sales = 500
	restarted.ledger.units_sold = 600
	restarted.ledger.money = 20000
	for i in range(2, 5):
		verify(restarted.ledger.buy("wing", "east", i), "build physical wing %d" % (i + 1))
	for group: Array in ShopRules.WINGS:
		for id: String in group:
			if not restarted.ledger.stock.has(id):
				restarted.ledger.buy("product", id, 0)
	verify(restarted.shelf_points.size() == 11 and restarted.delivery_points.size() == 11, "all departments have physical shelving and receiving")
	var far_route := restarted.aisles.route(restarted.keeper.position, restarted.shelf_points.electronics)
	verify(not far_route.is_empty() and restarted.customer_limit == 13, "continuous floor between five stages")
	root.remove_child(next)
	next.free()

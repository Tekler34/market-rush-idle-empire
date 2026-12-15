extends SceneTree

const FIRST := "regular/1"
const SECOND := "regular/2"
const SHOP := {"bread": 0, "milk": 0}
var passed := 0
var failed := 0
var folder := "user://visits-test-" + str(Time.get_ticks_usec())

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, detail: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error(detail)

func write_slot(path: String, data: Dictionary, generation: int) -> void:
	var body := JSON.stringify(data)
	var envelope := {"body": body, "generation": generation,
		"digest": ("%d|" % generation + body).sha256_text()}
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(envelope))
	file.close()

func model() -> void:
	var pages := VisitBook.new()
	check(pages.size() == 0 and pages.snapshot().is_empty(), "new store has no visit history")
	check(pages.last_sale_for(FIRST) == 0 and pages.count_for(FIRST) == 0 and pages.last_product_for(FIRST) == "", "unknown profile")
	check(VisitBook.identity("regular", 1) == FIRST and VisitBook.identity("regular", 2) == SECOND, "stable slots")
	check(VisitBook.identity("new", 1) == "" and VisitBook.identity("regular", 3) == "", "known cast only")
	for id: String in ["", "0", "worker/1", "regular/0", "regular/3", "regular/01", "regular/1/2", "/1", "vip/-1"]:
		check(not pages.record(id, "bread", 1, SHOP), "reject id " + id)
	check(not pages.record(FIRST, "eggs", 1, SHOP), "unlicensed product")
	check(not pages.record(FIRST, "bread", 0, SHOP), "zero sale")
	check(pages.record(FIRST, "bread", 7, SHOP), "first identified visit after gaps")
	var earlier := pages.snapshot()
	check(not pages.record(SECOND, "milk", 7, SHOP) and not pages.record(FIRST, "milk", 6, SHOP), "stale attribution")
	check(pages.record(SECOND, "milk", 8, SHOP) and pages.record(FIRST, "milk", 11, SHOP), "independent repeat")
	check(pages.size() == 2 and pages.count_for(FIRST) == 2 and pages.count_for(SECOND) == 1, "distinct histories")
	check(pages.last_sale_for(FIRST) == 11 and pages.last_product_for(FIRST) == "milk", "latest product")
	check(earlier[FIRST] == [1, 7, "bread"], "snapshot does not alias live counters")
	var data := pages.snapshot()
	var fresh := VisitBook.decode(data, SHOP, 11)
	check(fresh != null and fresh.snapshot() == data, "valid sparse history")
	data[FIRST][0] = 500
	check(fresh.count_for(FIRST) == 2 and pages.count_for(FIRST) == 2, "load and save detach rows")
	check(not fresh.record(SECOND, "bread", 11, SHOP), "restore high water mark")

func invalid_data() -> void:
	var invalid := [
		null, [], 2, {2: [1, 1, "bread"]}, {"regular/01": [1, 1, "bread"]},
		{"fake/1": [1, 2, "bread"]}, {FIRST: null}, {FIRST: [1]}, {FIRST: [1, 1, "bread", 1]},
		{FIRST: [true, 1, "bread"]}, {FIRST: [1, "1", "bread"]}, {FIRST: [1, 1, 1]},
		{FIRST: [-1, 2, "bread"]}, {FIRST: [0, 1, "bread"]}, {FIRST: [0.5, 2, "bread"]},
		{FIRST: [1, 1.5, "milk"]}, {FIRST: [2, 1, "bread"]}, {FIRST: [1, 11, "bread"]},
		{FIRST: [1, 1, "eggs"]}, {FIRST: [1, 1, "milk"], SECOND: [1, 1, "bread"]},
		{FIRST: [2, 2, "milk"], SECOND: [2, 3, "milk"], "vip/1": [1, 10, "bread"]}
	]
	var excess := {}
	for i in 21: excess[str(i)] = [1, i + 1, "milk"]
	invalid.append(excess)
	for i in invalid.size():
		check(VisitBook.decode(invalid[i], SHOP, 10) == null, "malformed history %d" % i)

func bounded() -> void:
	var identities: Array[String] = []
	for personality: String in CustomerTypes.DATA:
		for slot in range(1, VisitBook.PER_PERSONALITY + 1):
			identities.append(VisitBook.identity(personality, slot))
	check(identities.size() == 20, "fixed local roster")
	var pages := VisitBook.new()
	for i in 50000:
		if not pages.record(identities[i % identities.size()], "milk", i + 1, SHOP):
			check(false, "visit failed at %d" % i)
			return
	for id in identities:
		check(pages.count_for(id) == 2500, "per-identity count " + id)
	var payload := JSON.stringify(pages.snapshot())
	var bytes := payload.to_utf8_buffer().size()
	print("Visit book after 50000 model writes: %d profiles, %d JSON bytes" % [pages.size(), bytes])
	check(pages.size() == 20 and bytes < 1024, "bounded save size")
	var fresh := VisitBook.decode(JSON.parse_string(payload), SHOP, 50000)
	check(fresh != null and fresh.snapshot() == pages.snapshot(), "all slots round-trip")
	check(pages.regular_count() == 20 and pages.repeat_visits() == 49980 and fresh.repeat_visits() == 49980, "bounded identities with long paid history")
	check(fresh.snapshot()[FIRST][0] is int and fresh.snapshot()[FIRST][1] is int, "integer normalization")
	# Even long-running stores have a fixed number of rows. Probe near the
	# largest supported sale number with the longest current product key.
	const LIMIT := 9007199254740991
	var dense := {}
	for i in identities.size():
		dense[identities[i]] = [400000000000000, LIMIT - i, "electronics"]
	var encoded := JSON.stringify(dense)
	var loaded := VisitBook.decode(JSON.parse_string(encoded), {"electronics": 0}, LIMIT)
	check(loaded != null and loaded.snapshot() == dense, "large ledger round-trip")
	check(loaded.regular_count() == 20 and loaded.repeat_visits() == 7999999999999980, "large return totals preserve exact integer precision")
	check(encoded.to_utf8_buffer().size() < 1536, "long receipt numbers still fit")
	check(not pages.record(FIRST, "bread", LIMIT + 1, SHOP), "past exact integer range")

func migrate() -> void:
	var legacy := StoreLedger.new()
	legacy.sales = 60
	legacy.xp = 60
	legacy.units_sold = 81
	legacy.money = 2400
	legacy.book.add("sales", 60)
	legacy.book.add("units", 81)
	check(legacy.buy("wing", "east", 1) and legacy.buy("staff", "cashier", 0), "progressed store")
	check(legacy.buy("upgrade", "carry", 0) and legacy.pickup("fruit"), "basket and upgrade")
	legacy.layout.set_at("rack/bread", Vector2(360, 252))
	legacy.stock.milk = 3
	legacy.reduced_motion = true
	legacy.language = "tr"
	var current := ShopSave.new(folder + "/legacy")
	var old := current.snapshot(legacy)
	check(ShopSave.VERSION == 4 and not old.has("visits"), "no payload until first record")
	for version in range(1, 5):
		var data := old.duplicate(true)
		data.version = version
		if version < 4: data.erase("style")
		if version < 3: data.erase("book")
		if version < 4:
			data.erase("layout")
			data.erase("trade")
		if version == 1:
			data = {"version": 1, "money": 500, "sales": 8, "units": 9, "stock": {"bread": 2, "milk": 0},
				"returns": {"bread": 0, "milk": 0}, "carried": ["milk"], "utc": 12345}
		write_slot(current.base + ".0", data, version)
		var restored := StoreLedger.new()
		restored.visits.record(FIRST, "milk", 1, SHOP)
		check(current.restore(restored), "restore schema %d" % version)
		check(restored.sales == data.sales and restored.money == data.money and restored.visits.size() == 0, "legacy has no attributed visits")
		if version == 4:
			var round_trip := current.snapshot(restored)
			round_trip.erase("utc")
			data.erase("utc")
			# Legacy ShiftBook counters can be floats after Godot JSON loading.
			# Compare both save bodies as decoded JSON, including every nested field.
			check(JSON.parse_string(JSON.stringify(round_trip)) == JSON.parse_string(JSON.stringify(data)), "schema 4 preserved")

func recovery() -> void:
	var saves := ShopSave.new(folder + "/active")
	var s := StoreLedger.new()
	s.sales = 60
	s.xp = 60
	s.units_sold = 60
	s.staff.cashier = 1
	s.staff.stocker = 1
	s.stock.milk = 8
	s.stock.bread = 8
	check(s.visits.record(FIRST, "milk", 58, s.stock) and s.visits.record(FIRST, "bread", 60, s.stock), "seed named history")
	check(saves.save(s), "save existing history")
	var damaged := saves.snapshot(s)
	damaged.visits[FIRST][1] = 61
	damaged.money += 123
	write_slot(saves.base + ".1", damaged, 2)
	write_slot(saves.base + ".1.tmp", saves.snapshot(s), 3)
	var recovered := StoreLedger.new()
	var file := ShopSave.new(saves.base)
	check(file.restore(recovered) and file.generation == 1, "malformed but signed new slot and orphan ignored")
	check(recovered.money == s.money and recovered.visits.snapshot() == s.visits.snapshot(), "no partial restore")
	check(not recovered.visits.record(SECOND, "milk", 60, s.stock), "no replay after restart")
	check(recovered.prepare_offline(recovered.last_active_utc + 300, file), "pending offline earnings")
	var resumed := StoreLedger.new()
	check(file.restore(resumed) and not resumed.book.pending.is_empty(), "pending after restart")
	check(resumed.claim_offline(file) and resumed.sales > s.sales, "offline proceeds")
	check(file.restore(resumed) and resumed.visits.snapshot() == s.visits.snapshot(), "offline totals never invent visitors")
	check(not resumed.claim_offline(file) and resumed.visits.count_for(FIRST) == 2, "no repeated claims")

func run() -> void:
	if DirAccess.make_dir_absolute(folder) != OK:
		push_error("Could not reserve an isolated test folder")
		quit(1)
		return
	model()
	invalid_data()
	bounded()
	migrate()
	recovery()
	for path in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(path))
	DirAccess.remove_absolute(folder)
	print("Visit book: %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))

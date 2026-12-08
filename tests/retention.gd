extends SceneTree

var passed := 0
var failed := 0
var folder := "user://m3-test-"+str(Time.get_ticks_usec())
var slot: ShopSave
const MAIN := preload("res://scenes/main/shop.tscn")

func check(condition: bool,message: String) -> void:
	if condition: passed += 1
	else:
		failed += 1
		push_error(message)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if "--chicken-fixture" in OS.get_cmdline_user_args():
		var fixture := automated()
		fixture.book.add("sales",fixture.sales)
		fixture.book.add("units",fixture.units_sold)
		fixture.book.add("employees",2)
		fixture.book.add("cashier")
		fixture.language = "tr"
		ShiftEvents.begin(fixture,"chicken",0)
		var destination := ShopSave.new(OS.get_environment("TEMP").path_join("market-m3-chicken"))
		quit(0 if destination.save(fixture) else 1)
		return
	DirAccess.make_dir_recursive_absolute(folder)
	slot = ShopSave.new(folder+"/book")
	test_missions()
	test_offline()
	test_events()
	test_shoppers()
	test_catalog()
	test_migration()
	for name in DirAccess.get_files_at(folder): DirAccess.remove_absolute(folder.path_join(name))
	DirAccess.remove_absolute(folder)
	print("Retention: %d passed, %d failed" % [passed,failed])
	quit(int(failed > 0))

func test_missions() -> void:
	var s := StoreLedger.new()
	var b := s.book
	b.rotate_day("2026-12-08")
	b.add("sales",10)
	check(b.progress("ten") == 10 and b.progress("shift") == 10,"live sales and daily")
	check(b.badges.has("sales_0") and b.counts.badges == 1,"bronze stamp unlocks once")
	for id: String in ["ten","sales_0","shift"]:
		var start := s.money
		var prize := b.reward(id,b.day)
		check(s.claim(id,b.day,slot) and s.money == start+prize,"commit "+id)
		check(not s.claim(id,b.day,slot),"duplicate "+id)
		var restored := StoreLedger.new()
		check(ShopSave.new(slot.base).restore(restored) and restored.money == s.money and not restored.claim(id,b.day,slot),"durable "+id)
	b.rotate_day("2026-12-07")
	check(b.day == "2026-12-08" and b.claimed("shift"),"backward day retained")
	b.rotate_day("2026-12-12")
	check(b.progress("shift")==0 and not b.claimed("shift") and b.claimed("ten"),"forward day keeps permanent claims")
	b.add("sales",10)
	check(not s.claim("shift","2026-12-08",slot) and s.claim("shift",b.day,slot),"reject stale daily button")
	var broken := ShopSave.new(folder+"/missing/no-file")
	b.add("move")
	var wallet := s.money
	check(not s.claim("move",b.day,broken) and not b.claimed("move") and s.money == wallet,"failed reward commit rolled back")
	check(s.claim("move",b.day,slot),"retry failed mission")
	check(not ShiftBook.valid_date("2026-02-29") and ShiftBook.valid_date("2024-02-29"),"valid leap dates")
	var rep := b.reputation
	for i in range(8): b.score(90,true,9,0,false)
	check(b.reputation < rep,"bad visits change reputation")
	for i in range(30): b.score(0,false,0,3,true)
	check(b.reputation >= 95 and b.stars()==5 and b.counts.highest>=95,"reputation recoverable")
	var saved := b.snapshot()
	saved.counts.units = -1
	check(not b.valid(saved),"invalid counters rejected")

func automated() -> StoreLedger:
	var s := StoreLedger.new()
	s.xp = 60
	s.sales = 60
	s.units_sold = 60
	s.staff.assign({"cashier":1,"stocker":1})
	s.last_active_utc = 10000
	s.stock.bread = 4
	s.depot.milk = 2
	return s

func test_offline() -> void:
	var s := automated()
	check(OfflineShift.estimate(s,0).is_empty() and OfflineShift.estimate(s,9999).is_empty(),"bad/backward clock")
	s.staff.erase("cashier")
	check(OfflineShift.estimate(s,40000).is_empty(),"cashier required")
	s.staff.assign({"cashier":1})
	check(OfflineShift.estimate(s,40000).is_empty(),"stocker required")
	s.staff.stocker = 1
	s.last_active_utc = 0
	check(OfflineShift.estimate(s,40000).is_empty(),"missing timestamp")
	s.last_active_utc = 10000
	var p := OfflineShift.estimate(s,999999999)
	var info: Dictionary = p.summary
	check(info.away == 28800 and info.items == 6 and info.revenue == 38 and info.costs == 6 and info.net == 32,"bounded prepaid inventory")
	check(OfflineShift.estimate(s,999999999) == p and s.stock.bread == 4,"pure deterministic estimate")
	var ticket := s.open_ticket(20)
	s.reserve(ticket,"bread")
	check(OfflineShift.estimate(s,40000).summary.items == 5,"live reservation retained across suspension")
	s.abandon(ticket)
	s.staff.warehouse = 1
	s.money = 0
	s.stock.bread = 0
	s.depot.milk = 0
	check(OfflineShift.estimate(s,40000).is_empty(),"cannot buy without purchasing power")
	s.money = 40
	var replenished := OfflineShift.estimate(s,40000)
	check(replenished.summary.items > 6 and replenished.summary.net == replenished.summary.margin,"replenishment and wages paid")
	s = automated()
	var broken := ShopSave.new(folder+"/absent/offline")
	check(not s.prepare_offline(40000,broken) and s.stock.bread == 4 and s.book.pending.is_empty() and s.last_active_utc==10000,"prepare commit interrupted")
	var offline_slot := ShopSave.new(folder+"/offline")
	check(s.prepare_offline(40000,offline_slot) and s.stock.bread == 0 and s.money == 250,"pending receivable and inventory atomic")
	check(s.prepare_offline(40000,offline_slot) and s.book.pending.items==6,"same pending summary")
	var fresh := StoreLedger.new()
	offline_slot = ShopSave.new(offline_slot.base)
	check(offline_slot.restore(fresh) and fresh.book.pending.net == 32 and fresh.stock.bread==0,"restart before claim")
	check(not fresh.claim_offline(broken) and fresh.money==250 and fresh.sales==60 and fresh.book.pending.net==32,"failed reward commit restores summary and totals")
	check(fresh.claim_offline(offline_slot) and fresh.money==282 and fresh.sales==66 and fresh.book.counts.offline==32,"settled once")
	fresh = StoreLedger.new()
	check(offline_slot.restore(fresh) and not fresh.claim_offline(offline_slot) and fresh.book.counts.offline==32,"restart cannot double credit")
	check(OfflineShift.estimate(fresh,fresh.last_active_utc-3600).is_empty(),"no income during clock rollback")

func test_events() -> void:
	for id: String in ShiftEvents.DATA:
		var s := automated()
		var rng := RandomNumberGenerator.new()
		rng.seed = 77
		check(ShiftEvents.begin(s,id,0) and not ShiftEvents.begin(s,"cart",0),"exclusive event "+id)
		var wallet := s.money
		if id == "night":
			s.stock.milk = 1
			var n := s.open_ticket(8)
			check(s.reserve(n,"milk"),"discount budget")
			ShiftEvents.finish(s,false)
			check(s.collect(n) and s.enqueue(n) and s.checkout(n)==7,"reservation locks quoted price")
		elif id in ["delivery","chicken","outage"]:
			ShiftEvents.interact(s)
			ShiftEvents.interact(s)
			check(s.money == wallet+int(ShiftEvents.DATA[id][3]) and s.book.counts.events==1,"single interaction bonus "+id)
			if id == "delivery": check(s.depot.milk<=s.depot_limit(),"delivery capacity bound")
		elif ShiftEvents.GUEST.has(id):
			ShiftEvents.paid(s,ShiftEvents.GUEST[id],false)
			check(not s.book.event.is_empty(),"only designated guest qualifies")
			ShiftEvents.paid(s,ShiftEvents.GUEST[id],true)
		elif id == "cart":
			s.sales += 3
			ShiftEvents.paid(s,"regular",false)
		else:
			s.sales += 1
			for second in range(int(ShiftEvents.DATA[id][1])): ShiftEvents.tick(s,rng,0)
		check(s.book.event.is_empty() and s.book.cooldowns.has(id) and not ShiftEvents.eligible(s,id),"resolved and cooling "+id)
	var s := automated()
	var rng := RandomNumberGenerator.new()
	rng.seed = 22
	s.book.next_event = 1
	ShiftEvents.tick(s,rng,0)
	check(ShiftEvents.valid(s.book.event) and not s.book.event.is_empty(),"eligible schedule")
	check(not ShiftEvents.valid({"id":"chicken","left":0}),"damaged event rejected")

func test_shoppers() -> void:
	var scene := MAIN.instantiate()
	scene.save_prefix = ""
	var w := scene.get_node("ShopView/Store") as ShopWorld
	w.seed_override = 18
	root.add_child(scene)
	var shopper := w.pool[0]
	for id: String in CustomerTypes.DATA:
		w.ledger.book.event = {"id":"mystery","wing":0,"credited":false,"start":0,"left":30,"sent":true}
		shopper.enter(false,id)
		var t := w.ledger.tickets[shopper.ticket_id]
		check(t.personality == id and shopper.wanted <= CustomerTypes.DATA[id][5] and shopper.speed>0 and shopper.patience>0,"pooled profile "+id)
		check(t.budget >= int(w.ledger.catalog.products[shopper.favorite].sale),"affordable first choice "+id)
		w.ledger.abandon(shopper.ticket_id)
		shopper.deactivate()
	w.ledger.book.event = {}
	root.remove_child(scene)
	scene.free()

func test_catalog() -> void:
	check(ShiftBook.SERIES.size()*3 >= 40,"collection size")
	for locale: String in ["en","tr"]:
		TranslationServer.set_locale(locale)
		var keys: Array[String] = []
		for id: String in ShiftBook.MISSIONS: keys.append("m_"+id)
		for metric: String in ShiftBook.SERIES: keys.append("stat_"+metric)
		for id: String in ShiftBook.STAT_KEYS: keys.append("stat_"+id)
		for id: String in ShiftEvents.DATA:
			keys.append("e_"+id)
			keys.append("do_"+id)
		for id: String in CustomerTypes.RARE: keys.append("who_"+id)
		for key in keys: check(TranslationServer.translate(key) != key,locale+" "+key)

func test_migration() -> void:
	var s := automated()
	var persist := ShopSave.new(folder+"/old")
	var legacy := persist.snapshot(s)
	legacy.erase("book")
	legacy.version = 2
	var body := JSON.stringify(legacy)
	var file := FileAccess.open(persist.base+".0",FileAccess.WRITE)
	file.store_string(JSON.stringify({"generation":5,"body":body,"digest":("5|"+body).sha256_text()}))
	file.close()
	# Power lost before publishing a new slot.
	file = FileAccess.open(persist.base+".1.tmp",FileAccess.WRITE)
	file.store_string("{")
	file.close()
	var fresh := StoreLedger.new()
	check(persist.restore(fresh) and fresh.money==s.money and fresh.staff==s.staff and fresh.stock==s.stock and fresh.xp==60,"v2 migration with torn temporary write")
	check(fresh.book.counts.sales==60 and fresh.book.counts.revenue==0 and fresh.book.counts.employees==2 and fresh.book.badges.has("sales_0"),"only known history reconstructed")
	check(persist.save(fresh),"publish migrated generation")
	file = FileAccess.open(persist.base+".1",FileAccess.WRITE)
	file.store_string("corrupt")
	file.close()
	fresh = StoreLedger.new()
	check(ShopSave.new(persist.base).restore(fresh) and fresh.money==s.money,"recover migrated state from legacy backup")

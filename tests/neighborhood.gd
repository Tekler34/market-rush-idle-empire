extends "res://tests/visit_book.gd"

# Use the same queue and checkout code as an open store. Refill a test shelf
# between visits so stock exhaustion does not influence the service scenarios.
func pay(s: StoreLedger, personality := "regular", wait := 0.0, missed := false) -> bool:
	s.stock.bread = 1
	var serial := s.open_ticket(5)
	var ticket := s.tickets[serial]
	ticket.wait = wait
	ticket.missed = missed
	if not personality.is_empty():
		ticket.personality = personality
		ticket.visitor_id = s.visits.arrive(personality, serial)
	if not s.reserve(serial, "bread") or not s.collect(serial) or not s.enqueue(serial): return false
	var amount := s.checkout(serial)
	s.visits.depart(ticket.visitor_id, serial)
	return amount == 5 and s.checkout(serial) == 0

func outcomes() -> void:
	var s := StoreLedger.new()
	check(s.neighborhood_reputation() == 56 and s.visits.regular_count() == 0, "opening rating derives from the existing 70 service rating")
	check(pay(s) and s.book.reputation == 76 and s.neighborhood_reputation() == 61, "first purchase improves service only")
	check(pay(s, "vip") and s.visits.size() == 2 and s.return_points() == 0, "second distinct first visit is not a return")
	check(pay(s) and s.visits.regular_count() == 1 and s.return_points() == 1, "returning regular")
	check(pay(s) and s.visits.regular_count() == 1 and s.return_points() == 2, "repeat trips separate from people")
	check(pay(s, "vip") and s.visits.regular_count() == 2 and s.return_points() == 3, "second returning customer")
	var before := s.neighborhood_reputation()
	check(not s.visits.record(FIRST, "milk", s.sales, s.stock) and s.return_points() == 3, "replayed receipt cannot earn points")
	check(ShiftEvents.begin(s, "social", 0) and s.effective_reputation() > s.book.reputation, "temporary social boost active")
	check(s.neighborhood_reputation() == before, "temporary traffic bonus excluded")
	ShiftEvents.finish(s, false)
	check(pay(s, "regular", 55.0, true) and s.neighborhood_reputation() < before and s.return_points() == 4, "slow substituted sale lowers recent service but keeps the real visit")
	for i in 18:
		var serial := s.open_ticket(5)
		s.tickets[serial].visitor_id = s.visits.arrive("regular", serial)
		s.tickets[serial].wait = 60.0
		s.tickets[serial].missed = true
		s.abandon(serial)
		s.visits.depart(FIRST, serial)
	check(s.book.reputation == 30 and s.neighborhood_reputation() == 28 and s.return_points() == 4, "service floor and permanent return points")
	var low := s.neighborhood_reputation()
	var improved := true
	for i in 25:
		var score := s.neighborhood_reputation()
		if not pay(s) or s.neighborhood_reputation() < score: improved = false
	check(improved and s.book.reputation == 100 and s.neighborhood_reputation() == 100, "recovery to full rating by regular good service")
	check(s.return_points() == 20 and s.visits.repeat_visits() == 29 and s.visits.regular_count() == 2, "cap only the score, preserve real counts")
	check(pay(s, "") and s.visits.repeat_visits() == 29 and s.neighborhood_reputation() == 100, "unattributed receipts do not become loyalty")
	print("Neighborhood recovery: %d -> %d, %d returning customers, %d paid returns" % [low, s.neighborhood_reputation(), s.visits.regular_count(), s.visits.repeat_visits()])

func parity() -> void:
	var known := StoreLedger.new()
	var anonymous := StoreLedger.new()
	var same := true
	for i in 60:
		var wait := float(i % 19)
		var missed := i % 6 == 0
		if not pay(known, "regular", wait, missed) or not pay(anonymous, "", wait, missed): same = false
		if known.book.stars() != anonymous.book.stars() or known.effective_reputation() != anonymous.effective_reputation(): same = false
	check(same and known.sales == 60 and anonymous.sales == 60, "same service and demand after every transaction")
	check(known.neighborhood_reputation() == anonymous.neighborhood_reputation() + 20, "only attributed repeat payments contribute")
	var file := ShopSave.new(folder + "/legacy")
	var a := file.snapshot(known)
	var b := file.snapshot(anonymous)
	a.erase("visits")
	a.erase("utc")
	b.erase("utc")
	check(a == b, "same money, ratings, rewards, counters, inventory and save fields outside visit history")
	write_slot(file.base + ".0", file.snapshot(anonymous), 1)
	check(file.restore(known) and known.visits.repeat_visits() == 0 and known.visits.regular_count() == 0, "older save clears previous profile caches")
	check(known.neighborhood_reputation() == anonymous.neighborhood_reputation() and known.sales == 60, "no retroactive visits from legacy sales")

func offline_and_recovery() -> void:
	var file := ShopSave.new(folder + "/active")
	var shop := StoreLedger.new()
	var ok := true
	for i in 60:
		if not pay(shop, "regular" if i < 6 else "", 12.0, true): ok = false
	shop.stock.bread = 8
	shop.stock.milk = 8
	shop.staff.cashier = 1
	shop.staff.stocker = 1
	var score := shop.neighborhood_reputation()
	check(ok and shop.return_points() == 5 and file.save(shop), "non-maximal score saved")
	var damaged := file.snapshot(shop)
	damaged.visits[FIRST][0] = shop.sales + 1
	write_slot(file.base + ".1", damaged, 2)
	var fresh := StoreLedger.new()
	check(file.restore(fresh) and file.generation == 1 and fresh.neighborhood_reputation() == score, "reject impossible visits even with a valid digest")
	damaged = file.snapshot(shop)
	damaged.book.reputation = 101
	write_slot(file.base + ".1", damaged, 2)
	check(file.restore(fresh) and file.generation == 1 and fresh.neighborhood_reputation() == score, "invalid underlying service restores the prior generation")
	check(fresh.visits.regular_count() == 1 and fresh.visits.repeat_visits() == 5, "restore from history without incrementing twice")
	var now := fresh.last_active_utc
	check(not fresh.prepare_offline(now - 600, file) and fresh.neighborhood_reputation() == score, "backward clock")
	var plain := StoreLedger.new()
	check(file.restore(plain), "parallel shop restored for comparison")
	plain.visits = VisitBook.new()
	var plan := OfflineShift.estimate(fresh, now + 600)
	check(not plan.is_empty() and plan == OfflineShift.estimate(plain, now + 600), "repeat visits do not alter estimated earnings or inventory")
	var refused := ShopSave.new(folder + "/refused")
	refused.read_only = true
	check(not fresh.prepare_offline(now + 600, refused) and fresh.stock == plain.stock and fresh.neighborhood_reputation() == score, "failed offline write rolls back")
	check(fresh.prepare_offline(now + 600, file) and fresh.neighborhood_reputation() == score, "saved pending income")
	var resumed := StoreLedger.new()
	check(file.restore(resumed) and not resumed.book.pending.is_empty() and resumed.neighborhood_reputation() == score, "pending restart")
	check(not resumed.claim_offline(refused) and resumed.sales == 60 and resumed.neighborhood_reputation() == score, "failed claim cannot change service or visits")
	check(resumed.claim_offline(file) and resumed.sales > 60 and resumed.neighborhood_reputation() == score, "offline income leaves neighborhood reputation intact")
	check(file.restore(resumed) and not resumed.claim_offline(file) and resumed.neighborhood_reputation() == score, "persisted once across a second restart")
	check(resumed.visits.snapshot() == shop.visits.snapshot() and resumed.visits.repeat_visits() == 5, "no anonymous offline visitors attributed")
	check(pay(resumed) and resumed.visits.repeat_visits() == 6 and resumed.neighborhood_reputation() > score, "next live sale can recover after an offline gap")
	check(file.save(resumed) and file.restore(fresh) and fresh.neighborhood_reputation() == resumed.neighborhood_reputation() and fresh.return_points() == 6, "recovered progress retained")

func run() -> void:
	if DirAccess.make_dir_absolute(folder) != OK:
		push_error("Could not reserve an isolated test folder")
		quit(1)
		return
	outcomes()
	parity()
	offline_and_recovery()
	for path in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(path))
	DirAccess.remove_absolute(folder)
	print("Neighborhood: %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))

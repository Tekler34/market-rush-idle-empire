extends "res://tests/management_ui.gd"

const SHOP := preload("res://scenes/main/shop.tscn")
const FIRST := "regular/1"
const SECOND := "regular/2"

func allocation() -> void:
	var visits := VisitBook.new()
	check(visits.arrive("unknown", 4).is_empty() and visits.arrive("regular", 0).is_empty(), "reject invalid arrivals")
	check(visits.arrive("regular", 5) == FIRST and visits.arrive("regular", 5) == FIRST, "assignment is repeatable")
	check(visits.arrive("regular", 6) == SECOND and visits.arrive("regular", 7).is_empty(), "overlap uses another slot, then anonymity")
	check(visits.arrive("vip", 8) == "vip/1", "independent slots for other personalities")
	var stock := {"bread": 1}
	visits.record(SECOND, "bread", 1, stock)
	visits.record(FIRST, "bread", 2, stock)
	visits.depart(FIRST, 5)
	visits.depart(SECOND, 6)
	check(visits.arrive("regular", 9) == SECOND, "return the longest absent paid guest first")
	visits.depart(SECOND, 6)
	check(visits.arrive("regular", 10) == FIRST, "stale release cannot take away a new visit")

func queue_bread(guest: MarketShopper) -> void:
	var s := guest.ledger
	var t := guest.ticket_id
	check(s.reserve(t, "bread") and s.collect(t) and s.enqueue(t), "order and join an existing lane")
	guest.position = s.layout.queue(guest.home, s.slot(t))
	guest.queue_slot = s.slot(t)
	guest.state = MarketShopper.State.QUEUEING

func payment_and_reuse() -> void:
	var screen := SHOP.instantiate()
	screen.save_prefix = ""
	var w := screen.get_node("ShopView/Store") as ShopWorld
	w.seed_override = 17
	var s := w.ledger
	s.reduced_motion = true
	s.stock.milk = 8
	root.add_child(screen)
	w.next_spawn = 1000
	for i in 3: w._new_shopper()
	var a := w.pool[0]
	var b := w.pool[1]
	var c := w.pool[2]
	var d := w.pool[3]
	a.enter(true)
	var serial := a.ticket_id
	a.enter(false, "vip")
	check(s.tickets.size() == 1 and a.ticket_id == serial and a.personality == "regular", "active actor cannot be spawned twice")
	check(a.visitor_id == FIRST and a.previous_visits == 0 and s.tickets[serial].visitor_id == FIRST, "tutorial ticket")
	a.state = MarketShopper.State.SELECTING
	a.think(0.15)
	check(a.favorite == "bread" and s.tickets[serial].hold == "milk" and s.tickets[serial].missed, "real out-of-stock substitution")
	check(s.collect(serial) and s.enqueue(serial), "queue substitute")
	a.position = a.checkout_head()
	a.queue_slot = 0
	a.state = MarketShopper.State.QUEUEING
	s.stock.bread = 8
	c.rng.state = b.rng.state
	b.enter(false, "regular")
	c.enter(false, "regular")
	check(b.visitor_id == SECOND and c.visitor_id.is_empty() and c.active, "no extra actors or queue rejection")
	check(b.rng.state == c.rng.state and b.speed == c.speed and b.favorite == c.favorite and b.wanted == c.wanted
		and s.tickets[b.ticket_id].budget == s.tickets[c.ticket_id].budget, "same demand and random stream for assigned and anonymous visitors")
	queue_bread(b)
	check(s.checkout(b.ticket_id) == 0 and s.visits.size() == 0, "waiting in line is not a visit")
	s.receipt.connect(func(amount: int) -> void:
		check(amount == 9 and s.visits.count_for(FIRST) == 1, "visit visible to the receipt observer")
		check(s.checkout(serial) == 0, "reentrant checkout cannot charge again")
	, CONNECT_ONE_SHOT)
	check(w.serve(a, 0.4) and w.serve(a, 0.4, true) and s.sales == 0 and s.visits.size() == 0, "manual and automatic scan share a frame")
	a.service(0.4)
	check(not w.serve(a, 1.0, true) and s.checkout(serial) == 0, "both retry paths rejected")
	check(a.state == MarketShopper.State.LEAVING and a.previous_visits == 0 and s.visits.last_product_for(FIRST) == "milk", "actual item recorded on first visit")
	check(s.money == 259 and s.sales == 1 and s.book.counts.auto == 0 and s.visits.count_for(FIRST) == 1, "one payment and one visit")
	d.enter(false, "regular")
	check(d.visitor_id.is_empty(), "leaving shopper retains identity until exit")
	d.deactivate()
	var file := ShopSave.new("user://regulars-test-" + str(Time.get_ticks_usec()))
	check(file.save(s), "save while paid and unpaid actors are present")
	b.patience = 0.01
	b.think(0.2)
	check(s.returns.bread == 1 and s.visits.size() == 1 and s.tickets.size() == 1, "timeout returns goods without a visit")
	b.deactivate()
	a.deactivate()
	queue_bread(c)
	check(s.checkout(c.ticket_id) == 5 and s.visits.size() == 1 and s.visits.last_sale_for(FIRST) == 1, "anonymous sale remains anonymous after a slot opens")
	c.deactivate()
	b.enter(false, "regular")
	check(b.visitor_id == FIRST and b.previous_visits == 1 and s.tickets[b.ticket_id].visitor_id == FIRST, "identity survives pool reassignment")
	queue_bread(b)
	check(s.checkout(b.ticket_id) == 5 and s.visits.count_for(FIRST) == 2 and s.visits.last_sale_for(FIRST) == 3, "second visit after an anonymous receipt")
	b.deactivate()
	check(b.visitor_id.is_empty() and b.previous_visits == 0, "pooled state cleared")
	b.enter(false, "regular")
	check(b.previous_visits == 2 and s.reserve(b.ticket_id, "bread"), "return with fresh reservation")
	b.deactivate()
	b.deactivate()
	check(s.tickets.is_empty() and s.holds.bread == 0 and s.visits.count_for(FIRST) == 2, "forced return releases stock once")
	a.rng.state = b.rng.state
	b.enter(false, "regular")
	a.enter(false, "regular")
	check(b.previous_visits == 2 and a.previous_visits == 0 and b.rng.state == a.rng.state and b.favorite == a.favorite
		and b.wanted == a.wanted and s.tickets[b.ticket_id].budget == s.tickets[a.ticket_id].budget, "history leaves demand and budget unchanged")
	screen.queue_free()
	await process_frame

	var restart := SHOP.instantiate()
	restart.save_prefix = ""
	var world := restart.get_node("ShopView/Store") as ShopWorld
	var restored := world.ledger
	check(ShopSave.new(file.base).restore(restored), "restart with occupied slots")
	root.add_child(restart)
	var again := world.pool[0]
	again.enter(false, "regular")
	check(again.ticket_id == serial and again.visitor_id == FIRST and again.previous_visits == 1, "no ghost presence or ticket serial dependence")
	check(restored.returns.bread == 1 and restored.visits.count_for(SECOND) == 0 and restored.money == 259, "pending basket refunded once")
	queue_bread(again)
	check(world.serve(again, 1.0, true) and restored.book.counts.auto == 1 and restored.visits.count_for(FIRST) == 2, "cashier completes the repeat visit after restart")
	check(restored.sales == 2 and restored.money == 264 and restored.visits.last_product_for(FIRST) == "bread", "ordinary ledger and last purchase")
	restart.queue_free()
	await process_frame
	for suffix in [".0", ".1"]:
		if FileAccess.file_exists(file.base + suffix): DirAccess.remove_absolute(file.base + suffix)

func natural_shift() -> void:
	# No forced personality, entry, queue placement or payment in this scenario.
	var screen := SHOP.instantiate()
	screen.save_prefix = ""
	var w := screen.get_node("ShopView/Store") as ShopWorld
	w.seed_override = 17
	var s := w.ledger
	s.xp = 60
	s.sales = 60
	s.units_sold = 60
	s.staff.cashier = 1
	s.stock.bread = 8
	s.stock.milk = 8
	s.book.next_event = 300
	s.reduced_motion = true
	root.add_child(screen)
	w.manual_enabled = false
	var repeated := ""
	var present: Dictionary[String, bool] = {}
	var collision := false
	var elapsed := 0
	for tick in range(60 * 120):
		await physics_frame
		present.clear()
		for guest in w.pool:
			if not guest.active or guest.visitor_id.is_empty(): continue
			if present.has(guest.visitor_id): collision = true
			present[guest.visitor_id] = true
			if guest.previous_visits > 0 and s.visits.count_for(guest.visitor_id) == guest.previous_visits + 1:
				repeated = guest.visitor_id
		elapsed = tick + 1
		if not repeated.is_empty(): break
	check(not collision and w.pool.size() <= 5 and w.customer_limit == 5, "one active actor per identity under the normal cap")
	check(not repeated.is_empty() and s.visits.count_for(repeated) == 2, "natural repeat paid through cashier AI")
	check(s.visits.regular_count() == 1 and s.visits.repeat_visits() == 1
		and s.neighborhood_reputation() == s.neighborhood_service() + 1, "first actual return contributes one permanent point")
	check(s.sales - 60 == s.book.counts.auto and s.money == 250 + int(s.trade.today.revenue), "automated revenue reconciled")
	print("First repeat: %s at %.2f s, %d payments, %d pool actors" % [repeated, elapsed / 60.0, s.sales - 60, w.pool.size()])
	screen.queue_free()
	await process_frame

func run() -> void:
	allocation()
	await payment_and_reuse()
	await natural_shift()
	print("Regulars: %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))

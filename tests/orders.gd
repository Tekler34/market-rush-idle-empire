extends "res://tests/management_ui.gd"

func take(s: StoreLedger, ticket: int, id: String) -> void:
	check(s.reserve(ticket,id),"reserve "+id)
	check(s.collect(ticket),"collect "+id)

func receipts() -> void:
	var s := StoreLedger.new()
	var day := s.trade
	s.stock.bread = 7
	s.stock.milk = 5
	var first := s.open_ticket(50)
	var second := s.open_ticket(50)
	day.offer(second,"bread",0)
	day.offer(first,"milk",0)
	check(day.featured==second and day.requested=="bread","one guest at a time")
	take(s,first,"bread")
	take(s,second,"bread")
	s.book.event = {"id":"night"}
	take(s,second,"milk")
	s.book.event.clear()
	check(s.enqueue(first) and s.enqueue(second),"queue")
	check(s.checkout(second)==0 and day.today.sales==0,"no queue jump")
	check(s.checkout(first)==5 and day.today.orders==0,"other customer cannot fulfill")
	check(s.checkout(first)==0 and day.today.sales==1,"no replay")
	s.book.add("playtime",TradeDay.GAP)
	s.tickets[second].automated = true
	check(s.checkout(second)==12 and s.money==267,"locked night quote and no multiplier")
	check(day.today.orders==1 and day.featured==0 and day.streak==2,"automated order and exact streak boundary")
	check(day.today.items=={"milk":1,"bread":2} and day.today.units==3,"receipt product mix")
	check(day.today.revenue==17 and day.today.cost==8 and s.book.counts.profit==9,"actual gross profit")
	check(s.sales==2 and s.xp==2 and s.book.counts.auto==1 and s.stock.milk==4,"ledger stays authoritative")
	var third := s.open_ticket(20)
	day.offer(third,"milk",13)
	check(day.featured==0,"break between orders")
	s.book.add("playtime",TradeDay.GAP+1)
	day.advance(25)
	check(day.streak==0 and day.today.best==2,"streak timed out")
	day.offer(third,"milk",25)
	take(s,third,"bread")
	check(day.requested=="bread","accepted substitute")
	s.abandon(third)
	check(day.featured==0 and day.today.orders==1 and s.returns.bread==1,"abandoned purchase is returned")
	var fourth := s.open_ticket(20)
	day.offer(fourth,"bread",239)
	take(s,fourth,"bread")
	check(s.enqueue(fourth),"overnight queue")
	check(day.advance(240) and day.previous.sales==2 and day.today.sales==0,"06:00 rolls once")
	check(not day.advance(240) and not day.advance(230) and day.previous.best==2,"rollover idempotent")
	s.book.counts.playtime = 240
	check(s.checkout(fourth)==5 and day.today.sales==1 and day.today.orders==1 and day.streak==1,"payment date wins")
	check(day.previous.revenue==17 and day.today.revenue==5,"closed data is independent")
	var save := ShopSave.new("user://orders-"+str(Time.get_ticks_usec()))
	check(save.save(s),"save")
	var fresh := StoreLedger.new()
	check(ShopSave.new(save.base).restore(fresh),"restart")
	check(fresh.trade.snapshot()==day.snapshot() and fresh.money==s.money,"restores both reports and timer")
	var another := s.open_ticket(50)
	day.offer(another,"milk",260)
	take(s,another,"milk")
	s.book.counts.playtime=260
	check(save.save(s) and ShopSave.new(save.base).restore(fresh),"save unpaid visit")
	check(fresh.trade.featured==0 and fresh.returns.milk==1 and fresh.trade.today.orders==1,"no phantom ticket")
	var invalid := day.snapshot()
	invalid.today.items = {"unknown":1}
	check(not TradeDay.valid(invalid,s.stock,260),"unknown item")
	invalid = day.snapshot()
	invalid.today.revenue = -2
	check(not TradeDay.valid(invalid,s.stock,260),"negative receipt")
	invalid = day.snapshot()
	invalid.previous.orders = 9
	check(not TradeDay.valid(invalid,s.stock,260),"more orders than receipts")
	invalid = day.snapshot()
	invalid.streak = 2
	check(not TradeDay.valid(invalid,s.stock,260),"invalid streak")
	var old := save.snapshot(s)
	old.erase("trade")
	var body := JSON.stringify(old)
	var file := FileAccess.open(save.base+".0",FileAccess.WRITE)
	file.store_string(JSON.stringify({"body":body,"generation":42,"digest":("42|"+body).sha256_text()}))
	file.close()
	check(ShopSave.new(save.base).restore(fresh) and fresh.trade.today.partial,"schema 4 without analytics")
	check(fresh.trade.today.number==2 and fresh.trade.today.sales==0 and fresh.sales==3 and fresh.money==s.money,"no invented history")
	for ext in [".0",".1"]:
		if FileAccess.file_exists(save.base+ext): DirAccess.remove_absolute(save.base+ext)
	var auto := StoreLedger.new()
	auto.xp = 60
	auto.sales = 60
	auto.units_sold = 60
	auto.staff.assign({"cashier":1,"stocker":1})
	auto.last_active_utc = 10000
	auto.stock.bread = 4
	auto.depot.milk = 2
	var before := auto.trade.snapshot()
	check(auto.prepare_offline(40000,null) and auto.claim_offline(null) and auto.money==282,"offline calculation")
	check(auto.trade.snapshot()==before and not auto.claim_offline(null),"offline and live receipts separate")
	var long_day := TradeDay.new()
	var sample: Array[String] = ["milk"]
	for t in 24000:
		long_day.paid(t+1,sample,9,4,t)
	check(long_day.today.number==100 and long_day.previous.number==99 and long_day.previous.sales==240,"two bounded days")
	check(JSON.stringify(long_day.snapshot()).length()<550,"no per-receipt log")

func run() -> void:
	receipts()
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(720,1280)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	var game := preload("res://scenes/main/start.tscn").instantiate()
	game.save_prefix = ""
	var world := game.get_node("ShopView/Store") as ShopWorld
	world.seed_override = 17
	root.add_child(game)
	await layout_frames()
	check(not game.trade_strip and not ResourceLoader.has_cached("res://assets/premium/environment/asphalt.png"),"lazy at title")
	game._enter_shop()
	world.next_spawn = 10000.0
	world.set_physics_process(false)
	var s := world.ledger
	s.reduced_motion = true
	var who := world.pool[0]
	who.enter(true)
	check(s.trade.featured==0,"no orders during first sale tutorial")
	s.abandon(who.ticket_id)
	who.deactivate()
	s.sales = 1
	s.xp = 1
	s.units_sold = 1
	who.enter(false,"regular")
	who.set_physics_process(false)
	var id := who.favorite
	s.changed.emit()
	game.ticker.hide()
	var strip: TradeStrip = game.trade_strip
	check(strip.visible and strip.guest_id==who.ticket_id and strip.artwork and strip.scale==Vector2.ONE,"real artwork even in calm mode")
	check(world.order_stop(who)==world.station_for(ShopFixture.Kind.DELIVERY,id),"receiving shortcut")
	tap(strip)
	check(world.keeper.route.active() and game.stick.finger==-1,"tap routed to station")
	world.keeper.route.stop()
	check(s.pickup(id) and world.order_stop(who)==world.station_for(ShopFixture.Kind.SHELF,id),"carried shortcut")
	check(s.restock(id) and world.order_stop(who)==world.till,"stocked shortcut")
	game._toggle_camera()
	check(not strip.visible,"overview clear")
	game._toggle_camera()
	game._message("order_closed","")
	check(not strip.visible,"no clash with notifications")
	game.ticker.hide()
	take(s,who.ticket_id,id)
	check(s.enqueue(who.ticket_id) and s.checkout(who.ticket_id)>0,"pay real guest")
	check(s.trade.today.orders==1,"once only")
	game.ticker.hide()
	s.book.counts.playtime=239
	world.event_clock=0.99
	world._physics_process(0.02)
	check(game.ticker.visible and game.celebration=="yesterday","report notification")
	game.ticker.hide()
	var ledger := s.trade
	for product: String in ["milk","bread"]:
		s.stock[product]=2
		var sale := s.open_ticket(30)
		take(s,sale,product)
		s.enqueue(sale)
		s.checkout(sale)
	game.ticker.hide()
	for language: String in ["tr","en"]:
		s.language = language
		game._settings_changed()
		for size: Vector2i in [Vector2i(720,1280),Vector2i(1080,2400)]:
			root.size = size
			await layout_frames()
			game._layout()
			check(strip.visible and strip.detail.length()>1 and strip.timer_ratio>0,"streak strip")
			check(not strip.get_global_rect().intersects(game.collect.get_global_rect()),"clear of reward")
			tap(game.clock_button)
			await layout_frames()
			var journal: MarketJournal = game.journal
			check(journal.visible and journal.page=="report","clock opens live report")
			if not journal.visible: continue
			var page := journal.rows.get_child(0) as TradeReport
			check(page.totals.profit.text=="8" and page.totals.best.text=="2" and page.leaders[1].visible,"gross and ranking")
			check(page.totals.profit.get_line_count()==1 and page.totals.profit.size.x>18,"profit readable")
			check(journal.scroll.get_h_scroll_bar().max_value<=journal.scroll.size.x+1,"no horizontal overflow")
			for node in page.find_children("*","Label",true,false):
				var l := node as Label
				if not l.is_visible_in_tree(): continue
				check(l.get_global_rect().end.x<=journal.get_global_rect().end.x and not l.text.begins_with("order_"),"fit "+l.text)
			tap(journal.buttons.get_child(1))
			await layout_frames()
			check(journal.page=="yesterday" and journal.rows.get_child(0).totals.orders.text=="1","archived report")
			game._close_office()
			await layout_frames()
			check(journal.rows.get_child_count()==0 and journal.watchers.is_empty(),"release dashboard")
	check(ledger.previous.orders==1 and ledger.today.orders==0,"viewing does not write receipts")
	game.queue_free()
	for i in 6: await process_frame
	print("Orders: %d passed, %d failed"%[passed,failed])
	quit(int(failed>0))

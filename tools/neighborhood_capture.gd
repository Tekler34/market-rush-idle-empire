extends SceneTree
## Real shopper, cashier and HUD paths in an isolated, seeded store.
## Script the arrival order so the same three returning customers can be reviewed.
var folder := OS.get_environment("MARKET_CAPTURE_DIR")
var game: Control
var w: ShopWorld

func _initialize() -> void:
	run.call_deferred()

func frames(n: int) -> void:
	for i in n: await process_frame

func snap(id: String) -> void:
	await RenderingServer.frame_post_draw
	var s := w.ledger
	var image := root.get_texture().get_image()
	var saved := image.save_png(folder.path_join(id + ".png"))
	assert(saved == OK)
	print(id, " ", image.get_size(), " sales=", s.sales, " score=", s.neighborhood_reputation(), " returns=", s.visits.repeat_visits())

func tap(button: Button) -> void:
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = button.get_global_rect().get_center()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		root.push_input(event, true)

func journal(id: String) -> void:
	tap(game.neighborhood_button)
	await frames(30)
	assert(game.journal.visible and game.journal.page == "stats")
	await snap(id)
	tap(game.journal.close)
	await frames(22)

func run() -> void:
	assert(not folder.is_empty() and DisplayServer.get_name() != "headless")
	DirAccess.make_dir_recursive_absolute(folder)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(720, 1280)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(720, 1280)
	game = preload("res://scenes/main/shop.tscn").instantiate()
	game.save_prefix = ""
	w = game.get_node("ShopView/Store")
	w.seed_override = 17
	var s := w.ledger
	s.language = "tr"
	s.xp = 60
	s.sales = 60
	s.units_sold = 60
	s.book.add("sales", 60)
	s.book.add("units", 60)
	s.book.skip = true
	s.staff.cashier = 1
	s.stock.bread = 8
	s.stock.milk = 8
	s.book.next_event = 300
	root.add_child(game)
	w.next_spawn = 1000
	game._settings_changed()
	await frames(18)
	await journal("empty")
	for i in 2: w._new_shopper()
	var kinds := ["regular", "vip", "bargain"]
	for round_index in 2:
		for i in kinds.size():
			w.pool[i].enter(false, kinds[i])
			await frames(43)
		var greeted := false
		var ordered := false
		var paid := false
		for tick in 3600:
			await physics_frame
			if round_index == 1:
				var strip := game.trade_strip as TradeStrip
				if not ordered and strip.visible and strip.guest_id > 0 and strip.scale.x >= 0.99:
					await snap("order")
					ordered = true
				var layer: ShopFeedback = game.signals_layer
				for i in layer.visible_count:
					var bubble := layer.bubbles[i]
					if not bubble.returning or bubble.quip.is_empty() or bubble.age < 0.2: continue
					if not greeted and bubble.shopper.state != MarketShopper.State.LEAVING:
						await snap("welcome")
						greeted = true
						break
					if not paid and bubble.shopper.state == MarketShopper.State.LEAVING:
						await snap("paid")
						paid = true
						break
			if not w.pool.any(func(guest: MarketShopper) -> bool: return guest.active): break
		assert(s.sales == 60 + 3 * (round_index + 1))
		if round_index == 0:
			while int(s.book.counts.playtime) < s.trade.next_offer: await physics_frame
	assert(s.book.counts.auto == 6 and s.visits.regular_count() == 3)
	await frames(20)
	await journal("regulars")
	root.size = Vector2i(720, 1600)
	s.language = "en"
	s.reduced_motion = true
	game._settings_changed()
	await frames(12)
	await journal("regulars-en")
	# Restock through the ledger and verify that a fourth customer creates
	# a second page. The English shot uses reduced motion.
	for i in 4:
		if s.pickup("bread"): s.restock("bread")
	var guest := w.pool[0]
	for trip in 2:
		if trip > 0:
			while int(s.book.counts.playtime) < s.trade.next_offer: await physics_frame
		guest.enter(false, "impatient")
		var captured := false
		for tick in 2700:
			await physics_frame
			if not guest.active: break
			if trip == 1 and not captured and game.trade_strip.visible and game.signals_layer.visible_count:
				var bubble := game.signals_layer.bubbles[0] as ShopFeedback.Wish
				if bubble.returning and bubble.age > 0.45 and not bubble.quip.is_empty():
					await snap("welcome-en")
					captured = true
	assert(s.visits.regular_count() == 4)
	tap(game.neighborhood_button)
	await frames(12)
	await snap("page-en")
	var board := game.journal.rows.get_child(0) as NeighborhoodPanel
	tap(board.later)
	await frames(12)
	assert(board.first == 3)
	await snap("last-en")
	game.queue_free()
	await frames(5)
	quit()

extends "res://tests/management_ui.gd"

const SCREEN := preload("res://scenes/main/start.tscn")
const S := MarketShopper.State
const VIEWPORTS := [Vector2i(720, 1280), Vector2i(1080, 1920), Vector2i(1080, 2400), Vector2i(1179, 2556)]
var game: Control
var w: ShopWorld
var s: StoreLedger
var journal: MarketJournal

func panel() -> NeighborhoodPanel:
	return journal.rows.get_child(0) as NeighborhoodPanel

func open_stars() -> void:
	var stars := game.neighborhood_button as Button
	check(stars.size.y >= 60 and stars.accessibility_name.contains(tr("neighbor_rating")), "labeled star target")
	check(not stars.get_global_rect().intersects(game.clock_button.get_global_rect()), "clock and neighborhood have separate targets")
	tap(stars)
	await layout_frames()
	check(journal.visible and journal.page == "stats" and not w.manual_enabled, "stars open records and consume the tap")
	check(journal.title.text == tr("neighbor_title") and journal.buttons.get_child(2).button_pressed, "localized destination")

func close_panel() -> void:
	tap(journal.close)
	await layout_frames()
	check(not journal.visible and journal.rows.get_child_count() == 0 and journal.watchers.is_empty(), "rows and bindings released")
	check(w.manual_enabled and not w.keeper.route.active(), "no movement from menu taps")

func first_trip() -> void:
	await open_stars()
	check(panel().empty.visible and panel().guests.is_empty() and panel().score.text == "56 / 100", "new store and help")
	check(not ResourceLoader.has_cached(NeighborhoodPanel.ATLAS), "empty history loads no portraits")
	await close_panel()
	var shopper := w.pool[0]
	s.stock.bread = 4
	shopper.enter(true)
	shopper.set_physics_process(false)
	shopper.position = Vector2(355, 470)
	var layer := game.signals_layer as ShopFeedback
	layer.choose()
	check(layer.visible_count == 1 and not layer.bubbles[0].returning, "no greeting on first visit")
	var t := shopper.ticket_id
	check(s.reserve(t, "bread") and s.collect(t) and s.enqueue(t) and s.checkout(t) == 5, "first real receipt")
	shopper.deactivate()
	# Both possible requests must be in stock to offer the till shortcut.
	s.stock.milk = 1
	shopper.enter(false, "regular")
	shopper.set_physics_process(false)
	shopper.position = Vector2(355, 470)
	shopper.favorite = "bread"
	game.ticker.hide()
	s.changed.emit()
	layer.choose()
	check(layer.visible_count == 1 and layer.bubbles[0].returning and layer.bubbles[0].quip == tr("neighbor_hi"), "returning visitor greeting")
	var order := game.trade_strip as TradeStrip
	check(order.visible and order.title == tr("neighbor_order") % tr("p_" + s.trade.requested), "returning special order")
	check(order.accessibility_name.contains(order.title) and order.scale == Vector2.ONE, "readable order in reduced motion")
	s.language = "en"
	game._settings_changed()
	layer.choose()
	check(layer.bubbles[0].quip == "I'm back!" and order.title.begins_with("Regular · "), "English updates during an active trip")
	check(order.action == tr("order_till") % 1 and order.font.get_string_size(order.action, HORIZONTAL_ALIGNMENT_LEFT, -1, order.action_pixels).x <= 109, "English checkout action fits including arrow")
	s.language = "tr"
	game._settings_changed()
	layer.choose()
	check(layer.bubbles[0].quip == "Yine ben!" and order.title.begins_with("Müdavim · "), "Turkish updates during an active trip")
	shopper.state = S.SELECTING
	t = shopper.ticket_id
	s.tickets[t].missed = true
	s.stock.bread = 0
	layer.choose()
	check(layer.bubbles[0].face == ShopFeedback.Face.WORRIED and not layer.bubbles[0].returning, "unmet demand takes priority")
	s.tickets[t].budget = 9
	check(s.reserve(t, "milk") and s.collect(t) and s.enqueue(t), "substitute basket")
	shopper.state = S.QUEUEING
	check(w.serve(shopper, 1.0) and shopper.state == S.LEAVING, "repeat payment")
	layer.choose()
	check(layer.visible_count == 1 and layer.bubbles[0].quip == tr("neighbor_paid") % 2, "count after payment only")
	game._toggle_camera()
	layer.choose()
	check(layer.visible_count == 0 and not order.visible, "overview stays clear")
	game._toggle_camera()
	shopper.deactivate()
	await open_stars()
	var board := panel()
	check(board.guests.size() == 1 and board.guests[0].count.text == tr("neighbor_visits") % 2, "single regular card")
	check(board.guests[0].name.text == tr("neighbor_visitor"), "one regular needs no distinguishing number")
	check(board.guests[0].product.texture == load(s.catalog.products.milk.icon) and board.guests[0].basket.text.contains(tr("p_milk")), "actual substitute icon and label")
	check(board.guests[0].card.accessibility_name.contains(tr("p_milk")), "accessible receipt details")
	check(not board.pager and board.service.accessibility_name == tr("neighbor_service") and board.returns.accessibility_name == tr("neighbor_loyalty"), "both progress bars named and no empty pager")
	var old := board.score.text
	s.abandon(s.open_ticket(0))
	check(board.score.text != old and board.returns.value == 1 and board.guests.size() == 1, "service refreshes without inventing trips")
	await close_panel()
	check(not ResourceLoader.has_cached(NeighborhoodPanel.ATLAS), "portraits released on close")

func all_profiles() -> void:
	# Synthetic long history for paging and layout tests only.
	for kind: String in CustomerTypes.DATA:
		for slot in [1, 2]:
			var id := VisitBook.identity(kind, slot)
			for i in 2:
				s.sales += 1
				s.visits.record(id, "milk" if slot == 1 else "bread", s.sales, s.stock)
	s.xp = s.sales
	s.units_sold = s.sales
	s.book.add("sales", 40)
	s.changed.emit()
	var ids := s.visits.recent_regulars(20)
	check(ids.size() == 20 and s.visits.recent_regulars(0).is_empty(), "bounded profile list")
	for i in range(1, ids.size()):
		check(s.visits.last_sale_for(ids[i - 1]) > s.visits.last_sale_for(ids[i]), "sort by paid visit")
	for lang: String in ["en", "tr"]:
		s.language = lang
		game._settings_changed()
		for lane in range(1, 6):
			check(ManagementSheet.heavy_font().get_string_size(tr("order_till") % lane, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x <= 109, "all register shortcuts fit")
		for product: String in s.catalog.products:
			var caption := tr("neighbor_order") % tr("p_" + product)
			check(ManagementSheet.heavy_font().get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x <= 291, "order fits " + caption)
		for display: Vector2i in VIEWPORTS:
			root.size = display
			await layout_frames()
			game._layout()
			await layout_frames()
			await open_stars()
			var board := panel()
			check(board.score.text == "%d / 100" % s.neighborhood_reputation() and board.service.value == s.neighborhood_service(), "live score")
			check(board.returns.value == 20 and board.hint.text == tr("neighbor_full") % 20, "full loyalty guidance")
			check(board.guests.size() == 3 and board.earlier.disabled and not board.later.disabled, "three cards for twenty profiles")
			for panel_node in board.find_children("*", "PanelContainer", true, false):
				check(panel_node.mouse_filter == Control.MOUSE_FILTER_PASS, "swipes reach journal through " + str(panel_node.name))
			check(journal.scroll.get_global_rect().encloses(board.pager.get_global_rect()) and board.size.x <= journal.scroll.size.x, "pager reachable at " + str(display))
			check(board.regulars.get_line_count() == 1 and board.trips.get_line_count() == 1 and board.hint.get_line_count() <= 3, "localized wrapping")
			check(board.modulate.a == 1.0 and board.later.size.y >= 60, "motion off and large hit target")
			if display == VIEWPORTS[0]:
				var seen: Array[String] = []
				var captions: Array[String] = []
				for page_index in 7:
					for guest in board.guests:
						if not guest.card.visible: continue
						seen.append(guest.id)
						check(not captions.has(guest.name.text) and guest.name.text.ends_with("#" + guest.id.get_slice("/", 1)), "stable distinction between same-look regulars across pages")
						check(guest.card.accessibility_name.contains(guest.name.text), "spoken label distinguishes the visitor")
						captions.append(guest.name.text)
						check(guest.card.get_global_rect().encloses(guest.count.get_global_rect()) and guest.count.get_line_count() == 1, "visit count fits")
						check(guest.name.get_line_count() == 1 and guest.basket.get_line_count() == 1, "name and item fit")
					if board.later.disabled: break
					tap(board.later)
					await layout_frames()
				check(seen == ids and board.first == 18 and board.later.disabled, "every visitor reachable in order")
				tap(board.earlier)
				await layout_frames()
				check(board.first == 15 and board.guests[2].card.visible, "paging back reuses all slots")
			await close_panel()
		tap(game.navigation[3])
		await layout_frames()
		tap(journal.buttons.get_child(2))
		await layout_frames()
		check(journal.page == "stats" and panel().regulars.text == tr("neighbor_regulars") % 20, "journal route")
		journal.scroll.scroll_vertical = 315
		await layout_frames()
		var report := journal.rows.get_child(1).get_child(1) as Button
		tap(report)
		check(report.is_inside_tree() and journal.page == "stats", "daily shortcut survives touch delivery")
		await layout_frames()
		check(journal.page == "report", "daily report link preserved")
		await close_panel()

func atlas() -> void:
	var seen: Array[Rect2] = []
	for kind: String in CustomerTypes.DATA:
		var icon := NeighborhoodPanel.portrait(kind)
		check(icon.filter_clip and Rect2(Vector2.ZERO, icon.atlas.get_size()).encloses(icon.region) and not seen.has(icon.region), "distinct portrait for " + kind)
		seen.append(icon.region)
		check(not ResourceLoader.has_cached("res://assets/premium/packed/" + kind + ".png"), "no walking sheet to show a portrait")

func run() -> void:
	atlas()
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(720, 1280)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(720, 1280)
	game = SCREEN.instantiate()
	game.save_prefix = ""
	w = game.get_node("ShopView/Store")
	w.seed_override = 17
	s = w.ledger
	s.reduced_motion = true
	s.language = "tr"
	root.add_child(game)
	check(not game.neighborhood_button and not ResourceLoader.has_cached(NeighborhoodPanel.ATLAS), "title stays lazy")
	game._enter_shop()
	w.next_spawn = 10000
	w.set_physics_process(false)
	journal = game.journal
	await layout_frames()
	await first_trip()
	await all_profiles()
	s = null
	check(await preload("res://tests/fixtures/shop_teardown.gd").release(self,game), "release shop and audio playbacks")
	check(not is_instance_valid(journal), "release journal on exit")
	print("Neighborhood UI: %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))

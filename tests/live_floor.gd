extends "res://tests/management_ui.gd"

const S := MarketShopper.State
const Face := ShopFeedback.Face

func run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(720,1280)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	var game := preload("res://scenes/main/shop.tscn").instantiate()
	game.save_prefix = ""
	var world := game.get_node("ShopView/Store") as ShopWorld
	world.seed_override = 17
	root.add_child(game)
	world.next_spawn = 10000.0
	world.set_physics_process(false)
	var s := world.ledger
	var layer: ShopFeedback = game.signals_layer
	var first: MarketShopper = world.pool[0]
	var bread := world.station_for(ShopFixture.Kind.SHELF,"bread")
	var milk := world.station_for(ShopFixture.Kind.SHELF,"milk")
	check(world.next_stop()==world.fixtures[0],"guided pickup retains priority")
	s.sales = 1
	s.xp = 1
	s.units_sold = 1
	s.changed.emit()
	first.enter(false,"impatient")
	first.set_physics_process(false)
	first.position = Vector2(355,470)
	first.state = S.SELECTING
	first.favorite = "milk"
	first.home = 0
	var ticket := s.tickets[first.ticket_id]
	ticket.budget = 9
	check(first.waiting_for()=="","no false complaint on arrival")
	first.think(0.15)
	check(ticket.missed and first.waiting_for()=="milk","actual unsupplied request")
	check(ShopFeedback.face_for(first)==Face.WORRIED,"worry")
	var source := world.station_for(ShopFixture.Kind.DELIVERY,"milk")
	check(world.next_stop()==source and world.requests.milk==1,"real demand breaks tie")
	ticket.budget = 8
	check(first.waiting_for()=="" and world.next_stop()!=source,"budget")
	s.book.event = {"id":"night","left":12,"wing":0}
	check(first.waiting_for()=="milk" and s.current_price("milk")==7,"discount matches reservation")
	s.book.event.clear()
	ticket.budget = 9
	s.staff_bag.append("milk")
	check(world.next_stop()!=source,"incoming unit covers demand")
	s.staff_bag.clear()
	s.money = 2
	check(world.next_stop()!=source,"no unaffordable pickup")
	s.returns.milk = 1
	check(world.next_stop()==source,"return stock usable")
	s.returns.milk = 0
	s.money = 250
	var mark := s.money
	for lang: String in ["en","tr"]:
		s.language = lang
		game._settings_changed()
		for res: Vector2i in [Vector2i(720,1280),Vector2i(1080,2400)]:
			root.size = res
			await layout_frames()
			game._layout()
			await layout_frames()
			check(game.advice.visible and game.advice.text==TranslationServer.translate("hud_demand")%[TranslationServer.translate("p_milk"),1],"localized unmet demand")
			check(not game.advice.get_global_rect().intersects(game.next_action.get_global_rect()),"separate targets")
			for id: String in s.catalog.products:
				for key: String in ["hud_demand","hud_batch","hud_taken","hud_out","hud_low"]:
					var title := TranslationServer.translate("p_"+id)
					var copy := TranslationServer.translate(key)%[title,13] if key=="hud_demand" else TranslationServer.translate(key)%title
					check(game.display_font.get_string_size(copy,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x<338,lang+" "+key+" "+id)
			tap(game.advice)
			check(world.keeper.route.station==source and s.money==mark,"hint routes without spending")
			world.keeper.route.stop()
	layer.choose()
	check(layer.visible_count==1 and layer.bubbles[0].product=="milk","customer and product agree")
	game._toggle_camera()
	layer.choose()
	check(layer.visible_count==0 and not game.activity.visible,"overview decluttered")
	game._toggle_camera()
	check(s.pickup("milk") and world.next_stop()==milk and s.money==246,"carry hint")
	check(s.restock("milk") and s.stock.milk==1 and milk.scarce,"low shelf")
	first.favorite = "bread"
	first.think(0.7)
	check(ticket.hold=="milk" and first.looking_for()=="milk" and first.waiting_for()=="","substitution follows reservation")
	check(s.available("milk")==0 and s.stock.milk==1 and milk.caption.text.contains("1/8"),"hold not consumed")
	first.state = S.COLLECTING
	first.dwell = 0
	first.wanted = 1
	first.think(0.12)
	check(s.stock.milk==0 and first.state==S.TO_CHECKOUT and ShopFeedback.face_for(first)==Face.HAPPY,"picked substitute")
	check(world.next_stop()==world.till,"checkout first")
	first.state = S.QUEUEING
	ticket.wait = 6
	check(ShopFeedback.face_for(first)==Face.ANGRY,"impatient in line")
	first.personality = "regular"
	check(ShopFeedback.face_for(first)==Face.CLOCK,"line wait")
	var serial := first.ticket_id
	var start := s.money
	check(world.serve(first,1,true) and s.money==start+9 and s.book.counts.auto==1,"one cashier payment")
	check(s.checkout(serial)==0 and s.money==start+9,"no duplicate")
	check(layer.sales[0].total==9 and layer.sales[0].age==0.0 and first.state==S.LEAVING,"transaction-driven receipt")
	for id: String in CustomerTypes.RARE:
		first.personality = id
		check(ShopFeedback.face_for(first)==Face.WOW,id+" special thanks")
	first.deactivate()
	check(first.looking_for()=="" and first.reaction_left==0,"pool reset")
	first.enter(false,"regular")
	first.set_physics_process(false)
	first.patience = 0.1
	first.think(0.25)
	check(first.state==S.UNHAPPY and ShopFeedback.face_for(first)==Face.SAD,"timeout")
	first.deactivate()
	var after := s.money
	var node_count := layer.get_child_count()
	for i in 100:
		layer.paid(1)
	check(layer.sales.size()==3 and layer.get_child_count()==node_count and s.money==after,"fixed pool, no accounting side effects")
	s.reduced_motion = true
	s.style.values.quality = "low"
	game._settings_changed()
	layer._process(0.25)
	check(layer.active_sales<=3 and not layer.coin,"still mode skips coin draw")
	await layout_frames()
	game._open_office("staff")
	check(not layer.visible and layer.active_sales==0,"no effects bleed onto menus")
	game._close_office()
	check(layer.visible and not layer.visible_count,"re-enter clean")
	var page := (load(ShopFeedback.ART) as Texture2D).get_image()
	check(page.get_size()==Vector2i(216,216),"shared reactions sheet")
	for i in range(9):
		var bounds := page.get_region(Rect2i((i%3)*72,floori(i/3.0)*72,72,72)).get_used_rect()
		check(bounds.has_area() and Rect2i(1,1,70,70).encloses(bounds),"transparent guard %d"%i)
	game.queue_free()
	for i in range(6): await process_frame
	print("Live floor: %d passed, %d failed"%[passed,failed])
	quit(int(failed>0))

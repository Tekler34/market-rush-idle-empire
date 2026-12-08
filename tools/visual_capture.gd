extends SceneTree
# Graphical capture of the actual shop. Temporary model data never touches user saves.
func _initialize() -> void:
	run.call_deferred()

func capture(label: String) -> void:
	for i in range(4): await process_frame
	await RenderingServer.frame_post_draw
	var target := OS.get_environment("MARKET_CAPTURE_DIR")
	DirAccess.make_dir_recursive_absolute(target)
	var img := root.get_texture().get_image()
	if img.save_png(target.path_join(label+".png")) != OK: quit(1)

func run() -> void:
	if "--device-fixture" in OS.get_cmdline_user_args():
		write_device_fixtures()
		return
	var game := preload("res://scenes/main/shop.tscn").instantiate()
	game.save_prefix = ""
	var world := game.get_node("ShopView/Store") as ShopWorld
	world.seed_override = 71
	root.add_child(game)
	var s := world.ledger
	game._show_front()
	await capture("storefront")
	game._enter_shop()
	await capture("neighborhood")
	s.money = 24000
	s.xp = 500
	s.sales = 500
	s.units_sold = 750
	for role: String in ShopRules.ROLES: s.buy("staff",role,0)
	for i in range(4):
		s.buy("wing","east",s.wings)
		for id: String in s.catalog.products:
			if s.can_buy("product",id,0): s.buy("product",id,0)
		for id: String in s.stock: s.stock[id] = s.shelf_limit()
		s.changed.emit()
		game._visit_wing(i+1)
		for t in range(90): await physics_frame
		if i in [1,3]: await capture("supermarket" if i==1 else "empire")
	game._visit_wing(0)
	for i in range(150): await physics_frame
	await capture("automation")
	ShiftEvents.finish(s,false)
	ShiftEvents.begin(s,"chicken",0)
	for i in range(75): await physics_frame
	s.changed.emit()
	await capture("chicken")
	game._open_office()
	await capture("team")
	game._open_journal("badges")
	await capture("stamps")
	game._open_office("customize")
	await capture("studio")
	game._open_journal("cards")
	await game.journal.preview("compare")
	await capture("postcard")
	if game.journal.image:
		game.journal.image.save_png(OS.get_environment("MARKET_CAPTURE_DIR").path_join("comparison-story.png"))
	game.world.process_mode = Node.PROCESS_MODE_DISABLED
	s.last_active_utc = int(Time.get_unix_time_from_system())-3600
	if s.prepare_offline(int(Time.get_unix_time_from_system()),null):
		game._open_journal("offline")
		await capture("overnight")
	game.queue_free()
	await process_frame
	quit()

# Isolated fixture generation for QA emulators. The shipped entry scene never calls this.
func write_device_fixtures() -> void:
	var s := StoreLedger.new()
	s.money = 24000
	s.sales = 500
	s.xp = 500
	s.units_sold = 750
	s.book.add("sales",500)
	s.book.add("units",750)
	s.language = "en"
	for i in range(4): s.buy("wing","east",s.wings)
	for role: String in ShopRules.ROLES: s.buy("staff",role,0)
	for id: String in s.catalog.products:
		if s.can_buy("product",id,0): s.buy("product",id,0)
	for id: String in s.stock: s.stock[id] = s.capacity[id]
	for event: String in ["friday","chicken"]:
		s.book.event = {}
		ShiftEvents.begin(s,event,0)
		var dst := ShopSave.new(OS.get_environment("MARKET_CAPTURE_DIR").path_join("qa-"+event))
		if not dst.save(s):
			printerr("Could not write QA fixture for ",event)
			quit(1)
			return
	quit()

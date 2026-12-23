extends "res://tools/department_capture.gd"

func frame(id: String, focus: Vector2, zoom: float, clock: int) -> void:
	store.book.counts.playtime = clock
	store.changed.emit()
	game.get("ticker").hide()
	var room := world.room
	room.magnification = zoom
	room.track(world.get_viewport(),focus,0,true)
	room.district.advance(world.get_viewport(),clock,0,true,false)
	await step(5)
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(folder.path_join(id+".png"))==OK)

func run() -> void:
	folder = OS.get_environment("MARKET_CAPTURE_DIR")
	assert(folder!="" and DisplayServer.get_name()!="headless")
	DirAccess.make_dir_recursive_absolute(folder)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(720,1280)
	root.size = Vector2i(720,1280)
	game = preload("res://scenes/main/shop.tscn").instantiate()
	game.set("save_prefix","")
	world = game.get_node("ShopView/Store")
	world.seed_override = 93
	store = world.ledger
	store.language = "tr"
	root.add_child(game)
	world.set_physics_process(false)
	game.call("_settings_changed")
	await step(4)
	store.sales = 1
	store.book.skip = true
	stock_licenses()
	await frame("interior",Vector2(324,320),1.0,62)
	await frame("entry",Vector2(190,850),1.22,62)
	var previous := world.keeper.position
	world.keeper.position = DepartmentLayout.ENTRY-Vector2(0,48)
	world.room.district.update_sensors([world.keeper],1,true)
	await frame("open",Vector2(190,850),1.22,62)
	world.keeper.position = previous
	world.room.district.update_sensors([world.keeper],1,true)
	await frame("street",Vector2(190,850),0.75,62)
	await frame("night",Vector2(190,850),1.12,190)
	await frame("back",Vector2(270,60),1.28,62)
	ShiftEvents.begin(store,"delivery",0)
	await frame("delivery",Vector2(30,40),1.0,70)
	store.book.event.clear()
	store.money = 80000
	store.sales = 500
	store.units_sold = 800
	store.xp = 600
	for i in range(1,5): assert(store.buy("wing","east",i))
	stock_licenses()
	await step(40)
	world.room.overview = true
	await frame("full",Vector2.ZERO,1.0,62)
	assert(await preload("res://tests/fixtures/shop_teardown.gd").release(self,game))
	print("Architecture captured")
	quit()

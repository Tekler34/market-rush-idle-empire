extends "res://tools/architecture_capture.gd"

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
	await frame("empty",Vector2(450,330),1.32,62)
	for id: String in store.stock: store.stock[id] = 4
	await step(2)
	await frame("partial",Vector2(450,330),1.32,62)
	stock_licenses()
	await step(14)
	await frame("bakery",Vector2(450,330),1.32,62)
	await frame("night",Vector2(450,330),1.32,192)
	await frame("checkout",Vector2(430,698),1.45,62)
	store.money = 80000
	store.sales = 500
	store.units_sold = 800
	store.xp = 600
	for i in range(1,5): assert(store.buy("wing","east",i))
	store.capacity.bread = 12
	stock_licenses()
	await step(195)
	for i in 5:
		await frame("wing%d"%i,DepartmentLayout.origin(i)+Vector2(480,360),1.3,62)
	assert(await preload("res://tests/fixtures/shop_teardown.gd").release(self,game))
	print("Fittings captured")
	quit()

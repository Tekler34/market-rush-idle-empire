extends "res://tools/department_capture.gd"

## Reproducible visual review, no production save or scripted UI overlays.
func run() -> void:
	folder = OS.get_environment("MARKET_CAPTURE_DIR")
	assert(folder != "" and DisplayServer.get_name()!="headless")
	DirAccess.make_dir_recursive_absolute(folder)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(720,1280)
	root.size = Vector2i(1080,1920)
	game = preload("res://scenes/main/shop.tscn").instantiate()
	game.set("save_prefix","")
	world = game.get_node("ShopView/Store")
	world.seed_override = 93
	store = world.ledger
	store.language = "tr"
	root.add_child(game)
	await step(24)
	await photograph("opening")
	store.money = 40000
	store.xp = 600
	store.sales = 600
	store.units_sold = 900
	for i in range(5):
		if i>0: assert(store.buy("wing","east",i))
		stock_licenses()
		world.keeper.position = DepartmentLayout.origin(i)+Vector2(334,304 if i>0 else 392)
		await step(140)
		await photograph("bay-%d"%(i+1))
		if i==0:
			world.room.zoom_by(1.40)
			world.keeper.position = Vector2(418,315)
			await step(40)
			await photograph("grocer")
			world.room.zoom_by(1.0/1.40)
	store.language = "en"
	TranslationServer.set_locale("en")
	store.changed.emit()
	world.keeper.position = DepartmentLayout.origin(1)+Vector2(390,325)
	await step(150)
	await photograph("produce-en")
	for role: String in ShopRules.ROLES: assert(store.buy("staff",role,0))
	world.keeper.position = store.layout.head(0)+Vector2(-140,-31)
	await step(115)
	await photograph("till")
	game.call("_toggle_camera")
	await step(70)
	await photograph("overview")
	assert(await preload("res://tests/fixtures/shop_teardown.gd").release(self,game))
	print("Captured five bays")
	quit()

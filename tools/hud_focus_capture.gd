extends "res://tools/department_capture.gd"

## Real HUD, a staged customer and a scripted shop clock. No player save.
func shot(id: String) -> void:
	await step(14)
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	assert(frame.get_size()==root.size)
	assert(frame.save_png(folder.path_join(id+".png"))==OK)

func run() -> void:
	folder = OS.get_environment("MARKET_CAPTURE_DIR")
	assert(folder!="" and DisplayServer.get_name()!="headless")
	DirAccess.make_dir_recursive_absolute(folder)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(720,1280)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(1080,1920)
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
	world.room.track(world.get_viewport(),Vector2(324,347),0.0,true)
	await shot("start")
	store.sales = 1
	store.units_sold = 1
	store.xp = 1
	for action in ["move","pickup","restock","sales"]: store.book.add(action)
	store.book.counts.playtime = 65
	store.book.skip = true
	stock_licenses()
	world.room.district.advance(world.get_viewport(),65,0.0,false,false)
	game.get("ticker").hide()
	await shot("quiet")
	var guest := world.pool[0]
	guest.enter(false,"regular")
	guest.set_physics_process(false)
	guest.position = Vector2(368,445)
	store.book.event = {"id":"friday","left":51,"wing":0}
	store.changed.emit()
	game.get("ticker").hide()
	await shot("busy")
	game.call("_notice","mission","receipt")
	await shot("notice")
	game.get("ticker").hide()
	game.call("_toggle_mission")
	await shot("detail")
	store.language = "en"
	root.size = Vector2i(1080,2400)
	game.call("_settings_changed")
	game.call("_layout")
	await shot("english-detail")
	game.call("_toggle_camera")
	game.call("_toggle_camera")
	await shot("tall")
	assert(await preload("res://tests/fixtures/shop_teardown.gd").release(self,game))
	print("Captured HUD")
	quit()

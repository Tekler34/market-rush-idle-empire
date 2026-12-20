extends "res://tools/department_capture.gd"

## Fixed scenes for A/B captures. Never open a personal save.
func moment(id: String, clock: int) -> void:
	store.book.counts.playtime = clock
	world.event_clock = 0.0
	store.changed.emit()
	world.room.district.advance(world.get_viewport(),clock,0.0,store.reduced_motion,store.style.values.quality=="low")
	await step(3)
	await photograph(id)

## One 24-hour lighting cycle in eight seconds at 30 fps. Only the shop
## clock is advanced between samples. Characters use their normal ticks.
func film() -> void:
	root.size = Vector2i(720,1280)
	assert(store.buy("staff","cashier",0))
	await step(100)
	for clock in TradeDay.LENGTH:
		store.book.counts.playtime = clock
		world.event_clock = 0
		store.changed.emit()
		world.room.district.advance(world.get_viewport(),clock,0.0,false,false)
		await step(2)
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		assert(frame.get_size()==Vector2i(720,1280))
		assert(frame.save_jpg(folder.path_join("frame-%03d.jpg"%clock),0.97)==OK)

func run() -> void:
	folder = OS.get_environment("MARKET_CAPTURE_DIR")
	assert(folder!="" and DisplayServer.get_name()!="headless")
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
	await step(30)
	await moment("opening",0)
	store.money = 80000
	store.sales = 600
	store.units_sold = 900
	store.xp = 600
	stock_licenses()
	world.keeper.position = Vector2(354,326)
	await step(86)
	if "--film" in OS.get_cmdline_user_args():
		await film()
		assert(await preload("res://tests/fixtures/shop_teardown.gd").release(self,game))
		quit()
		return
	for pair in [["morning",10],["noon",61],["sunset",132],["night",190]]:
		await moment(pair[0],pair[1])
	store.book.event = {"id":"outage","left":9,"wing":0}
	await moment("outage",190)
	store.book.event = {}
	for i in range(1,5): assert(store.buy("wing","east",i))
	stock_licenses()
	for role: String in ShopRules.ROLES: assert(store.buy("staff",role,0))
	store.style.values.quality = "low"
	store.reduced_motion = true
	game.call("_settings_changed")
	world.keeper.position = DepartmentLayout.origin(4)+Vector2(342,324)
	await step(155)
	await moment("frozen",185)
	world.keeper.position = DepartmentLayout.origin(2)+Vector2(340,389)
	await moment("drinks",129)
	game.call("_toggle_camera")
	await moment("overview",195)
	assert(await preload("res://tests/fixtures/shop_teardown.gd").release(self,game))
	print("Light review complete")
	quit()

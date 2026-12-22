extends "res://tools/department_capture.gd"

## Scripted close-ups with a paid bread ticket per guest. No disk save.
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
	store.book.skip = true
	var guest := world.pool[0]
	var n := 0
	for id: String in CustomerTypes.DATA:
		store.stock.bread = 4
		guest.enter(false,id)
		guest.set_physics_process(false)
		guest.position = world.aisles.clear_position(ShopRules.queue_spot(0,0))
		guest.avatar.animate(0.01,Vector2.ZERO)
		world.room.track(world.get_viewport(),guest.position,0.0,true)
		assert(store.reserve(guest.ticket_id,"bread") and store.collect(guest.ticket_id) and store.enqueue(guest.ticket_id))
		guest.state = MarketShopper.State.QUEUEING
		assert(guest.start_payment())
		await step(23)
		guest.service(2)
		assert(guest.state==MarketShopper.State.LEAVING)
		game.get("ticker").hide()
		for f in 36:
			guest._physics_process(1.0/30)
			await step(2)
			if f==11 or "--film" in OS.get_cmdline_user_args():
				await RenderingServer.frame_post_draw
				var image := root.get_texture().get_image()
				assert(image.save_png(folder.path_join("%03d.png"%n))==OK)
			n += 1
		guest.deactivate()
	assert(await preload("res://tests/fixtures/shop_teardown.gd").release(self,game))
	print("Captured all ten")
	quit()

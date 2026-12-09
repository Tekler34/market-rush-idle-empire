extends SceneTree
## Fixed-step live viewport recording. Encode numbered images at 24 fps.
var game: Control
var world: ShopWorld
var folder := OS.get_environment("MARKET_FILM_DIR")
var frame := 0

func _initialize() -> void:
	run.call_deferred()

func film(seconds: float) -> void:
	for i in range(roundi(seconds*24)):
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		assert(image.save_jpg(folder.path_join("%05d.jpg" % frame),0.9) == OK)
		frame += 1
		await process_frame
		await process_frame

func run() -> void:
	assert(not folder.is_empty() and DisplayServer.get_name()!="headless")
	DirAccess.make_dir_recursive_absolute(folder)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(720,1280)
	root.size = Vector2i(540,960)
	game = preload("res://scenes/main/shop.tscn").instantiate()
	game.set("save_prefix","")
	world = game.get_node("ShopView/Store")
	world.seed_override = 17
	root.add_child(game)
	var store := world.ledger
	store.language = "tr"
	game.call("_settings_changed")
	await film(1)
	if "--forecourt" in OS.get_cmdline_user_args():
		world.keeper.position = Vector2(187,720)
		world.keeper.stick = (PremiumRoom.VIEW*Vector2.DOWN).normalized()
		await film(1.3)
		world.keeper.stick = Vector2.ZERO
		await film(1.2)
		world.keeper.position = Vector2(160,105)
		await film(1.8)
	world.keeper.stick = Vector2.RIGHT
	await film(0.9)
	world.keeper.stick = Vector2.ZERO
	store.money = 25000
	store.xp = 500
	store.sales = 400
	store.units_sold = 600
	for role: String in ShopRules.ROLES: store.buy("staff",role,0)
	game.call("_open_office","staff")
	await film(1.6)
	game.call("_close_office")
	for i in range(1,5):
		game.call("_open_office","wing")
		await film(0.65)
		assert(store.buy("wing","east",i))
		for id: String in store.catalog.products:
			if store.can_buy("product",id,0): store.buy("product",id,0)
		for id: String in store.stock: store.stock[id] = 4
		store.changed.emit()
		await film(1.25)
	game.call("_toggle_camera")
	await film(2.5)
	game.call("_map_visit",0)
	game.call("_zoom_camera",1.2)
	var sold := store.sales
	for i in range(2000):
		if not store.line.is_empty():
			var buyer := world.find_customer(store.line[0])
			if buyer and buyer.active:
				world.keeper.position = buyer.checkout_head()+Vector2(0,60)
				break
		await physics_frame
	await film(5.0)
	print("Recorded ",frame," frames; receipts during closing sequence ",store.sales-sold)
	quit()

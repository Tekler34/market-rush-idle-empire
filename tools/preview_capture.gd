extends SceneTree
## Drives the real store in an isolated session. All eight captures use the game viewport.
var world: ShopWorld
var game: Control
var clock := 0
var folder: String

func _initialize() -> void:
	run.call_deferred()

func snap(id: String) -> void:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image.save_png(folder.path_join(id + ".png")) != OK:
		push_error("Cannot write " + id)
		quit(1)

func step(n: int) -> void:
	for i in range(n):
		await physics_frame
		clock += 1

func run() -> void:
	folder = OS.get_environment("MARKET_CAPTURE_DIR")
	if folder.is_empty():
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(folder)
	var width := 1080 if "--large" in OS.get_cmdline_user_args() else 720
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(720,1280)
	root.size = Vector2i(width, width * 16 / 9)
	game = preload("res://scenes/main/shop.tscn").instantiate()
	game.set("save_prefix", "")
	world = game.get_node("ShopView/Store")
	world.seed_override = 71
	root.add_child(game)
	var s := world.ledger
	await step(12)
	await snap("01-opening")
	world.keeper.position = Vector2(364,280)
	await step(24)
	await snap("02-empty")
	world.keeper.position = world.delivery_points.bread
	await step(100)
	await snap("05-carry")
	world.keeper.position = world.shelf_points.bread
	await step(66)
	await snap("03-partial")
	world.keeper.position = Vector2(336,344)
	# Fill from actual receiving transactions, keeping the customer AI active.
	for id: String in StoreLedger.STARTERS:
		while s.stock[id] < s.capacity[id]:
			if not s.pickup(id) or not s.restock(id): break
	await step(2)
	await snap("04-full")
	for i in range(1800):
		await step(1)
		if world.pool[0].state in [MarketShopper.State.BROWSING,MarketShopper.State.COLLECTING]:
			break
	await snap("06-shopping")
	world.keeper.position = world.till.position + world.till.work_point()
	for i in range(1800):
		await step(1)
		if s.sales > 0: break
	await step(6)
	await snap("07-checkout")
	if s.sales == 0:
		printerr("Capture never reached checkout")
		quit(1)
		return
	s.money = 6000
	s.xp = 125
	s.buy("wing","east",1)
	world.keeper.position = Vector2(603,380)
	await step(130)
	await snap("08-expansion")
	print("Preview gallery ", width, "px, ", clock, " physics frames; sales=",s.sales," wings=",s.wings)
	quit(0 if s.wings == 2 else 1)

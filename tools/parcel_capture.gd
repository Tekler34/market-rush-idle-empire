extends SceneTree
## Deterministic clips from a throwaway game. All transfers and payment use live tasks.
var dest := OS.get_environment("MARKET_CAPTURE_DIR")
var game: Control
var world: ShopWorld
var s: StoreLedger

func _initialize() -> void:
	run.call_deferred()

func step(frames: int) -> void:
	for i in frames: await physics_frame

func clip(id: String, still: int) -> void:
	var folder := dest.path_join(id)
	DirAccess.make_dir_recursive_absolute(folder)
	for i in 48:
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		if i == still:
			assert(image.save_png(dest.path_join(id+".png")) == OK)
			print(id," stock ",s.stock," basket ",s.carried," staff ",s.staff_bag," sales ",s.sales)
		assert(image.save_jpg(folder.path_join("%02d.jpg" % i),0.94)==OK)
		await step(2)

func run() -> void:
	assert(dest != "" and DisplayServer.get_name() != "headless")
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(720,1280)
	root.size = Vector2i(720,1280)
	game = preload("res://scenes/main/shop.tscn").instantiate()
	game.set("save_prefix","")
	world = game.get_node("ShopView/Store")
	world.seed_override = 23
	world.next_spawn = 600
	s = world.ledger
	root.add_child(game)
	world.room.zoom_by(1.55)
	var keeper := world.keeper
	keeper.position = world.delivery_points.bread
	await clip("pickup",20)
	assert(s.carried.size()==4)
	keeper.position = Vector2(202,310)
	Input.action_press("ui_right")
	await step(4)
	await clip("carry",10)
	Input.action_release("ui_right")
	keeper.velocity = Vector2.ZERO
	keeper.position = world.shelf_points.bread
	await clip("shelf",12)
	assert(s.stock.bread == 4)
	world.manual_enabled = false
	s.xp = 600
	s.money = 3000
	s.sales = 10
	assert(s.buy("staff","stocker",0))
	keeper.position = Vector2(329,433)
	var worker := world.workers["stocker"]
	for tick in 1800:
		if worker.job == MarketEmployee.Job.FILL and worker.waypoint >= worker.path.size(): break
		await physics_frame
	assert(s.staff_bag.size() == 4)
	await clip("unload",17)
	assert(s.stock.milk == 4)
	keeper.position = s.layout.head(0)+Vector2(-149,7)
	assert(s.buy("staff","cashier",0))
	var buyer := world.pool[0]
	buyer.enter(false,"bulk")
	for tick in 3200:
		if buyer.state == MarketShopper.State.PAYING: break
		await physics_frame
	assert(buyer.state == MarketShopper.State.PAYING)
	var ticket := s.tickets[buyer.ticket_id]
	print("Checkout ",ticket.basket," price ",ticket.total)
	assert(ticket.basket.size()>=3)
	await clip("belt",9)
	assert(s.sales==11 and not s.tickets.has(buyer.ticket_id))
	assert(await preload("res://tests/fixtures/shop_teardown.gd").release(self,game))
	print("Finished all five clips")
	quit()

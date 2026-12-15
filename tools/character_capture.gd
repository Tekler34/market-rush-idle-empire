extends SceneTree

# Run with a graphical debug engine and --fixed-fps 60. Uses an unsaved shift.
var game: Control
var world: ShopWorld
var store: StoreLedger
var folder := ""

func _initialize() -> void:
	run.call_deferred()

func step(n: int) -> void:
	for i in range(n): await physics_frame

func frame() -> Image:
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

func shot(id: String) -> void:
	var image := await frame()
	assert(image.save_png(folder.path_join(id+".png"))==OK)

func record(id: String) -> void:
	var path := folder.path_join(id)
	DirAccess.make_dir_recursive_absolute(path)
	for i in range(48):
		var image := await frame()
		if i==6: assert(image.save_png(folder.path_join(id+".png"))==OK)
		assert(image.save_jpg(path.path_join("%02d.jpg"%i),0.93)==OK)
		await step(2)

func compare(role: String, actor: ShopAvatar) -> void:
	paused = true
	var look := actor.pack
	var stride := actor.external_direction
	var action := actor.pose
	var feet := Vector2i(actor.get_global_transform_with_canvas().origin)
	var area := Rect2i(feet-Vector2i(47,94),Vector2i(94,105))
	for style: String in ["new","old"]:
		if style=="old":
			actor.apply_pack(null)
			actor.animate(0.0,Vector2.ZERO,true)
		await RenderingServer.frame_post_draw
		var crop := world.get_viewport().get_texture().get_image().get_region(area)
		assert(crop.save_png(folder.path_join(role+"-"+style+".png"))==OK)
	actor.apply_pack(look)
	actor._play_pack(action,stride)
	paused = false

func work_clip(role: String, job: MarketEmployee.Job) -> void:
	var worker := world.workers[role]
	for tick in range(4200):
		if worker.job == job and worker.waypoint>=worker.path.size() and worker.avatar.pose == MarketEmployee.TASK_POSES[job]:
			print(role," working at ",worker.position)
			await compare(role,worker.avatar)
			await record(role)
			return
		await physics_frame
	printerr("No real task captured for ",role)
	await preload("res://tests/fixtures/shop_teardown.gd").release(self,game)
	quit(1)

func run() -> void:
	folder = OS.get_environment("MARKET_CAPTURE_DIR")
	if folder.is_empty() or DisplayServer.get_name()=="headless":
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(folder)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(720,1280)
	root.size = Vector2i(720,1280)
	game = preload("res://scenes/main/shop.tscn").instantiate()
	game.set("save_prefix","")
	world = game.get_node("ShopView/Store")
	world.seed_override = 47
	store = world.ledger
	root.add_child(game)
	world.room.zoom_by(1.45)
	await step(60)
	await compare("keeper",world.keeper.avatar)
	await shot("new-keeper")
	world.keeper.avatar.apply_pack(null)
	await step(2)
	await shot("old-keeper")
	world.keeper.avatar.apply_pack(ShopAvatar.WARDROBE.lookup("outfits/classic"))
	world.keeper.position = Vector2(546,537)
	Input.action_press("ui_left")
	await step(4)
	await record("walking")
	Input.action_release("ui_left")
	world.keeper.position = world.delivery_points.bread
	await step(150)
	assert(store.carried.size()>0)
	world.keeper.position = Vector2(202,310)
	Input.action_press("ui_right")
	await step(5)
	await record("carrying")
	Input.action_release("ui_right")
	world.keeper.position = world.shelf_points.bread
	await step(140)
	world.keeper.position = Vector2(325,400)
	store.money = 60000
	store.xp = 600
	store.sales = 600
	store.units_sold = 700
	for role: String in ShopRules.ROLES: assert(store.buy("staff",role,0))
	await work_clip("stocker",MarketEmployee.Job.FILL)
	await work_clip("cashier",MarketEmployee.Job.SCAN)
	store.depot["milk"] = 0
	await work_clip("warehouse",MarketEmployee.Job.DELIVER)
	await work_clip("manager",MarketEmployee.Job.INSPECT)
	ShiftEvents.finish(store,false)
	assert(ShiftEvents.begin(store,"robot",0))
	await step(45)
	await compare("assistant",world.event_art.assistant_avatar)
	await record("robot")
	for wing in range(1,5):
		assert(store.buy("wing","east",wing))
		for id: String in store.catalog.products:
			if store.can_buy("product",id,0): store.buy("product",id,0)
	for id: String in store.stock: store.stock[id] = store.capacity[id]
	store.changed.emit()
	game.call("_toggle_camera")
	await step(70)
	await record("empire")
	assert(await preload("res://tests/fixtures/shop_teardown.gd").release(self,game))
	print("Captured both keeper looks and eight gameplay sequences")
	quit()

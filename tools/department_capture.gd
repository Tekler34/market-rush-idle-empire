extends SceneTree

var game: Control
var world: ShopWorld
var store: StoreLedger
var folder := ""
var performance_file: FileAccess

func _initialize() -> void:
	run.call_deferred()

func step(frames: int) -> void:
	for i in range(frames): await physics_frame

func photograph(id: String, wing := -1) -> void:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	assert(image.get_size()==Vector2i(1080,1920))
	assert(image.save_png(folder.path_join(id+".png"))==OK)
	if wing==0 and "--opening-art" in OS.get_cmdline_user_args():
		var crop := world.get_viewport().get_texture().get_image()
		crop.resize(442,481,Image.INTERPOLATE_LANCZOS)
		assert(crop.save_webp(folder.path_join("opening.webp"),false,0.92)==OK)

func stock_licenses() -> void:
	for id: String in store.catalog.products:
		if store.can_buy("product",id,0): store.buy("product",id,0)
	for id: String in store.stock: store.stock[id] = store.capacity[id]
	store.changed.emit()

func visit(index: int) -> void:
	world.keeper.position = DepartmentLayout.origin(index) + Vector2(309,374)
	await step(182)

func measure(mode: String) -> void:
	var times := PackedFloat32Array()
	var draws := PackedInt32Array()
	var last := Time.get_ticks_usec()
	var view := world.get_viewport()
	for i in range(270):
		await process_frame
		var now := Time.get_ticks_usec()
		# Recycle completed visits immediately to keep this load test at its configured cap.
		for customer in world.pool:
			if not customer.active: customer.enter(false)
		if i >= 30:
			times.append((now-last)/1000.0)
			draws.append(view.get_render_info(Viewport.RENDER_INFO_TYPE_CANVAS,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
		last = now
	times.sort()
	draws.sort()
	var calls := draws[120]
	var tex := Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)
	performance_file.store_line("%s median_ms=%.2f p95_ms=%.2f store_draw_calls=%d texture_bytes=%d active=%d staff=%d" % [mode,times[120],times[228],calls,roundi(tex),world.pool.filter(func(p: MarketShopper)->bool: return p.active).size(),world.workers.size()])
	performance_file.flush()

func run() -> void:
	folder = OS.get_environment("MARKET_CAPTURE_DIR")
	if folder.is_empty() or DisplayServer.get_name()=="headless":
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(folder)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(720,1280)
	root.size = Vector2i(1080,1920)
	game = preload("res://scenes/main/shop.tscn").instantiate()
	game.set("save_prefix","")
	world = game.get_node("ShopView/Store")
	world.seed_override = 93
	store = world.ledger
	root.add_child(game)
	await step(12)
	await photograph("stage-1",0)
	store.money = 40000
	store.xp = 600
	store.sales = 600
	store.units_sold = 900
	stock_licenses()
	await step(22)
	await photograph("stocked")
	for role: String in ShopRules.ROLES: store.buy("staff",role,0)
	for wing in range(1,5):
		assert(store.buy("wing","east",wing))
		stock_licenses()
		await visit(wing)
		await photograph("stage-%d"%(wing+1),wing)
	for i in range(world.customer_limit):
		if i >= world.pool.size(): world._new_shopper()
		if not world.pool[i].active: world.pool[i].enter(false)
	await visit(2)
	await photograph("busy")
	world.keeper.position = world.workers["stocker"].position + Vector2(100,62)
	await step(57)
	await photograph("automation")
	world.keeper.position = ShopRules.lane_head(4)+Vector2(-120,-32)
	await step(70)
	await photograph("checkouts")
	ShiftEvents.finish(store,false)
	assert(ShiftEvents.begin(store,"friday",4))
	world.keeper.position = DepartmentLayout.origin(4) + Vector2(280,380)
	await step(65)
	await photograph("black-friday")
	game.call("_toggle_camera")
	await step(80)
	await photograph("overview")
	performance_file = FileAccess.open(folder.path_join("performance.txt"),FileAccess.WRITE)
	await measure("overview")
	game.call("_toggle_camera")
	world.room.zoom_by(1.32)
	await step(75)
	await measure("local-detail")
	for preset: String in ["low","high"]:
		store.style.values.quality = preset
		store.changed.emit()
		await step(60)
		await measure(preset)
	performance_file.close()
	print("Captured five departments, two camera samples, pool ",world.pool.size())
	game.queue_free()
	await process_frame
	await process_frame
	quit()

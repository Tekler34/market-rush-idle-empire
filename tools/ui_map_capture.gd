extends SceneTree
## Isolated gameplay evidence. Never opens the player's save.
var game: Control
var world: ShopWorld
var profile_file: FileAccess
var profile_mode := "--profile" in OS.get_cmdline_user_args()
var folder := OS.get_environment("MARKET_CAPTURE_DIR")

func _initialize() -> void:
	run.call_deferred()

func wait_frames(count: int) -> void:
	for i in range(count): await physics_frame

func photo(id: String) -> void:
	await wait_frames(22)
	await RenderingServer.frame_post_draw
	var picture := root.get_texture().get_image()
	assert(picture.get_size() == root.size)
	assert(picture.save_webp(folder.path_join(id+".webp"),false,0.90) == OK)

func sample(stage: int) -> void:
	if not profile_mode: return
	var store := world.ledger
	ShiftEvents.finish(store,false)
	ShiftEvents.begin(store,"friday",stage)
	while world.pool.size() < world.customer_limit: world._new_shopper()
	var frame_ms: Array[float] = []
	var draws: Array[int] = []
	var previous := Time.get_ticks_usec()
	for i in range(210):
		for visitor in world.pool:
			if not visitor.active: visitor.enter(false)
		await process_frame
		var now := Time.get_ticks_usec()
		if i >= 30:
			frame_ms.append((now-previous)/1000.0)
			draws.append(world.get_viewport().get_render_info(Viewport.RENDER_INFO_TYPE_CANVAS,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
		previous = now
	frame_ms.sort()
	draws.sort()
	profile_file.store_line("%d,%d,%d,%.2f,%.2f,%d,%d" % [stage+1,world.pool.size(),world.workers.size(),frame_ms[90],frame_ms[171],draws[90],Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)])
	profile_file.flush()

func run() -> void:
	assert(not folder.is_empty() and DisplayServer.get_name() != "headless")
	DirAccess.make_dir_recursive_absolute(folder)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(720,1280)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(1080,2400 if "--tall" in OS.get_cmdline_user_args() else 1920)
	game = preload("res://scenes/main/shop.tscn").instantiate()
	game.set("save_prefix","")
	world = game.get_node("ShopView/Store")
	world.seed_override = 17
	root.add_child(game)
	if profile_mode:
		profile_file = FileAccess.open(folder.path_join("desktop-profile.csv"),FileAccess.WRITE)
		profile_file.store_line("stage,customers,employees,median_ms,p95_ms,world_draw_calls,texture_bytes")
	await photo("stage-1")
	var store := world.ledger
	store.money = 40000
	store.sales = 600
	store.xp = 600
	store.units_sold = 900
	for role: String in ShopRules.ROLES: store.buy("staff",role,0)
	await sample(0)
	for index in range(1,5):
		if index == 2:
			game.call("_open_office","wing")
			await photo("expansion-preview")
			game.call("_close_office")
		assert(store.buy("wing","east",index))
		for id: String in store.catalog.products:
			if store.can_buy("product",id,0): store.buy("product",id,0)
		for id: String in store.stock: store.stock[id] = store.capacity[id]
		store.changed.emit()
		game.call("_visit_wing",index)
		await wait_frames(175)
		await photo("stage-%d" % (index+1))
		await sample(index)
	world.keeper.stick = Vector2.DOWN
	await wait_frames(24)
	world.keeper.stick = Vector2.ZERO
	game.call("_zoom_camera",1.23)
	await photo("follow")
	game.call("_toggle_camera")
	await wait_frames(80)
	await photo("overview")
	game.call("_map_visit",0)
	world.keeper.position = ShopRules.lane_head(0)
	await wait_frames(80)
	for i in range(1800):
		var busy := false
		for shopper in world.pool:
			if shopper.active and shopper.state == MarketShopper.State.PAYING:
				world.keeper.position = shopper.checkout_head() + Vector2(0,74)
				busy = true
				break
		if busy: break
		await physics_frame
	await photo("checkout")
	for tab: String in ["staff","upgrade","wing","settings"]:
		game.call("_open_office",tab)
		await photo(tab)
		game.call("_close_office")
	for tab: String in ["missions","badges"]:
		game.call("_open_journal",tab)
		await photo(tab)
		game.call("_close_office")
	store.last_active_utc = int(Time.get_unix_time_from_system()) - 3600
	if store.prepare_offline(int(Time.get_unix_time_from_system()),null):
		game.call("_open_journal","offline")
		await photo("offline")
	quit()

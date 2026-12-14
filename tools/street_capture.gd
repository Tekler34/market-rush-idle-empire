extends SceneTree
## Isolated visual QA. Only this harness sets the play clock for time-lapse captures.
var folder := OS.get_environment("MARKET_CAPTURE_DIR")
var game: Control
var world: ShopWorld

func _initialize() -> void:
	run.call_deferred()

func snap(id: String) -> void:
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(folder.path_join(id+".png"))==OK)
	print(id," ",int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED))," cars ",world.room.district.traffic.car_count)

func settle(time: int, frames := 6) -> void:
	world.ledger.book.counts.playtime = time
	world.event_clock = 0
	world.ledger.changed.emit()
	for i in frames: await physics_frame

func run() -> void:
	assert(not folder.is_empty() and DisplayServer.get_name()!="headless")
	DirAccess.make_dir_recursive_absolute(folder)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(720,1280)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(720,1280)
	game = preload("res://scenes/main/start.tscn").instantiate()
	game.save_prefix = ""
	world = game.get_node("ShopView/Store")
	world.seed_override = 17
	root.add_child(game)
	var s := world.ledger
	s.language = "tr"
	game._settings_changed()
	await settle(0)
	game._enter_shop()
	await settle(0,12)
	await snap("morning")
	world.room.zoom_by(0.65)
	await settle(62,63)
	await snap("day")
	await settle(133,12)
	await snap("sunset")
	await settle(192,20)
	await snap("night")
	game._toggle_camera()
	await settle(190,58)
	await snap("corner")
	game._toggle_camera()
	world.keeper.position = Vector2(196,864)
	await settle(188,65)
	await snap("crossing")
	for cycle in 4:
		game._open_office("staff")
		await settle(188,33)
		if cycle==0 or cycle==3: await snap("team%d"%cycle)
		game._open_journal("badges")
		await settle(188,33)
		if cycle==0 or cycle==3: await snap("journal%d"%cycle)
		game._close_office()
		await settle(188,12)
		await snap("return%d"%cycle)
	s.money = 80000
	s.sales = 500
	s.units_sold = 800
	s.xp = 600
	s.style.values.quality = "low"
	for i in range(1,5): assert(s.buy("wing","east",i))
	for id: String in s.catalog.products:
		if not s.stock.has(id): assert(s.buy("product",id,0))
	for id: String in s.stock: s.stock[id] = s.capacity[id]
	for role: String in ShopRules.ROLES: assert(s.buy("staff",role,0))
	game._settings_changed()
	game._toggle_camera()
	await settle(183,160)
	await snap("expanded")
	game._toggle_camera()
	s.language = "en"
	s.reduced_motion = true
	game._settings_changed()
	await settle(196,20)
	await snap("calm")
	game.queue_free()
	for i in 5: await process_frame
	quit()

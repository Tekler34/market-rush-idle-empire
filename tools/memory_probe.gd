extends SceneTree
## Local graphical QA. Keep the output outside the project and never open a player save.
var folder := OS.get_environment("MARKET_CAPTURE_DIR")
var game: Control
var table: FileAccess
var paths := PackedStringArray()

func _initialize() -> void:
	run.call_deferred()

func collect(dir: String) -> void:
	for file in DirAccess.get_files_at(dir):
		if file.get_extension() == "import":
			paths.append(dir.path_join(file.get_basename()))
	for sub in DirAccess.get_directories_at(dir):
		collect(dir.path_join(sub))

func sample(id: String) -> void:
	for i in range(28): await process_frame
	await RenderingServer.frame_post_draw
	var report := FileAccess.open(folder.path_join(id+".tsv"),FileAccess.WRITE)
	var total := 0
	for path in paths:
		if not ResourceLoader.has_cached(path): continue
		var image := ResourceLoader.get_cached_ref(path) as Texture2D
		if not image: continue
		var pixels := image.get_width()*image.get_height()
		total += pixels
		report.store_line("%d\t%s"%[pixels,path])
	report.close()
	table.store_line("%s,%d,%d,%d,%d,%d,%d"%[id,Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED),Performance.get_monitor(Performance.MEMORY_STATIC),Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT),Performance.get_monitor(Performance.OBJECT_NODE_COUNT),total,Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)])
	table.flush()
	assert(root.get_texture().get_image().save_png(folder.path_join(id+".png")) == OK)

func run() -> void:
	assert(not folder.is_empty() and DisplayServer.get_name() != "headless")
	DirAccess.make_dir_recursive_absolute(folder)
	collect("res://assets")
	table = FileAccess.open(folder.path_join("probe.csv"),FileAccess.WRITE)
	table.store_line("phase,texture_bytes,static_bytes,resources,nodes,image_pixels,video_bytes")
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(720,1280)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(720,1280)
	game = load("res://scenes/main/start.tscn").instantiate()
	game.save_prefix = ""
	var world := game.get_node("ShopView/Store") as ShopWorld
	world.seed_override = 17
	root.add_child(game)
	var store := world.ledger
	store.language = "tr"
	game._settings_changed()
	await sample("front")
	if "--preferences" in OS.get_cmdline_user_args():
		game._front_settings()
		await sample("settings")
		game._close_office()
		await sample("back")
	game._enter_shop()
	await sample("opening")
	game._open_office("staff")
	await sample("team")
	game._open_journal("badges")
	await sample("badges")
	game._close_office()
	await sample("returned")
	store.money = 80000
	store.sales = 500
	store.units_sold = 800
	store.xp = 600
	for i in range(1,5): assert(store.buy("wing","east",i))
	for id: String in store.catalog.products:
		if not store.stock.has(id): assert(store.buy("product",id,0))
	for id: String in store.stock: store.stock[id] = store.capacity[id]
	for role: String in ShopRules.ROLES: assert(store.buy("staff",role,0))
	game._toggle_camera()
	for i in range(120): await physics_frame
	await sample("expanded")
	game._open_office("product")
	await sample("products")
	game._close_office()
	await sample("play")
	table.close()
	game.queue_free()
	await process_frame
	await process_frame
	quit()

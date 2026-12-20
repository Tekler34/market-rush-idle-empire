extends SceneTree

## Graphical, isolated profile. No user saves or wall-clock offline grants.
## Run without --fixed-fps to measure frame intervals. Pass -- --low for Low.
## Add --after-dark to sample the same two cameras under cabinet lighting.
var game: Control
var world: ShopWorld
var quality := "standard"
var batch: int

func _initialize() -> void:
	run.call_deferred()

func sample(phase: String, count: int) -> void:
	for i in range(30):
		await process_frame
	var times := PackedFloat64Array()
	times.resize(count)
	var peak_calls := 0
	var peak_objects := 0
	var peak_primitives := 0
	var peak_buffer := 0
	var previous := Time.get_ticks_usec()
	for i in range(count):
		await process_frame
		var now := Time.get_ticks_usec()
		times[i] = (now - previous) / 1000.0
		previous = now
		peak_calls = maxi(peak_calls, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		peak_objects = maxi(peak_objects, int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)))
		peak_primitives = maxi(peak_primitives, int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
		peak_buffer = maxi(peak_buffer, int(Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED)))
	times.sort()
	print("profile,%s,%d,%s,%d,%.3f,%.3f,%d,%d,%d,%d,%d,%d" % [
		quality, batch, phase, count, times[count / 2], times[ceili(count * 0.95) - 1],
		peak_calls, peak_objects, peak_primitives, peak_buffer,
		Performance.get_monitor(Performance.MEMORY_STATIC),
		Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)])

func run() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("A graphical renderer is required")
		quit(2)
		return
	if "--low" in OS.get_cmdline_user_args(): quality = "low"
	batch = ProjectSettings.get_setting("rendering/gl_compatibility/item_buffer_size")
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(720, 1280)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(720, 1600)
	game = preload("res://scenes/main/shop.tscn").instantiate()
	game.save_prefix = ""
	world = game.get_node("ShopView/Store") as ShopWorld
	world.seed_override = 80
	var s := world.ledger
	s.money = 100000
	s.sales = 500
	s.units_sold = 500
	s.xp = 500
	s.language = "tr"
	var after_dark := "--after-dark" in OS.get_cmdline_user_args()
	if after_dark: s.book.counts.playtime = 184
	s.style.values.quality = quality
	root.add_child(game)
	for i in range(1, 5):
		assert(s.buy("wing", "east", i))
	for id: String in s.catalog.products:
		if not s.stock.has(id): assert(s.buy("product", id, 0))
		s.stock[id] = s.capacity[id]
	for role: String in ShopRules.ROLES:
		assert(s.buy("staff", role, 0))
	var sale := 0
	for type: String in CustomerTypes.DATA:
		for slot in range(1, VisitBook.PER_PERSONALITY + 1):
			for visit in range(2):
				sale += 1
				assert(s.visits.record(VisitBook.identity(type, slot), "bread", sale, s.stock))
	ShiftEvents.begin(s, "friday", 0)
	for i in range(world.customer_limit):
		if i >= world.pool.size(): world._new_shopper()
		if not world.pool[i].active: world.pool[i].enter(false)
	assert(s.wings == 5 and world.pool.size() == 13 and s.staff.size() == 4)
	assert(s.visits.regular_count() == 20 and s.book.event.id == "friday")
	print("kind,quality,batch,phase,frames,median_ms,p95_ms,peak_calls,peak_objects,peak_primitives,peak_buffer_bytes,static_bytes,texture_bytes")
	await sample("follow", 240)
	game._toggle_camera()
	await sample("overview", 120)
	if after_dark:
		assert(world.room.district.night==1)
		assert(await preload("res://tests/fixtures/shop_teardown.gd").release(self,game))
		quit()
		return
	# Freeze during the initial menu chain. Closing resumes real gameplay.
	world.process_mode = Node.PROCESS_MODE_DISABLED
	for i in range(3):
		game._open_journal("stats")
		await sample("records%d" % i, 10)
		game._open_journal("badges")
		await sample("badges%d" % i, 10)
		game._open_office("product")
		await sample("products%d" % i, 10)
		game._close_office()
		await sample("return%d" % i, 10)
	game.queue_free()
	await process_frame
	quit()

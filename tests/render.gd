extends SceneTree

# This suite requires actual Canvas rendering. Invoke it without --headless.
var failures := 0
var passes := 0

func _initialize() -> void:
	run.call_deferred()

func verify(ok: bool,action: String) -> void:
	if ok: passes += 1
	else:
		failures += 1
		push_error(action)

func run() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("A graphical display is required for postcard readback")
		quit(2)
		return
	var game := preload("res://scenes/main/shop.tscn").instantiate()
	game.save_prefix = ""
	var world := game.get_node("ShopView/Store") as ShopWorld
	world.seed_override = 80
	var s := world.ledger
	s.money = 100000
	s.sales = 500
	s.units_sold = 500
	s.xp = 500
	root.add_child(game)
	for i in range(4): s.buy("wing","east",s.wings)
	for id: String in s.catalog.products:
		if not s.stock.has(id): s.buy("product",id,0)
	for id: String in ShopRules.ROLES: s.buy("staff",id,0)
	for id: String in s.stock: s.stock[id]=s.shelf_limit()
	ShiftEvents.begin(s,"friday",0)
	for i in range(world.customer_limit):
		if i >= world.pool.size(): world._new_shopper()
		if not world.pool[i].active: world.pool[i].enter(false)
	var frames := PackedFloat32Array()
	var previous := Time.get_ticks_usec()
	for i in range(270):
		await process_frame
		var now := Time.get_ticks_usec()
		if i>=30: frames.append((now-previous)/1000.0)
		previous = now
	frames.sort()
	print("Expanded store: wings=%d shoppers=%d staff=%d event=%s frames=%d median_ms=%.2f p95_ms=%.2f" % [s.wings,world.pool.size(),s.staff.size(),String(s.book.event.get("id","")),frames.size(),frames[frames.size()/2],frames[floori(frames.size()*0.95)]])
	verify(world.pool.size()<=world.customer_limit and s.wings==5 and s.staff.size()==4,"expanded profile configuration")
	var path := "user://qa-story-%d.png" % OS.get_process_id()
	var samples := {}
	for topic: String in ["team","wing","revenue","rare","rush","compare","stamp/sales_0"]:
		var img := await MarketStory.render(game,s,topic)
		verify(img != null and img.get_size()==Vector2i(1080,1920),"render "+topic)
		if not img: continue
		verify(img.get_pixel(4,800) != img.get_pixel(60,800) and img.get_pixel(540,789) != img.get_pixel(60,800),"painted borders and artwork "+topic)
		if topic == "team":
			var colors := {}
			for x in range(120,950,30):
				colors[img.get_pixel(x,790).to_html()] = true
			verify(colors.size()>4,"painted shop survives the card draw until GPU readback")
		var bytes := img.save_png_to_buffer()
		var digest := hash(bytes)
		verify(not samples.has(digest),"different illustrated card "+topic)
		samples[digest] = true
		verify(img.save_png(path)==OK and Image.load_from_file(path).get_size()==img.get_size(),"PNG roundtrip "+topic)
	DirAccess.remove_absolute(path)
	game.queue_free()
	await process_frame
	print("Rendered cards: %d passed, %d failed" % [passes,failures])
	quit(int(failures>0))

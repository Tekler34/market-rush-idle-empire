extends SceneTree
## Graphical regression sequence, deliberately isolated from user://.
var folder := OS.get_environment("MARKET_CAPTURE_DIR")
var game: Control
var shop: ShopWorld
var tick := 0

func _initialize() -> void:
	run.call_deferred()

func advance(count: int) -> void:
	for n in count:
		await physics_frame
		tick += 1

func snap(id: String) -> void:
	await RenderingServer.frame_post_draw
	print(id," frame ",tick," sales ",shop.ledger.sales," visible ",game.signals_layer.visible_count," texture ",int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)))
	assert(root.get_texture().get_image().save_png(folder.path_join(id+".png"))==OK)

func run() -> void:
	assert(not folder.is_empty() and DisplayServer.get_name()!="headless")
	DirAccess.make_dir_recursive_absolute(folder)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(720,1280)
	root.size = Vector2i(720,1280)
	game = preload("res://scenes/main/shop.tscn").instantiate()
	game.save_prefix = ""
	shop = game.get_node("ShopView/Store")
	shop.seed_override = 17
	root.add_child(game)
	shop.ledger.language = "tr"
	game._settings_changed()
	await advance(75)
	await snap("entry")
	await advance(150)
	await snap("request")
	game._go_next()
	await advance(124)
	await snap("collect")
	game._go_next()
	await advance(172)
	if not shop.ledger.carried.is_empty():
		push_error("Restock interrupted before capture")
		quit(1)
		return
	await snap("stock")
	game._go_next()
	for i in range(720):
		if shop.ledger.sales>0: break
		await advance(1)
	if shop.ledger.sales==0:
		push_error("No paid ticket in capture window")
		quit(1)
		return
	await advance(20)
	await snap("payment")
	await advance(22)
	await snap("happy")
	await advance(250)
	await snap("demand")
	game._go_next()
	await advance(250)
	await snap("route")
	shop.ledger.language = "en"
	game._settings_changed()
	await advance(20)
	await snap("english")
	await advance(140)
	await snap("waiting")
	game.queue_free()
	await advance(6)
	await rush()
	quit()

func rush() -> void:
	# Independent stress fixture. Use all ten real customer looks within the stage-five cap.
	game = preload("res://scenes/main/shop.tscn").instantiate()
	game.save_prefix = ""
	shop = game.get_node("ShopView/Store")
	shop.seed_override = 17
	var ledger := shop.ledger
	ledger.sales = 500
	ledger.xp = 600
	ledger.units_sold = 800
	ledger.money = 80000
	ledger.language = "tr"
	ledger.style.values.quality = "low"
	for i in range(1,5): assert(ledger.buy("wing","east",i))
	for id: String in ledger.catalog.products:
		if not ledger.stock.has(id): assert(ledger.buy("product",id,0))
	for id: String in ledger.stock: ledger.stock[id] = ledger.capacity[id]
	for role: String in ShopRules.ROLES: assert(ledger.buy("staff",role,0))
	root.add_child(game)
	game._settings_changed()
	assert(ShiftEvents.begin(ledger,"friday",0))
	assert(shop.customer_limit==13 and shop.workers.size()==4)
	var ids := CustomerTypes.DATA.keys()
	while shop.pool.size()<shop.customer_limit: shop._new_shopper()
	for i in shop.pool.size(): shop.pool[i].enter(false,ids[i%ids.size()])
	var peak := 0
	var marks := 0
	for i in range(1000):
		await advance(1)
		peak = maxi(peak,int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)))
		marks = maxi(marks,game.signals_layer.visible_count)
		if i==202: await snap("rush")
		if i==570: game._toggle_camera()
		if i==651: await snap("overview")
		if i==690: game._toggle_camera()
	assert(marks<=2 and shop.pool.size()==13)
	print("Rush sample texture peak ",peak," simultaneous cues ",marks," auto receipts ",ledger.book.counts.auto)
	game.queue_free()
	await advance(6)

extends SceneTree
## Run from the project with a private MARKET_CAPTURE_DIR. No user save is opened.
var folder := OS.get_environment("MARKET_CAPTURE_DIR")
var game: Control
var world: ShopWorld

func _initialize() -> void:
	run.call_deferred()

func frames(n: int) -> void:
	for i in n: await process_frame

func shot(id: String) -> void:
	await frames(6)
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(folder.path_join(id+".png"))==OK)
	print(id," textures ",int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED))," nodes ",int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)))

func mouse(at: Vector2, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.position = at
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	root.push_input(e,true)

func tap(b: Button) -> void:
	var p := b.get_global_rect().get_center()
	mouse(p,true)
	mouse(p,false)

func open_plan() -> void:
	tap(game.navigation[0])
	await frames(30)
	tap(game.office.buttons.get_child(2))
	await frames(12)

func move_fixture(to: Vector2, key: String, capture := "") -> void:
	var editor: Control = game.planner
	var from: Vector2 = editor.draft.at(key)
	var anchor := Vector2(0,-46)
	mouse(editor.get_global_transform()*(editor.focus*from+anchor),true)
	for i in range(1,13):
		var event := InputEventMouseMotion.new()
		event.button_mask = MOUSE_BUTTON_MASK_LEFT
		event.position = editor.get_global_transform()*(editor.focus*from.lerp(to,float(i)/12)+anchor)
		root.push_input(event,true)
		await frames(1)
	if capture!="": await shot(capture)
	mouse(editor.get_global_transform()*(editor.focus*to+anchor),false)
	await frames(4)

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
	game._enter_shop()
	await frames(22)
	await shot("before")
	tap(game.navigation[0])
	await frames(32)
	await shot("market")
	tap(game.office.buttons.get_child(2))
	await shot("editor")
	await move_fixture(Vector2(360,252),"rack/bread","drag")
	await shot("placed")
	await move_fixture(Vector2(360,252),"rack/milk","blocked")
	tap(game.planner.undo)
	await move_fixture(Vector2(540,648),"lane/0")
	await shot("lanes")
	tap(game.planner.save)
	await frames(23)
	await shot("after")
	print("floor ",s.layout.changes)
	assert(s.layout.changes.size()==2)
	s.money = 80000
	s.sales = 500
	s.units_sold = 650
	s.xp = 500
	for wing in range(1,5): assert(s.buy("wing","east",wing))
	for id: String in s.catalog.products:
		if not s.stock.has(id): assert(s.buy("product",id,0))
	for id: String in s.stock: s.stock[id] = s.capacity[id]
	for role: String in ShopRules.ROLES: assert(s.buy("staff",role,0))
	s.language = "en"
	s.reduced_motion = true
	s.style.values.quality = "low"
	game._settings_changed()
	root.size = Vector2i(720,1600)
	await frames(45)
	for i in 4:
		await open_plan()
		tap(game.planner.previous)
		if i==0:
			await move_fixture(DepartmentLayout.origin(4)+Vector2(360,270),"rack/frozen","cold")
			await shot("fifth")
			tap(game.planner.close)
			await shot("discard")
			game.planner.back()
		game.planner.finish(false)
		await frames(8)
		await shot("return"+str(i))
	game.queue_free()
	await frames(6)
	quit()

extends SceneTree

var passed := 0
var failed := 0

func check(ok: bool, title: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		printerr("FAIL ",title)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game := preload("res://scenes/main/shop.tscn").instantiate()
	game.save_prefix = ""
	root.add_child(game)
	var world: ShopWorld = game.world
	var store := world.ledger
	for display: Vector2i in [Vector2i(720,1280),Vector2i(1080,1920),Vector2i(1080,2400),Vector2i(1440,3200),Vector2i(1179,2556)]:
		root.size = display
		await process_frame
		game._layout()
		var surface: Rect2 = game.world_image.get_global_rect()
		check(surface.position.length() < 1 and surface.size.distance_to(game.size)<2,"edge-to-edge %s" % display)
		check(surface.is_equal_approx(game.stick.get_global_rect()),"touch surface matches world")
		var previous := -1.0
		for button: Button in game.navigation:
			var rect := button.get_global_rect()
			check(surface.encloses(rect) and rect.position.x >= previous and rect.size.y>50,"safe separated navigation")
			previous = rect.end.x
	var center: Vector2 = game.stick.get_global_rect().get_center()
	game._toggle_camera()
	for index in range(2):
		var touch := InputEventScreenTouch.new()
		touch.index = index
		touch.pressed = true
		touch.position = center+Vector2(index*80,0)
		root.push_input(touch,true)
	var stretch := InputEventScreenDrag.new()
	stretch.index = 1
	stretch.position = center+Vector2(170,0)
	root.push_input(stretch,true)
	check(not world.room.overview and world.room.magnification>1,"native viewport pinch exits overview")
	var native_scale := InputEventMagnifyGesture.new()
	native_scale.factor = 0.85
	native_scale.position = center
	var zoom_before := world.room.magnification
	root.push_input(native_scale,true)
	check(world.room.magnification < zoom_before,"native Android scale factor")
	for index in [1,0]:
		var up := InputEventScreenTouch.new()
		up.index = index
		up.position = center
		root.push_input(up,true)
	check(game.stick.finger == -1 and world.keeper.stick == Vector2.ZERO,"both native contacts released")
	for i in range(4):
		game.navigation[i].pressed.emit()
		check((game.office.visible if i<3 else game.journal.visible) and game.stick.finger == -1,"navigation opens real panel")
		game._close_office()
	store.reduced_motion = true
	game._open_office("settings")
	check(game.office.modulate.a == 1.0,"reduced-motion sheet ready")
	game._close_office()
	store.money = 60000
	store.xp = 600
	store.sales = 600
	store.units_sold = 900
	var expected := [5,7,9,11,13]
	for stage in range(5):
		if stage > 0: check(store.buy("wing","east",stage),"legacy department purchase index")
		for id: String in ShopRules.WINGS[stage]:
			if not store.stock.has(id): store.buy("product",id,0)
		check(world.customer_limit == expected[stage],"stage cap")
		for id: String in store.stock:
			for index in range(stage+1):
				check(not world.aisles.route(ShopRules.lane_head(index),world.shelf_points[id]).is_empty(),"departments connected")
		for i in range(stage+1):
			var at := DepartmentLayout.origin(i)
			check(DepartmentLayout.department(at+Vector2(65,120))==i,"stable spatial lookup")
			for wall in DepartmentLayout.walls(stage+1):
				var cell := Vector2i((wall.get_center()/ShopAisles.CELL).floor())
				check(world.aisles.grid.is_point_solid(cell),"outer boundary sealed")
	var extent := DepartmentLayout.bounds(5)
	check(extent.size.x/extent.size.y >= 0.8 and extent.size.x/extent.size.y <= 1.25,"square footprint")
	check(DepartmentLayout.origin(1).x != DepartmentLayout.origin(0).x and DepartmentLayout.origin(2).y != DepartmentLayout.origin(0).y,"physical expansion on two axes")
	for key: String in PremiumUI.NAV_KEYS:
		for state: String in ["normal","pressed","disabled"]:
			check(PremiumUI.skin("buttons/"+key+"_"+state,39).texture != null,"button artwork")
	for language: String in ["tr","en"]:
		TranslationServer.set_locale(language)
		check(TranslationServer.translate("quality_low") != TranslationServer.translate("low"),"graphics and empty-stock labels differ")
		game._refresh()
		for i in range(4):
			check(game.navigation[i].text == TranslationServer.translate(["nav_store","nav_team","nav_tools","nav_journal"][i]),"localized label")
	game.queue_free()
	await process_frame
	print("UI and map: %d passed, %d failed" % [passed,failed])
	quit(1 if failed else 0)

extends "res://tools/ui_map_capture.gd"

func run() -> void:
	assert(not folder.is_empty() and DisplayServer.get_name() != "headless")
	DirAccess.make_dir_recursive_absolute(folder)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(720,1280)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(1080,1920)
	game = preload("res://scenes/main/shop.tscn").instantiate()
	game.set("save_prefix","")
	world = game.get_node("ShopView/Store")
	world.seed_override = 17
	root.add_child(game)
	var store := world.ledger
	store.language = "tr"
	game.call("_settings_changed")
	if "--low" in OS.get_cmdline_user_args():
		store.style.values.quality = "low"
		game.call("_settings_changed")
	await photo("opening")
	world.room.overview = true
	await wait_frames(80)
	await photo("stage-1")
	world.room.overview = false
	world.keeper.position = Vector2(192,DepartmentLayout.CELL.y-136)
	await wait_frames(90)
	await photo("storefront")
	world.keeper.position = DepartmentLayout.ENTRY
	await wait_frames(90)
	await photo("glass-entrance")
	# Inspect the public realm with the real camera basis; keep actors and HUD live.
	for subject: String in ["parking","delivery","landscaping","terrace"]:
		var feet: Vector2 = {"parking":Vector2(275,DepartmentLayout.CELL.y+176),"delivery":world.room.district.dock+Vector2(0,-40),"landscaping":Vector2(-75,550),"terrace":Vector2(DepartmentLayout.CELL.x+160,488)}[subject]
		await exterior_photo(subject,feet)
	if "--first-pass" in OS.get_cmdline_user_args():
		quit()
		return
	for language: String in ["tr","en"]:
		store.language = language
		game.call("_settings_changed")
		game.call("_open_office","staff")
		await photo("hiring-"+language)
		game.call("_close_office")
	if "--hiring-only" in OS.get_cmdline_user_args():
		quit()
		return
	store.money = 50000
	store.sales = 600
	store.xp = 600
	store.units_sold = 900
	for role: String in ShopRules.ROLES: store.buy("staff",role,0)
	if profile_mode:
		profile_file = FileAccess.open(folder.path_join("desktop-profile.csv"),FileAccess.WRITE)
		profile_file.store_line("stage,customers,employees,median_ms,p95_ms,world_draw_calls,texture_bytes")
	world.room.overview = true
	await sample(0)
	for i in range(1,5):
		assert(store.buy("wing","east",i))
		for id: String in store.catalog.products:
			if store.can_buy("product",id,0): store.buy("product",id,0)
		for id: String in store.stock: store.stock[id] = store.capacity[id]
		store.changed.emit()
		await wait_frames(70)
		await photo("stage-%d"%(i+1))
		await sample(i)
	world.room.overview = false
	for language: String in ["tr","en"]:
		store.language = language
		game.call("_settings_changed")
		game.call("_open_office","staff")
		await photo("staff-"+language)
		game.call("_close_office")
		game.call("_notice","mission","move")
		await photo("notification-"+language)
	game.queue_free()
	await process_frame
	await process_frame
	quit()

func exterior_photo(subject: String,feet: Vector2) -> void:
	await wait_frames(3)
	var viewport := world.get_viewport()
	world.set_physics_process(false)
	var previous := viewport.canvas_transform
	var basis := PremiumRoom.VIEW.scaled(Vector2.ONE*1.25)
	var size := viewport.get_visible_rect().size
	basis.origin = size*0.5-basis*feet
	viewport.canvas_transform = basis
	world.room.district.update_road_view(viewport)
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_webp(folder.path_join(subject+".webp"),false,0.90)==OK)
	viewport.canvas_transform = previous
	world.room.district.update_road_view(viewport)
	world.set_physics_process(true)

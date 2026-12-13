extends "res://tools/ui_map_capture.gd"

func run() -> void:
	assert(not folder.is_empty() and DisplayServer.get_name()!="headless")
	DirAccess.make_dir_recursive_absolute(folder)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(720,1280)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(1080,2400 if "--tall" in OS.get_cmdline_user_args() else 1920)
	for language: String in ["tr","en"]:
		game = preload("res://scenes/main/shop.tscn").instantiate()
		game.set("save_prefix","")
		world = game.get_node("ShopView/Store")
		world.seed_override = 29
		root.add_child(game)
		await wait_frames(10)
		var store := world.ledger
		store.language = language
		store.money = 7500
		store.xp = 40
		store.sales = 40
		store.units_sold = 60
		game.call("_settings_changed")
		game.call("_open_office","staff")
		await photo(language+"-hiring")
		store.xp = 130
		store.sales = 130
		store.units_sold = 200
		for role: String in ShopRules.ROLES: assert(store.buy("staff",role,0))
		game.office.open("staff")
		if game.office.has_method("set_training"): game.office.call("set_training",true)
		await photo(language+"-training")
		for key: String in ["upgrade","wing","product","settings","customize"]:
			if key=="wing": assert(store.buy("wing","east",1))
			game.call("_open_office",key)
			await photo(language+"-"+key)
		for key: String in ["missions","badges"]:
			game.call("_open_journal",key)
			await photo(language+"-"+key)
		store.last_active_utc = int(Time.get_unix_time_from_system())-3700
		assert(store.prepare_offline(int(Time.get_unix_time_from_system()),null))
		game.call("_open_journal","offline")
		await photo(language+"-offline")
		game.queue_free()
		await process_frame
	quit()

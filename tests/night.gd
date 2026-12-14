extends "res://tests/management_ui.gd"

func run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(720,1280)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	var game := preload("res://scenes/main/start.tscn").instantiate()
	game.save_prefix = ""
	var world: ShopWorld = game.get_node("ShopView/Store")
	world.seed_override = 17
	root.add_child(game)
	await layout_frames()
	check(not ResourceLoader.has_cached(StreetLife.ROAD_ART) and not game.sky_icon.atlas,"defer scenery and clock at title")
	check(game.office==null and game.stick==null and game.sheet.get_child_count()==0,"cold title has no gameplay controls")
	game.notification(NOTIFICATION_OS_MEMORY_WARNING)
	game.notification(NOTIFICATION_APPLICATION_PAUSED)
	check(paused and game.suspended,"pause at title without an input layer")
	game.notification(NOTIFICATION_APPLICATION_RESUMED)
	check(not paused and not game.suspended and game.front.visible,"resume to title")
	game._toggle_language()
	check(game.front.enter.text==TranslationServer.translate("front_play") and not game.world_image,"cold language switch")
	game._enter_shop()
	await layout_frames()
	check(game.world_image!=null and game.office!=null and game.sky_icon.atlas!=null,"deferred controls bound")
	var s := world.ledger
	var sky := world.room.district
	var road := sky.traffic
	var view: SubViewport = game.get_node("ShopView")
	world.set_physics_process(false)
	check(ShopSave.VERSION==4 and CustomerTypes.DATA.size()==10,"existing schema and cast")
	check(s.money==250 and s.current_price("milk")==9,"starting economy")
	var model := ShopSave.new("")
	var before := model.snapshot(s)
	for stamp in [0,35,65,113,140,176,200,224,239]:
		sky.advance(view,stamp,0.0,false,false)
		check(sky.night>=0 and sky.night<=1 and road.car_count<=32,"bounded offset %d"%stamp)
		if stamp==65: check(sky.self_modulate==Color.WHITE and not sky.lights.visible,"noon")
		if stamp==200: check(sky.lights.visible and sky.wall_lights.visible and sky.night==1.0,"after dark")
		check(s.current_price("milk")==9 and s.book.event.is_empty(),"ambient lighting cannot start a sale")
	sky.advance(view,239.99,0.0,false,false)
	var last := sky.self_modulate
	sky.advance(view,240,0.0,false,false)
	check(last.is_equal_approx(sky.self_modulate),"seamless dawn")
	var after := model.snapshot(s)
	before.erase("utc")
	after.erase("utc")
	check(before==after,"decorative clock and traffic have no ledger effects")
	sky.advance(view,60,0.0,false,false)
	s.book.event = {"id":"night","left":5,"wing":0}
	s.changed.emit()
	sky.advance(view,60,0.8,false,false)
	check(sky.night==1.0 and not game.watch.visible and s.current_price("milk")==7,"existing discount priority")
	s.book.event = {"id":"outage","left":5,"wing":0}
	s.changed.emit()
	sky.advance(view,184,0.9,false,false)
	check(not sky.reflected.visible and not sky.wall_lights.visible and sky.lights.visible,"outage leaves street lit")
	s.book.event.clear()
	s.changed.emit()
	sky.advance(view,60,0.0,false,false)
	check(sky.night==0 and game.watch.visible and s.current_price("milk")==9,"event release")
	for language: String in ["tr","en"]:
		s.language = language
		game._settings_changed()
		for size: Vector2i in [Vector2i(720,1280),Vector2i(1080,2400)]:
			root.size = size
			await layout_frames()
			game._layout()
			for hour in [0,60,130,180,239,240]:
				s.book.counts.playtime = hour
				s.changed.emit()
				var minutes: int = (360+hour*6)%1440
				check(game.time_label.text=="%02d:%02d"%[minutes/60,minutes%60],"clock %d"%hour)
				check(game.time_label.accessibility_name==TranslationServer.translate("hud_shop_clock")%game.time_label.text,"spoken time")
				check(not game.watch.get_global_rect().intersects(game.collect.get_global_rect()),"clock touch clearance")
				check(game.time_label.get_combined_minimum_size().x<=84 and game.watch.mouse_filter==Control.MOUSE_FILTER_IGNORE,"clock fit")
		for i in 2:
			var mark: AtlasTexture = game.zoom_keys[i].icon
			check(mark.get_image().get_used_rect().has_area(),"nonempty zoom glyph")
		var zoom := world.room.magnification
		tap(game.zoom_keys[0])
		check(world.room.magnification>zoom,"zoom still works")
		tap(game.zoom_keys[1])
	s.reduced_motion = true
	game._settings_changed()
	check(not road.visible and not road.fleet and road.car_count==0,"calm releases road")
	for person in road.routes: check(not person.frames and not person.visible,"calm releases pedestrian")
	s.reduced_motion = false
	game._settings_changed()
	var pool_count := world.pool.size()
	s.money = 80000
	s.sales = 600
	s.units_sold = 800
	s.xp = 600
	for stage in range(1,6):
		if stage>1: check(s.buy("wing","east",stage-1),"expand")
		check(world.customer_limit==3+2*stage and world.pool.size()==pool_count,"no added shoppers")
		check(road==sky.traffic and road.routes.size()==3,"same ambient pool")
		check(road.north==sky.dock.y-506 and road.east==DepartmentLayout.bounds(stage).end.x+770,"roads follow perimeter")
		world.room.overview = true
		world.room.track(view,world.keeper.position,0,true)
		var seen := {}
		var valid := true
		for tick in 90:
			sky.advance(view,float(tick)*0.1,0.10,false,stage%2==0)
			for person in road.routes:
				var wing := DepartmentLayout.department(person.feet)
				if wing!=-1 and wing<stage: valid = false
			for i in road.car_count:
				var ground := PremiumRoom.VIEW.affine_inverse()*road.positions[i]
				var wing := DepartmentLayout.department(ground)
				if wing!=-1 and wing<stage: valid = false
				seen[road.vehicles[i]] = true
				for j in i:
					if (road.vehicles[i]<2)!=(road.vehicles[j]<2) and road.positions[i].distance_to(road.positions[j])<90: valid=false
		check(valid and not seen.is_empty(),"safe roads and sidewalks at stage %d"%stage)
		road.clear_motion()
		sky.advance(view,12,0.0,false,true)
		check(road.visible and road.car_count>0 and road.fleet!=null,"resident when visible")
		var old_camera := view.canvas_transform
		view.canvas_transform = Transform2D(0.0,Vector2(-50000,-50000))
		road.update_view(view,60,2.2,true,0)
		check(road.car_count==0 and not road.fleet,"invisible road released")
		for person in road.routes: check(not person.visible and not person.frames,"invisible walker released")
		view.canvas_transform = old_camera
	for pass_id in 3:
		game._open_office("staff")
		await layout_frames()
		check(not game.floor_sizes.is_empty() and game.office.visible,"remember active font pages")
		game._open_journal("badges")
		await layout_frames()
		game._close_office()
		check(game.floor_sizes.is_empty() and game.sheet.visible,"release temporary sizes")
		await layout_frames()
	s.book.counts.playtime = 672
	var path := "user://test-night-"+str(Time.get_ticks_usec())
	var save := ShopSave.new(path)
	check(save.save(s),"save")
	var restored := StoreLedger.new()
	check(ShopSave.new(path).restore(restored),"restore")
	check(restored.book.counts.playtime==672 and restored.money==s.money and restored.wings==5,"existing playtime carries the cycle")
	for ext in [".0",".1"]:
		if FileAccess.file_exists(path+ext): DirAccess.remove_absolute(path+ext)
	game.queue_free()
	for i in 6: await process_frame
	print("Street: %d passed, %d failed"%[passed,failed])
	quit(int(failed>0))

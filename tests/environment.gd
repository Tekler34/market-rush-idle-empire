extends SceneTree

var passed := 0
var failed := 0

func check(value: bool,subject: String) -> void:
	if value: passed += 1
	else:
		failed += 1
		printerr("FAIL ",subject)

func _initialize() -> void:
	run.call_deferred()

func read_ground(view: SubViewport, district: MarketDistrict) -> PackedByteArray:
	district.queue_redraw()
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	await process_frame
	await RenderingServer.frame_post_draw
	return view.get_texture().get_image().get_data()

func verify_road_window(world: ShopWorld) -> void:
	var district := world.room.district
	var view := world.get_viewport() as SubViewport
	var transform_before := view.canvas_transform
	var mode_before := world.process_mode
	var update_before := view.render_target_update_mode
	world.process_mode = Node.PROCESS_MODE_DISABLED
	var street := DepartmentLayout.CELL.y + 418
	var ring := DepartmentLayout.bounds(5).end.x + 770
	var centers := [Vector2(740,street),district.dock+Vector2(0,-506),Vector2(-251,0),Vector2(ring,0)]
	for center: Vector2 in centers:
		var basis := PremiumRoom.VIEW
		basis.origin = Vector2(view.size)*0.5 - basis*center
		view.canvas_transform = basis
		district.update_road_view(view)
		var region := district.road_region
		check(region.encloses(basis.affine_inverse()*view.get_visible_rect()),"projected corners inside painted region")
		view.canvas_transform = basis.translated(Vector2(20,30))
		district.update_road_view(view)
		check(district.road_region == region,"small pans reuse the draw list")
		if DisplayServer.get_name() == "headless": continue
		var bounded := await read_ground(view,district)
		district.road_region = Rect2(-10000,-10000,20000,20000)
		var whole := await read_ground(view,district)
		check(not bounded.is_empty() and bounded == whole,"bounded stripes match full draw at "+str(center))
		district.road_region = Rect2()
		check(whole != await read_ground(view,district),"comparison includes visible street markings")
	view.canvas_transform = transform_before
	district.update_road_view(view)
	view.render_target_update_mode = update_before
	world.process_mode = mode_before

func run() -> void:
	var game := preload("res://scenes/main/shop.tscn").instantiate()
	game.save_prefix = ""
	root.add_child(game)
	var world: ShopWorld = game.world
	var store := world.ledger
	var district := world.room.district
	store.money = 100000
	store.xp = 600
	store.sales = 600
	store.units_sold = 900
	for stage in range(1,6):
		if stage>1: check(store.buy("wing","east",stage-1),"purchase triggers rebuild")
		var length := 0.0
		var expected := 0.0
		var entries := 0
		var docks := 0
		for i in range(stage):
			for side: Vector2i in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
				if not DepartmentLayout.adjacent(i,side,stage):
					expected += DepartmentLayout.CELL.x if side.y!=0 else DepartmentLayout.CELL.y
		for bay in district.bays:
			var middle := (bay.ground_start+bay.ground_end)*0.5
			var normal := bay.ground_start.direction_to(bay.ground_end).orthogonal()
			var a := DepartmentLayout.department(middle+normal)
			var b := DepartmentLayout.department(middle-normal)
			check((a>=0 and a<stage)!=(b>=0 and b<stage),"surface on purchased perimeter")
			length += bay.span
			if bay.kind=="entry": entries+=1
			if bay.kind=="dock": docks+=1
		check(is_equal_approx(length,expected) and entries==1 and docks==1,"continuous modular frontage and service entry")
		for position in district.placements:
			var id := DepartmentLayout.department(position)
			check(id<0 or id>=stage,"exterior prop outside floor")
		for fixture in world.fixtures:
			var destination := fixture.position+fixture.work_point()
			check(not world.aisles.route(DepartmentLayout.ENTRY,destination).is_empty(),"public entrance reaches fixture")
			check(not world.aisles.route(destination,DepartmentLayout.ENTRY).is_empty(),"return path to doors")
		check(world.customer_limit==3+stage*2,"stage population")
		world.keeper.position = DepartmentLayout.ENTRY-Vector2(0,37)
		district.entry.update_view([world.keeper],true,1)
		check(district.entry.door_open==1 and district.entry.modulate.a<0.4,"nearby actor opens and cuts away doors")
		world.keeper.position = Vector2(336,240)
		district.entry.update_view([world.keeper],true,1)
		check(district.entry.door_open==0 and district.entry.modulate.a==1,"clear doors close and restore")
	await verify_road_window(world)
	var temp := ShopSave.new("user://district-%d"%OS.get_process_id())
	var restored := StoreLedger.new()
	check(temp.save(store) and temp.restore(restored) and restored.wings==5 and restored.money==store.money,"layout rebuild preserves saved ledger")
	for slot in [".0",".1"]:
		if FileAccess.file_exists(temp.base+slot): DirAccess.remove_absolute(temp.base+slot)
	store.money = 0
	for language: String in ["tr","en"]:
		store.language=language
		game._settings_changed()
		game._notice("mission","move")
		await process_frame
		check(game.ticker.get_rect().end.x<=game.sheet.size.x and game.ticker.get_minimum_size().y<=game.ticker.size.y,"notice fits "+language)
		game._open_office("staff")
		await process_frame
		await process_frame
		for action: Button in game.office.offers:
			if action.disabled:
				var font := action.get_theme_color("font_disabled_color")
				var surface := action.get_theme_stylebox("disabled") as StyleBoxTexture
				check((font.srgb_to_linear().get_luminance()+0.05)/(surface.modulate_color.srgb_to_linear().get_luminance()+0.05)>=4.5,"disabled action has bright text over a shaded backing")
			var card: Control = action.get_parent().get_parent()
			check(card.get_global_rect().encloses(action.get_global_rect()),"hire price stays inside card")
			var body: VBoxContainer = action.get_meta("details")
			check(body.get_global_rect().end.x<=action.get_global_rect().position.x and card.get_global_rect().encloses(body.get_global_rect()),"wrapped text and icons fit")
		game._close_office()
	check(await preload("res://tests/fixtures/shop_teardown.gd").release(self,game), "release shop and audio playbacks")
	print("Environment: ",passed," passed, ",failed," failed")
	quit(int(failed>0))

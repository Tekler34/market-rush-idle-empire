extends SceneTree

var checks := 0
var fails := 0
var game: Control
var world: ShopWorld
var ticks := 0

func check(ok: bool, name: String) -> void:
	checks += 1
	if not ok:
		printerr("FAIL ",name)
		fails += 1

func step(count: int) -> void:
	for i in range(count):
		await physics_frame
		ticks += 1

func _initialize() -> void:
	run.call_deferred()

func touch(id: int, point: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = id
	e.position = point
	e.pressed = down
	root.push_input(e,true)

func tap_station(f: ShopFixture) -> void:
	var art := f.display.rack if f.display else f.art
	var px := art.get_global_transform_with_canvas()*art.get_rect().get_center()
	var local: Vector2 = px*game.stick.size/Vector2(world.get_viewport().size)
	var point: Vector2 = game.stick.get_global_transform_with_canvas()*local
	touch(2,point,true)
	touch(2,point,false)
	check(world.keeper.route.station==f,"tap resolves to "+str(f.kind)+" "+f.product)

func arrive(f: ShopFixture) -> void:
	for i in range(1200):
		if not world.keeper.route.active(): break
		await step(1)
	check(world.keeper.position.distance_to(f.position+f.work_point())<5,"walk to "+f.product+" "+str(f.lane))

func run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(720,1280)
	root.size = Vector2i(720,1280)
	game = preload("res://scenes/main/shop.tscn").instantiate()
	game.save_prefix = ""
	world = game.get_node("ShopView/Store")
	world.seed_override = 17
	root.add_child(game)
	var ledger := world.ledger
	await step(5)
	var supply := world.station_for(ShopFixture.Kind.DELIVERY,"bread")
	var shelf := world.station_for(ShopFixture.Kind.SHELF,"bread")
	check(world.next_stop()==supply,"next required supply")
	tap_station(supply)
	await arrive(supply)
	await step(62)
	check(ledger.carried.size()==4 and ledger.money==242,"player pays for exact goods")
	check(world.next_stop()==shelf,"next required shelf")
	tap_station(shelf)
	await arrive(shelf)
	await step(68)
	check(ledger.carried.is_empty() and world.next_stop()==world.till,"shelf then service")
	tap_station(world.till)
	await arrive(world.till)
	for i in range(650):
		if ledger.sales>0: break
		await step(1)
	print("Three taps, first sale at %.2f s" % (ticks/60.0))
	check(ledger.sales==1 and ledger.money==247 and ticks < 1800,"paid exactly once before 30 seconds")
	var pad: FloorStick = game.stick
	world.walk_to_station(supply)
	pad._begin(0,Vector2(210,390))
	pad._drag(Vector2(268,390))
	check(not world.keeper.route.active(),"joystick overrides route")
	pad.release()
	var safe: Vector2 = pad.get_global_transform_with_canvas()*Vector2(321,405)
	touch(0,safe,true)
	touch(1,safe+Vector2(70,0),true)
	touch(1,safe+Vector2(70,0),false)
	touch(0,safe,false)
	check(not world.keeper.route.active(),"no stray walk after pinch")
	world.walk_to_station(supply)
	game._open_office("staff")
	var old := world.keeper.position
	await step(20)
	check(not world.keeper.route.active() and old==world.keeper.position,"no walking behind sheets")
	game._close_office()
	check(world.manual_enabled and world.keeper.is_physics_processing(),"manual control returned")
	ledger.xp=600
	ledger.money=50000
	ledger.units_sold=950
	ledger.sales=600
	for wing in range(1,5):
		check(ledger.buy("wing","east",wing),"wing")
	for id: String in ledger.catalog.products:
		if not ledger.stock.has(id): check(ledger.buy("product",id,0),"product")
	check(DepartmentLayout.CELL.x*DepartmentLayout.CELL.y > 680*824*1.2,"larger walkable floor")
	var trip := world.station_for(ShopFixture.Kind.SHELF,"electronics")
	check(world.walk_to_station(trip),"long cross-store walk")
	await arrive(trip)
	check(ledger.money>0 and ledger.carried.is_empty(),"no extra purchases walking past racks")
	for i in range(5):
		var clerk := ShopRules.cashier_station(i)
		check(not world.aisles.route(DepartmentLayout.ENTRY,clerk).is_empty(),"cashier behind belt")
		check(clerk.distance_to(ShopRules.lane_head(i)+Vector2(-62,0))>100,"clerk and player distinct")
		var seen: Array[Vector2] = []
		for n in range(13):
			var at := ShopRules.queue_spot(i,n)
			check(at.distance_to(clerk)>=59 and DepartmentLayout.department(at)==i,"checkout clearance")
			for previous in seen:
				check((PremiumRoom.VIEW*(at-previous)).length()>44,"projected line separation")
			seen.append(at)
	for id: String in ["cherry","bicycle","terrace","flowers","team","market","upgrade","missions","coin"]:
		var tex := load(PremiumUI.DISTRICT+id+".webp") as Texture2D
		check(tex!=null and tex.get_width()<=248 and tex.get_image().detect_alpha()!=Image.ALPHA_NONE,"sprite "+id)
	ledger.reduced_motion = true
	world.room.district.set_evening(true,true)
	check(world.room.district.lights.modulate.a == 1,"immediate twilight for reduced motion")
	world.room.district.set_evening(false,true)
	check(world.room.district.lights.modulate.a == 0,"daylight restored")
	for role: String in ShopRules.ROLES: check(ledger.buy("staff",role,0),"staff")
	game._open_office("staff")
	await step(5)
	check(game.office.duties.size()==4,"live assignments")
	for label: Label in game.office.duties.values():
		check(not label.text.is_empty() and not label.text.begins_with("job_"),"duty localized")
	game.office.open("product")
	for id: String in ledger.stock:
		var gauge := game.office.gauges[id] as ProgressBar
		check(gauge.value==ledger.stock[id] and gauge.max_value==ledger.capacity[id],"live gauge "+id)
	game._close_office()
	check(game.office.duties.is_empty() and game.office.gauges.is_empty(),"no retired live rows retained")
	game.queue_free()
	await process_frame
	print("Promenade: %d checks, %d failures" % [checks,fails])
	quit(int(fails>0))

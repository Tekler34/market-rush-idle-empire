extends SceneTree
var passes := 0
var failures := 0

func check(ok: bool,label: String) -> void:
	if ok: passes += 1
	else:
		failures += 1
		printerr("FAIL ",label)

func step(n: int) -> void:
	for i in range(n): await physics_frame

func _initialize() -> void:
	run.call_deferred()

func visible_faces(display: StockDisplay) -> int:
	var total := 0
	for face in display.facings:
		if face.visible: total += 1
	return total

func character_pack(avatar: ShopAvatar) -> void:
	var bank := SpriteFrames.new()
	for name: String in ["idle","walk_left","carry_right","work_back","rare"]:
		bank.add_animation(name)
		bank.add_frame(name,preload("res://assets/art/people/keeper.tres"))
	var look := MarketCharacterLook.new()
	look.frames = bank
	check(look.clip("scan","back")=="work_back","pack work fallback")
	avatar.apply_pack(look)
	check(avatar.animated.visible and not avatar.portrait.visible,"optional pack mounted")
	avatar.gesture_time = 0
	avatar.carrying = false
	avatar.animate(0.02,Vector2(-110,0))
	check(avatar.animated.animation=="walk_left","directional walking")
	avatar.carrying = true
	avatar.animate(0.02,Vector2(110,0))
	check(avatar.animated.animation=="carry_right","directional cargo")
	avatar.gesture("rare")
	avatar.animate(0.02,Vector2.ZERO)
	check(avatar.animated.animation=="rare","expression")
	avatar.calm = true
	avatar.animate(0.02,Vector2.ZERO)
	check(not avatar.animated.is_playing(),"motion accessibility")
	avatar.apply_pack(null)
	check(avatar.portrait.visible and not avatar.animated.visible,"existing art restored")
	avatar.calm = false

func run() -> void:
	if "--device-fixture" in OS.get_cmdline_user_args():
		var seeded := StoreLedger.new()
		seeded.money = 80000
		seeded.sales = 500
		seeded.xp = 500
		seeded.units_sold = 620
		seeded.language = "en"
		for wing in range(1,5): seeded.buy("wing","east",wing)
		for id: String in seeded.catalog.products:
			if not seeded.stock.has(id): seeded.buy("product",id,0)
		for id: String in seeded.stock: seeded.stock[id] = seeded.capacity[id]
		for role: String in ShopRules.ROLES: seeded.buy("staff",role,0)
		ShiftEvents.begin(seeded,"friday",4)
		var output := OS.get_environment("MARKET_CAPTURE_DIR")
		quit(0 if not output.is_empty() and ShopSave.new(output.path_join("empire")).save(seeded) else 1)
		return
	var game := preload("res://scenes/main/shop.tscn").instantiate()
	game.save_prefix = ""
	var world := game.get_node("ShopView/Store") as ShopWorld
	world.seed_override = 19
	var s := world.ledger
	s.money = 60000
	s.xp = 500
	s.sales = 500
	s.units_sold = 700
	root.add_child(game)
	world.next_spawn = 99999
	for stage in range(5):
		if stage > 0: check(s.buy("wing","east",stage),"expand "+str(stage))
		for id: String in ShopRules.WINGS[stage]:
			if not s.stock.has(id): check(s.buy("product",id,0),"license "+id)
		check(world.room.sections==stage+1 and world.built_wings==s.wings,"built stage")
		var marker := DepartmentLayout.origin(stage) + Vector2(330,360)
		world.room.track(world.get_viewport(),marker,0.02,true)
		var projection := world.get_viewport().canvas_transform
		check(projection.x.normalized().is_equal_approx(PremiumRoom.VIEW.x.normalized()),"continuous perspective")
		check(world.get_viewport().get_visible_rect().has_point(projection*marker),"camera bounds")
	for fixture in world.fixtures:
		var body := fixture.get_child(0) as CollisionShape2D
		check(body!=null and body.position==ShopFixture.FOOTPRINT.get_center(),"foot anchor")
		check((body.shape as RectangleShape2D).size==ShopFixture.FOOTPRINT.size,"ground blocker")
		check(fixture.art != null or fixture.display != null,"loaded fixture")
		if fixture.kind!=ShopFixture.Kind.SHELF: continue
		var id := fixture.product
		var display := fixture.display
		check(display.unit.resource_path==s.catalog.products[id].shelf,id+" facing")
		check(not world.aisles.route(world.delivery_points.bread,world.shelf_points[id]).is_empty(),"route "+id)
		check(not world.aisles.route(world.shelf_points[id],ShopRules.lane_head(ShopRules.wing_for(id))).is_empty(),"route to till "+id)
		s.stock[id] = 0
		s.changed.emit()
		check(visible_faces(display)==0,"empty "+id)
		check(s.pickup(id) and s.restock(id) and visible_faces(display)==1,"fill "+id)
		var ticket := s.open_ticket(1000)
		check(s.reserve(ticket,id) and visible_faces(display)==1,"reserved "+id)
		check(s.collect(ticket) and visible_faces(display)==0,"collect "+id)
		s.abandon(ticket)
		s.stock[id] = s.capacity[id]
		s.changed.emit()
		check(visible_faces(display)==s.capacity[id],"full "+id)
	for wing in range(5):
		for index in range(13):
			var point := ShopRules.queue_spot(wing,index)
			check(not world.aisles.route(world.shelf_points[ShopRules.WINGS[wing][0]],point).is_empty(),"reachable queue %s/%s"%[wing,index])
	game._toggle_camera()
	world.room.track(world.get_viewport(),world.keeper.position,0.02,true)
	for pos: Vector2 in [Vector2(0,70),DepartmentLayout.origin(4)+Vector2(DepartmentLayout.CELL.x,0),DepartmentLayout.origin(4)+DepartmentLayout.CELL,Vector2(0,DepartmentLayout.CELL.y)]:
		check(world.get_viewport().get_visible_rect().has_point(world.get_viewport().canvas_transform*pos),"map fits")
	game._zoom_camera(1.25)
	check(not world.room.overview and world.room.magnification>1,"zoom resumes follow")
	var pad: FloorStick = game.stick
	var initial_zoom := world.room.magnification
	for finger in [1,2]:
		var touch := InputEventScreenTouch.new()
		touch.index = finger
		touch.position = Vector2(finger*70,220)
		touch.pressed = true
		pad._gui_input(touch)
	var drag := InputEventScreenDrag.new()
	drag.index = 2
	drag.position = Vector2(200,220)
	pad._gui_input(drag)
	check(world.room.magnification>initial_zoom and world.keeper.stick==Vector2.ZERO,"two-finger pinch leaves keeper still")
	pad.release()
	check(pad.finger==-1 and pad.secondary==-1,"both pointers released")
	character_pack(world.keeper.avatar)
	# Trace a real restocker and cashier to the last department with the keeper in the first.
	s.stock.frozen = 0
	for id: String in ShopRules.ROLES: check(s.buy("staff",id,0),"hire "+id)
	for i in range(4800):
		if s.stock.frozen>0: break
		await physics_frame
	check(s.stock.frozen>0 and DepartmentLayout.department(world.workers.stocker.position)==4,"restock fifth wing")
	var shopper := world.pool[0]
	shopper.enter(false,"regular")
	shopper.home = 4
	shopper.favorite = "frozen"
	shopper.wanted = 1
	shopper.door = MarketShopper.DOOR
	shopper.position = shopper.door
	shopper.patience = 150
	s.tickets[shopper.ticket_id].budget = 1000
	shopper._idle(MarketShopper.State.SELECTING,0.0)
	for i in range(7200):
		if s.sales>500: break
		await physics_frame
	check(s.sales==501 and int(s.book.counts.auto)>0,"cashier serves fifth wing")
	var temp := ShopSave.new("user://department-test-%d"%OS.get_process_id())
	check(temp.save(s),"save expanded ledger")
	var restored := StoreLedger.new()
	check(temp.restore(restored) and restored.wings==5 and restored.money==s.money and restored.staff==s.staff,"restore all five")
	DirAccess.remove_absolute(temp.base+".0")
	world.next_spawn = 0.0
	ShiftEvents.finish(s,false)
	ShiftEvents.begin(s,"friday",4)
	await step(60*65)
	check(world.pool.size()<=13 and s.tickets.size()<=13,"bounded rush")
	for id: String in s.stock:
		check(s.available(id)>=0 and s.stock[id]<=s.capacity[id],"inventory after crowd "+id)
	game.queue_free()
	await process_frame
	print("Departments: ",passes," passed, ",failures," failed")
	quit(int(failures>0))

extends SceneTree

var passed := 0
var failed := 0
var world: ShopWorld
var s: StoreLedger
const FRAME := 1.0/60.0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, message: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		printerr("FAIL ",message)

func grip_and_layers() -> void:
	var content: Array[String] = []
	for id: String in s.catalog.products: content.append(id)
	content.append("milk")
	check(content.size()==12,"max capacity with all eleven illustrations")
	for role: String in ["keeper","cashier","stocker","warehouse","manager","robot"]:
		var a := ShopAvatar.new()
		root.add_child(a)
		a.setup(0 if role=="keeper" else 1,role)
		a.display_goods(content)
		a.animate(FRAME,Vector2.ZERO)
		var tray := a.basket
		var midpoint := (a.rig.left_hand.to_global(a.rig.palm)+a.rig.right_hand.to_global(a.rig.palm))*0.5
		check(midpoint.distance_to(tray.global_position)<0.01,role+" grip between real wrists")
		var occupied := {}
		for i in content.size():
			var item := a.parcel_sprites[i]
			occupied[item.position] = true
			check(item.visible and item.texture.resource_path==s.catalog.products[content[i]].carry and
				item.get_index()>tray.get_index() and item.get_index()<tray.rim.get_index(),role+" layer "+content[i])
		check(occupied.size()==12,role+" distinct positions")
		for travel: Vector2 in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
			var velocity := PremiumRoom.VIEW.basis_xform_inv(travel*185)
			a.animate(FRAME,velocity)
			var rear := travel == Vector2.UP
			check((tray.get_index()<a.animated.get_index())==rear and (tray.rim.get_index()<a.animated.get_index())==rear,role+" depth")
			if travel.x != 0:
				check(tray.position.x*travel.x>9 and absf(tray.position.x)<22,role+" profile stays within reach")
				var old := tray.position
				a.animate(FRAME,velocity)
				check(not old.is_equal_approx(tray.position),role+" follows profile stride")
		a.display_goods(["milk"])
		a.receive_from(Vector2(113,-77),0)
		check(a.parcel_sprites[0].global_position.is_equal_approx(Vector2(113,-77)),role+" leaves the actual crate")
		a.animate(FRAME,Vector2.ZERO)
		var age := tray.ages[0]
		a.display_goods(["milk"])
		check(age==tray.ages[0] and not a.parcel_sprites[1].visible,role+" refresh preserves pickup progress")
		a.calm = true
		a.animate(FRAME,Vector2.ZERO)
		var frozen := a.parcel_sprites[0].position
		a.animate(0.05,Vector2.ZERO)
		check(frozen==a.parcel_sprites[0].position and frozen.distance_to(tray.position)<15 and
			a.parcel_sprites[0].z_index == 0,role+" reduced motion cancels in-flight pickup")
		a.display_goods([])
		a.release_spares()
		check(not tray.visible and not tray.rim.visible and a.parcel_sprites[0].texture==null,role+" empty pool releases units")
		a.free()

func shelf_flow() -> void:
	var rack := world.station_for(ShopFixture.Kind.SHELF,"bread")
	var d := rack.display
	var a := world.keeper.avatar
	world.keeper.position = world.shelf_points.bread
	check(s.pickup("milk") and s.pickup("bread"),"mixed load")
	a.animate(FRAME,Vector2.ZERO)
	var departure := a.parcel_sprites[1].global_position
	check(world._stock_one(rack),"bread dropped into real slot")
	check(a.shown==["milk"] and d.last_count==1 and d.flying.size()==1 and d.facings[0].visible,"remaining parcel and single facing")
	check(d.unit_center(0).distance_to(departure)<0.02,"actual departing bread position")
	d._process(0.075)
	var in_air := d.unit_center(0)
	check(in_air.distance_to(departure)>10 and d.facings[0].texture.resource_path==s.catalog.products.bread.carry,"same facing follows the arc")
	var buyer := world.pool[0]
	buyer.enter(true)
	buyer.position = world.shelf_points.bread
	buyer.state = MarketShopper.State.COLLECTING
	buyer.dwell = 0.0
	check(s.reserve(buyer.ticket_id,"bread"),"can reserve in flight")
	buyer.think(FRAME)
	check(d.flying.is_empty() and not d.facings[0].visible and s.stock.bread==0,"early collection cancels flight")
	check(buyer.avatar.parcel_sprites[0].global_position.distance_to(in_air)<0.02,"handoff from last drawn position")
	d._process(0.4)
	check(not d.facings[0].visible,"no ghost landing")
	buyer.deactivate()
	check(s.pickup("bread") and world._stock_one(rack),"same slot reused")
	d._process(0.3)
	d._process(0.2)
	check(d.facings[0].texture==d.unit and not d.facings[0].centered and d.facings[0].z_index==0 and
		not d.is_processing(),"restored shelf art and idle clock")
	check(s.pickup("bread") and world._stock_one(rack),"second shelf handoff")
	s.reduced_motion = true
	s.changed.emit()
	check(d.flying.is_empty() and not d.is_processing() and d.facings[1].texture==d.unit,"calm mid-transfer")
	check(s.pickup("bread") and world._stock_one(rack) and d.flying.is_empty(),"direct in calm mode")
	s.reduced_motion = false
	s.changed.emit()
	check(s.pickup("bread") and world._stock_one(rack),"fourth slot")
	s.capacity.bread = 12
	s.changed.emit()
	check(d.flying.is_empty() and d.facings[3].visible and d.cabinet=="vitrine","upgrade during landing")
	var saved := ShopSave.new().snapshot(s)
	check(saved.version==4 and saved.stock.bread==4 and saved.carried==["milk"],"unchanged shelf save")

func batch() -> void:
	s.money = 40000
	s.xp = 600
	check(s.buy("staff","stocker",0),"hire at unchanged cost")
	var worker := world.workers["stocker"]
	worker.product = "milk"
	worker.position = world.delivery_points.milk
	worker.job = MarketEmployee.Job.RECEIVE
	worker.wait = 0
	worker._physics_process(FRAME)
	check(s.staff_bag.size()==4 and worker.avatar.shown==s.staff_bag,"real batch")
	worker.position = world.shelf_points.milk
	worker.waypoint = worker.path.size()
	worker.wait = 0
	worker.avatar.animate(0.4,Vector2.ZERO)
	worker._physics_process(FRAME)
	var d := world.station_for(ShopFixture.Kind.SHELF,"milk").display
	check(s.staff_bag.is_empty() and not worker.avatar.basket.visible and d.flying.size()==4,"one flight per committed worker unit")
	check(d.flying[0].elapsed>d.flying[3].elapsed,"staggered rows")
	d._process(0.3)
	check(d.flying.size()>0 and d.flying.size()<4,"independent arrivals")
	d.settle()
	check(not d.is_processing() and d.flying.is_empty() and s.stock.milk==4,"layout edit settles without writing stock")

func ticket(guest: MarketShopper, lane: int, items: Array[String]) -> void:
	guest.enter(true)
	guest.home = lane
	var id := guest.ticket_id
	s.tickets[id].budget = 1000
	for product in items:
		check(s.reserve(id,product) and s.collect(id),"collect "+product)
	check(s.enqueue(id,lane),"real queue")
	guest.position = s.layout.queue(lane,s.slot(id))
	guest.queue_slot = s.slot(id)
	guest.avatar.display_goods(s.tickets[id].basket)
	guest.state = MarketShopper.State.QUEUEING

func conveyors() -> void:
	for i in range(1,5): check(s.buy("wing","east",i),"expand for multi-lane check")
	check(world.registers.size()==5 and world.customer_limit==13 and CustomerTypes.DATA.size()==10,"original lane and population rules")
	if not s.stock.has("frozen"): check(s.buy("product","frozen",0),"frozen license")
	s.stock.frozen = 1
	s.changed.emit()
	var a := world.pool[0]
	world._new_shopper()
	var b := world.pool[1]
	var first := world.registers[0].belt
	var last := world.registers[4].belt
	var contents: Array[String] = ["bread","milk","milk","bread","bread","milk"]
	ticket(a,0,contents)
	ticket(b,4,["frozen"])
	var serial := a.ticket_id
	var total := s.tickets[serial].total
	var start := s.money
	check(world.serve(a,0.2,true) and world.serve(b,0.2),"two attended lanes")
	check(not a.avatar.carrying and first.pictures.size()==contents.size() and last.pictures.size()==1,"one owner per illustration")
	for i in contents.size():
		check(first.pictures[i].resource_path==s.catalog.products[contents[i]].carry,"ordered illustration")
		if i>0: check(first.point(i-1).x>first.point(i).x,"leader first on belt")
	var p := first.progress
	world.serve(a,0.2)
	check(first.progress==p and s.money==start,"no double tick or early credit")
	var before := ShopSave.new().snapshot(s)
	check(before.returns.bread==3 and before.returns.milk==3 and before.returns.frozen==1,"unpaid baskets counted just once")
	s.reduced_motion = true
	s.changed.emit()
	var parked := last.point(0)
	await physics_frame
	world.serve(b,0.26)
	check(last.point(0)==parked and last.progress>p,"reduced motion preserves scan clock")
	b.deactivate()
	check(last.pictures.is_empty() and last.ticket_id==0 and s.returns.frozen==1,"abandon clears only its lane")
	check(world.serve(a,0.6,true) and s.money==start+total and total==42 and s.sales==1,"one payment for real total")
	check(first.ticket_id==0 and first.pictures.is_empty() and s.checkout(serial)==0,"no retained tray or duplicate receipt")
	a.deactivate()
	await physics_frame
	ticket(b,0,["bread"])
	check(world.serve(b,0.1) and first.pictures.size()==1,"reused lane")
	b.state = MarketShopper.State.TO_CHECKOUT
	s.changed.emit()
	check(first.pictures.is_empty() and b.avatar.shown==["bread"],"reposition restores unpaid goods")
	b.deactivate()

func run() -> void:
	var game := preload("res://scenes/main/shop.tscn").instantiate()
	game.save_prefix = ""
	world = game.get_node("ShopView/Store")
	world.seed_override = 23
	world.next_spawn = 1000
	s = world.ledger
	root.add_child(game)
	game.process_mode = Node.PROCESS_MODE_DISABLED
	grip_and_layers()
	shelf_flow()
	batch()
	await conveyors()
	assert(await preload("res://tests/fixtures/shop_teardown.gd").release(self,game))
	print("Parcel motion: %d passed, %d failed" % [passed,failed])
	quit(int(failed>0))

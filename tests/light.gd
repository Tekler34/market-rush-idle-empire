extends "res://tests/management_ui.gd"

func run() -> void:
	var game := preload("res://scenes/main/start.tscn").instantiate()
	game.save_prefix = ""
	var world := game.get_node("ShopView/Store") as ShopWorld
	world.seed_override = 93
	root.add_child(game)
	await layout_frames()
	check(not ResourceLoader.has_cached(PremiumRoom.SHADOW_PATH),"shadow deferred")
	check(not ResourceLoader.has_cached(CarryBasket.ART),"basket deferred")
	check(not world.room.district and world.fixtures.is_empty(),"no lighting rig at title")
	game._enter_shop()
	world.set_physics_process(false)
	var view := game.get_node("ShopView") as SubViewport
	var s := world.ledger
	var sky := world.room.district
	s.money = 60000
	s.xp = 600
	s.sales = 600
	s.units_sold = 900
	var sheet: Texture2D
	for stage in range(5):
		if stage>0: check(s.buy("wing","east",stage),"grow")
		for id: String in ShopRules.WINGS[stage]:
			if not s.stock.has(id): check(s.buy("product",id,0),id)
		sky.advance(view,12,0.0,false,false)
		await RenderingServer.frame_post_draw
		if stage==0: sheet = sky.beam_texture
		check(sheet!=null and sheet.get_size()==Vector2(32,64) and sheet==sky.beam_texture,"one beam mask")
		var openings := 0
		for bay in sky.bays:
			if not bay.near_side and bay.kind!="dock": openings+=2
		check(sky.pane_count==openings and sky.sun.visible,"exterior panes only "+str(stage))
		check(sky.fixtures.size()==world.fixtures.size(),"fixture registry")
		check(sky.bulbs.size()==stage+1,"one pendant per cell")
		for bulb in sky.bulbs: check(not bulb.visible and bulb.texture==sky.glow,"shared unlit bulb")
		sky.advance(view,190,0.0,false,false)
		check(not sky.sun.visible and sky.cast==Vector2.ZERO,"night removes direct light")
		for i in sky.bulbs.size():
			check(sky.bulbs[i].is_visible_in_tree()!=DepartmentLayout.adjacent(i,Vector2i.UP,stage+1),"exterior pendant")
	var bakery := world.station_for(ShopFixture.Kind.SHELF,"bread")
	check(bakery.light.finish=="bakery","initial bread cabinet")
	s.capacity.bread = 12
	s.changed.emit()
	check(bakery.light.finish=="vitrine" and bakery.light.position==bakery.display.rack.offset,"light follows upgrade")
	var lit := 0
	for f in world.fixtures:
		var expected := f.kind==ShopFixture.Kind.TILL or (f.display!=null and f.product in ["milk","water","eggs","juice","frozen","electronics","bread"])
		check((f.light!=null)==expected,ShopLayout.key_for(f))
		check(f.ground_shade.texture==PremiumRoom.penumbra,"reuse shadow")
		if not expected: continue
		lit+=1
		check(f.light.spill.texture==f.ground_shade.texture and f.light.spill.visible,"night floor spill")
		check(f.light.spill.global_position.is_equal_approx(f.position+Vector2(0,25)),"projected spill")
		check(f.light.get_parent()==f.light.housing and not f.light.is_processing(),"light stays under products")
	check(lit==12,"seven lighted displays and five checkouts")
	var book := ShopSave.new("")
	var before := book.snapshot(s)
	sky.blackout = true
	sky.advance(view,190,0.0,false,true)
	for f in world.fixtures:
		if f.light: check(not f.light.visible and not f.light.spill.visible,"no powered cabinet in outage")
		check(f.caption.modulate==Color.WHITE,"labels retain contrast")
	for bulb in sky.bulbs: check(not bulb.visible,"bulbs off")
	sky.blackout = false
	sky.advance(view,12,0.0,true,true)
	var shadow := bakery.ground_shade.offset
	sky.advance(view,130,0.0,true,true)
	check(shadow==bakery.ground_shade.offset,"steady shadow in reduced motion")
	sky.advance(view,130,0.0,false,false)
	check(shadow!=bakery.ground_shade.offset,"directional evening shadow")
	sky.advance(view,240,0.0,false,false)
	var first := sky.cast
	sky.advance(view,239.99,0.0,false,false)
	check(first.distance_to(sky.cast)<0.01,"dawn continuity")
	sky.set_evening(true,true)
	check(bakery.light.visible and bakery.light.spill.visible and not sky.sun.visible,"discount lighting")
	var after := book.snapshot(s)
	before.erase("utc")
	after.erase("utc")
	check(before==after,"lighting leaves saves untouched")
	check(await preload("res://tests/fixtures/shop_teardown.gd").release(self,game),"release")
	print("Light: %d passed, %d failed" % [passed,failed])
	quit(int(failed>0))

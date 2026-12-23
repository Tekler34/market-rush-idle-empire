extends "res://tests/management_ui.gd"

func run() -> void:
	var game := preload("res://scenes/main/start.tscn").instantiate()
	game.save_prefix = ""
	var world := game.get_node("ShopView/Store") as ShopWorld
	world.seed_override = 93
	root.add_child(game)
	await layout_frames()
	check(not ResourceLoader.has_cached(MarketKit.ART),"no architecture sheet on title")
	game._enter_shop()
	world.set_physics_process(false)
	var district := world.room.district
	var page := district.entry.sheet
	check(page.get_size()==Vector2(1024,640),"atlas dimensions")
	var image := page.get_image()
	var used: Array[Rect2] = []
	for area: Rect2 in [MarketKit.GLASS,MarketKit.INSIDE,MarketKit.SHUTTER,MarketKit.DOORS,
			MarketKit.CANOPY,MarketKit.LOGO,MarketKit.CART,MarketKit.FLOWERS,MarketKit.MAT,
			MarketKit.TITLE,MarketKit.FRUIT,MarketKit.LANTERN,MarketKit.BORDER]:
		check(Rect2(Vector2.ZERO,page.get_size()).encloses(area),"in bounds")
		check(image.get_region(Rect2i(area)).get_used_rect().has_area(),"nonempty component")
		for prior in used: check(not prior.intersects(area),"separate source regions")
		used.append(area)
	var s := world.ledger
	s.money = 80000
	s.sales = 500
	s.units_sold = 800
	s.xp = 600
	for i in 5:
		if i>0: check(s.buy("wing","east",i),"grow")
		for id: String in ShopRules.WINGS[i]:
			if not s.stock.has(id): check(s.buy("product",id,0),"license")
		var entry := district.entry
		var dock := district.loading_bay
		check(district.bays.has(entry) and district.bays.has(dock),"live doors")
		for bay in district.bays: check(bay.sheet==page,"one atlas")
		check((entry.ground_start+entry.ground_end).x*0.5==DepartmentLayout.ENTRY.x,"aligned door")
		world.keeper.position = DepartmentLayout.ENTRY-Vector2(0,48)
		entry.update_view([world.keeper],false,0.1)
		check(entry.door_open>0 and entry.door_open<1,"animated opening")
		entry.update_view([world.keeper],true,0.1)
		check(entry.door_open==1 and entry.modulate.a<=0.3,"cutaway")
		entry.update_view([],true,0.1)
		check(entry.door_open==0 and entry.modulate.a==1,"closed")
		var cash := s.money
		var stock := s.stock.duplicate()
		dock.set_loading(true,false,0.2)
		check(dock.door_open>0 and dock.door_open<1 and entry.door_open==0,"independent shutter")
		dock.set_loading(true,true,0.2)
		check(dock.door_open==1,"instant accessible mode")
		dock.set_loading(false,true,0.2)
		check(dock.door_open==0 and s.money==cash and s.stock==stock,"cosmetic")
		check(district.trees.size()>0 and district.tree_scale.size()==district.trees.size(),"canopy anchors")
		var tree := district.trees[0]
		var anchor := tree.position
		var view := world.get_viewport()
		var original := view.canvas_transform
		view.canvas_transform = PremiumRoom.VIEW
		var moved := false
		for k in 5:
			district._sway(view,0.12,false,true)
			for plant in district.trees:
				if absf(PremiumRoom.VIEW.basis_xform(plant.transform.x).angle())>0.001: moved = true
		check(moved and tree.position==anchor,"wind with fixed roots")
		district._sway(view,0.1,true,true)
		for plant in district.trees:
			check(absf(PremiumRoom.VIEW.basis_xform(plant.transform.x).angle())<0.0001,"calm reset")
		view.canvas_transform = original
		for fixture in world.fixtures:
			if fixture.kind!=ShopFixture.Kind.DELIVERY: continue
			var tile := fixture.art.texture as AtlasTexture
			check(tile and tile.atlas==page and tile.region==MarketKit.CART,"cart")
			check(fixture.receiving_tray.visible==(s.depot[fixture.product]>0),"live tray")
	check(await preload("res://tests/fixtures/shop_teardown.gd").release(self,game),"release")
	print("Architecture: %d passed, %d failed"%[passed,failed])
	quit(int(failed>0))

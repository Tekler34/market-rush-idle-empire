extends SceneTree

var checks := 0
var failures := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr(message)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var catalog := ProductCatalog.new()
	for id: String in catalog.products:
		var display := StockDisplay.new()
		root.add_child(display)
		display.configure(id,catalog)
		check(display.rack.texture.resource_path.begins_with("res://assets/premium/interior/"),id+" cabinet artwork")
		check(display.covers_head(Vector2(0,-12)) and not display.covers_head(Vector2(0,12)),id+" actor occlusion")
		for count: int in [0,3,12,11,0]:
			display.refresh(count,12,true)
			var shown := 0
			for facing in display.facings:
				shown += int(facing.visible)
				check(Rect2(display.rack.offset,display.rack.texture.get_size()).has_point(facing.position),id+" deck bounds")
			check(shown==count,id+" shelf count")
		if id=="bread":
			check(display.cabinet=="vitrine","expanded bakery case")
		display.free()
	var game := preload("res://scenes/main/shop.tscn").instantiate()
	game.save_prefix = ""
	root.add_child(game)
	game._show_front()
	check(game.front.poster.texture!=null,"visible poster")
	game._enter_shop()
	check(game.front.poster.texture==null and game.front.mark.texture==null,"release title textures")
	for page: String in ["staff","product","settings","upgrade"]:
		game._open_office(page)
		check(game.office.rows.get_child_count()>0,page+" open")
		game._open_journal("badges")
		check(game.office.rows.get_child_count()==0 and game.office.offers.is_empty(),"previous sheet released")
		game._close_office()
		check(game.journal.rows.get_child_count()==0 and game.journal.watchers.is_empty(),"closed journal released")
	check(ManagementSheet.action_surface("hover")==ManagementSheet.action_surface("normal"),"share immutable action skin")
	check(game.front.poster.texture==null,"title art stays released after navigation")
	check(game.world.keeper.avatar.appearance==null,"motion pack skips fallback atlas")
	check_layouts(game.world)
	game.free()
	print("Interior: %d checks, %d failures" % [checks,failures])
	quit(int(failures>0))

func check_layouts(world: ShopWorld) -> void:
	var store := world.ledger
	store.money = 50000
	store.xp = 600
	store.sales = 600
	store.units_sold = 900
	store.reduced_motion = true
	check(CustomerTypes.DATA.size()==10,"personality count")
	check(ShopRules.ROLES=={"cashier":285,"stocker":115,"warehouse":140,"manager":260},"employee prices")
	check(ShopRules.WING_COST==[0,500,650,980,1600],"expansion costs")
	check(ShopRules.UPGRADES=={"stride":45,"carry":35,"shelf":55,"scan":55,"staff_stride":70,"efficiency":80,"traffic":85,"depot":60},"upgrade prices")
	var prices := {"bread":[2,5],"milk":[4,9],"eggs":[5,12],"fruit":[8,18],"vegetables":[6,15],
		"chocolate":[10,25],"water":[2,6],"juice":[7,16],"coffee":[15,35],"frozen":[18,44],"electronics":[100,250]}
	for id: String in prices:
		var item := store.catalog.products[id]
		check([int(item.purchase),int(item.sale)]==prices[id],id+" price pair")
	for stage in range(5):
		if stage>0:
			check(store.buy("wing","east",stage),"buy stage "+str(stage+1))
		for id: String in ShopRules.WINGS[stage]:
			if not store.stock.has(id):
				check(store.buy("product",id,0),"license "+id)
		check(world.customer_limit==[5,7,9,11,13][stage],"stage population")
		world.room.overview = true
		world.room.track(world.get_viewport(),world.keeper.position,0.2,true)
		for f in world.fixtures:
			var point := f.position+f.work_point()
			check(not world.aisles.route(DepartmentLayout.ENTRY,point).is_empty(),"accessible fixture")
			check(world.get_viewport().get_visible_rect().has_point(world.get_viewport().canvas_transform * f.position),"overview fit")
			check(f.z_index==world.room.depth(f.position),"fixture sorted on ground")
			if f.kind==ShopFixture.Kind.TILL:
				check(f.position+ShopFixture.APPROACH==ShopRules.lane_head(f.lane),"lane anchor")
				check(f.lane_sign.text=="%02d" % (f.lane+1),"checkout number")
				check(not world.aisles.route(point,ShopRules.queue_spot(f.lane,0)).is_empty(),"cashier to customer")
			elif f.kind==ShopFixture.Kind.SHELF:
				check(f.category_sign.text==TranslationServer.translate("p_"+f.product),"localized sign "+f.product)
				check(not f.category_sign.visible and not f.plate.visible,"quiet overview")
				check(not world.aisles.route(world.delivery_points[f.product],point).is_empty(),"restocking route")
			else:
				check(f.receiving_tray.visible==(store.depot[f.product]>0),"warehouse tray")
		world.room.overview = false
		world.room.track(world.get_viewport(),world.keeper.position,0.2,true)
		for i in range(stage+1):
			check(world.room.pendants[i].visible!=DepartmentLayout.adjacent(i,Vector2i.UP,stage+1),"wall fixture follows perimeter")
	var slot := ShopSave.new("user://interior-%d"%OS.get_process_id())
	var copy := StoreLedger.new()
	check(ShopSave.VERSION==4 and slot.save(store) and slot.restore(copy),"schema 4 round trip")
	check(copy.stock==store.stock and copy.money==store.money and copy.wings==5,"restore licensed departments")
	for suffix in [".0",".1"]:
		if FileAccess.file_exists(slot.base+suffix):
			DirAccess.remove_absolute(slot.base+suffix)

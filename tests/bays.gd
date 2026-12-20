extends SceneTree

var passed := 0
var failures := 0

func check(ok: bool, detail: String) -> void:
	if ok:
		passed += 1
	else:
		printerr("FAIL ",detail)
		failures += 1

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game := preload("res://scenes/main/shop.tscn").instantiate()
	game.save_prefix = ""
	var world := game.get_node("ShopView/Store") as ShopWorld
	world.seed_override = 93
	root.add_child(game)
	var s := world.ledger
	s.money = 60000
	s.xp = 600
	s.sales = 600
	s.units_sold = 900
	s.reduced_motion = true
	for wing in range(5):
		if wing>0: check(s.buy("wing","east",wing),"expansion")
		for id: String in ShopRules.WINGS[wing]:
			if not s.stock.has(id): check(s.buy("product",id,0),id)
		check(world.fixtures.size()==2*s.stock.size()+wing+1,"one inset per active fixture")
	var sheet := load(BayFinish.SHEET) as Texture2D
	check(sheet.get_size()==Vector2(1040,344),"source dimensions")
	check(BayFinish.PRODUCTS.size()==s.catalog.products.size(),"catalog coverage")
	var patches: Array[Rect2] = []
	var styles := {}
	var crowns := {}
	for f in world.fixtures:
		var key := ShopLayout.key_for(f)
		var mat := f.inlay
		check(mat.texture==sheet and mat.region_filter_clip_enabled,key+" shared guarded sheet")
		check(not mat.z_as_relative and mat.z_index < f.ground_shade.z_index,key+" contact shadow")
		check(mat.global_position.is_equal_approx(f.position+Vector2(0,-18)),key+" anchor")
		check(is_zero_approx(mat.global_transform.x.y) and is_zero_approx(mat.global_transform.y.x),key+" ground projection")
		var area := mat.global_transform * mat.get_rect()
		var wing_rect := Rect2(DepartmentLayout.origin(f.lane),DepartmentLayout.CELL)
		check(wing_rect.encloses(area) and area.encloses(Rect2(f.position+ShopFixture.FOOTPRINT.position,ShopFixture.FOOTPRINT.size)),key+" boundaries")
		var clear := true
		for other in patches:
			if other.intersects(area): clear = false
		check(clear,key+" separate insets")
		patches.append(area)
		styles[mat.region_rect] = true
		if not f.display: continue
		var sign := f.category_sign
		check((sign.get_child(0) as Sprite2D).texture==sheet,key+" shared fascia")
		check((sign.get_child(1) as Sprite2D).texture.resource_path==s.catalog.products[f.product].icon,key+" crest")
		if f.display.cabinet=="cooler":
			var badge := f.display.get_child(1) as Sprite2D
			check(badge.texture==sheet and badge.region_rect.size==Vector2(51,54),key+" canopy")
			crowns[badge.region_rect] = true
		for count: int in [s.capacity[f.product],1,0]:
			s.stock[f.product] = count
			f.refresh(s)
			check(f.display.last_count==count and f.inlay==mat,key+" live stock")
			if f.display.cabinet=="cooler": check(f.plate.position.x>=30,key+" warning clearance")
	check(styles.size()==10 and crowns.size()==4,"distinct materials and cooler illustrations")
	for lang: String in ["en","tr"]:
		TranslationServer.set_locale(lang)
		s.changed.emit()
		for f in world.fixtures:
			if not f.display: continue
			var sign := f.category_sign
			var width := sign.get_theme_font("font").get_string_size(sign.text,HORIZONTAL_ALIGNMENT_LEFT,-1,sign.get_theme_font_size("font_size")).x
			check(sign.text==TranslationServer.translate("p_"+f.product) and width<=138,lang+" "+f.product+" text")
	world.room.overview = true
	world.room.track(world.get_viewport(),world.keeper.position,0.25,true)
	for f in world.fixtures:
		if f.display: check(not f.category_sign.get_child(0).is_visible_in_tree() and f.inlay.is_visible_in_tree(),"overview "+f.product)
	check(await preload("res://tests/fixtures/shop_teardown.gd").release(self,game),"release")
	print("Bays: %d passed, %d failed" % [passed,failures])
	quit(int(failures>0))

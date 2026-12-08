extends SceneTree

var passed := 0
var failed := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, message: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		printerr("FAIL ",message)

func visible_units(display: StockDisplay) -> int:
	var count := 0
	for sprite in display.facings:
		if sprite.visible: count += 1
	return count

func run() -> void:
	if "--staff-fixture" in OS.get_cmdline_user_args():
		var staffed := StoreLedger.new()
		staffed.money = 1500
		staffed.xp = 80
		staffed.sales = 80
		staffed.units_sold = 100
		staffed.language = "en"
		staffed.buy("staff","cashier",0)
		staffed.buy("staff","stocker",0)
		var writer := ShopSave.new(OS.get_environment("MARKET_CAPTURE_DIR").path_join("staff"))
		quit(0 if staffed.staff.size()==2 and writer.save(staffed) else 1)
		return
	var catalog := ProductCatalog.new()
	var imported: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://docs/premium_sources.json"))
	for row: Dictionary in imported.files:
		var path := "res://"+String(row.path)
		check(ResourceLoader.exists(path),path)
		var texture := load(path) as Texture2D
		check(texture != null and texture.get_size() == Vector2(row.size[0],row.size[1]),"dimensions "+path)
		check(FileAccess.get_sha256(path) == row.sha256,"content "+path)
	for id: String in catalog.products:
		var row := catalog.products[id]
		for role: String in ["icon","carry","shelf","crate","tray"]:
			check(String(row[role]).get_file()==id+".png" and ResourceLoader.exists(row[role]),id+"/"+role)
	var restored := StoreLedger.new()
	var baseline := ShopSave.new("res://tests/fixtures/beta-040/market")
	check(baseline.restore(restored) and restored.money==242 and restored.carried.count("bread")==4,"retail 0.4.0 APK save")
	var game := preload("res://scenes/main/shop.tscn").instantiate()
	game.save_prefix = ""
	root.add_child(game)
	var world: ShopWorld = game.world
	var s := world.ledger
	var shelf := world.fixtures[1]
	var d := shelf.display
	check(d != null and visible_units(d)==0,"empty on entry")
	check(s.pickup("bread") and world.keeper.avatar.parcel_sprites[0].texture.resource_path==catalog.products.bread.carry,"carry mapping")
	check(s.restock("bread") and visible_units(d)==1,"one real unit has one facing")
	var t := s.open_ticket(20)
	check(s.reserve(t,"bread") and visible_units(d)==1,"held merchandise remains on the board")
	check(s.collect(t) and visible_units(d)==0,"collected unit disappears")
	var initial := s.money
	check(s.enqueue(t) and s.checkout(t)==5 and s.money==initial+5,"cash received")
	check(s.checkout(t)==0 and s.money==initial+5,"duplicate payment")
	for rank in range(5):
		s.capacity.bread = 8+4*rank
		s.stock.bread = s.capacity.bread
		s.changed.emit()
		check(visible_units(d)==s.capacity.bread,"fully stocked rank %d"%rank)
		var seen := {}
		for face in d.facings:
			seen[face.position]=true
		check(seen.size()==s.capacity.bread,"distinct slot positions")
		s.stock.bread-=1
		s.changed.emit()
		check(visible_units(d)==s.stock.bread,"single removal from upgraded shelf")
	await physics_frame
	await physics_frame
	var transform := world.get_viewport().canvas_transform
	var round_trip := transform.affine_inverse()*(transform*world.shelf_points.bread)
	check(round_trip.distance_to(world.shelf_points.bread)<0.01,"navigation projection roundtrip")
	var right := transform.affine_inverse().basis_xform(Vector2.RIGHT).normalized()
	check(transform.basis_xform(right).normalized().distance_to(Vector2.RIGHT)<0.001,"rightward drag")
	var body := shelf.get_child(0) as CollisionShape2D
	check(body != null and body.position==ShopFixture.FOOTPRINT.get_center(),"ground footprint")
	check(not world.aisles.route(world.delivery_points.bread,world.shelf_points.bread).is_empty(),"open receiving-to-shelf aisle")
	check(d.get_global_transform_with_canvas().x.normalized().distance_to(Vector2.RIGHT)<0.001,"upright artwork")
	check(world.room.depth(shelf.position+Vector2(0,40))>world.room.depth(shelf.position),"shopper in front of shelf")
	game.queue_free()
	await process_frame
	print("Premium preview: ",passed," passed, ",failed," failed")
	quit(int(failed>0))

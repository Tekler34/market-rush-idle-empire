extends SceneTree

# Unsaved acceptance shift. Use a graphical Godot binary and --fixed-fps 60.
var folder: String
var game: Control
var world: ShopWorld
var buyer: MarketShopper

func _initialize() -> void:
	run.call_deferred()

func step(count: int) -> void:
	for i in range(count): await physics_frame

func crop(actor: ShopAvatar) -> Image:
	var feet := Vector2i(actor.get_global_transform_with_canvas().origin)
	return world.get_viewport().get_texture().get_image().get_region(Rect2i(feet-Vector2i(48,96),Vector2i(96,108)))

func portraits() -> void:
	for id: String in CustomerTypes.DATA:
		buyer.enter(false,id)
		paused = true
		buyer.position = Vector2(318,364)
		buyer.scale = Vector2.ONE
		buyer.avatar.gesture_time = 0
		buyer.avatar.animate(0.0,Vector2.ZERO)
		world.room.track(world.get_viewport(),buyer.position,0.0,true)
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png(folder.path_join(id+".png"))==OK)
		assert(crop(buyer.avatar).save_png(folder.path_join(id+"-new.png"))==OK)
		var look := buyer.avatar.pack
		buyer.avatar.apply_pack(null)
		buyer.avatar.animate(0.0,Vector2.ZERO)
		await RenderingServer.frame_post_draw
		assert(crop(buyer.avatar).save_png(folder.path_join(id+"-old.png"))==OK)
		buyer.avatar.apply_pack(look)
		var angles := Image.create_empty(8*96,108,false,Image.FORMAT_RGBA8)
		for i in range(8):
			var movement := PremiumRoom.VIEW.basis_xform_inv(Vector2.from_angle(i*PI/4)*130)
			buyer.avatar.animate(0.02,movement)
			await RenderingServer.frame_post_draw
			var tile := crop(buyer.avatar)
			angles.blit_rect(tile,Rect2i(Vector2i.ZERO,tile.get_size()),Vector2i(96*i,0))
		assert(angles.save_png(folder.path_join(id+"-angles.png"))==OK)
		world.ledger.abandon(buyer.ticket_id)
		buyer.deactivate()
		paused = false

func run() -> void:
	folder = OS.get_environment("MARKET_CAPTURE_DIR")
	if folder.is_empty() or DisplayServer.get_name()=="headless":
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(folder.path_join("film"))
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(720,1280)
	root.size = Vector2i(720,1280)
	game = preload("res://scenes/main/shop.tscn").instantiate()
	game.set("save_prefix","")
	world = game.get_node("ShopView/Store")
	world.seed_override = 48
	root.add_child(game)
	world.next_spawn = 99999
	buyer = world.pool[0]
	world.room.zoom_by(1.3)
	world.keeper.position = Vector2(380,420)
	await step(15)
	await portraits()
	var shop := world.ledger
	shop.money = 2000
	shop.xp = 90
	assert(shop.buy("staff","cashier",0))
	shop.stock.bread = 6
	shop.changed.emit()
	buyer.enter(true)
	var start_sales := shop.sales
	var seen := {}
	var tail := 0
	for i in range(480):
		await RenderingServer.frame_post_draw
		seen[MarketShopper.State.keys()[buyer.state]] = true
		assert(root.get_texture().get_image().save_jpg(folder.path_join("film/%04d.jpg"%i),0.92)==OK)
		if shop.sales > start_sales:
			tail += 1
			if tail==12: break
		await step(5)
	print("Customer visit states ",seen.keys()," paid receipts ",shop.sales-start_sales)
	quit(0 if shop.sales>start_sales and seen.has("BROWSING") and seen.has("PAYING") else 1)

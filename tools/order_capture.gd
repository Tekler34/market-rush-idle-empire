extends SceneTree
## Isolated visual QA with real checkout paths. Set MARKET_CAPTURE_DIR.
var folder := OS.get_environment("MARKET_CAPTURE_DIR")
var game: Control
var world: ShopWorld
var orders_seen := false
var streak_seen := false

func _initialize() -> void:
	run.call_deferred()

func snap(id: String) -> void:
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(folder.path_join(id+".png"))==OK)
	print(id," ",world.ledger.trade.today)

func wait_frames(n: int) -> void:
	for i in n: await physics_frame

func run() -> void:
	assert(not folder.is_empty() and DisplayServer.get_name()!="headless")
	DirAccess.make_dir_recursive_absolute(folder)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(720,1280)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(720,1280)
	game = preload("res://scenes/main/start.tscn").instantiate()
	game.save_prefix = ""
	world = game.get_node("ShopView/Store")
	world.seed_override = 17
	root.add_child(game)
	var s := world.ledger
	s.language = "tr"
	game._settings_changed()
	game._enter_shop()
	await wait_frames(15)
	await snap("opening")
	for step in 56:
		if game.trade_strip.visible and game.trade_strip.guest_id>0:
			if not orders_seen and game.trade_strip.scale.x>0.99:
				await snap("order")
				orders_seen = true
			game.trade_strip.pressed.emit()
		else:
			game._go_next()
		await wait_frames(53)
		if game.trade_strip.visible and s.trade.streak>=2 and game.trade_strip.guest_id==0 and not streak_seen:
			await snap("streak")
			streak_seen = true
		if s.trade.today.sales>=6 and orders_seen and streak_seen: break
	game.clock_button.pressed.emit()
	await wait_frames(32)
	await snap("today")
	game._close_office()
	# Fast-forward the closing time only. Retain actual paid basket totals.
	s.book.counts.playtime = TradeDay.LENGTH-1
	world.event_clock = 0.95
	await wait_frames(28)
	await snap("closed")
	game._open_journal("yesterday")
	await wait_frames(32)
	await snap("report")
	game._close_office()
	root.size = Vector2i(720,1600)
	s.language = "en"
	s.reduced_motion = true
	game._settings_changed()
	await wait_frames(5)
	game._open_journal("yesterday")
	await wait_frames(10)
	await snap("tall")
	game._close_office()
	game.queue_free()
	await wait_frames(6)
	quit()

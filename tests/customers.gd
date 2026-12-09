extends SceneTree

var passed := 0
var failed := 0

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		printerr("FAIL ",label)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game := preload("res://scenes/main/shop.tscn").instantiate()
	game.save_prefix = ""
	var world := game.get_node("ShopView/Store") as ShopWorld
	root.add_child(game)
	var shopper := world.pool[0]
	var actor := shopper.avatar
	check(CustomerTypes.DATA.size()==10,"existing ten personalities")
	for id: String in CustomerTypes.DATA:
		shopper.enter(false,id)
		var look := actor.pack
		check(look!=null and look.eight_directions,id+" registered on pooled shopper")
		if look!=null:
			check(look.feet_pivot==Vector2(0.5,0.94) and look.source_height==224,id+" anchor")
			actor.gesture_time = 0
			for i in range(8):
				var dir: String = MarketCharacterLook.OCTANTS[i]
				var motion := PremiumRoom.VIEW.basis_xform_inv(Vector2.from_angle(i*PI/4)*130)
				actor.animate(0.02,motion)
				check(actor.animated.animation=="walk_"+dir and look.frames.get_frame_count(actor.animated.animation)==4,id+" walks "+dir)
				check(actor.animated.offset.is_equal_approx(-Vector2(128,128)*look.feet_pivot) and actor.animated.position.y==0,id+" ground")
				actor.animate(0.02,Vector2.ZERO)
				check(actor.animated.animation=="idle_"+dir,id+" holds heading")
				actor.calm = true
				actor.animate(0.02,motion)
				check(not actor.animated.is_playing() and actor.animated.frame==0,id+" reduced movement")
				actor.calm = false
			check(look.projected_heading(Vector2.from_angle(deg_to_rad(24)),"right")=="right",id+" boundary stability")
			check(look.projected_heading(Vector2.from_angle(deg_to_rad(28)),"right")=="front_right",id+" intentional turn")
		world.ledger.abandon(shopper.ticket_id)
		shopper.deactivate()
	var s := world.ledger
	check(s.money==250 and world.customer_limit==5,"opening economy and cap")
	s.sales = 650
	s.units_sold = 700
	s.xp = 650
	s.money = 50000
	for wing in range(1,5):
		check(s.buy("wing","east",wing) and world.customer_limit==5+2*wing,"expansion cap")
	check(ShiftEvents.begin(s,"friday",4) and world.customer_limit==13,"Black Friday cap")
	var prefix := "user://customer-qa-%d"%Time.get_ticks_usec()
	var save := ShopSave.new(prefix)
	s.book.last_rare = "golden"
	check(save.save(s),"save expanded schema")
	var restored := StoreLedger.new()
	check(save.restore(restored) and restored.book.last_rare=="golden" and restored.money==s.money and restored.wings==5,"restore existing IDs and progression")
	for suffix in [".0",".1",".0.tmp",".1.tmp"]:
		if FileAccess.file_exists(prefix+suffix): DirAccess.remove_absolute(ProjectSettings.globalize_path(prefix+suffix))
	game.queue_free()
	await process_frame
	print("Customer artwork: ",passed," passed, ",failed," failed")
	quit(int(failed>0))

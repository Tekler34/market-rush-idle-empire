extends SceneTree

var world: ShopWorld
var shop: Control
var frames := 0
var failures := 0
var movement_actions := ["ui_left", "ui_right", "ui_up", "ui_down"]

func _initialize() -> void:
	run.call_deferred()

func expect(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		printerr("FAIL  ", label)

func step(count: int) -> void:
	for i in range(count):
		await physics_frame
		frames += 1

func stop() -> void:
	for action: String in movement_actions:
		Input.action_release(action)

func move_to(goal: Vector2) -> void:
	for i in range(360):
		var diff := goal - world.keeper.position
		if diff.length() < 11:
			stop()
			await step(12)
			return
		stop()
		if absf(diff.x) > 7:
			Input.action_press("ui_right" if diff.x > 0 else "ui_left")
		if absf(diff.y) > 7:
			Input.action_press("ui_down" if diff.y > 0 else "ui_up")
		await step(1)
	stop()
	expect(false, "could not walk to %s from %s" % [goal, world.keeper.position])

func touch(index: int, pressed: bool, at: Vector2) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.pressed = pressed
	event.position = at
	root.push_input(event, true)

func run() -> void:
	shop = load("res://scenes/main/shop.tscn").instantiate() as Control
	shop.set("save_prefix", "")
	root.add_child(shop)
	world = shop.get_node("ShopView/Store") as ShopWorld
	await step(2)
	var ledger := world.ledger
	expect(ledger.money == 250 and world.guide == "pickup", "new shift")
	await move_to(Vector2(126, 245))
	await step(75)
	expect(ledger.carried.size() == 4 and ledger.money == 242, "walk to a delivery and buy four loaves")
	await move_to(Vector2(515, 245))
	await step(72)
	expect(ledger.carried.is_empty() and world.guide == "serve", "stock bread shelf through proximity")
	await move_to(Vector2(330, 251))
	await move_to(Vector2(330, ShopRules.lane_head(0).y))
	await move_to(ShopRules.lane_head(0) + Vector2(0,3))
	for i in range(600):
		if ledger.sales > 0:
			break
		await step(1)
	expect(ledger.sales == 1 and ledger.money == 247, "first real shopper pays once at the till")
	var first_seconds := frames / 60.0
	expect(first_seconds <= 30, "first sale within 30 simulated seconds")
	print("First sale after %.2f simulated seconds. Wallet %d." % [first_seconds, ledger.money])
	# Route all the way back to the bakery and collide with its front edge.
	await move_to(Vector2(330, ShopRules.lane_head(0).y+2))
	await move_to(Vector2(330, 250))
	await move_to(Vector2(515, 250))
	Input.action_press("ui_up")
	await step(70)
	stop()
	expect(world.keeper.position.y >= 222 and world.keeper.position.y < 230, "solid fixture stops the keeper")
	var stick := shop.get("stick") as FloorStick
	var point := stick.get_global_transform_with_canvas() * Vector2(180, 300)
	touch(2, true, point)
	var drag := InputEventScreenDrag.new()
	drag.index = 2
	drag.position = point + Vector2(60, 0)
	root.push_input(drag, true)
	expect(world.keeper.stick.x > 0.9, "real GUI touch and drag drive joystick")
	touch(3, false, point)
	expect(world.keeper.stick.x > 0.9, "second finger cannot cancel movement")
	touch(2, false, point)
	expect(world.keeper.stick == Vector2.ZERO, "release stops joystick")
	var language := shop.get("language") as Button
	var original := TranslationServer.get_locale().get_slice("_", 0)
	expect(ProjectSettings.get_setting("input_devices/pointing/emulate_mouse_from_touch"), "touch maps to Godot button input")
	var button_point := language.get_global_transform_with_canvas() * (language.size * 0.5)
	await click_button(button_point)
	expect(TranslationServer.get_locale().get_slice("_", 0) != original, "pointer click switches HUD language")
	await click_button(button_point)
	expect(TranslationServer.get_locale().get_slice("_", 0) == original, "pointer click restores HUD language")
	# Leave the shop unattended until impatient shoppers have returned their baskets.
	await step(60 * 165)
	expect(ledger.abandoned > 0, "unserved shoppers recover on timeout")
	expect(ledger.tickets.size() <= world.customer_limit, "bounded customer pool")
	expect(ledger.money == 247 and ledger.sales == 1, "unattended checkout cannot pay")
	for id: String in StoreLedger.STARTERS:
		expect(ledger.available(id) >= 0 and ledger.stock[id] <= ledger.capacity[id], "stock invariant " + id)
	await trade_until_goal()
	print("Playable shift: %d failures after %.1f simulated seconds." % [failures, frames / 60.0])
	quit(1 if failures else 0)

func click_button(at: Vector2) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = at
		event.global_position = at
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		root.push_input(event, true)
		await step(2)

func trade_until_goal() -> void:
	var begin := frames
	for trip in range(5):
		for y: int in [int(world.shelf_points.bread.y), int(world.shelf_points.milk.y)]:
			await move_to(Vector2(330, world.keeper.position.y))
			await move_to(Vector2(330, y))
			await move_to(Vector2(124, y))
			await step(100)
			await move_to(Vector2(515, y))
			await step(103)
		await move_to(Vector2(330, world.shelf_points.milk.y))
		await move_to(Vector2(330, ShopRules.lane_head(0).y))
		await move_to(ShopRules.lane_head(0))
		for i in range(1500):
			if world.ledger.sales >= 10:
				break
			await step(1)
		if world.ledger.sales >= 10:
			break
	expect(world.ledger.sales >= 10 and world.guide == "more", "ten-sale shift goal through normal play")
	print("Recovered shop reached %d sales in %.1f additional simulated seconds." % [world.ledger.sales, (frames - begin) / 60.0])

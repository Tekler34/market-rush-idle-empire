extends "res://tests/management_ui.gd"

func run() -> void:
	var game := preload("res://scenes/main/shop.tscn").instantiate()
	game.save_prefix = ""
	var world := game.get_node("ShopView/Store") as ShopWorld
	world.seed_override = 93
	root.add_child(game)
	world.set_physics_process(false)
	var s := world.ledger
	var guest := world.pool[0]
	var layer: ShopFeedback = game.signals_layer
	check(layer.expressions==null,"lazy on entry")
	var art := load(CustomerExpression.ART) as Texture2D
	check(art.get_size()==Vector2(640,256),"5 by 2")
	var image := art.get_image()
	var seen := {}
	check(CustomerTypes.DATA.size()==10 and CustomerExpression.PROFILES.size()==10,"roster")
	for id: String in CustomerTypes.DATA:
		var rect := Rect2i(CustomerExpression.cell(id))
		check(not seen.has(rect) and Rect2i(0,0,640,256).encloses(rect),"unique "+id)
		seen[rect] = true
		var bounds := image.get_region(rect).get_used_rect()
		check(bounds.size.x>=100 and Rect2i(1,1,126,126).encloses(bounds),"padded "+id)
		check(CustomerExpression.lean(id,0)==0 and CustomerExpression.lean(id,0.85)==0,"neutral ends "+id)
		var peak := 0.0
		for tick in range(60):
			peak = maxf(peak,absf(CustomerExpression.lean(id,tick/60.0)))
		check(peak>0.025 and peak<0.09,"motion bound "+id)
		s.stock.bread = 3
		guest.enter(false,id)
		guest.set_physics_process(false)
		guest.position = world.aisles.clear_position(ShopRules.queue_spot(0,0))
		check(guest.avatar.animated.rotation==0,"pool reset")
		var ticket := guest.ticket_id
		check(s.reserve(ticket,"bread") and s.collect(ticket) and s.enqueue(ticket),"order")
		guest.state = MarketShopper.State.QUEUEING
		check(guest.start_payment(),"scan")
		var cash := s.money
		guest.service(2)
		guest.service(2)
		check(s.money==cash+5 and s.stock.bread==2 and not s.tickets.has(ticket),"one payment")
		check(ShopFeedback.face_for(guest)>=0 and guest.state==MarketShopper.State.LEAVING,"farewell")
		guest._physics_process(0.09)
		check(absf(guest.avatar.animated.rotation)>0.001,"expressive "+id)
		s.reduced_motion = true
		guest._physics_process(0.03)
		check(guest.avatar.animated.rotation==0 and guest.reaction_left>0,"calm "+id)
		s.reduced_motion = false
		guest.state = MarketShopper.State.UNHAPPY
		check(ShopFeedback.face_for(guest)==ShopFeedback.Face.SAD,"sad intact")
		guest.deactivate()
	check(await preload("res://tests/fixtures/shop_teardown.gd").release(self,game),"release")
	print("Expressions: %d passed, %d failed"%[passed,failed])
	quit(int(failed>0))

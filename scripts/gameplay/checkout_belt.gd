class_name CheckoutBelt
extends Node2D

## The ticket still owns the goods. This view borrows the already loaded
## illustrations only while this lane is serving that specific customer.
const SHADOW := preload("res://resources/characters/contact.tres")
## Projected from the infeed, scanner and roller tray in blender_fittings.py.
const FEED := Vector2(51.4,136.1)
const ROLLER := Vector2(138.7,109.5)
const SCANNER := Vector2(180.3,96.5)
const BAGGING := Vector2(244.3,78.8)
const CROSS := Vector2(15,16)
var customer: MarketShopper
var ticket_id := 0
var pictures: Array[Texture2D] = []
var starts := PackedVector2Array()
var progress := 0.0
var calm := false

func present(who: MarketShopper) -> void:
	if who.state != MarketShopper.State.PAYING or not who.ledger.tickets.has(who.ticket_id): return
	var new_order := ticket_id != who.ticket_id
	if new_order:
		if ticket_id != 0: clear(who.ledger)
		var avatar := who.avatar
		var order := who.ledger.tickets[who.ticket_id]
		avatar.display_goods(order.basket)
		for i in order.basket.size():
			var item := avatar.parcel_sprites[i]
			pictures.append(item.texture)
			starts.append(to_local(item.global_position)+Vector2(0,16))
		ticket_id = who.ticket_id
		customer = who
		avatar.display_goods([])
		z_index = 115
	var parked := calm and not new_order
	calm = who.ledger.reduced_motion
	progress = clampf(1.0-who.scan_remaining/MarketShopper.SCAN_TIME,0.0,1.0)
	if not (parked and calm): queue_redraw()

func refresh(store: StoreLedger) -> void:
	if ticket_id == 0: return
	if not store.tickets.has(ticket_id) or not is_instance_valid(customer) or not customer.active \
			or customer.ticket_id != ticket_id or customer.state != MarketShopper.State.PAYING:
		clear(store)
	elif calm != store.reduced_motion:
		calm = store.reduced_motion
		queue_redraw()

func clear(store: StoreLedger) -> void:
	# A moved register can put the buyer back on the approach path.
	if store.tickets.has(ticket_id) and is_instance_valid(customer) and customer.ticket_id == ticket_id:
		customer.avatar.display_goods(store.tickets[ticket_id].basket)
	customer = null
	ticket_id = 0
	pictures.clear()
	starts.clear()
	progress = 0.0
	queue_redraw()

## Coordinates on the rendered 300 x 236 counter, with the origin at
## its upper left. The counter itself supplies scale and projection.
func point(i: int) -> Vector2:
	var count := pictures.size()
	var spacing := minf(0.36,1.0/maxi(1,count-1))
	var lane := FEED.lerp(ROLLER,spacing*(count-1-i))
	if calm: return lane
	# Unload together to the left of the buyer's face. Keep the purchase
	# order on the rubber belt, with one pass over the reader per unit.
	if progress < 0.22:
		var f := progress/0.22
		return starts[i].lerp(lane,f)-Vector2(52,10)*4.0*f*(1.0-f)
	var span := 0.34 if count > 1 else 0.0
	var t := clampf((progress-0.22-span*i/maxi(1,count-1))/(0.78-span),0.0,1.0)
	if t < 0.6: return lane.lerp(SCANNER,t/0.6)
	var tray := BAGGING + Vector2(14-14*(i%3),4*(i%3))-CROSS*0.65*floori(i/3.0)
	return SCANNER.lerp(tray,smoothstep(0.6,1.0,t))

func _draw() -> void:
	if pictures.is_empty(): return
	# The rubber and parcels share one scan clock. Empty lanes need no timer.
	if not calm:
		var travel := clampf((progress-0.22)/0.60,0,1)
		for j in 4:
			var center := FEED.lerp(ROLLER,fposmod(0.25*j+travel*1.45,1.0))
			draw_line(center-CROSS,center+CROSS,Color("#869abc70"),2.2,true)
	var beam := false
	for i in pictures.size():
		var at := point(i)
		var tex := pictures[i]
		var dims := tex.get_size()
		var edge := 43.0 if pictures.size() <= 4 else 36.0
		if at.x > SCANNER.x: edge *= lerpf(1.0,0.78,smoothstep(SCANNER.x,BAGGING.x,at.x))
		dims *= edge/maxf(dims.x,dims.y)
		if calm or progress >= 0.22:
			draw_texture_rect(SHADOW,Rect2(at-Vector2(19,6),Vector2(38,12)),false)
		draw_texture_rect(tex,Rect2(at-Vector2(dims.x*0.5,dims.y),dims),false)
		if not calm and at.distance_squared_to(SCANNER)<15*15: beam = true
	if beam:
		var a := SCANNER+Vector2(-18,-9)
		var b := SCANNER+Vector2(17,-20)
		draw_line(a,b,Color("#ff452d99"),7.0,true)
		draw_line(a,b,Color("#ffe8ac"),2.3,true)

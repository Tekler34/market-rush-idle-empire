class_name ShopFeedback
extends Control

## One canvas shared by every shopper and till. Positions are in sheet space,
## independent of the projected floor and of the Zoom/Follow controls.
enum Face { HAPPY, WORRIED, SAD, LOVE, ANGRY, WOW, CLOCK, RECEIPT, GLINT }
const ART := "res://assets/premium/hud/reactions.png"
const COIN := "res://assets/premium/district/coin.webp"
const MAX_VISIBLE := 3
const LIFE := 1.18
const S := MarketShopper.State

class Sale:
	var age := LIFE
	var plate := ManagementSheet.slab("#126249","#ffe175",22,4)
	var at := Vector2.ZERO
	var total := 0
	var text := ""
	var width := 0.0

class Wish:
	var icon: Texture2D
	var shopper: MarketShopper
	var ticket := -1
	var product := ""
	var face := -1
	var age := 0.0
	var center := Vector2.ZERO
	var offset := 0.0
	var bounds := Rect2()
	var quip := ""
	var returning := false

var shop: ShopWorld
var view: SubViewport
var wallet: Control
var stickers: Texture2D
var expressions: Texture2D
var coin: Texture2D
var title := ManagementSheet.heavy_font()
var bubbles: Array[Wish] = []
var sales: Array[Sale] = []
var visible_count := 0
var elapsed := 0.0
var next_read := 0.0
var safe := Rect2()
var request_plate := ManagementSheet.slab("#fffcf0","#173962",20,4)
var delay_plate := ManagementSheet.slab("#fff3c4","#b8441a",20,4)
var welcome_plate := ManagementSheet.slab("#fff4c8","#d57513",20,4)
var owner_sheet: Control
var active_sales := 0
var order_space := false
var order_middle := 0.0
var header_end := 235.0
var order_star: Texture2D
var sparks := Control.new()

func bind(world: ShopWorld,viewport: SubViewport,account: Control,parent: Control) -> void:
	shop = world
	view = viewport
	wallet = account
	owner_sheet = parent
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for i in MAX_VISIBLE:
		sales.append(Sale.new())
		bubbles.append(Wish.new())
	# Only coin flights cross the HUD. The world and its bubbles stay under the controls.
	sparks.mouse_filter = MOUSE_FILTER_IGNORE
	sparks.z_index = 10
	add_child(sparks)
	sparks.draw.connect(_draw_coins)
	shop.ledger.receipt.connect(paid)
	visibility_changed.connect(_visibility)
	_visibility()

func _visibility() -> void:
	set_process(is_visible_in_tree())
	if is_visible_in_tree():
		next_read = 0
		return
	for sale in sales: sale.age = LIFE
	for wish in bubbles: wish.shopper = null
	active_sales = 0
	visible_count = 0
	sparks.queue_redraw()
	queue_redraw()

func _screen(point: Vector2) -> Vector2:
	return (view.canvas_transform*point)*size/Vector2(view.size)

func _wallet() -> Vector2:
	return wallet.get_parent().position + Vector2(25,36)-get_parent().position

func paid(amount: int) -> void:
	if amount<=0 or not is_visible_in_tree() or view.size.x<=2: return
	var origin := _screen(shop.receipt_location)+Vector2(-77,-136)*shop.room.zoom_now
	if not Rect2(90,355,size.x-180,size.y-640).has_point(origin) or shop.room.overview:
		origin = _wallet()+Vector2(-34,328)
	var slot := sales[0]
	for item in sales:
		if item.age<LIFE and item.at.distance_squared_to(origin)<110*110:
			# Simultaneous receipts from the same spot share the total.
			slot = item
			break
		if item.age>slot.age: slot = item
	var merge := slot.age<0.28 and slot.at.distance_squared_to(origin)<110*110
	slot.total = amount + (slot.total if merge else 0)
	slot.text = "+%d" % slot.total
	slot.width = title.get_string_size(slot.text,HORIZONTAL_ALIGNMENT_LEFT,-1,28).x
	slot.at = origin
	slot.age = 0
	elapsed = 1.0
	queue_redraw()

static func face_for(who: MarketShopper) -> int:
	match who.state:
		S.LEAVING:
			if who.reaction_left<=0: return -1
			if who.personality in CustomerTypes.RARE: return Face.WOW
			return Face.LOVE if who.ledger.book.stars()>=4 else Face.HAPPY
		S.UNHAPPY:
			if who.reaction_left>0: return Face.SAD
		S.TO_CHECKOUT:
			if who.reaction_left>0: return Face.HAPPY
		S.QUEUEING:
			if who.patience<10: return Face.ANGRY
			var ticket := who.ledger.tickets.get(who.ticket_id) as StoreLedger.Ticket
			if ticket and ticket.wait>=4:
				return Face.ANGRY if who.personality=="impatient" else Face.CLOCK
		S.SELECTING,S.SEARCHING:
			if who.waiting_for()!="": return Face.WORRIED
	return -1

func _anchor(who: MarketShopper) -> Vector2:
	return _screen(who.position)-Vector2(0,64*shop.room.zoom_now+32)

func choose() -> void:
	var previous := visible_count
	visible_count = 0
	safe = Rect2(-get_parent().position+Vector2(9,header_end),owner_sheet.size-Vector2(18,302+header_end))
	if not shop.room.overview and shop.room.zoom_now>0.75:
		var limit := 2 if shop.ledger.style.values.quality=="low" else MAX_VISIBLE
		var greeted := false
		# Give the tracked guest one of the existing bubble slots.
		var featured := shop.ledger.trade.featured if order_space else 0
		for priority in range(-1 if featured>0 else 0,2):
			for who in shop.pool:
				if visible_count>=limit: break
				# The order banner stays up. Its duplicate bubble would cover the scanner.
				if not who.active or who.state == S.PAYING: continue
				var special := featured>0 and who.ticket_id==featured
				if (priority<0)!=special: continue
				var face := face_for(who)
				if not special and (face>=0)!=(priority==0): continue
				var at := _anchor(who)
				if not safe.has_point(at): continue
				var product := who.looking_for()
				if special and product.is_empty(): product = shop.ledger.trade.requested
				if face<0 and product.is_empty(): continue
				var joke := ""
				var welcome := not greeted and who.previous_visits > 0 and face < 0 and who.state in [S.ENTERING,S.TO_SHELF]
				if welcome:
					joke = tr("neighbor_hi" if who.previous_visits % 2 == 1 else "neighbor_again")
				elif who.previous_visits > 0 and who.state == S.LEAVING and face >= 0:
					welcome = true
					joke = tr("neighbor_paid") % shop.ledger.visits.count_for(who.visitor_id)
				elif who.personality in ["confused","mischief","millionaire"] and who.state in [S.BROWSING,S.LEAVING]:
					joke = tr("quip_"+who.personality)
				var extent := Vector2(94 if product!="" and face>=0 else 58,55)
				var icon_bounds := extent
				if not joke.is_empty(): extent.x += title.get_string_size(joke,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x + (20 if special else 6)
				var bounds := Rect2(at-extent*0.5,extent)
				var shift := 0.0
				# Keep the requested product visible in tighter aisles.
				if welcome and (bounds.size.x > 227 or not safe.encloses(bounds) or _blocked(bounds,who)):
					joke = ""
					bounds = Rect2(at-icon_bounds*0.5,icon_bounds)
				if _blocked(bounds,who):
					# A customer walking past the till often passes behind the owner.
					# Slide the bubble to the free side, keeping its tail by the speaker.
					shift = 44.0 if at.x>=_screen(shop.keeper.position).x else -44.0
					bounds.position.x += shift
					if _blocked(bounds,who): continue
				if not safe.encloses(bounds): continue
				if welcome and not joke.is_empty() and face < 0: greeted = true
				var wish := bubbles[visible_count]
				if wish.ticket!=who.ticket_id or wish.face!=face or wish.product!=product: wish.age = 0.0
				wish.shopper = who
				wish.ticket = who.ticket_id
				wish.face = face
				if wish.product!=product:
					wish.icon = shop.station_for(ShopFixture.Kind.DELIVERY,product).delivery_icon.texture if product!="" else null
					wish.product = product
				wish.quip = joke
				wish.returning = welcome
				wish.offset = shift
				wish.center = at+Vector2(shift,0)
				wish.bounds = bounds
				visible_count += 1
	for i in range(visible_count,previous): bubbles[i].shopper = null

func _blocked(bounds: Rect2,who: MarketShopper) -> bool:
	if bounds.grow(16).has_point(_screen(shop.keeper.position)-Vector2(0,42*shop.room.zoom_now)): return true
	for i in visible_count:
		if bubbles[i].bounds.grow(6).intersects(bounds): return true
	for other in shop.pool:
		if other.active and other!=who and bounds.grow(13).has_point(_screen(other.position)-Vector2(0,44*shop.room.zoom_now)): return true
	return false

func _process(delta: float) -> void:
	if not shop or view.size.x<=2: return
	var had_sales := active_sales>0
	var had_marks := visible_count>0 or had_sales
	next_read -= delta
	if next_read<=0 or (shop.room.overview and visible_count>0):
		next_read = 0.10
		choose()
	active_sales = 0
	for item in sales:
		if item.age<LIFE:
			item.age += delta
			active_sales += 1
	for i in visible_count:
		var wish := bubbles[i]
		wish.age += delta
		wish.center = _anchor(wish.shopper)+Vector2(wish.offset,0)
	if not had_marks and visible_count==0 and active_sales==0: return
	elapsed += delta
	if elapsed>=0.03 or (active_sales==0 and visible_count==0):
		elapsed = 0.0
		queue_redraw()
		if active_sales>0 or had_sales: sparks.queue_redraw()

func _stamp(id: int,at: Vector2,side: float,tint := Color.WHITE) -> void:
	if not stickers: stickers = load(ART)
	draw_texture_rect_region(stickers,Rect2(at-Vector2.ONE*side*0.5,Vector2.ONE*side),Rect2(id%3*72,floori(id/3.0)*72,72,72),tint)

func _draw() -> void:
	if not shop or view.size.x<=2: return
	if not shop.room.overview:
		for i in visible_count:
			var wish := bubbles[i]
			if wish.shopper.active and wish.shopper.state != S.PAYING and wish.shopper.ticket_id==wish.ticket:
				_bubble(wish)
	for sale in sales:
		if sale.age<LIFE: _checkout(sale)

func _bubble(wish: Wish) -> void:
	var at := wish.center
	var w := wish.bounds.size.x
	if not safe.encloses(Rect2(at-wish.bounds.size*0.5,wish.bounds.size)): return
	var pop := 1.0 if shop.ledger.reduced_motion else 1.0-0.23*pow(maxf(0.0,1.0-wish.age*6),2)
	draw_set_transform(at,0,Vector2.ONE*pop)
	var worried := wish.face==Face.WORRIED or wish.face==Face.ANGRY
	var plate := delay_plate if worried else (welcome_plate if wish.returning else request_plate)
	draw_circle(Vector2(-wish.offset*0.46,29),5,Color("#fff8dc"),true,-1,true)
	draw_style_box(plate,Rect2(-w/2,-26,w,51))
	var x := 29-w/2
	if wish.product!="":
		draw_texture_rect(wish.icon,Rect2(x-20,-21,40,40),false)
		x += 36
	if wish.face>=0:
		if wish.face in [Face.HAPPY,Face.LOVE,Face.WOW]:
			if not expressions: expressions = load(CustomerExpression.ART)
			var id := wish.shopper.personality
			var turn := 0.0 if shop.ledger.reduced_motion else CustomerExpression.lean(id,wish.age)*2.0
			var side := 43.0 if wish.product!="" else 49.0
			draw_set_transform(at+Vector2(x,-1)*pop,turn,Vector2.ONE*pop)
			draw_texture_rect_region(expressions,Rect2(-side/2,-side/2,side,side),CustomerExpression.cell(id))
			draw_set_transform(at,0,Vector2.ONE*pop)
		else:
			_stamp(wish.face,Vector2(x,-1),40)
		x += 36
	if order_space and wish.ticket==shop.ledger.trade.featured:
		if not order_star: order_star = PlayHud.icon(PlayHud.Motif.STAR)
		draw_texture_rect(order_star,Rect2(w/2-20,-32,30,30),false)
	if not wish.quip.is_empty():
		draw_string(title,Vector2(x-12,5),wish.quip,HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("#183962"))
	draw_set_transform(Vector2.ZERO)

func _checkout(sale: Sale) -> void:
	var t := minf(1,sale.age/LIFE)
	var still := shop.ledger.reduced_motion
	var alpha := 1.0-smoothstep(0.69,0.98,t)
	var at := sale.at - Vector2(0,0 if still else 30*ease(t,0.38))
	var w := sale.width+62
	var tint := Color(1,1,1,alpha)
	draw_set_transform(at,0,Vector2.ONE*(1.0 if still else 1.0-0.20*maxf(0,1-t*8)))
	sale.plate.bg_color = Color(0.07,0.38,0.29,alpha)
	sale.plate.border_color = Color(1,0.88,0.46,alpha)
	draw_style_box(sale.plate,Rect2(-w*0.5,-24,w,50))
	_stamp(Face.RECEIPT,Vector2(24-w*0.5,0),41,tint)
	draw_string(title,Vector2(45-w*0.5,10),sale.text,HORIZONTAL_ALIGNMENT_LEFT,-1,28,Color("#fff39a")*tint)
	draw_set_transform(Vector2.ZERO)
	if still: return
	if shop.ledger.style.values.quality!="low":
		_stamp(Face.GLINT,at+Vector2(w/2,-22),24*sin(PI*t),tint)
		_stamp(Face.GLINT,at+Vector2(-w/2,16),18*sin(PI*t),tint)

func _draw_coins() -> void:
	if shop.ledger.reduced_motion: return
	for sale in sales:
		if sale.age<LIFE: _flight(sale)

func _flight(sale: Sale) -> void:
	if not coin: coin = load(COIN)
	var count := 1 if shop.ledger.style.values.quality=="low" else (5 if shop.ledger.style.values.quality=="high" else 3)
	var at := sale.at-Vector2(0,30*ease(sale.age/LIFE,0.38))
	for i in count:
		var f := clampf((sale.age-0.11-i*0.063)/0.79,0,1)
		if f<=0 or f>=1: continue
		var side := (float(i)-(count-1)*0.5)*34
		var destination := _wallet()
		var center := at.lerp(destination,f*f)+Vector2(side+52*sin(f*PI),-72)*sin(f*PI)
		var diameter := 31+7*sin(f*PI)
		var alpha := 1.0
		if order_space:
			# Keep the action caption readable as coins pass under the order.
			var strip_y: float = center.y+get_parent().position.y-order_middle
			alpha = smoothstep(36.0,62.0,absf(strip_y))
		sparks.draw_texture_rect(coin,Rect2(center-Vector2.ONE*diameter*0.5,Vector2.ONE*diameter),false,Color(1,1,1,alpha))

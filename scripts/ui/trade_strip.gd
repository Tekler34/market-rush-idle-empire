class_name TradeStrip
extends Button
## Single hit target and canvas for an active order or the latest receipt.
var title := ""
var detail := ""
var action := ""
var action_pixels := 20
var artwork: Texture2D
var art_key := ""
var guest_id := 0
var timer_ratio := 0.0
var font := ManagementSheet.heavy_font()
var backing := ManagementSheet.slab("#143969","#7ce2e7",23,4)
var capsule := ManagementSheet.slab("#ffce52","#dd8132",18,4)
var pulse: Tween

func _init() -> void:
	PlayHud.quiet(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	button_down.connect(queue_redraw)
	button_up.connect(queue_redraw)
	hide()

func present(world: ShopWorld) -> void:
	var ledger := world.ledger
	var prior_action := action
	var trade := ledger.trade
	var play := int(ledger.book.counts.playtime)
	var guest := world.find_customer(trade.featured) if trade.featured>0 else null
	var done := trade.completed_at>=0 and play-trade.completed_at<4
	var station := world.order_stop(guest) if guest else null
	var key := ""
	guest_id = 0
	timer_ratio = 0
	if guest and station:
		guest_id = guest.ticket_id
		var id := trade.requested
		key = ledger.catalog.products[id].icon
		title = tr("neighbor_order" if guest.previous_visits > 0 else "order_request")%tr("p_"+id)
		var kind := tr("neighbor_visitor" if guest.personality == "regular" else "who_"+guest.personality)
		detail = kind+"   ·   "+tr("order_wait")%maxi(0,ceili(guest.patience))
		if station.kind==ShopFixture.Kind.TILL:
			action = tr("order_till") % (station.lane + 1)
		elif station.product!=id: action = tr("order_help")
		else: action = tr("go_collect" if station.kind==ShopFixture.Kind.DELIVERY else "go_fill")
	elif done or trade.streak>=2:
		key = "medal"
		title = tr("order_served") if done else tr("order_run")%trade.streak
		detail = tr("order_run")%trade.streak if done and trade.streak>=2 else tr("order_best")%int(trade.today.best)
		action = tr("order_report")
		if trade.streak>=2: timer_ratio = clampf(1.0-float(play-trade.last_sale)/(TradeDay.GAP+1),0,1)
	else:
		hide()
		artwork = null
		art_key = ""
		return
	if action != prior_action:
		for px: int in [20, 18, 16]:
			action_pixels = px
			if font.get_string_size(action, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x <= 109: break
	if ledger.reduced_motion and pulse:
		pulse.kill()
		pulse = null
		scale = Vector2.ONE
	if art_key!=key:
		art_key = key
		artwork = PlayHud.icon(PlayHud.Motif.STAR) if key=="medal" else load(key) as Texture2D
		if pulse: pulse.kill()
		scale = Vector2.ONE
		if not ledger.reduced_motion:
			pulse = create_tween()
			pulse.tween_property(self,"scale",Vector2.ONE,0.18).from(Vector2.ONE*0.93).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	accessibility_name = title+" · "+detail+" · "+action
	show()
	queue_redraw()

func _draw() -> void:
	if not artwork: return
	var dy := 2 if button_pressed else 0
	draw_set_transform(Vector2(0,dy))
	draw_style_box(backing,Rect2(Vector2.ZERO,size))
	var side := artwork.get_size()
	side *= 61.0/maxf(side.x,side.y)
	draw_texture_rect(artwork,Rect2(Vector2(38,36)-side*0.5,side),false)
	var pixels := 22 if font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x<=291 else 18
	draw_string(font,Vector2(76,31),title,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,Color.WHITE)
	draw_string(font,Vector2(76,56),detail,HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("#a6efef"))
	draw_style_box(capsule,Rect2(375,11,121,48))
	draw_string(font,Vector2(377,42),action,HORIZONTAL_ALIGNMENT_CENTER,117,action_pixels,Color("#4e301d"))
	if timer_ratio>0: draw_line(Vector2(76,65),Vector2(76+282*timer_ratio,65),Color("#ffd758"),4)
	draw_set_transform(Vector2.ZERO)

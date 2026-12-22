class_name MarketShopper
extends Node2D

signal reacted
signal picked(shopper: MarketShopper, product: String)

const SCAN_TIME := 0.65

enum State { ENTERING, SELECTING, TO_SHELF, BROWSING, COLLECTING, SEARCHING, TO_CHECKOUT, QUEUEING, PAYING, LEAVING, UNHAPPY }

var personality := "regular"
var state := State.ENTERING
var active := false
var idle_ticks := 0
var avatar := ShopAvatar.new()
var ledger: StoreLedger
var aisles: ShopAisles
var shelf_points: Dictionary[String, Vector2] = {}
var ticket_id := 0
var visitor_id := ""
var previous_visits := 0
var patience := 0.0
var speed := 150.0
var wanted := 1
var favorite := "bread"
var queue_slot := -1
var rng := RandomNumberGenerator.new()
var route := PackedVector2Array()
var waypoint := 0
var dwell := 0.0
var travel_limit := 0.0
var scan_remaining := 0.0
var reaction_left := 0.0
var waiting_point := Vector2.ZERO
var home := 0
var door := Vector2.ZERO
const DOOR := DepartmentLayout.ENTRY

func setup(index: int, store: StoreLedger, map: ShopAisles, fronts: Dictionary[String, Vector2]) -> void:
	ledger = store
	aisles = map
	shelf_points = fronts
	waiting_point = Vector2(305 + (index % 2) * 79, 520 - floori((index % 5) / 2.0) * 94 + (index % 2) * 25)
	add_child(avatar)
	avatar.setup(1 + index % 5,"",true)
	deactivate()

func enter(first: bool, visitor := "") -> void:
	if active: return
	idle_ticks = 0
	active = true
	visible = true
	personality = "regular" if first else (visitor if visitor != "" else CustomerTypes.choose(rng,ledger.effective_reputation()))
	var event_guest: bool = visitor != "" and ShiftEvents.GUEST.get(ledger.book.event.get("id",""),"") == visitor
	var profile: Array = CustomerTypes.DATA[personality]
	speed = 168 if first else float(profile[3])*rng.randf_range(0.94,1.06)
	patience = 120 if first else float(profile[4])
	wanted = 1 if first else rng.randi_range(3 if personality in ["millionaire","bulk"] else 1,int(profile[5]))
	reaction_left = 0.0
	avatar.dress(personality)
	if avatar.animated: avatar.animated.rotation = 0.0
	if personality in CustomerTypes.RARE:
		avatar.gesture("rare",0.85)
		ledger.book.last_rare = personality
		if not event_guest or not ledger.book.event.get("credited",false):
			ledger.book.add("rare")
			if event_guest: ledger.book.event.credited = true
		ledger.book.notice.emit("rare",personality)
		if not ledger.reduced_motion:
			scale = Vector2.ONE * 0.78
			create_tween().tween_property(self,"scale",Vector2.ONE,0.32).set_trans(Tween.TRANS_BACK)
	home = 0 if first else rng.randi_range(0, ledger.wings - 1)
	if event_guest: home = int(ledger.book.event.get("wing",home))
	door = DOOR
	position = door
	favorite = "bread" if first else _preference()
	var price := int(ledger.catalog.products[favorite].sale)
	ticket_id = ledger.open_ticket(12 if first else rng.randi_range(price+int(profile[1]), price+int(profile[2])))
	visitor_id = ledger.visits.arrive(personality, ticket_id)
	previous_visits = ledger.visits.count_for(visitor_id)
	var ticket := ledger.tickets[ticket_id]
	ticket.personality = personality
	ticket.visitor_id = visitor_id
	ticket.guest = event_guest
	if ledger.sales>0 and ledger.stock.has(favorite):
		ledger.trade.offer(ticket_id,favorite,int(ledger.book.counts.playtime))
	queue_slot = -1
	avatar.display_goods(ticket.basket)
	_walk(State.ENTERING, aisles.clear_position(waiting_point + DepartmentLayout.origin(home)))
	set_physics_process(true)

func _preference() -> String:
	var choice: String = ShopRules.WINGS[home][0]
	var preferred := String(CustomerTypes.DATA[personality][6])
	if preferred in ShopRules.WINGS[home] and ledger.stock.has(preferred) and rng.randf() < 0.75: return preferred
	if personality == "bargain": return choice
	var weight := 0
	for id: String in ShopRules.WINGS[home]:
		if ledger.stock.has(id):
			var demand := int(ledger.catalog.products[id].demand)
			weight += demand
			if rng.randi_range(1, weight) <= demand:
				choice = id
	return choice

func checkout_head() -> Vector2:
	return ledger.layout.head(home)

func deactivate() -> void:
	if active:
		# A forced pool return must also cancel any outstanding reservation.
		if ledger.tickets.has(ticket_id): ledger.abandon(ticket_id)
		ledger.visits.depart(visitor_id, ticket_id)
	visitor_id = ""
	previous_visits = 0
	visible = false
	active = false
	reaction_left = 0.0
	route.clear()
	set_physics_process(false)

func trim_idle_costume() -> void:
	if active or not avatar.pack: return
	idle_ticks += 1
	if idle_ticks >= 8: avatar.release_spares(true)

func _walk(next: State, destination: Vector2) -> void:
	state = next
	route = aisles.route(position, destination)
	waypoint = 0
	travel_limit = 10.0
	if route.is_empty():
		_leave_failed()

func _leave_failed() -> void:
	ledger.abandon(ticket_id)
	deactivate()

func _idle(next: State, duration: float) -> void:
	state = next
	if next == State.BROWSING: avatar.gesture("browse",duration)
	if next == State.QUEUEING and personality == "impatient": avatar.gesture("impatient",1.4)
	dwell = duration
	route.clear()

func think(delta: float) -> void:
	if not active:
		return
	if state != State.LEAVING and state != State.UNHAPPY:
		patience -= delta
		if state in [State.QUEUEING,State.SELECTING,State.SEARCHING] and ledger.tickets.has(ticket_id): ledger.tickets[ticket_id].wait += delta
		if patience <= 0:
			ledger.abandon(ticket_id)
			avatar.display_goods([])
			reacted.emit()
			avatar.gesture("disappointed",0.85)
			reaction_left = 1.9
			_walk(State.UNHAPPY, door)
			return
	dwell -= delta
	match state:
		State.SELECTING, State.SEARCHING:
			if dwell > 0:
				return
			var requested := favorite
			if not ledger.reserve(ticket_id, requested):
				ledger.tickets[ticket_id].missed = true
				requested = ""
				for id: String in ShopRules.WINGS[home]:
					if id != favorite and ledger.reserve(ticket_id, id):
						requested = id
						break
				if requested.is_empty():
					if not ledger.tickets[ticket_id].basket.is_empty():
						_to_queue()
					else:
						dwell = 0.45
					return
			var offset := Vector2((ticket_id % 3 - 1) * 31, 0)
			_walk(State.TO_SHELF, shelf_points[requested] + offset)
		State.BROWSING:
			if dwell <= 0:
				_idle(State.COLLECTING, 0.15)
		State.COLLECTING:
			if dwell <= 0 and ledger.collect(ticket_id):
				reaction_left = 0.85
				avatar.display_goods(ledger.tickets[ticket_id].basket)
				picked.emit(self,ledger.tickets[ticket_id].basket[-1])
				if ledger.tickets[ticket_id].basket.size() >= wanted:
					_to_queue()
				else:
					favorite = _preference()
					_idle(State.SEARCHING, 0.2)
		State.QUEUEING, State.TO_CHECKOUT:
			if ledger.slot(ticket_id) != queue_slot:
				_follow_queue()

func _to_queue() -> void:
	if ledger.enqueue(ticket_id, home):
		_follow_queue()

func _follow_queue() -> void:
	queue_slot = ledger.slot(ticket_id)
	if queue_slot >= 0:
		_walk(State.TO_CHECKOUT, ledger.layout.queue(home,queue_slot))

func start_payment() -> bool:
	if state != State.QUEUEING or ledger.slot(ticket_id) != 0:
		return false
	_idle(State.PAYING, SCAN_TIME)
	scan_remaining = SCAN_TIME
	return true

func service(delta: float) -> void:
	if state != State.PAYING:
		return
	# The register advances only while attended.
	scan_remaining -= delta
	if scan_remaining <= 0:
		if ledger.checkout(ticket_id) > 0:
			var cleared: Array[String] = []
			avatar.display_goods(cleared)
			avatar.gesture("celebrate",0.5)
			reaction_left = 1.65
			_walk(State.LEAVING, door)

func _physics_process(delta: float) -> void:
	reaction_left = maxf(0.0,reaction_left-delta)
	var movement := Vector2.ZERO
	if waypoint < route.size():
		travel_limit -= delta
		if travel_limit <= 0:
			_leave_failed()
			return
		var previous := position
		position = position.move_toward(route[waypoint], speed * delta)
		movement = (position - previous) / delta
		if position.distance_squared_to(route[waypoint]) < 0.1:
			waypoint += 1
			# The watchdog measures stalled travel between points, including long cross-store routes.
			travel_limit = 10.0
			if waypoint == route.size():
				_arrive()
	avatar.animate(delta, movement, state == State.BROWSING or state == State.PAYING)
	# Animate about the existing foot pivot without touching the path or stride.
	if avatar.animated and reaction_left>0 and not ledger.reduced_motion and state in [State.LEAVING, State.TO_CHECKOUT]:
		var age := (1.65 if state==State.LEAVING else 0.85)-reaction_left
		avatar.animated.rotation = CustomerExpression.lean(personality,age)

func relocate() -> void:
	position = aisles.clear_position(position)
	var ticket := ledger.tickets.get(ticket_id) as StoreLedger.Ticket
	match state:
		State.TO_SHELF,State.BROWSING,State.COLLECTING:
			if ticket and ticket.hold!="":
				var goal := shelf_points[ticket.hold]+Vector2((ticket_id%3-1)*31,0)
				if state==State.TO_SHELF or position.distance_to(goal)>1.0: _walk(State.TO_SHELF,goal)
		State.TO_CHECKOUT,State.QUEUEING,State.PAYING:
			if ticket:
				var slot := ledger.slot(ticket_id)
				if slot>=0 and (state==State.TO_CHECKOUT or position.distance_to(ledger.layout.queue(home,slot))>1.0):
					_follow_queue()
		State.ENTERING: _walk(state,aisles.clear_position(waiting_point+DepartmentLayout.origin(home)))
		_: repath()

func repath() -> void:
	position = aisles.clear_position(position)
	if waypoint < route.size():
		_walk(state, route[-1])

func _arrive() -> void:
	match state:
		State.ENTERING: _idle(State.SELECTING, 0.1)
		State.TO_SHELF: _idle(State.BROWSING, 1.35 if personality == "confused" else (0.22 if personality == "impatient" else 0.45))
		State.TO_CHECKOUT:
			_idle(State.QUEUEING, 0.0)
		State.LEAVING, State.UNHAPPY: deactivate()

## A held unit or insufficient budget cannot count as unmet demand.
func waiting_for() -> String:
	if not active or (state!=State.SELECTING and state!=State.SEARCHING): return ""
	var ticket := ledger.tickets.get(ticket_id) as StoreLedger.Ticket
	if not ticket or not ticket.missed or not ticket.hold.is_empty() or not ticket.basket.is_empty(): return ""
	if not ledger.stock.has(favorite) or ledger.available(favorite)>0: return ""
	return favorite if ledger.current_price(favorite)<=ticket.budget else ""

func looking_for() -> String:
	if not active: return ""
	var ticket := ledger.tickets.get(ticket_id) as StoreLedger.Ticket
	if not ticket: return ""
	if ticket.hold!="": return ticket.hold
	if state==State.ENTERING or state==State.SELECTING or state==State.SEARCHING:
		if ledger.stock.has(favorite) and ticket.total+ledger.current_price(favorite)<=ticket.budget: return favorite
	return ""

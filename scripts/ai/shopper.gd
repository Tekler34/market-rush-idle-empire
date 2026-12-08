class_name MarketShopper
extends Node2D

enum State { ENTERING, SELECTING, TO_SHELF, BROWSING, COLLECTING, SEARCHING, TO_CHECKOUT, QUEUEING, PAYING, LEAVING, UNHAPPY }

var state := State.ENTERING
var active := false
var avatar := ShopAvatar.new()
var ledger: StoreLedger
var aisles: ShopAisles
var shelf_points: Dictionary[String, Vector2] = {}
var ticket_id := 0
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
var thought := ""
var waiting_point := Vector2.ZERO
var home := 0
var door := Vector2.ZERO
const DOOR := Vector2(187, 663)
const HEAD := Vector2(510, 603)

func setup(index: int, store: StoreLedger, map: ShopAisles, fronts: Dictionary[String, Vector2]) -> void:
	ledger = store
	aisles = map
	shelf_points = fronts
	waiting_point = Vector2(305 + (index % 2) * 79, 520 - floori((index % 5) / 2.0) * 94 + (index % 2) * 25)
	add_child(avatar)
	avatar.setup(1 + index % 5)
	deactivate()

func enter(first: bool) -> void:
	active = true
	visible = true
	queue_redraw()
	speed = 168 if first else rng.randf_range(130, 171)
	patience = 120 if first else rng.randf_range(46, 70)
	wanted = 1 if first else rng.randi_range(1, 2)
	home = 0 if first else rng.randi_range(0, ledger.wings - 1)
	door = DOOR + Vector2(680 * home, 0)
	position = door
	favorite = "bread" if first else _preference()
	var price := int(ledger.catalog.products[favorite].sale)
	ticket_id = ledger.open_ticket(12 if first else rng.randi_range(price, price + 20))
	queue_slot = -1
	avatar.display_goods(ledger.tickets[ticket_id].basket)
	_walk(State.ENTERING, waiting_point + Vector2(680 * home, 0))
	set_physics_process(true)

func _preference() -> String:
	var choice: String = ShopRules.WINGS[home][0]
	var weight := 0
	for id: String in ShopRules.WINGS[home]:
		if ledger.stock.has(id):
			var demand := int(ledger.catalog.products[id].demand)
			weight += demand
			if rng.randi_range(1, weight) <= demand:
				choice = id
	return choice

func checkout_head() -> Vector2:
	return HEAD + Vector2(680 * home, 0)

func deactivate() -> void:
	visible = false
	active = false
	thought = ""
	set_physics_process(false)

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
	dwell = duration
	route.clear()

func think(delta: float) -> void:
	if not active:
		return
	if state != State.LEAVING and state != State.UNHAPPY:
		patience -= delta
		if patience <= 0:
			ledger.abandon(ticket_id)
			thought = "…"
			_walk(State.UNHAPPY, door)
			queue_redraw()
			return
	dwell -= delta
	match state:
		State.SELECTING, State.SEARCHING:
			if dwell > 0:
				return
			var requested := favorite
			if not ledger.reserve(ticket_id, requested):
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
				avatar.display_goods(ledger.tickets[ticket_id].basket)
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
		_walk(State.TO_CHECKOUT, checkout_head() + Vector2(-51 * (queue_slot % 8), 34 * mini(1, floori(queue_slot / 8.0))))

func start_payment() -> bool:
	if state != State.QUEUEING or ledger.slot(ticket_id) != 0:
		return false
	_idle(State.PAYING, 0.65)
	scan_remaining = 0.65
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
			thought = "♥"
			queue_redraw()
			_walk(State.LEAVING, door)

func _physics_process(delta: float) -> void:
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
			if waypoint == route.size():
				_arrive()
	avatar.animate(delta, movement, state == State.BROWSING or state == State.PAYING)

func repath() -> void:
	position = aisles.clear_position(position)
	if waypoint < route.size():
		_walk(state, route[-1])

func _arrive() -> void:
	match state:
		State.ENTERING: _idle(State.SELECTING, 0.1)
		State.TO_SHELF: _idle(State.BROWSING, 0.45)
		State.TO_CHECKOUT:
			_idle(State.QUEUEING, 0.0)
		State.LEAVING, State.UNHAPPY: deactivate()

func _draw() -> void:
	if not thought.is_empty():
		draw_circle(Vector2(24, -61), 12, Color("#fff1c9"), true, -1, true)
		draw_string(ThemeDB.fallback_font, Vector2(18, -56), thought, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#b36952"))

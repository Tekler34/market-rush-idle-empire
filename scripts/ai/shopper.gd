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
const DOOR := Vector2(187, 663)
const HEAD := Vector2(510, 603)

func setup(index: int, store: StoreLedger, map: ShopAisles, fronts: Dictionary[String, Vector2]) -> void:
	ledger = store
	aisles = map
	shelf_points = fronts
	waiting_point = Vector2(305 + (index % 2) * 79, 520 - floori(index / 2.0) * 94 + (index % 2) * 25)
	add_child(avatar)
	avatar.setup(1 + index % 5)
	deactivate()

func enter(first: bool) -> void:
	active = true
	visible = true
	queue_redraw()
	position = DOOR
	speed = 168 if first else rng.randf_range(130, 171)
	patience = 120 if first else rng.randf_range(46, 70)
	wanted = 1 if first else rng.randi_range(1, 2)
	var bread_weight := int(ledger.catalog.products.bread.demand)
	var total_weight := bread_weight + int(ledger.catalog.products.milk.demand)
	favorite = "bread" if first or rng.randi_range(1, total_weight) <= bread_weight else "milk"
	ticket_id = ledger.open_ticket(12 if first else rng.randi_range(9, 26))
	queue_slot = -1
	avatar.display_goods(ledger.tickets[ticket_id].basket)
	_walk(State.ENTERING, waiting_point)
	set_physics_process(true)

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
			_walk(State.UNHAPPY, DOOR)
			queue_redraw()
			return
	dwell -= delta
	match state:
		State.SELECTING, State.SEARCHING:
			if dwell > 0:
				return
			var requested := favorite
			if not ledger.reserve(ticket_id, requested):
				requested = "milk" if favorite == "bread" else "bread"
				if not ledger.reserve(ticket_id, requested):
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
					favorite = "milk" if favorite == "bread" else "bread"
					_idle(State.SEARCHING, 0.2)
		State.QUEUEING, State.TO_CHECKOUT:
			if ledger.line.find(ticket_id) != queue_slot:
				_follow_queue()

func _to_queue() -> void:
	if ledger.enqueue(ticket_id):
		_follow_queue()

func _follow_queue() -> void:
	queue_slot = ledger.line.find(ticket_id)
	if queue_slot >= 0:
		_walk(State.TO_CHECKOUT, HEAD + Vector2(-51 * queue_slot, 0))

func start_payment() -> bool:
	if state != State.QUEUEING or ledger.line.is_empty() or ledger.line[0] != ticket_id:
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
			thought = "+"
			queue_redraw()
			_walk(State.LEAVING, DOOR)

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
		draw_string(ThemeDB.fallback_font, Vector2(18, -56), thought, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#397762"))

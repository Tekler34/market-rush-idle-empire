class_name ShopWorld
extends Node2D

const FIXTURE := preload("res://scenes/objects/fixture.tscn")
const SHOPPER := preload("res://scenes/customers/shopper.tscn")
const REACH := 68.0
@export_range(1, 6) var customer_limit := 5
@onready var actors: Node2D = $Actors
@onready var keeper: ShopKeeper = $Actors/Keeper
var ledger := StoreLedger.new()
var aisles := ShopAisles.new()
var fixtures: Array[ShopFixture] = []
var pool: Array[MarketShopper] = []
var shelf_points: Dictionary[String, Vector2] = {}
var till: ShopFixture
var target: ShopFixture
var work_delay := 0.0
var next_spawn := 0.0
var planning := 0.0
var planning_index := 0
var first_spawn := true
var guide := "pickup"

func _ready() -> void:
	_fixture(ShopFixture.Kind.DELIVERY, "bread", Vector2(123, 206))
	_fixture(ShopFixture.Kind.SHELF, "bread", Vector2(522, 206))
	_fixture(ShopFixture.Kind.DELIVERY, "milk", Vector2(123, 404))
	_fixture(ShopFixture.Kind.SHELF, "milk", Vector2(522, 404))
	till = _fixture(ShopFixture.Kind.TILL, "", Vector2(510, 564))
	_wall(Rect2(0, 0, 680, 80))
	_wall(Rect2(0, 676, 680, 64))
	_wall(Rect2(0, 80, 26, 596))
	_wall(Rect2(654, 80, 26, 596))
	aisles.bake(fixtures)
	for i in range(customer_limit):
		var shopper := SHOPPER.instantiate() as MarketShopper
		actors.add_child(shopper)
		shopper.setup(i, ledger, aisles, shelf_points)
		pool.append(shopper)
	ledger.changed.connect(_update_guide)
	ledger.receipt.connect(_show_payment)
	_update_guide()

func _fixture(kind: ShopFixture.Kind, id: String, at: Vector2) -> ShopFixture:
	var fixture := FIXTURE.instantiate() as ShopFixture
	actors.add_child(fixture)
	fixture.configure(kind, id, at, ledger)
	fixtures.append(fixture)
	if kind == ShopFixture.Kind.SHELF:
		shelf_points[id] = at + ShopFixture.APPROACH
	return fixture

func _wall(bounds: Rect2) -> void:
	var wall := StaticBody2D.new()
	var collision := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = bounds.size
	collision.shape = rectangle
	wall.position = bounds.get_center()
	wall.add_child(collision)
	add_child(wall)

func _update_guide() -> void:
	keeper.avatar.display_goods(ledger.carried)
	if target:
		target.highlighted = false
		target.queue_redraw()
	target = null
	if ledger.sales == 0:
		if ledger.stock.bread > 0 or not ledger.line.is_empty() or _has_basket():
			guide = "serve"
			target = till
		elif ledger.carried.has("bread"):
			guide = "restock"
			target = fixtures[1]
		else:
			guide = "pickup"
			target = fixtures[0]
	else:
		guide = "ten" if ledger.sales < 10 else "more"
	if target:
		target.highlighted = true
		target.queue_redraw()

func _has_basket() -> bool:
	for ticket: StoreLedger.Ticket in ledger.tickets.values():
		if not ticket.basket.is_empty():
			return true
	return false

func _physics_process(delta: float) -> void:
	next_spawn -= delta
	if next_spawn <= 0:
		next_spawn = 4.8
		if first_spawn or ledger.sales > 0 or ledger.tickets.is_empty():
			for shopper in pool:
				if not shopper.active:
					shopper.enter(ledger.sales == 0)
					first_spawn = false
					break
	planning += delta
	if planning >= 0.12 / pool.size():
		var elapsed := planning
		planning = 0.0
		pool[planning_index].think(elapsed * pool.size())
		planning_index = (planning_index + 1) % pool.size()
	work_delay = maxf(0, work_delay - delta)
	for fixture in fixtures:
		if not fixture.in_reach(keeper.position, REACH):
			continue
		if fixture.kind == ShopFixture.Kind.TILL:
			_ring_up(delta)
		elif work_delay <= 0:
			var moved := false
			if fixture.kind == ShopFixture.Kind.DELIVERY:
				moved = ledger.pickup(fixture.product)
			else:
				moved = ledger.restock(fixture.product)
			if moved:
				work_delay = float(ledger.catalog.products[fixture.product].restock_time)
				keeper.work_time = work_delay
		break

func _ring_up(delta: float) -> void:
	if ledger.line.is_empty():
		return
	for shopper in pool:
		if shopper.active and shopper.ticket_id == ledger.line[0]:
			shopper.start_payment()
			if shopper.state == MarketShopper.State.PAYING:
				keeper.work_time = 0.25
				shopper.service(delta)
			break

func _show_payment(amount: int) -> void:
	var tag := Label.new()
	tag.text = "+%d" % amount
	tag.add_theme_color_override("font_color", Color("#ffe4a0"))
	tag.add_theme_constant_override("outline_size", 7)
	tag.add_theme_color_override("font_outline_color", Color("#386754"))
	tag.add_theme_font_size_override("font_size", 31)
	tag.position = till.position + Vector2(23, -70)
	tag.z_index = 8
	add_child(tag)
	var tween := create_tween().set_parallel()
	tween.tween_property(tag, "position:y", tag.position.y - 37, 0.85)
	tween.tween_property(tag, "modulate:a", 0.0, 0.35).set_delay(0.55)
	tween.chain().tween_callback(tag.queue_free)

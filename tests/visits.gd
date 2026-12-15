extends SceneTree

var checks := 0
var failures := 0
const MAIN := preload("res://scenes/main/shop.tscn")

func _initialize() -> void:
	run.call_deferred()

func verify(ok: bool,detail: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(detail)

func run() -> void:
	for id: String in CustomerTypes.DATA:
		var screen := MAIN.instantiate()
		screen.save_prefix = ""
		var w := screen.get_node("ShopView/Store") as ShopWorld
		w.seed_override = 137
		var s := w.ledger
		s.xp = 60
		s.sales = 60
		s.units_sold = 60
		s.staff.cashier = 1
		s.stock.bread = 8
		s.stock.milk = 8
		root.add_child(screen)
		w.next_spawn = 1000
		var event_id := ""
		for e: String in ShiftEvents.GUEST:
			if ShiftEvents.GUEST[e] == id: event_id=e
		if event_id != "": ShiftEvents.begin(s,event_id,0)
		var customer := w.pool[0]
		customer.enter(false,id)
		var serial := customer.ticket_id
		var wanted := customer.wanted
		for tick in range(60*80):
			await physics_frame
			if not customer.active: break
		verify(not customer.active and not s.tickets.has(serial) and s.line.is_empty(),"guest leaves "+id)
		verify(s.sales==61 and s.units_sold>60 and s.book.counts.auto==1,"real cashier payment "+id)
		var visitor := VisitBook.identity(id, 1)
		verify(s.visits.size()==1 and s.visits.count_for(visitor)==1 and s.visits.last_sale_for(visitor)==61,"one paid visit per basket "+id)
		verify(s.stock.bread+s.stock.milk+(s.units_sold-60)==16 and s.holds.bread+s.holds.milk==0,"no invented/lost stock "+id)
		if id in ["bulk","millionaire"]: verify(s.units_sold-60==wanted and wanted>=3,"valid large basket "+id)
		if event_id!="": verify(s.book.event.is_empty() and s.book.counts.events==1,"actual event receipt "+event_id)
		screen.queue_free()
		await process_frame
	print("Personality visits: %d checks, %d failures" % [checks,failures])
	quit(int(failures>0))

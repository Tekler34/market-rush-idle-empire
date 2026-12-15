class_name StoreLedger
extends RefCounted

signal checkpoint
signal changed
signal receipt(amount: int)
signal investment(kind: String, id: String)

class Ticket:
	var personality := "regular"
	var visitor_id := ""
	var missed := false
	var wait := 0.0
	var guest := false
	var automated := false
	var quoted := 0
	var lane := 0
	var hold: String = ""
	var basket: Array[String] = []
	var budget: int
	var total: int = 0

const CARRY_LIMIT := 4
const STARTERS: Array[String] = ["bread", "milk"]
const RETURN_POINTS_CAP := 20
var catalog := ProductCatalog.new()
var book := ShiftBook.new()
var trade := TradeDay.new()
var visits := VisitBook.new()
var layout := ShopLayout.new()
var style := MarketPresentation.new()
var money := 250
var sales := 0
var units_sold := 0
var abandoned := 0
var carried: Array[String] = []
var stock: Dictionary[String, int] = {"bread": 0, "milk": 0}
var capacity: Dictionary[String, int] = {"bread": 8, "milk": 8}
var returns: Dictionary[String, int] = {"bread": 0, "milk": 0}
var holds: Dictionary[String, int] = {"bread": 0, "milk": 0}
var tickets: Dictionary[int, Ticket] = {}
var line: Array[int] = []
var _serial := 0
var xp := 0
var wings := 1
var staff: Dictionary[String, int] = {}
var upgrades: Dictionary[String, int] = {}
var depot: Dictionary[String, int] = {"bread": 0, "milk": 0}
var staff_bag: Array[String] = []
var language := "tr" if TranslationServer.get_locale().begins_with("tr") else "en"
var reduced_motion := false
var last_active_utc := 0
var boost_time := 0.0

func effective_reputation() -> int:
	return mini(100,book.reputation + (8 if book.event.get("id","") == "social" else 0))

## Recent service can recover after poor visits. Paid returns are permanent.
## Only the original service rating affects traffic, stars and offline trading.
func neighborhood_service() -> int:
	return roundi(book.reputation * (100 - RETURN_POINTS_CAP) / 100.0)

func return_points() -> int:
	return mini(RETURN_POINTS_CAP, visits.repeat_visits())

func neighborhood_reputation() -> int:
	return neighborhood_service() + return_points()

func level() -> int:
	return ShopRules.level_for(xp)

func rank_of(kind: String, id: String) -> int:
	match kind:
		"staff": return staff.get(id, 0)
		"upgrade": return upgrades.get(id, 0)
		"wing": return wings
		"product": return int(stock.has(id))
	return -1

func price(kind: String, id: String) -> int:
	var rank := rank_of(kind, id)
	match kind:
		"staff":
			if ShopRules.ROLES.has(id) and rank < ShopRules.MAX_SKILL:
				return int(ShopRules.ROLES[id]) * (rank + 1)
		"upgrade":
			if ShopRules.UPGRADES.has(id) and rank < ShopRules.MAX_UPGRADE:
				return int(ShopRules.UPGRADES[id]) * (rank + 1)
		"wing":
			if id == "east" and wings < ShopRules.WINGS.size():
				return ShopRules.WING_COST[wings]
		"product":
			if catalog.products.has(id) and rank == 0:
				return int(catalog.products[id].purchase) * 7
	return -1

func required_level(kind: String, id: String) -> int:
	match kind:
		"staff": return ShopRules.ROLE_LEVEL.get(id, 99)
		"upgrade": return 2
		"wing": return ShopRules.WING_LEVEL[mini(wings, ShopRules.WING_LEVEL.size() - 1)]
		"product": return ShopRules.WING_LEVEL[maxi(0, ShopRules.wing_for(id))]
	return 99

func can_buy(kind: String, id: String, expected: int) -> bool:
	var cost := price(kind, id)
	return (expected == rank_of(kind, id) and cost > 0 and money - cost >= ShopRules.FLOAT_CASH
		and level() >= required_level(kind, id) and (kind != "product" or ShopRules.wing_for(id) < wings))

func buy(kind: String, id: String, expected: int) -> bool:
	if not can_buy(kind, id, expected):
		return false
	money -= price(kind, id)
	match kind:
		"staff": staff[id] = expected + 1
		"upgrade":
			upgrades[id] = expected + 1
			if id == "shelf":
				for product: String in stock:
					capacity[product] = shelf_limit()
		"wing":
			activate_product(ShopRules.WINGS[wings][0])
			wings += 1
		"product": activate_product(id)
	match kind:
		"staff":
			if expected == 0:
				book.add("employees")
				if id == "cashier": book.add("cashier")
		"upgrade":
			book.add("upgrades")
			if id == "shelf": book.add("shelf")
		"wing":
			book.add("expansions")
			book.add("products")
		"product": book.add("products")
	investment.emit(kind, id)
	changed.emit()
	return true

func activate_product(id: String) -> void:
	stock[id] = 0
	capacity[id] = shelf_limit()
	holds[id] = 0
	returns[id] = 0
	depot[id] = 0

func shelf_limit() -> int:
	return 8 + 4 * upgrades.get("shelf", 0)

func carry_limit() -> int:
	return CARRY_LIMIT + 2 * upgrades.get("carry", 0)

func depot_limit() -> int:
	return 4 + 4 * upgrades.get("depot", 0)

func bulk_delivery(id: String, count: int) -> int:
	if not depot.has(id):
		return 0
	var cost := int(catalog.products[id].purchase)
	var quantity := mini(count, mini(depot_limit() - depot[id], floori(float(money - ShopRules.FLOAT_CASH) / cost)))
	if quantity <= 0:
		return 0
	depot[id] += quantity
	money -= quantity * cost
	changed.emit()
	return quantity

func take_unit(id: String, bag: Array[String], limit: int) -> bool:
	if not stock.has(id) or bag.size() >= limit:
		return false
	if carried.count(id) + staff_bag.count(id) >= capacity[id] - stock[id]:
		return false
	var data := catalog.products[id]
	if returns[id] > 0:
		returns[id] -= 1
	elif depot[id] > 0:
		depot[id] -= 1
	elif money >= int(data.purchase):
		money -= int(data.purchase)
	else:
		return false
	bag.append(id)
	changed.emit()
	return true

func pickup(id: String) -> bool:
	if not take_unit(id, carried, carry_limit()): return false
	if book.counts.pickup == 0: book.add("pickup")
	return true

func restock(id: String) -> bool:
	if not put_unit(id, carried): return false
	if book.counts.restock == 0: book.add("restock")
	return true

func put_unit(id: String, bag: Array[String]) -> bool:
	if not bag.has(id) or not stock.has(id) or stock[id] >= capacity[id]:
		return false
	bag.erase(id)
	stock[id] += 1
	changed.emit()
	return true

func open_ticket(budget: int) -> int:
	_serial += 1
	var ticket := Ticket.new()
	ticket.budget = maxi(0, budget)
	tickets[_serial] = ticket
	return _serial

func available(id: String) -> int:
	return stock.get(id, 0) - holds.get(id, 0)

func current_price(id: String) -> int:
	var regular := int(catalog.products[id].sale)
	if book.event.get("id","") == "night":
		return maxi(int(catalog.products[id].purchase)+1,floori(regular*0.85))
	return regular

func reserve(ticket_id: int, id: String) -> bool:
	var ticket := tickets.get(ticket_id) as Ticket
	if not ticket or not ticket.hold.is_empty() or available(id) <= 0 or line.has(ticket_id):
		return false
	var price_now := current_price(id)
	if ticket.total + price_now > ticket.budget:
		return false
	# An out-of-stock substitution becomes the guest's real order.
	if trade.featured==ticket_id and ticket.basket.is_empty(): trade.requested = id
	holds[id] += 1
	ticket.quoted = price_now
	ticket.hold = id
	changed.emit()
	return true

func collect(ticket_id: int) -> bool:
	var ticket := tickets.get(ticket_id) as Ticket
	if not ticket or ticket.hold.is_empty():
		return false
	var id := ticket.hold
	holds[id] -= 1
	stock[id] -= 1
	ticket.hold = ""
	ticket.basket.append(id)
	ticket.total += ticket.quoted
	changed.emit()
	return true

func enqueue(ticket_id: int, lane: int = 0) -> bool:
	var ticket := tickets.get(ticket_id) as Ticket
	if not ticket or ticket.basket.is_empty() or not ticket.hold.is_empty() or line.has(ticket_id):
		return false
	if lane < 0 or lane >= wings:
		return false
	ticket.lane = lane
	line.append(ticket_id)
	changed.emit()
	return true

func slot(ticket_id: int) -> int:
	if not tickets.has(ticket_id):
		return -1
	var n := 0
	for other in line:
		if other == ticket_id:
			return n
		if tickets[other].lane == tickets[ticket_id].lane:
			n += 1
	return -1

func checkout(ticket_id: int) -> int:
	if slot(ticket_id) != 0:
		return 0
	var ticket := tickets[ticket_id]
	var amount := ticket.total
	money += amount
	sales += 1
	units_sold += ticket.basket.size()
	xp += 1
	var cost := 0
	for id in ticket.basket: cost += int(catalog.products[id].purchase)
	var line_length := line.size()-1
	line.erase(ticket_id)
	tickets.erase(ticket_id)
	# Both cashier and manual sales come through this single commit point.
	# Record the actual last item, including a substitute, before any notices.
	if not ticket.visitor_id.is_empty():
		visits.record(ticket.visitor_id, ticket.basket[-1], sales, stock)
	trade.paid(ticket_id,ticket.basket,amount,cost,int(book.counts.playtime))
	book.add("sales")
	book.add("units",ticket.basket.size())
	book.add("revenue",amount)
	book.add("profit",maxi(0,amount-cost))
	if ticket.automated: book.add("auto")
	if ticket.personality == "vip": book.add("vip")
	if ticket.personality == "golden": book.add("golden")
	book.score(ticket.wait,ticket.missed,line_length,int(upgrades.get("efficiency",0)),true)
	ShiftEvents.paid(self,ticket.personality,ticket.guest)
	changed.emit()
	receipt.emit(amount)
	return amount

func abandon(ticket_id: int) -> void:
	var ticket := tickets.get(ticket_id) as Ticket
	if not ticket:
		return
	if not ticket.hold.is_empty():
		holds[ticket.hold] -= 1
	for id: String in ticket.basket:
		returns[id] += 1
	line.erase(ticket_id)
	tickets.erase(ticket_id)
	trade.release(ticket_id,int(book.counts.playtime))
	book.score(ticket.wait,ticket.missed,line.size(),0,false)
	abandoned += 1
	changed.emit()

# A failed disk commit restores the exact live state, including active tickets.
func claim(id: String,date_token: String,saves: ShopSave) -> bool:
	var amount := book.reward(id,date_token)
	if amount <= 0: return false
	var before := book.snapshot()
	var flags := book.daily_claims if ShiftBook.MISSIONS.has(id) and ShiftBook.MISSIONS[id][0] == "daily" else book.claims
	flags[id] = true
	money += amount
	book.set_block_signals(true)
	book.add("claims")
	book.set_block_signals(false)
	if saves and not saves.save(self):
		money -= amount
		book.load_data(before)
		return false
	book.announce_committed(before)
	book.notice.emit("reward",id)
	changed.emit()
	return true

func prepare_offline(now: int,saves: ShopSave) -> bool:
	if not book.pending.is_empty(): return true
	var plan := OfflineShift.estimate(self,now)
	if plan.is_empty(): return false
	var original := [stock.duplicate(),depot.duplicate(),returns.duplicate(),last_active_utc]
	stock.assign(plan.stock)
	depot.assign(plan.depot)
	returns.assign(plan.returns)
	book.pending = plan.summary
	last_active_utc = maxi(now,last_active_utc)
	if saves and not saves.save(self):
		stock.assign(original[0])
		depot.assign(original[1])
		returns.assign(original[2])
		last_active_utc = original[3]
		book.pending = {}
		return false
	return true

func claim_offline(saves: ShopSave) -> bool:
	if book.pending.is_empty(): return false
	var before := book.snapshot()
	var result := book.pending
	book.pending = {}
	var earned := int(result.net)
	var customers := int(result.customers)
	var items := int(result.items)
	money += earned
	sales += customers
	xp += customers
	units_sold += items
	if not book.event.is_empty(): book.event.start = int(book.event.start)+customers
	book.set_block_signals(true)
	book.add("sales",customers)
	book.add("auto",customers)
	book.add("units",items)
	book.add("profit",int(result.margin))
	book.add("revenue",int(result.revenue))
	book.add("offline",earned)
	book.set_block_signals(false)
	if saves and not saves.save(self):
		money -= earned
		sales -= customers
		xp -= customers
		units_sold -= items
		book.load_data(before)
		return false
	book.announce_committed(before)
	book.notice.emit("reward","offline")
	changed.emit()
	return true

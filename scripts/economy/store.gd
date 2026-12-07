class_name StoreLedger
extends RefCounted

signal changed
signal receipt(amount: int)

class Ticket:
	var hold: String = ""
	var basket: Array[String] = []
	var budget: int
	var total: int = 0

const CARRY_LIMIT := 4
const STARTERS: Array[String] = ["bread", "milk"]
var catalog := ProductCatalog.new()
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

func pickup(id: String) -> bool:
	if not stock.has(id) or carried.size() >= CARRY_LIMIT:
		return false
	var data := catalog.products[id]
	if carried.count(id) >= mini(int(data.stack_size), capacity[id] - stock[id]):
		return false
	if returns[id] > 0:
		returns[id] -= 1
	elif money >= int(data.purchase):
		money -= int(data.purchase)
	else:
		return false
	carried.append(id)
	changed.emit()
	return true

func restock(id: String) -> bool:
	if not carried.has(id) or stock[id] >= capacity[id]:
		return false
	carried.erase(id)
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

func reserve(ticket_id: int, id: String) -> bool:
	var ticket := tickets.get(ticket_id) as Ticket
	if not ticket or not ticket.hold.is_empty() or available(id) <= 0 or line.has(ticket_id):
		return false
	if ticket.total + int(catalog.products[id].sale) > ticket.budget:
		return false
	holds[id] += 1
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
	ticket.total += int(catalog.products[id].sale)
	changed.emit()
	return true

func enqueue(ticket_id: int) -> bool:
	var ticket := tickets.get(ticket_id) as Ticket
	if not ticket or ticket.basket.is_empty() or not ticket.hold.is_empty() or line.has(ticket_id):
		return false
	line.append(ticket_id)
	changed.emit()
	return true

func checkout(ticket_id: int) -> int:
	if line.is_empty() or line[0] != ticket_id or not tickets.has(ticket_id):
		return 0
	var ticket := tickets[ticket_id]
	var amount := ticket.total
	money += amount
	sales += 1
	units_sold += ticket.basket.size()
	line.pop_front()
	tickets.erase(ticket_id)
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
	abandoned += 1
	changed.emit()

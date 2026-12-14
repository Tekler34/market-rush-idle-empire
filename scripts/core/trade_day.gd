class_name TradeDay
extends RefCounted
## Receipt analytics use the shop's 06:00 clock. No payout, RNG or wall clock.
const LENGTH := 240
const GAP := 12
const BREAK := 12

var today := _empty(1)
var previous := {}
var streak := 0
var last_sale := 0
var completed_at := -1
var next_offer := 0
# The featured visitor is ephemeral like every other unpaid ticket.
var featured := 0
var requested := ""

static func _empty(number: int) -> Dictionary:
	return {"number":number,"sales":0,"units":0,"revenue":0,"cost":0,"orders":0,
		"best":0,"items":{},"partial":false}

static func number_at(play: int) -> int:
	@warning_ignore("integer_division")
	return play / LENGTH + 1

func advance(play: int) -> bool:
	if play-last_sale > GAP: streak = 0
	var number := number_at(play)
	if number <= int(today.number): return false
	previous = today if int(today.number)==number-1 else _empty(number-1)
	today = _empty(number)
	streak = 0
	completed_at = -1
	return true

func offer(ticket: int, product: String, play: int) -> void:
	if featured == 0 and play >= next_offer:
		featured = ticket
		requested = product

func release(ticket: int, play: int) -> void:
	if featured != ticket: return
	featured = 0
	requested = ""
	next_offer = play + BREAK

func paid(ticket: int, basket: Array[String], amount: int, cost: int, play: int) -> void:
	advance(play)
	streak += 1
	last_sale = play
	today.best = maxi(streak,int(today.best))
	today.sales += 1
	today.revenue += amount
	today.cost += cost
	today.units += basket.size()
	for id in basket:
		today.items[id] = int(today.items.get(id,0))+1
	if featured == ticket:
		if requested in basket:
			today.orders += 1
			completed_at = play
		release(ticket,play)

func snapshot() -> Dictionary:
	return {"today":today.duplicate(true),"previous":previous.duplicate(true),
		"streak":streak,"last":last_sale,"next":next_offer}

func restore(data: Dictionary, play: int) -> void:
	featured = 0
	requested = ""
	completed_at = -1
	today = data.get("today",_empty(number_at(play))).duplicate(true)
	if data.is_empty(): today.partial = play % LENGTH != 0
	previous = data.get("previous",{}).duplicate(true)
	# Godot JSON decodes number fields as floats. Restore the integer ledger contract.
	for row: Dictionary in [today,previous]:
		if row.is_empty(): continue
		for key: String in ["number","sales","units","revenue","cost","orders","best"]:
			row[key] = int(row[key])
		for product: String in row.items:
			row.items[product] = int(row.items[product])
	streak = int(data.get("streak",0))
	last_sale = int(data.get("last",0))
	next_offer = int(data.get("next",0))
	advance(play)

static func _valid_row(row: Variant, products: Dictionary, day: int) -> bool:
	if not row is Dictionary or row.size()!=9 or not row.get("items") is Dictionary: return false
	if not row.get("partial") is bool or not ShiftBook.whole(row.get("number")) or row.number!=day or day<1: return false
	for key: String in ["sales","units","revenue","cost","orders","best"]:
		if not ShiftBook.whole(row.get(key)): return false
	if row.sales>row.units or row.cost>row.revenue or row.best>row.sales or row.orders>row.sales: return false
	if (row.sales==0)!=(row.best==0) or (row.sales==0)!=(row.units==0): return false
	var total := 0
	for id: String in row.items:
		if not products.has(id) or not ShiftBook.whole(row.items[id],int(row.units)) or row.items[id]==0: return false
		total += int(row.items[id])
	return total==row.units

static func valid(data: Variant, products: Dictionary, play: int) -> bool:
	if not data is Dictionary or data.size()!=5 or not data.get("previous") is Dictionary: return false
	if not _valid_row(data.get("today"),products,number_at(play)): return false
	if not data.previous.is_empty() and not _valid_row(data.previous,products,number_at(play)-1): return false
	if not ShiftBook.whole(data.get("last"),play) or not ShiftBook.whole(data.get("next"),play+BREAK): return false
	return ShiftBook.whole(data.get("streak"),int(data.today.best))

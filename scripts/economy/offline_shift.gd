class_name OfflineShift
extends RefCounted

const LIMIT := 8 * 3600
# Trade in discrete service slots. Reinvest settled receipts within this shift.
static func estimate(s: StoreLedger, now: int) -> Dictionary:
	if not s.staff.has("cashier") or not s.staff.has("stocker") or now <= s.last_active_utc or s.last_active_utc <= 0:
		return {}
	var away := mini(now-s.last_active_utc,LIMIT)
	if away < 60: return {}
	var shelf := s.stock.duplicate()
	var depot := s.depot.duplicate()
	var returns := s.returns.duplicate()
	var wallet := s.money
	var revenue := 0
	var costs := 0
	var goods := 0
	var customers := 0
	var items := 0
	var ids := s.stock.keys()
	ids.sort()
	var skill := int(s.staff.stocker)+int(s.staff.cashier)+int(s.upgrades.get("efficiency",0))+int(s.staff.get("manager",0))
	var handling := int(s.upgrades.get("staff_stride",0)) + (s.shelf_limit()-8)/4 + int(s.staff.get("warehouse",0))
	var interval := maxi(14,48 - handling - maxi(0,s.book.reputation-70)/10 - skill*2 - mini(s.wings,4)*2 - int(s.upgrades.get("scan",0))*2 - int(s.upgrades.get("traffic",0)))
	var slots := floori(float(away)/interval)
	var demand := 0
	for id: String in ids: demand += int(s.catalog.products[id].demand)
	for i in range(slots):
		var cursor := (i*31) % maxi(1,demand)
		var preferred := 0
		for j in range(ids.size()):
			cursor -= int(s.catalog.products[ids[j]].demand)
			if cursor < 0:
				preferred = j
				break
		var served := false
		for j in range(ids.size()):
			var id: String = ids[(preferred+j)%ids.size()]
			var data := s.catalog.products[id]
			var units := mini(1 + int(s.staff.stocker)/2, s.capacity[id])
			var sold := 0
			for unit in range(units):
				var expense := 1 # One coin per handled item, including till and stocking labor.
				if shelf[id] > s.holds[id]: shelf[id] -= 1
				elif returns[id] > 0: returns[id] -= 1
				elif depot[id] > 0: depot[id] -= 1
				elif s.staff.has("warehouse") and wallet >= ShopRules.FLOAT_CASH + int(data.purchase) + expense:
					expense += int(data.purchase)
				else: break
				if wallet + int(data.sale) < expense: break
				revenue += int(data.sale)
				costs += expense
				goods += int(data.purchase)
				wallet += int(data.sale)-expense
				sold += 1
			if sold > 0:
				customers += 1
				items += sold
				served = true
				break
		if not served: break
	if items == 0: return {}
	return {"stock":shelf,"depot":depot,"returns":returns,"summary":{"away":away,"customers":customers,"items":items,"revenue":revenue,"costs":costs,"net":revenue-costs,"margin":maxi(0,revenue-goods-items)}}

static func valid(d: Dictionary) -> bool:
	if d.is_empty(): return true
	for key: String in ["away","customers","items","revenue","costs","net","margin"]:
		if not ShiftBook.whole(d.get(key)): return false
	return d.away >= 60 and d.away <= LIMIT and d.customers > 0 and d.customers <= d.items and d.items <= LIMIT and d.net == d.revenue-d.costs and d.margin <= d.revenue

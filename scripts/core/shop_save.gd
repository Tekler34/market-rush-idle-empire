class_name ShopSave
extends RefCounted

const VERSION := 4
const MAX_BYTES := 256 * 1024
var base: String
var generation := 0
var active_slot := -1
var read_only := false

func _init(prefix := "user://market") -> void:
	base = prefix

func snapshot(s: StoreLedger) -> Dictionary:
	# Customers and routes restart at the door. Move their unpaid goods and the
	# stocker's load back to receiving in the snapshot only.
	s.style.sync(s)
	s.trade.advance(int(s.book.counts.playtime))
	var refunds := s.returns.duplicate()
	for ticket: StoreLedger.Ticket in s.tickets.values():
		for id in ticket.basket:
			refunds[id] += 1
	for id in s.staff_bag:
		refunds[id] += 1
	var data := {"version": VERSION, "money": s.money, "sales": s.sales, "units": s.units_sold,
		"xp": s.xp, "level": s.level(), "wings": s.wings, "staff": s.staff.duplicate(),
		"upgrades": s.upgrades.duplicate(), "stock": s.stock.duplicate(), "returns": refunds,
		"depot": s.depot.duplicate(), "carried": s.carried.duplicate(), "language": s.language,
		"reduced_motion": s.reduced_motion, "style":s.style.values.duplicate(), "book":s.book.snapshot(), "trade":s.trade.snapshot(), "layout":s.layout.changes.duplicate(true), "utc": maxi(s.last_active_utc,int(Time.get_unix_time_from_system()))}
	if s.visits.size() > 0: data["visits"] = s.visits.snapshot()
	return data

func save(s: StoreLedger) -> bool:
	if read_only:
		return false
	var data := snapshot(s)
	var body := JSON.stringify(data)
	var next := 1 if active_slot == 0 else 0
	var file_path := base + "." + str(next)
	var tmp := file_path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if not f:
		return false
	f.store_string(JSON.stringify({"generation": generation + 1, "body": body,
		"digest": ("%d|" % (generation + 1) + body).sha256_text()}))
	f.flush()
	var status := f.get_error()
	f.close()
	if status != OK or _read(tmp, s).is_empty():
		return false
	# Replacing the inactive slot never disturbs the last committed generation.
	if DirAccess.rename_absolute(tmp, file_path) != OK:
		return false
	generation += 1
	active_slot = next
	s.last_active_utc = data.utc
	return true

func restore(s: StoreLedger) -> bool:
	var chosen: Dictionary = {}
	for index in range(2):
		var entry := _read(base + "." + str(index), s)
		if not entry.is_empty() and (chosen.is_empty() or entry.generation > chosen.generation):
			chosen = entry
			active_slot = index
	if chosen.is_empty():
		return false
	generation = int(chosen.generation)
	var d: Dictionary = chosen.data
	s.money = int(d.money)
	s.sales = int(d.sales)
	s.units_sold = int(d.units)
	s.xp = int(d.xp)
	s.wings = int(d.wings)
	s.language = d.language
	s.reduced_motion = d.reduced_motion
	s.last_active_utc = int(d.utc)
	_copy_counts(s.staff, d.staff)
	_copy_counts(s.upgrades, d.upgrades)
	s.tickets.clear()
	s.line.clear()
	s.staff_bag.clear()
	s.stock.clear()
	s.depot.clear()
	s.capacity.clear()
	s.holds.clear()
	s.returns.clear()
	for id: String in d.stock:
		s.activate_product(id)
		s.stock[id] = int(d.stock[id])
		s.returns[id] = int(d.returns[id])
		s.depot[id] = int(d.depot[id])
	s.carried.assign(d.carried)
	s.layout = chosen.layout
	s.visits = chosen.visits
	s.book.load_data(d.book)
	s.trade.restore(d.get("trade",{}),int(s.book.counts.playtime))
	s.style.values = d.style.duplicate()
	for key: String in ["master","effects","music","unlocks"]: s.style.values[key] = int(s.style.values[key])
	s.style.sync(s)
	# Transient shoppers restart at the door, including an event visitor.
	if not s.book.event.is_empty(): s.book.event.sent = false
	return true

func _copy_counts(target: Dictionary[String, int], source: Dictionary) -> void:
	target.clear()
	for key: String in source:
		target[key] = int(source[key])

func _read(path: String, s: StoreLedger) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if not f or f.get_length() > MAX_BYTES:
		return {}
	var parser := JSON.new()
	if parser.parse(f.get_as_text()) != OK or not parser.data is Dictionary:
		return {}
	var envelope: Dictionary = parser.data
	for key: String in ["generation", "body", "digest"]:
		if not envelope.has(key):
			return {}
	if not _number(envelope.generation, 1) or not envelope.body is String:
		return {}
	if ("%d|" % int(envelope.generation) + String(envelope.body)).sha256_text() != envelope.digest:
		return {}
	if parser.parse(envelope.body) != OK or not parser.data is Dictionary:
		return {}
	var d: Dictionary = parser.data
	if not _number(d.get("version"), 1):
		return {}
	if int(d.version) > VERSION:
		read_only = true
		return {}
	if int(d.version) == 1:
		var defaults := snapshot(StoreLedger.new())
		for key: String in ["money", "sales", "units", "carried", "stock", "returns", "utc"]:
			if not d.has(key):
				return {}
			defaults[key] = d[key]
		defaults.xp = d.sales
		if not _number(defaults.xp):
			return {}
		defaults.level = ShopRules.level_for(int(defaults.xp))
		d = defaults
		d.version = 2
	if int(d.version) == 2:
		if not _valid(d,s): return {}
		var legacy := ShiftBook.new()
		legacy.add("sales",int(d.sales))
		legacy.add("units",int(d.units))
		legacy.add("employees",d.staff.size())
		legacy.add("cashier",int(d.staff.has("cashier")))
		legacy.add("expansions",int(d.wings)-1)
		legacy.add("products",d.stock.size()-2)
		for id: String in d.upgrades: legacy.add("upgrades",int(d.upgrades[id]))
		legacy.add("shelf",int(d.upgrades.get("shelf",0)))
		if d.sales > 0:
			for key: String in ["move","pickup","restock"]: legacy.add(key)
		d.book = legacy.snapshot()
		d.version = 3
	if int(d.version) == 3:
		d.style = MarketPresentation.DEFAULTS.duplicate()
		d.version = VERSION
	if not MarketPresentation.valid(d.get("style")): return {}
	if not d.get("book") is Dictionary or not s.book.valid(d.book): return {}
	if not _valid(d, s):
		return {}
	if d.has("trade") and not TradeDay.valid(d.trade,d.stock,int(d.book.counts.playtime)): return {}
	var layout := ShopLayout.decode(d.get("layout",{}),d.stock,int(d.wings))
	if not layout: return {}
	# Earlier saves have no visitor attribution. Never infer names from sales.
	var visits := VisitBook.decode(d.get("visits",{}),d.stock,int(d.sales))
	if not visits: return {}
	return {"generation": int(envelope.generation), "data": d, "layout":layout, "visits":visits}

func _number(value: Variant, minimum := 0, maximum := 9007199254740991) -> bool:
	return ((value is int or value is float) and value >= minimum and value <= maximum and int(value) == value)

func _valid(d: Dictionary, s: StoreLedger) -> bool:
	for key: String in ["money", "sales", "units", "xp", "level", "wings", "utc"]:
		if not _number(d.get(key)):
			return false
	if d.wings < 1 or d.wings > ShopRules.WINGS.size() or d.level != ShopRules.level_for(int(d.xp)):
		return false
	if d.level < ShopRules.WING_LEVEL[int(d.wings) - 1] or d.units < d.sales or d.sales != d.xp:
		return false
	if not d.get("language") in ["en", "tr"] or not d.get("reduced_motion") is bool or not d.get("carried") is Array:
		return false
	for key: String in ["staff", "upgrades", "stock", "returns", "depot"]:
		if not d.get(key) is Dictionary:
			return false
	for role: String in d.staff:
		if not ShopRules.ROLES.has(role) or not _number(d.staff[role], 1, ShopRules.MAX_SKILL):
			return false
		if d.level < ShopRules.ROLE_LEVEL[role]:
			return false
	if not d.upgrades.is_empty() and d.level < 2:
		return false
	for id: String in d.upgrades:
		if not ShopRules.UPGRADES.has(id) or not _number(d.upgrades[id], 1, ShopRules.MAX_UPGRADE):
			return false
	if d.carried.size() > 4 + 2 * int(d.upgrades.get("carry", 0)):
		return false
	for product: Variant in d.carried:
		if not product is String or not d.stock.has(product):
			return false
	for id: String in StoreLedger.STARTERS:
		if not d.stock.has(id):
			return false
	for wing in range(int(d.wings)):
		if not d.stock.has(ShopRules.WINGS[wing][0]):
			return false
	if d.stock.size() != d.depot.size() or d.stock.size() != d.returns.size():
		return false
	for id: String in d.stock:
		if not s.catalog.products.has(id) or ShopRules.wing_for(id) >= d.wings:
			return false
		if not _number(d.stock[id], 0, 8 + 4 * int(d.upgrades.get("shelf", 0))):
			return false
		if not _number(d.depot.get(id), 0, 4 + 4 * int(d.upgrades.get("depot", 0))) or not _number(d.returns.get(id)):
			return false
	return true

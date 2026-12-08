class_name ShiftBook
extends RefCounted

signal notice(kind: String, key: String)
# Each collection series has three independently claimable stamps.
const SERIES := {
	"sales":[10,100,500], "units":[50,300,1500], "revenue":[1000,5000,20000],
	"profit":[250,1500,7500], "employees":[1,2,4], "upgrades":[1,8,24],
	"expansions":[1,2,4], "products":[3,6,11], "happy":[5,50,250],
	"vip":[1,10,40], "rare":[1,8,30], "events":[1,10,50],
	"auto":[10,100,500], "chicken":[1,3,10], "golden":[1,3,9],
	"offline":[50,500,5000]
}
const MISSIONS := {
	"move":["tutorial","move",1,1], "load":["tutorial","pickup",1,1],
	"fill":["tutorial","restock",1,1], "receipt":["tutorial","sales",1,2],
	"collect":["tutorial","claims",1,1], "tools":["tutorial","upgrades",1,3],
	"team":["tutorial","cashier",1,4], "newwing":["tutorial","expansions",1,6],
	"ten":["main","sales",10,4], "fifty":["main","units",50,5],
	"thousand":["main","revenue",1000,8], "shelf":["main","shelf",1,4],
	"range":["expansion","products",4,8], "branch":["expansion","expansions",2,12],
	"guest":["challenge","vip",1,5], "stars":["challenge","highest",95,8],
	"rush":["event","friday",1,6], "hen":["event","chicken",1,4],
	"shift":["daily","sales",10,3], "basket":["daily","units",20,3]
}
const STAT_KEYS := ["sales","units","revenue","profit","employees","upgrades","expansions","playtime","rare","events","badges","highest","offline"]
const EXTRA := ["cashier","shelf","move","pickup","restock","claims","friday","auto","happy","vip","golden","chicken","products"]
var counts := {}
var claims := {}
var badges := {}
var daily_claims := {}
var day := ""
var baseline := {}
var reputation := 70
var skip := false
var sound := true
var haptics := true
var pending := {}
var event := {}
var cooldowns := {}
var next_event := 75
var last_rare := ""
var revision := 0

func _init() -> void:
	for key: String in STAT_KEYS + EXTRA:
		counts[key] = 0
	counts.highest = reputation
	counts.products = 2

func rotate_day(date: String) -> void:
	if date <= day or not valid_date(date):
		return
	day = date
	baseline = {"sales":counts.sales, "units":counts.units}
	daily_claims.clear()
	revision += 1

static func valid_date(value: String) -> bool:
	if value.length() != 10 or value[4] != "-" or value[7] != "-":
		return false
	var clean := value.replace("-", "")
	if not clean.is_valid_int() or clean.length() != 8:
		return false
	var month := value.substr(5,2).to_int()
	var year := value.left(4).to_int()
	var leap := year%4 == 0 and (year%100 != 0 or year%400 == 0)
	var days := [31,29 if leap else 28,31,30,31,30,31,31,30,31,30,31]
	return month >= 1 and month <= 12 and value.right(2).to_int() >= 1 and value.right(2).to_int() <= int(days[month-1])

func add(key: String, amount := 1) -> void:
	var old := int(counts[key])
	counts[key] = old + amount
	revision += 1
	if SERIES.has(key):
		for tier in range(3):
			var id := "%s_%d" % [key,tier]
			if counts[key] >= SERIES[key][tier] and not badges.has(id):
				badges[id] = true
				counts.badges += 1
				notice.emit("badge", id)
	for id: String in MISSIONS:
		var row: Array = MISSIONS[id]
		if row[1] != key: continue
		var start := int(baseline.get(key,0)) if row[0] == "daily" else 0
		if old - start < row[2] and counts[key] - start >= row[2]:
			notice.emit("mission",id)

func announce_committed(before: Dictionary) -> void:
	for id: String in badges:
		if not before.badges.has(id): notice.emit("badge",id)
	for id: String in MISSIONS:
		var data: Array = MISSIONS[id]
		var offset := int(baseline.get(data[1],0)) if data[0] == "daily" else 0
		if int(before.counts[data[1]])-offset < data[2] and progress(id) == data[2]:
			notice.emit("mission",id)

func score(wait: float, missed: bool, queue: int, efficiency: int, bought: bool) -> int:
	var result := clampi(roundi(100 - minf(32,wait*0.6) - (9 if missed else 0) - mini(queue,6)*2 + mini(efficiency,5)*2 - (35 if not bought else 0)),20,100)
	var previous := reputation
	reputation = clampi(roundi((reputation * 4.0 + result) / 5.0),30,100)
	if result >= 88 and bought: add("happy")
	if result >= 98 and reputation >= 96: reputation = mini(100,reputation+1)
	if reputation > counts.highest: add("highest", reputation-int(counts.highest))
	if stars() > roundi(previous / 20.0): notice.emit("reputation","highest")
	revision += 1
	return result

func stars() -> int:
	return clampi(roundi(reputation / 20.0),1,5)

func progress(id: String) -> int:
	var row: Array = MISSIONS[id]
	return clampi(int(counts[row[1]]) - (int(baseline.get(row[1],0)) if row[0] == "daily" else 0),0,int(row[2]))

func claimed(id: String) -> bool:
	return claims.has(id) or daily_claims.has(id)

func reward(id: String, date_token: String) -> int:
	if claimed(id): return 0
	if badges.has(id): return 2 + id.right(1).to_int()*2
	if not MISSIONS.has(id): return 0
	var row: Array = MISSIONS[id]
	if row[0] == "daily" and (day == "" or date_token != day): return 0
	return int(row[3]) if progress(id) == row[2] else 0

func snapshot() -> Dictionary:
	return {"counts":counts.duplicate(),"claims":claims.duplicate(),"badges":badges.duplicate(),"daily_claims":daily_claims.duplicate(),"day":day,"baseline":baseline.duplicate(),"reputation":reputation,"skip":skip,"sound":sound,"haptics":haptics,"pending":pending.duplicate(true),"event":event.duplicate(true),"cooldowns":cooldowns.duplicate(),"next_event":next_event,"last_rare":last_rare}

func load_data(d: Dictionary) -> void:
	for key: String in d:
		set(key,d[key].duplicate(true) if d[key] is Dictionary else d[key])
	revision += 1

static func whole(v: Variant, maximum := 9007199254740991) -> bool:
	return (v is int or v is float) and v >= 0 and v <= maximum and int(v) == v

func valid(d: Dictionary) -> bool:
	var defaults := snapshot()
	if d.size() != defaults.size(): return false
	for key: String in defaults:
		if not d.has(key): return false
		if defaults[key] is Dictionary and not d[key] is Dictionary: return false
		if defaults[key] is bool and not d[key] is bool: return false
		if defaults[key] is String and not d[key] is String: return false
	for key: String in counts:
		if not whole(d.counts.get(key)): return false
	if d.counts.size() != counts.size() or not whole(d.reputation,100) or not whole(d.next_event,3600): return false
	if d.day != "" and not valid_date(d.day): return false
	if d.last_rare != "" and not CustomerTypes.DATA.has(d.last_rare): return false
	for key: String in d.baseline:
		if key not in ["sales","units"] or not whole(d.baseline[key],int(d.counts[key])): return false
	for id: String in d.badges:
		var metric := id.get_slice("_",0)
		var tier := id.right(1).to_int()
		if not SERIES.has(metric) or tier not in range(3) or id != "%s_%d" % [metric,tier] or d.badges[id] != true or d.counts[metric] < SERIES[metric][tier]: return false
	if d.counts.badges != d.badges.size(): return false
	for id: String in d.claims:
		if not d.badges.has(id) and (not MISSIONS.has(id) or MISSIONS[id][0] == "daily"): return false
		if d.claims[id] != true: return false
	for id: String in d.daily_claims:
		if not MISSIONS.has(id) or MISSIONS[id][0] != "daily" or d.daily_claims[id] != true: return false
	for key: String in d.cooldowns:
		if not ShiftEvents.DATA.has(key) or not whole(d.cooldowns[key],3600): return false
	return OfflineShift.valid(d.pending) and ShiftEvents.valid(d.event)

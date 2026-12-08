class_name ShiftEvents
extends RefCounted

# Weight, duration in open-store seconds, cooldown, completion bonus, minimum level.
const DATA := {
	"friday":[8,45,300,5,1], "spree":[4,65,360,4,2],
	"social":[6,60,300,4,1], "chicken":[10,42,210,4,1],
	"cart":[6,42,270,5,1], "outage":[4,24,450,3,2],
	"night":[8,50,240,4,1], "delivery":[7,35,240,2,1],
	"robot":[7,45,270,4,3], "mystery":[4,65,300,5,2]
}
const GUEST := {"spree":"millionaire","social":"influencer","mystery":"mischief"}

static func valid(e: Dictionary) -> bool:
	if e.is_empty(): return true
	if not DATA.has(e.get("id")): return false
	for key: String in ["left","start","wing"]:
		if not ShiftBook.whole(e.get(key)): return false
	return e.left > 0 and e.left <= DATA[e.id][1] and e.wing < ShopRules.WINGS.size() and e.get("sent") is bool and e.get("credited",false) is bool

static func eligible(s: StoreLedger,id: String) -> bool:
	return DATA.has(id) and s.book.event.is_empty() and s.sales > 0 and s.level() >= DATA[id][4] and int(s.book.cooldowns.get(id,0)) == 0 and (id != "robot" or not s.staff.is_empty())

static func begin(s: StoreLedger,id: String,wing: int) -> bool:
	if not eligible(s,id): return false
	s.book.event = {"id":id,"left":DATA[id][1],"start":s.sales,"wing":clampi(wing,0,s.wings-1),"sent":false,"credited":false}
	s.book.notice.emit("event",id)
	s.checkpoint.emit()
	return true

static func finish(s: StoreLedger,success: bool) -> void:
	if s.book.event.is_empty(): return
	var id := String(s.book.event.id)
	s.book.event = {}
	s.book.cooldowns[id] = DATA[id][2]
	s.book.next_event = 50
	if success:
		s.money += int(DATA[id][3])
		s.book.add("events")
		if id in ["chicken","friday"]: s.book.add(id)
		s.book.notice.emit("complete",id)
	s.changed.emit()
	s.checkpoint.emit()

static func tick(s: StoreLedger,rng: RandomNumberGenerator,wing: int) -> void:
	for key: String in s.book.cooldowns:
		s.book.cooldowns[key] = maxi(0,int(s.book.cooldowns[key])-1)
	if not s.book.event.is_empty():
		var e := s.book.event
		e.left = int(e.left)-1
		if e.left <= 0:
			finish(s,e.id in ["friday","night","robot"] and s.sales > e.start)
	elif s.sales > 0:
		s.book.next_event = maxi(0,s.book.next_event-1)
		if s.book.next_event == 0:
			var choice := ""
			var total := 0
			for id: String in DATA:
				if eligible(s,id):
					total += int(DATA[id][0])
					if rng.randi_range(1,total) <= DATA[id][0]: choice = id
			if choice != "": begin(s,choice,wing)

static func interact(s: StoreLedger) -> void:
	var id := String(s.book.event.get("id",""))
	if id == "delivery":
		for product: String in s.depot:
			s.depot[product] = mini(s.depot_limit(),s.depot[product]+2)
	if id in ["chicken","outage","delivery"]: finish(s,true)

static func paid(s: StoreLedger,personality: String,guest: bool) -> void:
	var id := String(s.book.event.get("id",""))
	if (guest and GUEST.get(id,"") == personality) or (id == "cart" and s.sales-int(s.book.event.start) >= 3):
		finish(s,true)

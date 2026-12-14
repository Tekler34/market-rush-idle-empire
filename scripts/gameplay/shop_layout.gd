class_name ShopLayout
extends RefCounted

## Only deviations from the original blueprint are stored, in local floor units.
## The delivery and retail halves keep their product ID. A checkout keeps its lane.
const STEP := 18
const TILL := "lane/"
const RACK := "rack/"
const DOCK := "dock/"
var changes := {}

static func key_for(f: ShopFixture) -> String:
	if f.kind==ShopFixture.Kind.TILL: return TILL+str(f.lane)
	return (RACK if f.kind==ShopFixture.Kind.SHELF else DOCK)+f.product

static func wing_of(key: String) -> int:
	if key.begins_with(TILL): return key.trim_prefix(TILL).to_int()
	return ShopRules.wing_for(key.get_slice("/",1))

static func original(key: String) -> Vector2:
	var department := wing_of(key)
	if key.begins_with(TILL): return ShopRules.lane_head(department)-ShopFixture.APPROACH
	var slot: int = ShopRules.WINGS[department].find(key.get_slice("/",1))
	return DepartmentLayout.anchor(department,slot,key.begins_with(DOCK))

func at(key: String) -> Vector2:
	if not changes.has(key): return original(key)
	return DepartmentLayout.origin(wing_of(key))+Vector2(changes[key][0],changes[key][1])

func set_at(key: String, point: Vector2) -> void:
	if point==original(key):
		changes.erase(key)
	else:
		var local := point-DepartmentLayout.origin(wing_of(key))
		changes[key] = [int(local.x),int(local.y)]

func copy() -> ShopLayout:
	var result := ShopLayout.new()
	# Pairs are replaced wholesale, never changed in place.
	result.changes = changes.duplicate()
	return result

func head(wing: int) -> Vector2:
	return at(TILL+str(wing))+ShopFixture.APPROACH

func queue(wing: int, slot: int) -> Vector2:
	return ShopRules.queue_spot(wing,slot)+(head(wing)-ShopRules.lane_head(wing))

func cashier(wing: int) -> Vector2:
	return ShopRules.cashier_station(wing)+(head(wing)-ShopRules.lane_head(wing))

static func snap(key: String, world_point: Vector2) -> Vector2:
	var base := original(key)
	if world_point.distance_squared_to(base)<STEP*STEP: return base
	return world_point.snapped(Vector2.ONE*STEP)

func issue(key: String, point: Vector2) -> String:
	var wing := wing_of(key)
	var start := DepartmentLayout.origin(wing)
	var local := point-start
	var lane := TILL+str(wing)
	var moving_till := key==lane
	if point!=original(key):
		if not Rect2(120,161,517,578).has_point(local): return "plan_walls"
		if moving_till:
			if local.y>680 or (local.x>374 if wing==4 else local.x<382): return "plan_queue"
		if local.distance_squared_to(Vector2(690,780))<100*100: return "plan_walls"
	var till := point if moving_till else at(lane)
	var head_at := till+ShopFixture.APPROACH
	var hand := 1 if wing==4 else -1
	var line_left := minf(head_at.x,head_at.x+hand*330)
	var queue_area := Rect2(line_left-30,head_at.y+60,390,131)
	# Include future license positions. The original layout stays usable even
	# if the last missing product is purchased after the player moves a rack.
	for id: String in ShopRules.WINGS[wing]:
		for prefix: String in [RACK,DOCK]:
			var other := prefix+id
			var anchor := point if key==other else at(other)
			if not moving_till and other!=key:
				if _too_close(point,anchor): return "plan_space"
				continue
			if anchor==original(other) and till==original(lane): continue
			if _too_close(anchor,till): return "plan_space"
			var feet := Rect2(anchor+ShopFixture.FOOTPRINT.position,ShopFixture.FOOTPRINT.size)
			if feet.grow(21).intersects(queue_area) or feet.grow(29).has_point(head_at+Vector2(28,-144)):
				return "plan_queue"
	return ""

static func _too_close(a: Vector2,b: Vector2) -> bool:
	var ground := (a-b).abs()
	var screen := (PremiumRoom.VIEW*(a-b)).abs()
	return (ground.x<216 and ground.y<162) or (screen.x<111 and screen.y<98)

static func decode(data: Variant, products: Dictionary, wings: int) -> ShopLayout:
	var result := ShopLayout.new()
	if not data is Dictionary or data.size()>products.size()*2+wings: return null
	for key: String in data:
		var id := key.get_slice("/",1)
		if key.begins_with(TILL):
			if not id.is_valid_int() or id.to_int()<0 or id.to_int()>=wings or key!=TILL+str(id.to_int()): return null
		elif not products.has(id) or key not in [RACK+id,DOCK+id]: return null
		var pair: Variant = data[key]
		if not pair is Array or pair.size()!=2 or not ShiftBook.whole(pair[0],756) or not ShiftBook.whole(pair[1],936): return null
		if int(pair[0])%STEP or int(pair[1])%STEP: return null
		result.changes[key] = [int(pair[0]),int(pair[1])]
	for key: String in result.changes:
		if not result.issue(key,result.at(key)).is_empty(): return null
	return result

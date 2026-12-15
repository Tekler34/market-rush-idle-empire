class_name StockDisplay
extends Node2D

## The display owns merchandise sprites. StoreLedger owns all quantities.
var rack := Sprite2D.new()
var facings: Array[Sprite2D] = []
var unit: Texture2D
## Long edge of each display deck and its vertical row spacing (normalized art coordinates).
const DECKS := {
	"vitrine": [0.19,0.418,0.86,0.296,0.154],
	"bakery": [0.19,0.53,0.90,0.38,0.14],
	"cooler": [0.22,0.53,0.93,0.38,0.14],
	"gondola": [0.31,0.48,0.94,0.26,0.21],
	"endcap": [0.25,0.51,0.95,0.34,0.18],
	"produce": [0.12,0.62,0.82,0.455,0.065],
	"freezer": [0.095,0.365,0.76,0.15,0.091],
	"electronics": [0.16,0.39,0.79,0.155,0.07]
}
const DEPARTMENTS := {"bread":"bakery","milk":"cooler","eggs":"cooler","fruit":"produce",
	"vegetables":"produce","juice":"cooler","water":"cooler","frozen":"freezer",
	"chocolate":"endcap","electronics":"electronics"}
var cabinet := ""
var obscured := false
var tray_depth := false
var slot_width := 0.0
var slot_height := 0.0
var last_count := -1
var last_capacity := -1
var size_per_unit := 0.0
var pulses: Dictionary[int,float] = {}
var departure := Vector2.ZERO
var finished: Array[int] = []

## Each moving unit uses its committed facing. Its shelf anchor never moves.
## A purchase can reclaim it even before the animation has finished.
class Flight:
	var from: Vector2
	var diameter: float
	var elapsed: float

const TRAVEL := 0.265
var flying: Dictionary[int,Flight] = {}

func _ready() -> void:
	set_process(false)

func place(index: int, start: Vector2, carried: Texture2D, diameter: float, stagger: int) -> void:
	if index < 0 or index >= last_count or not carried: return
	pulses.erase(index)
	var flight := Flight.new()
	flight.from = to_local(start)
	flight.diameter = diameter/scale.x
	flight.elapsed = -minf(0.15,stagger*0.036)
	flying[index] = flight
	var item := facings[index]
	item.texture = carried
	item.centered = true
	_sample(item,flight)
	set_process(true)

func _sample(item: Sprite2D, flight: Flight) -> void:
	var t := clampf(flight.elapsed/TRAVEL,0.0,1.0)
	var arc := 4.0*t*(1.0-t)
	var size := item.texture.get_size()
	var dest := item.position - Vector2(0,unit.get_height()*size_per_unit*0.5)
	# Swing clear of the face before rising toward the shelf. Return to
	# fixture depth only after the item has reached the shelf plane.
	var outside := 1.0 if (dest.x-flight.from.x)*scale.x > 19 else -1.0
	var arc_x := sin(PI*minf(1.0,t/0.78))
	var at := flight.from.lerp(dest,smoothstep(0.0,1.0,t))
	at += Vector2(outside*33*arc_x,-9*arc)/scale
	item.z_index = 220 if t<0.76 else 0
	var diameter := lerpf(flight.diameter,maxf(unit.get_width(),unit.get_height())*size_per_unit,t)
	item.scale = Vector2.ONE * (diameter+6*arc/scale.y)/maxf(size.x,size.y)
	item.rotation = -arc*0.35
	item.offset = (at-item.position).rotated(-item.rotation)/item.scale

func _land(index: int) -> void:
	var item := facings[index]
	item.texture = unit
	item.centered = false
	item.offset = Vector2(-unit.get_width()*0.5,-unit.get_height())
	item.scale = Vector2.ONE*size_per_unit
	item.rotation = 0.0
	item.z_index = 0
	flying.erase(index)

func settle() -> void:
	for index: int in flying.keys(): _land(index)
	for index: int in pulses:
		facings[index].scale = Vector2.ONE*size_per_unit
	pulses.clear()
	set_process(false)

func _process(delta: float) -> void:
	# One active clock per rack. No throwaway tween on a batch delivery.
	finished.clear()
	for i: int in pulses:
		var t := minf(1.0,pulses[i]+delta/0.14)
		pulses[i] = t
		facings[i].scale = Vector2.ONE*size_per_unit*(1.0+0.11*sin(PI*t))
		if t>=1.0: finished.append(i)
	for i in finished: pulses.erase(i)
	finished.clear()
	for i: int in flying:
		var flight := flying[i]
		flight.elapsed += delta
		if flight.elapsed >= TRAVEL: finished.append(i)
		else: _sample(facings[i],flight)
	for i in finished:
		_land(i)
		pulses[i] = 0.0
	if pulses.is_empty() and flying.is_empty(): set_process(false)

func configure(id: String, catalog: ProductCatalog) -> void:
	set_cabinet(DEPARTMENTS.get(id,"gondola"))
	add_child(rack)
	unit = load(catalog.products[id].shelf) as Texture2D

func set_cabinet(id: String) -> void:
	cabinet = id
	rack.texture = load("res://assets/premium/interior/%s.webp" % cabinet) as Texture2D
	tray_depth = cabinet in ["produce","electronics","freezer"]
	var deck: Array = DECKS[cabinet]
	slot_width = rack.texture.get_width() * (float(deck[2]) - float(deck[0]))
	# On sloped decks, cap the sprite height at the gap to the next shelf lip.
	var height_ratio := 0.139 if tray_depth else float(deck[4])*0.97
	slot_height = rack.texture.get_height()*height_ratio
	rack.centered = false
	rack.offset = Vector2(-rack.texture.get_width()*0.5, -rack.texture.get_height()+4)
	scale = Vector2.ONE * 142.0 / rack.texture.get_width()

# Screen coordinates before camera zoom. An actor in front already wins the depth sort.
func covers_head(feet_delta: Vector2) -> bool:
	var height := rack.texture.get_height()*scale.y
	return feet_delta.y < 0 and feet_delta.y > -height+32 and absf(feet_delta.x)<55

func refresh(count: int, capacity: int, calm: bool) -> void:
	if count < last_count:
		departure = unit_center(count)
	if (calm or capacity != last_capacity) and (not pulses.is_empty() or not flying.is_empty()):
		settle()
	if capacity != last_capacity:
		if cabinet in ["bakery","vitrine"]:
			var finish := "vitrine" if capacity > 8 else "bakery"
			if finish != cabinet: set_cabinet(finish)
		var cols := ceili(capacity/3.0)
		size_per_unit = minf(slot_width/cols/unit.get_width(), slot_height/unit.get_height())
		while facings.size() < capacity:
			var item := Sprite2D.new()
			item.texture = unit
			item.centered = false
			item.offset = Vector2(-unit.get_width()*0.5,-unit.get_height())
			add_child(item)
			facings.append(item)
		for i in range(capacity):
			var t := (float(i % cols)+0.5)/cols
			var row := floori(float(i)/cols)
			var lip := _slot(t,row)
			facings[i].position = rack.offset + lip
			facings[i].scale = Vector2.ONE*size_per_unit
		last_capacity = capacity
	elif count == last_count:
		return
	for i in range(facings.size()):
		var item := facings[i]
		item.visible = i < count
		if not item.visible:
			if flying.has(i): _land(i)
			pulses.erase(i)
			item.scale = Vector2.ONE*size_per_unit
		if i >= last_count and i < count and last_count >= 0 and not calm:
			pulses[i] = 0.0
	set_process(not pulses.is_empty() or not flying.is_empty())
	last_count = count

func _slot(t: float, row: int) -> Vector2:
	var deck: Array = DECKS[cabinet]
	var front := Vector2(lerpf(deck[0],deck[2],t),lerpf(deck[1],deck[3],t))
	if tray_depth:
		# Each successive bin is closer to the viewer along the cabinet's short axis.
		front.x += 0.045 * row
	front.y += float(deck[4])*row
	return front*rack.texture.get_size()

func slot_in_world(index: int) -> Vector2:
	if facings.is_empty(): return global_position
	return facings[clampi(index,0,facings.size()-1)].global_position

func unit_center(index: int) -> Vector2:
	if index < 0 or index >= facings.size(): return global_position
	var unit_sprite := facings[index]
	return unit_sprite.to_global(unit_sprite.get_rect().get_center())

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
var pulses: Dictionary[int,Tween] = {}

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
	if capacity != last_capacity:
		if cabinet in ["bakery","vitrine"]:
			var finish := "vitrine" if capacity > 8 else "bakery"
			if finish != cabinet: set_cabinet(finish)
		for pulse: Tween in pulses.values():
			if pulse.is_valid(): pulse.kill()
		pulses.clear()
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
		if i >= last_count and i < count and last_count >= 0 and not calm:
			if pulses.has(i): pulses[i].kill()
			item.scale = Vector2.ONE*size_per_unit*0.66
			var tween := create_tween()
			pulses[i] = tween
			tween.tween_property(item,"scale",Vector2.ONE*size_per_unit,0.16).set_trans(Tween.TRANS_BACK)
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

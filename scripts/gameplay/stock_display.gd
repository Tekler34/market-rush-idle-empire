class_name StockDisplay
extends Node2D

## Coordinates below are shelf lip positions in the native pixels of each cleaned cabinet.
var rack := Sprite2D.new()
var facings: Array[Sprite2D] = []
var unit: Texture2D
const CABINETS := {
	"bakery": ["shelves/bakery_empty",121.0,100.0,37.0],
	"rack": ["shelves/shelf_empty",125.0,100.0,37.0],
	"cooler": ["refrigerators/dairy_empty",108.0,64.0,32.0],
	"produce": ["shelves/produce_empty",146.0,146.0,39.0],
	"freezer": ["refrigerators/freezer_empty",140.0,80.0,24.0]
}
const DEPARTMENTS := {"bread":"bakery","milk":"cooler","eggs":"cooler","fruit":"produce",
	"vegetables":"produce","juice":"cooler","water":"cooler","frozen":"freezer"}
var cabinet := ""
var slot_width := 0.0
var slot_height := 0.0
var last_count := -1
var last_capacity := -1
var size_per_unit := 0.0
var pulses: Dictionary[int,Tween] = {}

func configure(id: String, catalog: ProductCatalog) -> void:
	cabinet = DEPARTMENTS.get(id,"rack")
	var layout: Array = CABINETS[cabinet]
	rack.texture = load("res://assets/premium/%s.png" % layout[0]) as Texture2D
	rack.flip_h = cabinet in ["produce","freezer"]
	slot_width = layout[2]
	slot_height = layout[3]
	rack.centered = false
	rack.offset = Vector2(-rack.texture.get_width()*0.5, -rack.texture.get_height()+4)
	add_child(rack)
	unit = load(catalog.products[id].shelf) as Texture2D
	scale = Vector2.ONE * float(layout[1]) / rack.texture.get_width()

func refresh(count: int, capacity: int, calm: bool) -> void:
	if capacity != last_capacity:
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
	match cabinet:
		"cooler": return Vector2(49+66*t,107-17*t+38*row)
		"produce": return Vector2(189-150*t+10*row,58+35*t+11*row)
		"freezer": return Vector2(108-81*t+10*row,29+20*t+12*row)
		"bakery": return Vector2(54+92*t,109-44*t+44*row)
	return Vector2(54+92*t,70-44*t+44*row)

func slot_in_world(index: int) -> Vector2:
	if facings.is_empty(): return global_position
	return facings[clampi(index,0,facings.size()-1)].global_position

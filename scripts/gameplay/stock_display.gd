class_name StockDisplay
extends Node2D

## Coordinates below are shelf lip positions in the native pixels of each cleaned cabinet.
var rack := Sprite2D.new()
var facings: Array[Sprite2D] = []
var unit: Texture2D
var milk := false
var last_count := -1
var last_capacity := -1
var size_per_unit := 0.0
var pulses: Dictionary[int,Tween] = {}

func configure(id: String, catalog: ProductCatalog) -> void:
	milk = id == "milk"
	rack.texture = preload("res://assets/premium/refrigerators/dairy_empty.png") if milk else preload("res://assets/premium/shelves/bakery_empty.png")
	rack.centered = false
	rack.offset = Vector2(-rack.texture.get_width()*0.5, -rack.texture.get_height()+4)
	add_child(rack)
	unit = load(catalog.products[id].shelf) as Texture2D
	scale = Vector2.ONE * (104.0 if milk else 121.0) / rack.texture.get_width()

func refresh(count: int, capacity: int, calm: bool) -> void:
	if capacity != last_capacity:
		var cols := ceili(capacity/3.0)
		size_per_unit = minf((64.0 if milk else 100.0)/cols/unit.get_width(), (32.0 if milk else 37.0)/unit.get_height())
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
			var lip := Vector2(49+66*t,107-17*t+38*row) if milk else Vector2(54+92*t,109-44*t+44*row)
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

func slot_in_world(index: int) -> Vector2:
	if facings.is_empty(): return global_position
	return facings[clampi(index,0,facings.size()-1)].global_position

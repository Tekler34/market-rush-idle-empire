class_name ShopAisles
extends RefCounted

const CELL := 12
var grid := AStarGrid2D.new()

func bake(fixtures: Array[ShopFixture]) -> void:
	grid.region = Rect2i(0, 0, 57, 58)
	grid.cell_size = Vector2(CELL, CELL)
	grid.offset = Vector2(CELL / 2.0, CELL / 2.0)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for x in range(grid.region.size.x):
		for y in range(grid.region.size.y):
			var cell := Vector2i(x, y)
			var point := grid.get_point_position(cell)
			var solid := not Rect2(37, 88, 606, 590).has_point(point)
			if not solid:
				for fixture in fixtures:
					var bounds := ShopFixture.FOOTPRINT.grow(16)
					bounds.position += fixture.position
					if bounds.has_point(point):
						solid = true
						break
			grid.set_point_solid(cell, solid)

func route(start: Vector2, finish: Vector2) -> PackedVector2Array:
	var a := Vector2i((start / CELL).floor())
	var b := Vector2i((finish / CELL).floor())
	if not grid.is_in_boundsv(a) or not grid.is_in_boundsv(b):
		return PackedVector2Array()
	var path := grid.get_point_path(a, b)
	if not path.is_empty():
		path.remove_at(0)
		path.append(finish)
	return path

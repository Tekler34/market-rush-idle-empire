class_name ShopAisles
extends RefCounted

const CELL := 12
var grid := AStarGrid2D.new()

func bake(fixtures: Array[ShopFixture], wings := 1) -> void:
	var area := DepartmentLayout.bounds(wings).merge(DepartmentLayout.APRON)
	var low := Vector2i((area.position/CELL).floor())
	var high := Vector2i((area.end/CELL).ceil())
	grid.region = Rect2i(low,high-low)
	grid.cell_size = Vector2(CELL, CELL)
	grid.offset = Vector2(CELL / 2.0, CELL / 2.0)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	var blockers := DepartmentLayout.walls(wings)
	for i in range(blockers.size()): blockers[i] = blockers[i].grow(14)
	for x in range(grid.region.position.x,grid.region.end.x):
		for y in range(grid.region.position.y,grid.region.end.y):
			var cell := Vector2i(x, y)
			var point := grid.get_point_position(cell)
			var wing := DepartmentLayout.department(point)
			var solid := (wing < 0 or wing >= wings) and not DepartmentLayout.APRON.has_point(point)
			for wall in blockers:
				if wall.has_point(point):
					solid = true
					break
			if not solid:
				for fixture in fixtures:
					var bounds := ShopFixture.FOOTPRINT.grow(16)
					bounds.position += fixture.position
					if bounds.has_point(point):
						solid = true
						break
			grid.set_point_solid(cell, solid)

func clear_position(at: Vector2) -> Vector2:
	var cell := Vector2i((at / CELL).floor())
	if grid.is_in_boundsv(cell) and not grid.is_point_solid(cell):
		return at
	for radius in range(1, 13):
		for x in range(-radius, radius + 1):
			for y in range(-radius, radius + 1):
				var other := cell + Vector2i(x, y)
				if grid.is_in_boundsv(other) and not grid.is_point_solid(other):
					return grid.get_point_position(other)
	return at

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

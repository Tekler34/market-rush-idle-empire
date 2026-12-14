class_name ShopAisles
extends RefCounted

# Keep exact world coordinates for endpoints and physics. The 18-unit cells
# still have clearance on both sides of a shelf and align with the layout grid.
const CELL := 18
var grid := AStarGrid2D.new()

func bake(fixtures: Array[ShopFixture], wings := 1, draft: ShopLayout = null) -> void:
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
	for fixture in fixtures:
		var box := ShopFixture.FOOTPRINT.grow(16)
		box.position += draft.at(ShopLayout.key_for(fixture)) if draft else fixture.position
		blockers.append(box)
	# Fill the open rectangle first, then paint obstacle spans. Reuse the
	# existing grid on same-size edits, including cells cleared by the move.
	grid.fill_solid_region(grid.region,false)
	for x in range(low.x,high.x):
		for y in range(low.y,high.y):
			var cell := Vector2i(x,y)
			var point := grid.get_point_position(cell)
			var wing := DepartmentLayout.department(point)
			if (wing<0 or wing>=wings) and not DepartmentLayout.APRON.has_point(point):
				grid.set_point_solid(cell,true)
	for bounds in blockers:
		var begin := Vector2i(((bounds.position-grid.offset)/CELL).ceil())
		var end := Vector2i(((bounds.end-grid.offset)/CELL).ceil())
		var clipped := Rect2i(begin,end-begin).intersection(grid.region)
		if clipped.has_area(): grid.fill_solid_region(clipped,true)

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

class_name DepartmentLayout
extends RefCounted

## The stable purchase index maps to this grid. The entrance stays on the south facade.
const GRID := [Vector2i(0,0), Vector2i(1,0), Vector2i(0,-1), Vector2i(1,-1), Vector2i(2,-1)]
const CELL := Vector2(680,824)

const APRON := Rect2(109,800,156,64)
const ENTRY := Vector2(187,832)

static func origin(index: int) -> Vector2:
	return Vector2(GRID[index]) * CELL

static func department(point: Vector2) -> int:
	return GRID.find(Vector2i((point / CELL).floor()))

static func adjacent(index: int, direction: Vector2i, count: int) -> bool:
	var other := GRID.find(GRID[index] + direction)
	return other >= 0 and other < count

static func bounds(count: int) -> Rect2:
	var area := Rect2(origin(0),CELL)
	for index in range(1,count):
		area = area.merge(Rect2(origin(index),CELL))
	return area

static func walls(count: int) -> Array[Rect2]:
	var result: Array[Rect2] = []
	for i in range(count):
		var at := origin(i)
		if not adjacent(i, Vector2i.LEFT, count):
			result.append(Rect2(at,Vector2(24,CELL.y)))
		if not adjacent(i, Vector2i.RIGHT, count):
			result.append(Rect2(at+Vector2(656,0),Vector2(24,CELL.y)))
		if not adjacent(i, Vector2i.DOWN, count):
			if i == 0:
				result.append(Rect2(0,800,109,24))
				result.append(Rect2(265,800,415,24))
				result.append(Rect2(109,824,8,40))
				result.append(Rect2(257,824,8,40))
				result.append(Rect2(109,855,156,9))
			else:
				result.append(Rect2(at+Vector2(0,800),Vector2(680,24)))
		if adjacent(i, Vector2i.UP, count):
			# Both service banks share a five-panel-wide central cross aisle.
			result.append(Rect2(at,Vector2(170,76)))
			result.append(Rect2(at+Vector2(510,0),Vector2(170,76)))
		else:
			result.append(Rect2(at,Vector2(680,76)))
	return result

static func projected_bounds(count: int, projection: Transform2D) -> Rect2:
	var result := Rect2(projection*origin(0),Vector2.ZERO)
	for i in range(count):
		var start := origin(i)
		for corner: Vector2 in [Vector2.ZERO,Vector2(CELL.x,0),CELL,Vector2(0,CELL.y)]:
			var at := projection*(start+corner)
			result = result.expand(at)
			result = result.expand(at+Vector2(0,-96))
	return result

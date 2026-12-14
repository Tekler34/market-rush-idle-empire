class_name DepartmentLayout
extends RefCounted

## The stable purchase index maps to this grid. The entrance stays on the south facade.
const GRID := [Vector2i(0,0), Vector2i(1,0), Vector2i(0,-1), Vector2i(1,-1), Vector2i(2,-1)]
const CELL := Vector2(756,936)

const APRON := Rect2(109,CELL.y-24,156,64)
const ENTRY := Vector2(187,CELL.y+8)

# Delivery and shelf anchors share a clear transverse aisle. Stagger successive
# bays slightly left so the front cabinet doesn't cover the one behind it.
const RETAIL := [
	[Vector2(522,206),Vector2(490,442)],
	[Vector2(508,213),Vector2(478,452)],
	[Vector2(552,172),Vector2(508,368),Vector2(464,564)],
	[Vector2(516,206),Vector2(487,448)],
	[Vector2(510,212),Vector2(474,448)]
]
const LANES := [Vector2(475,714),Vector2(470,714),Vector2(612,718),Vector2(584,714),Vector2(155,714)]

static func anchor(index: int, slot: int, service := false) -> Vector2:
	var local: Vector2 = RETAIL[index][slot]
	if service: local.x = 123
	return origin(index) + local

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
			result.append(Rect2(at+Vector2(CELL.x-24,0),Vector2(24,CELL.y)))
		if not adjacent(i, Vector2i.DOWN, count):
			if i == 0:
				result.append(Rect2(0,CELL.y-24,109,24))
				result.append(Rect2(265,CELL.y-24,CELL.x-265,24))
				result.append(Rect2(109,CELL.y,8,40))
				result.append(Rect2(257,CELL.y,8,40))
				result.append(Rect2(109,CELL.y+31,156,9))
			else:
				result.append(Rect2(at+Vector2(0,CELL.y-24),Vector2(CELL.x,24)))
		if adjacent(i, Vector2i.UP, count):
			# Both service banks share a five-panel-wide central cross aisle.
			result.append(Rect2(at,Vector2(170,76)))
			result.append(Rect2(at+Vector2(CELL.x-170,0),Vector2(170,76)))
		else:
			result.append(Rect2(at,Vector2(CELL.x,76)))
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

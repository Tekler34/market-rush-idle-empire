class_name WalkRoute
extends Node2D

## A single player request. Costs and work still happen only on arrival in ShopWorld.
var path := PackedVector2Array()
var cursor := 0
var stalled := 0.0
var last_distance := INF
var station: ShopFixture

func begin(points: PackedVector2Array, fixture: ShopFixture) -> void:
	path = points
	cursor = 0
	station = fixture
	last_distance = INF
	stalled = 0
	queue_redraw()

func active() -> bool:
	return cursor < path.size()

func stop() -> void:
	if active() or station:
		cursor = path.size()
		station = null
		queue_redraw()

func velocity_to_next(feet: Vector2, speed: float, delta: float) -> Vector2:
	while active() and feet.distance_squared_to(path[cursor]) < 10.0:
		cursor += 1
		last_distance = INF
		stalled = 0
		if cursor % 2 == 0 or not active(): queue_redraw()
	if not active():
		station = null
		return Vector2.ZERO
	var offset := path[cursor]-feet
	var distance := offset.length()
	if distance < last_distance-0.1:
		stalled = 0
		last_distance = distance
	else:
		stalled += delta
		if stalled > 0.65:
			stop()
			return Vector2.ZERO
	return offset.normalized()*minf(speed,distance/delta)

func _draw() -> void:
	if not active(): return
	for i in range(cursor+1,path.size()-1,3):
		draw_circle(path[i],5.5,Color("#206c62cc"),true,-1,true)
		draw_circle(path[i],3.7,Color("#fff5ab"),true,-1,true)
	var goal := path[-1]
	draw_arc(goal,19,0,TAU,32,Color("#166951"),7,true)
	draw_arc(goal,19,0,TAU,32,Color("#fff4ae"),3,true)
	draw_circle(goal,6,Color("#ffc737"),true,-1,true)

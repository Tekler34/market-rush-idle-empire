class_name FloorStick
extends Control

signal moved(direction: Vector2)
var finger := -1
var origin := Vector2.ZERO
var knob := Vector2.ZERO
const RADIUS := 57.0

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed and finger == -1:
			_begin(touch.index, touch.position)
		elif not touch.pressed and touch.index == finger:
			release()
		accept_event()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == finger:
			_drag(drag.position)
			accept_event()
	elif event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		if button.button_index == MOUSE_BUTTON_LEFT:
			if button.pressed and finger == -1:
				_begin(-2, button.position)
			elif not button.pressed and finger == -2:
				release()
			accept_event()
	elif event is InputEventMouseMotion and finger == -2:
		_drag((event as InputEventMouseMotion).position)
		accept_event()

func _begin(id: int, point: Vector2) -> void:
	finger = id
	origin = point
	knob = Vector2.ZERO
	queue_redraw()

func _drag(point: Vector2) -> void:
	knob = (point - origin).limit_length(RADIUS)
	moved.emit(knob / RADIUS)
	queue_redraw()

func release() -> void:
	finger = -1
	knob = Vector2.ZERO
	moved.emit(Vector2.ZERO)
	queue_redraw()

func _draw() -> void:
	if finger == -1:
		return
	draw_circle(origin, RADIUS, Color("#28584e57"), true, -1, true)
	draw_arc(origin, RADIUS, 0, TAU, 48, Color("#fff4d9ce"), 3, true)
	draw_circle(origin + knob, 23, Color("#fff1d1e6"), true, -1, true)

class_name FloorStick
extends Control

signal moved(direction: Vector2)
signal zoomed(factor: float)
signal tapped(pixel: Vector2)
var candidate := false
var down_ms := 0
var secondary := -1
var primary_at := Vector2.ZERO
var secondary_at := Vector2.ZERO
var pinch_span := 0.0
var finger := -1
var origin := Vector2.ZERO
var knob := Vector2.ZERO
const RADIUS := 57.0
var base: Texture2D
var thumb: Texture2D

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			if finger == -1:
				_begin(touch.index,touch.position)
				primary_at = touch.position
			elif secondary == -1 and touch.index != finger:
				candidate = false
				secondary = touch.index
				secondary_at = touch.position
				pinch_span = maxf(primary_at.distance_to(secondary_at),1.0)
				knob = Vector2.ZERO
				moved.emit(knob)
				queue_redraw()
		elif touch.index == secondary:
			secondary = -1
			origin = primary_at
		elif touch.index == finger:
			if secondary == -1: _end(touch.position, touch.canceled)
			else:
				finger = secondary
				secondary = -1
				primary_at = secondary_at
				origin = primary_at
		accept_event()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index != finger and drag.index != secondary: return
		if drag.index == finger: primary_at = drag.position
		else: secondary_at = drag.position
		if secondary != -1:
			var distance := maxf(1.0,primary_at.distance_to(secondary_at))
			zoomed.emit(distance/pinch_span)
			pinch_span = distance
		else: _drag(drag.position)
		accept_event()
	elif event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		if button.button_index == MOUSE_BUTTON_LEFT:
			if button.pressed and finger == -1:
				_begin(-2, button.position)
			elif not button.pressed and finger == -2:
				_end(button.position,false)
			accept_event()
	elif event is InputEventMouseMotion and finger == -2:
		_drag((event as InputEventMouseMotion).position)
		accept_event()

func _begin(id: int, point: Vector2) -> void:
	candidate = true
	down_ms = Time.get_ticks_msec()
	finger = id
	origin = point
	knob = Vector2.ZERO
	queue_redraw()

func _drag(point: Vector2) -> void:
	if point.distance_to(origin) > 12: candidate = false
	if candidate: return
	knob = (point - origin).limit_length(RADIUS)
	moved.emit(knob / RADIUS)
	queue_redraw()

func _end(point: Vector2, canceled: bool) -> void:
	var tap := candidate and not canceled and point.distance_to(origin) <= 12 and Time.get_ticks_msec()-down_ms < 450
	release()
	if tap: tapped.emit(point)

func release() -> void:
	candidate = false
	secondary = -1
	finger = -1
	knob = Vector2.ZERO
	moved.emit(Vector2.ZERO)
	queue_redraw()

func _draw() -> void:
	if finger == -1 or secondary != -1:
		return
	if not base:
		base = load("res://assets/premium/ui/controls/joystick_base.png")
		thumb = load("res://assets/premium/ui/controls/joystick_knob.png")
	draw_texture_rect(base,Rect2(origin-Vector2.ONE*RADIUS,Vector2.ONE*RADIUS*2),false)
	draw_texture_rect(thumb,Rect2(origin+knob-Vector2(25,25),Vector2(50,50)),false)

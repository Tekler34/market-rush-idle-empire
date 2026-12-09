class_name MarketFacadeBay
extends Node2D

const GLASS := preload("res://assets/premium/environment/gallery.tres")
const WALL := preload("res://assets/premium/environment/interior_wall.tres")
const LOGO := preload("res://assets/premium/environment/letterboard.tres")
const FABRIC := preload("res://assets/premium/environment/canvas.tres")
const SHUTTER := preload("res://assets/premium/environment/shutter.tres")
const PIER := preload("res://assets/premium/environment/stone.tres")
const CORNICE := preload("res://assets/premium/environment/plaster.tres")
const LAMP := preload("res://assets/premium/decorations/porch_light.png")
var span: float
var kind: String
var near_side: bool
var door_open := 0.0
var faded := false
var dept := -1
var ground_start: Vector2
var ground_end: Vector2

func build(a: Vector2, b: Vector2, type: String, foreground: bool, department: int) -> void:
	ground_start = a
	ground_end = b
	span = a.distance_to(b)
	kind = type
	near_side = foreground
	dept = department
	transform = Transform2D(a.direction_to(b), PremiumRoom.VIEW.affine_inverse().basis_xform(Vector2.DOWN), a)
	z_index = 1400 + roundi((PremiumRoom.VIEW * ((a+b)*0.5)).y) if foreground else -12
	queue_redraw()

func covers(feet: Vector2) -> bool:
	var a := PremiumRoom.VIEW * ground_start
	var b := PremiumRoom.VIEW * ground_end
	var p := PremiumRoom.VIEW * feet
	var t := (p.x-a.x)/(b.x-a.x)
	return t >= -0.12 and t <= 1.12 and lerpf(a.y,b.y,t)-p.y >= -8 and lerpf(a.y,b.y,t)-p.y <= 104

func update_view(actors: Array[Node2D], calm: bool, delta: float) -> void:
	if not near_side: return
	faded = false
	var occupied := false
	for actor in actors:
		if not actor.visible: continue
		if covers(actor.position): faded = true
		if kind == "entry" and actor.position.distance_squared_to((ground_start+ground_end)*0.5) < 122*122: occupied = true
	var alpha := 0.25 if faded else 1.0
	modulate.a = alpha if calm else move_toward(modulate.a,alpha,delta*5.0)
	if kind == "entry":
		var next := move_toward(door_open,float(occupied),1.0 if calm else delta*3.5)
		if door_open != next:
			door_open = next
			queue_redraw()

func _draw() -> void:
	if span <= 0: return
	var h := 92.0
	if kind == "entry":
		# Independent sliding leaves retract to reveal the real threshold.
		for i in range(2):
			var width := span * (1.0-door_open) * 0.5
			if width > 0.1:
				var x := 0.0 if i==0 else span-width
				draw_texture_rect_region(GLASS,Rect2(x,-h,width,h),Rect2(0,10,GLASS.get_width()*(1-door_open),80))
		draw_texture_rect(LOGO,Rect2(-8,-126,span+16,44),false)
	else:
		draw_texture_rect(GLASS if near_side else WALL,Rect2(0,-h,span,h),false)
		if kind == "dock":
			draw_texture_rect(SHUTTER,Rect2(span*0.20,-75,span*0.60,75),false)
		elif dept >= 0:
			draw_rect(Rect2(7,-49,span-14,21),Color("#315445"))
			draw_string(ThemeDB.fallback_font,Vector2(7,-34),tr("dept_%d"%dept),HORIZONTAL_ALIGNMENT_CENTER,span-14,14,Color("#fff2d6"))
		if not near_side and kind != "dock":
			draw_texture_rect(LAMP,Rect2(9,-67,10,21),false)
	# Continuous coping and a masonry pier finish every joint, including the sliding door pockets.
	draw_texture_rect(CORNICE,Rect2(0,-98,span,6),false)
	draw_texture_rect(PIER,Rect2(0,-91,8,91),false)
	draw_rect(Rect2(0,-6,11,6),Color("#8b827a"))
	if kind=="entry":
		draw_texture_rect(PIER,Rect2(span-8,-91,8,91),false)
	if kind in ["entry","shopfront"]:
		draw_rect(Rect2(0,-80,span,29),Color(0.16,0.13,0.10,0.23))
		draw_set_transform_matrix(Transform2D(Vector2.RIGHT,Vector2(0.43,1.0),Vector2(0,-86)))
		draw_texture_rect(FABRIC,Rect2(-1,0,span+2,17),false)
		draw_set_transform_matrix(Transform2D.IDENTITY)
		draw_texture_rect(FABRIC,Rect2(6,-69,span+2,8),false,Color("#e6c7ae"))
		draw_line(Vector2(6,-61),Vector2(span+8,-61),Color("#86523d"),2,true)

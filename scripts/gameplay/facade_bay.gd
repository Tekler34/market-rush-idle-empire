class_name MarketFacadeBay
extends Node2D

# Keep the exterior page out of the title screen and share across all wall bays.
class Materials:
	var glass := load("res://assets/premium/environment/gallery.tres") as Texture2D
	var wall := load("res://assets/premium/environment/interior_wall.tres") as Texture2D
	var logo := load("res://assets/premium/environment/letterboard.tres") as Texture2D
	var fabric := load("res://assets/premium/environment/canvas.tres") as Texture2D
	var shutter := load("res://assets/premium/environment/shutter.tres") as Texture2D
	var pier := load("res://assets/premium/environment/stone.tres") as Texture2D
	var cornice := load("res://assets/premium/environment/plaster.tres") as Texture2D
	var lamp := load("res://assets/premium/decorations/porch_light.png") as Texture2D

static var finish: Materials
var span: float
var kind: String
var near_side: bool
var door_open := 0.0
var faded := false
var dept := -1
var sign_text := ""
var ground_start: Vector2
var ground_end: Vector2

func build(a: Vector2, b: Vector2, type: String, foreground: bool, department: int) -> void:
	if not finish: finish = Materials.new()
	ground_start = a
	ground_end = b
	span = a.distance_to(b)
	kind = type
	near_side = foreground
	dept = department
	if dept>=0: sign_text = tr("dept_%d"%dept)
	transform = Transform2D(a.direction_to(b), PremiumRoom.VIEW.affine_inverse().basis_xform(Vector2.DOWN), a)
	z_index = 1400 + roundi((PremiumRoom.VIEW * ((a+b)*0.5)).y) if foreground else -12
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and dept>=0:
		sign_text = tr("dept_%d"%dept)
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
				draw_texture_rect_region(finish.glass,Rect2(x,-h,width,h),Rect2(0,10,finish.glass.get_width()*(1-door_open),80))
		draw_texture_rect(finish.logo,Rect2(-8,-126,span+16,44),false)
	else:
		draw_texture_rect(finish.glass if near_side else finish.wall,Rect2(0,-h,span,h),false)
		if kind == "dock":
			draw_texture_rect(finish.shutter,Rect2(span*0.20,-75,span*0.60,75),false)
		elif dept >= 0:
			draw_rect(Rect2(7,-49,span-14,21),Color("#315445"))
			var font := ManagementSheet.heavy_font()
			var width := font.get_string_size(sign_text,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
			var pixels := clampi(floori(14*(span-22)/maxf(1,width)),8,14)
			draw_string(font,Vector2(7,-34),sign_text,HORIZONTAL_ALIGNMENT_CENTER,span-14,pixels,Color("#fff2d6"))
		if not near_side and kind != "dock":
			draw_texture_rect(finish.lamp,Rect2(9,-67,10,21),false)
	# Continuous coping and a masonry pier finish every joint, including the sliding door pockets.
	draw_texture_rect(finish.cornice,Rect2(0,-98,span,6),false)
	draw_texture_rect(finish.pier,Rect2(0,-91,8,91),false)
	draw_rect(Rect2(0,-6,11,6),Color("#8b827a"))
	if kind=="entry":
		draw_texture_rect(finish.pier,Rect2(span-8,-91,8,91),false)
	if kind in ["entry","shopfront"]:
		draw_rect(Rect2(0,-80,span,29),Color(0.16,0.13,0.10,0.23))
		draw_set_transform_matrix(Transform2D(Vector2.RIGHT,Vector2(0.43,1.0),Vector2(0,-86)))
		draw_texture_rect(finish.fabric,Rect2(-1,0,span+2,17),false)
		draw_set_transform_matrix(Transform2D.IDENTITY)
		draw_texture_rect(finish.fabric,Rect2(6,-69,span+2,8),false,Color("#e6c7ae"))
		draw_line(Vector2(6,-61),Vector2(span+8,-61),Color("#86523d"),2,true)

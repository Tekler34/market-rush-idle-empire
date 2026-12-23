class_name MarketFacadeBay
extends Node2D

var sheet: Texture2D
var ornament := 0
var unloading := false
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
	sheet = load(MarketKit.ART)
	ornament = posmod(roundi(a.x/189.0)+roundi(a.y/234.0),3)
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
	var height := lerpf(a.y,b.y,t)-p.y
	return t >= -0.12 and t <= 1.12 and height >= -8 and height <= (142 if kind=="entry" else 104)

func set_loading(enabled: bool, calm: bool, delta: float) -> void:
	if kind!="dock": return
	unloading = enabled
	var next := move_toward(door_open,float(enabled),1.0 if calm else delta*1.6)
	if door_open!=next:
		door_open = next
		queue_redraw()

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

func _piece(area: Rect2, target: Rect2) -> void:
	draw_texture_rect_region(sheet,target,area)

func _draw() -> void:
	if span<=0: return
	var whole := Rect2(-0.35,-100,span+0.7,100)
	if kind=="entry":
		# Outside edges disappear into the pockets. Handles travel with the glass.
		var fraction := 1.0-smoothstep(0.0,1.0,door_open)
		var visible_width := span*0.5*fraction
		var texels := MarketKit.DOORS.size.x*0.5*fraction
		if visible_width>0.1:
			var middle := MarketKit.DOORS.get_center().x
			_piece(Rect2(middle-texels,MarketKit.DOORS.position.y,texels,MarketKit.DOORS.size.y),Rect2(0,-77,visible_width,77))
			_piece(Rect2(middle,MarketKit.DOORS.position.y,texels,MarketKit.DOORS.size.y),Rect2(span-visible_width,-77,visible_width,77))
	elif near_side:
		_piece(MarketKit.GLASS,whole)
		if kind=="shopfront" and ornament!=1:
			_piece(MarketKit.FLOWERS,Rect2(8,-41,span-16,28))
		elif kind=="bay" and ornament==0:
			_piece(MarketKit.FRUIT,Rect2(span*0.29,-66,span*0.42,37))
	elif kind=="dock":
		if door_open==0:
			_piece(MarketKit.SHUTTER,whole)
		else:
			# Lift the slats behind the lintel. Keep the guide rails stationary.
			var x := span*0.22
			var w := span-2*x
			var lift := 56.0*smoothstep(0,1,door_open)
			_piece(MarketKit.SHUTTER,whole)
			draw_rect(Rect2(x,-lift,w,lift),Color("#193945"))
			var opening := minf(lift,48)
			_piece(Rect2(764,468-244*opening/48,248,244*opening/48),Rect2(span*0.39,-opening,49,opening))
			_piece(Rect2(751,64+lift*2,178,144-lift*2),Rect2(x,-72,w,72-lift))
	else:
		_piece(MarketKit.INSIDE,whole)
		if dept>=0:
			_piece(MarketKit.TITLE,Rect2(4,-65,span-8,54))
			var font := ManagementSheet.heavy_font()
			var width := font.get_string_size(sign_text,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x
			var pixels := clampi(floori(15*(span-41)/maxf(1,width)),8,15)
			draw_string(font,Vector2(18,-34),sign_text,HORIZONTAL_ALIGNMENT_CENTER,span-36,pixels,Color("#fff2d6"))
		elif ornament==0:
			_piece(MarketKit.FRUIT,Rect2(span*0.25,-55,span*0.50,35))
		elif ornament==1:
			_piece(MarketKit.FLOWERS,Rect2(span*0.2,-65,span*0.58,20))
	if kind in ["entry","shopfront"]:
		draw_rect(Rect2(0,-82,span,31),Color(0.06,0.14,0.15,0.32))
		draw_set_transform_matrix(Transform2D(Vector2.RIGHT,Vector2(0.24,1.0),Vector2(0,-95)))
		_piece(MarketKit.CANOPY,Rect2(-1,0,span+2,36))
		draw_set_transform_matrix(Transform2D.IDENTITY)
		if kind=="entry":
			_piece(MarketKit.LOGO,Rect2(-27,-141,span+54,55))
		else:
			_piece(MarketKit.LANTERN,Rect2(-6,-67,21,32))

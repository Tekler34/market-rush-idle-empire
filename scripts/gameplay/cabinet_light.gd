class_name CabinetLight
extends Node2D

## Local art in rack source pixels. Draw once below moving stock, including
## the glass display the bakery switches to on its first capacity upgrade.
const AMBER := Color("#ffb243")
const ICE := Color("#8de4ff")
const AQUA := Color("#36ffde")
var spill := Sprite2D.new()
var housing: Sprite2D
var finish := ""

func mount(f: ShopFixture) -> void:
	housing = f.display.rack if f.display else f.art
	housing.add_child(self)
	housing.texture_changed.connect(_refit)
	spill.texture = PremiumRoom.penumbra
	spill.z_as_relative = false
	spill.z_index = -24
	spill.transform = PremiumRoom.VIEW.scaled_local(Vector2(240,125)/spill.texture.get_size())
	spill.position = PremiumRoom.VIEW*Vector2(0,25)
	f.visual.add_child(spill)
	_refit()

func _refit() -> void:
	finish = housing.texture.resource_path.get_file().get_basename()
	position = Vector2(-housing.texture.get_width()*0.5,4-housing.texture.get_height())
	spill.self_modulate = tint()
	queue_redraw()

func tint() -> Color:
	match finish:
		"bakery","vitrine": return AMBER
		"electronics","checkout": return AQUA
	return ICE

func expose(night: float, daylight: float, blackout: bool) -> void:
	visible = not blackout
	spill.visible = not blackout and night>0.035
	if blackout: return
	modulate.a = 0.20 + daylight*0.19 + night*0.75
	spill.modulate.a = night*(0.24 if finish=="checkout" else 0.60)

func _pool(at: Vector2, size: Vector2, tone: Color) -> void:
	draw_texture_rect(PremiumRoom.penumbra,Rect2(at-size*0.5,size),false,tone)

func _rail(a: Vector2, b: Vector2, reach: Vector2, tone: Color) -> void:
	var start := Color(tone,0.72)
	var end := Color(tone,0.0)
	draw_polygon(PackedVector2Array([a,b,b+reach,a+reach]),PackedColorArray([start,start,end,end]))
	draw_line(a,b,tone.lightened(0.75),3,true)

func _reflection(a: Vector2, b: Vector2, width: float) -> void:
	var edge := Vector2(width,-0.21*width)
	var high := Color(0.94,1,1,0.51)
	var low := Color(0.82,0.97,1,0.035)
	draw_polygon(PackedVector2Array([a,a+edge,b+edge,b]),PackedColorArray([high,high,low,low]))

func _draw() -> void:
	match finish:
		"bakery","vitrine":
			var open := finish=="bakery"
			var left := Vector2(60,110) if open else Vector2(62,114)
			var right := Vector2(245,73) if open else Vector2(254,75)
			for i in 3:
				var bulb := left.lerp(right,(i+0.5)/3.0)
				_pool(bulb+Vector2(0,14),Vector2(86,106),AMBER)
				_pool(bulb,Vector2(26,26),Color("#fffde1"))
			if not open:
				_reflection(Vector2(148,98),Vector2(83,237),22)
				_reflection(Vector2(179,92),Vector2(114,231),7)
		"cooler":
			_rail(Vector2(60,110),Vector2(247,72),Vector2(0,121),ICE)
			_rail(Vector2(60,255),Vector2(247,217),Vector2(0,-38),ICE)
			_reflection(Vector2(132,96),Vector2(62,248),25)
			_reflection(Vector2(166,89),Vector2(96,241),8)
			_reflection(Vector2(228,77),Vector2(158,229),14)
		"freezer":
			_rail(Vector2(23,89),Vector2(212,46),Vector2(46,100),ICE)
			_rail(Vector2(70,192),Vector2(259,148),Vector2(-20,-42),ICE)
			_reflection(Vector2(132,65),Vector2(86,187),16)
			_reflection(Vector2(199,50),Vector2(153,172),8)
		"electronics":
			# Light the headphone silhouettes from the front lip of each step.
			for row in 3:
				var offset := Vector2(17.6,40.0)*row
				_rail(Vector2(35,112)+offset,Vector2(224,68)+offset,Vector2(-12,-36),AQUA)
			_pool(Vector2(116,63),Vector2(146,58),Color(AQUA,0.36))
		"checkout":
			_pool(Vector2(168,41),Vector2(53,45),Color(AQUA,0.60))
			_pool(CheckoutBelt.SCANNER,Vector2(43,22),Color("#ff6235"))

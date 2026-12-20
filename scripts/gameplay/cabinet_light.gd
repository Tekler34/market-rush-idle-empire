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
			for bulb: Vector2 in ([Vector2(81,106),Vector2(144,94),Vector2(202,81)] if open else [Vector2(86,41),Vector2(197,30)]):
				_pool(bulb+Vector2(0,14),Vector2(92,115),AMBER)
				_pool(bulb,Vector2(32,32),Color("#fffde1"))
			if not open:
				_reflection(Vector2(158,50),Vector2(90,151),22)
				_reflection(Vector2(189,46),Vector2(120,147),7)
		"cooler":
			_rail(Vector2(47,101),Vector2(238,62),Vector2(8,122),ICE)
			_rail(Vector2(57,257),Vector2(249,217),Vector2(-4,-38),ICE)
			_reflection(Vector2(132,87),Vector2(62,215),25)
			_reflection(Vector2(166,80),Vector2(96,208),8)
			_reflection(Vector2(228,67),Vector2(157,219),14)
		"freezer":
			_rail(Vector2(23,63),Vector2(215,13),Vector2(58,54),ICE)
			_rail(Vector2(80,128),Vector2(280,68),Vector2(-40,-42),ICE)
			_reflection(Vector2(132,40),Vector2(85,120),16)
			_reflection(Vector2(199,22),Vector2(153,102),8)
		"electronics":
			_rail(Vector2(86,136),Vector2(294,76),Vector2(0,31),AQUA)
			_pool(Vector2(158,43),Vector2(146,58),Color(AQUA,0.36))
		"checkout":
			_pool(Vector2(154,28),Vector2(53,45),Color(AQUA,0.60))
			_pool(Vector2(154,79),Vector2(43,22),Color("#ff6235"))

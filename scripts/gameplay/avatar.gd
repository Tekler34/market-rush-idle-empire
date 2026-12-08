class_name ShopAvatar
extends Node2D

var portrait := Sprite2D.new()
var parcel_sprites: Array[Sprite2D] = []
var steps := 0.0
var stride := 0.0
var is_keeper := false
var is_working := false
var calm := false
var icons: Dictionary[String, Texture2D] = {}

func setup(index: int, uniform := "") -> void:
	is_keeper = index == 0
	var texture_name := "keeper" if is_keeper else "shopper_%d" % index
	portrait.texture = load("res://assets/people/%s.svg" % (uniform if not uniform.is_empty() else texture_name)) as Texture2D
	portrait.position.y = -34
	portrait.scale = Vector2.ONE * 0.81
	add_child(portrait)
	_add_parcel()

func _add_parcel() -> void:
	var i := parcel_sprites.size()
	var parcel := Sprite2D.new()
	parcel.scale = Vector2.ONE * 0.57
	parcel.position = Vector2(10 + floori(i / 4.0) * 9, 13 - 9 * (i % 4))
	parcel.visible = false
	portrait.add_child(parcel)
	parcel_sprites.append(parcel)

func display_goods(goods: Array[String]) -> void:
	while parcel_sprites.size() < goods.size():
		_add_parcel()
	for i in range(parcel_sprites.size()):
		parcel_sprites[i].visible = i < goods.size()
		if i < goods.size():
			var id := goods[i]
			if not icons.has(id):
				icons[id] = load("res://assets/products/%s.svg" % id) as Texture2D
			parcel_sprites[i].texture = icons[id]

func animate(delta: float, movement: Vector2, working := false) -> void:
	if calm:
		portrait.rotation = 0.0
		portrait.position.y = -34
		return
	if movement.length_squared() < 1 and not working and stride == 0.0 and not is_working:
		return
	steps = fmod(steps + delta * (12.0 if movement.length_squared() > 1 else 3.0), TAU)
	stride = sin(steps) if movement.length_squared() > 1 else 0.0
	is_working = working
	portrait.position.y = -34.0 - absf(stride) * 2.6 - (sin(steps) * 1.5 if working else 0.4 * sin(steps))
	portrait.rotation = stride * 0.038
	for parcel in parcel_sprites:
		if parcel.visible:
			parcel.rotation = -stride * 0.06
	if absf(movement.x) > 3:
		portrait.scale.x = absf(portrait.scale.x) * signf(movement.x)
	queue_redraw()

func _draw() -> void:
	draw_set_transform(Vector2(0, 1), 0, Vector2(1, 0.35))
	draw_circle(Vector2.ZERO, 24, Color("#58604739"), true, -1, true)
	if is_keeper:
		draw_arc(Vector2.ZERO, 30, 0, TAU, 36, Color("#338372"), 3, true)
	draw_set_transform(Vector2.ZERO)
	draw_line(Vector2(-9, -11), Vector2(-10, -2 + stride * 3), Color("#4b574f"), 8, true)
	draw_line(Vector2(9, -11), Vector2(10, -2 - stride * 3), Color("#4b574f"), 8, true)

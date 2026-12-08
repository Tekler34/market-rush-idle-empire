class_name ShopFixture
extends StaticBody2D

enum Kind { DELIVERY, SHELF, TILL }
var kind: Kind
var product: String
var caption := Label.new()
var plate := Panel.new()
var art := Sprite2D.new()
var units: Array[Sprite2D] = []
var highlighted := false
var old_capacity := 0
var empty := false
var calm := false
var pulse := 0.0
var previous_stock := -1
const FOOTPRINT := Rect2(-80, -68, 160, 72)
const APPROACH := Vector2(0, 39)

func configure(type: Kind, id: String, at: Vector2, ledger: StoreLedger) -> void:
	kind = type
	product = id
	position = at
	collision_layer = 1
	collision_mask = 0
	var blocker := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = FOOTPRINT.size
	blocker.shape = shape
	blocker.position = FOOTPRINT.get_center()
	add_child(blocker)
	var stand := "register"
	if kind == Kind.DELIVERY:
		stand = "crates_%s" % (id if id in StoreLedger.STARTERS else "mixed")
	elif kind == Kind.SHELF:
		stand = {"bread":"bakery","milk":"dairy","eggs":"dairy","fruit":"produce","vegetables":"produce","frozen":"freezer"}.get(id,"shelf")
	art.texture = load("res://assets/art/fixtures/%s.tres" % stand) as Texture2D
	art.scale = Vector2(0.80,0.64)
	art.position = Vector2(0, -52)
	add_child(art)
	if kind == Kind.SHELF:
		for i in range(8):
			var item := Sprite2D.new()
			item.texture = load(ledger.catalog.products[id].icon) as Texture2D
			item.scale = Vector2.ONE * 0.25
			item.position = Vector2(-51 + (i % 4) * 34, -63 + floori(i / 4.0) * 27)
			add_child(item)
			units.append(item)
	plate.position = Vector2(-81, -116 if kind == Kind.TILL else -2)
	plate.size = Vector2(162, 29)
	plate.add_theme_stylebox_override("panel", ShopTheme.box("#fff5db", 12))
	add_child(plate)
	caption.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size", 19)
	caption.add_theme_color_override("font_color", Color("#32594d"))
	plate.add_child(caption)
	ledger.changed.connect(refresh.bind(ledger))
	refresh(ledger)

func refresh(ledger: StoreLedger) -> void:
	calm = ledger.reduced_motion
	set_process(highlighted and not calm)
	if kind == Kind.SHELF:
		caption.text = "%s  %d/%d" % [tr(("shelf_" if product in StoreLedger.STARTERS else "p_") + product), ledger.stock[product], ledger.capacity[product]]
		if old_capacity != ledger.capacity[product]:
			old_capacity = ledger.capacity[product]
			art.self_modulate = Color.WHITE if old_capacity == 8 else Color("#ffedbd")
		empty = ledger.stock[product] == 0
		for i in range(units.size()):
			var show_unit := i < ceili(8.0 * int(ledger.stock[product]) / int(ledger.capacity[product]))
			if show_unit and not units[i].visible and previous_stock >= 0 and not calm:
				units[i].scale = Vector2.ONE*0.17
				create_tween().tween_property(units[i],"scale",Vector2.ONE*0.25,0.18).set_trans(Tween.TRANS_BACK)
			units[i].visible = show_unit
		previous_stock = ledger.stock[product]
	elif kind == Kind.DELIVERY:
		caption.text = tr("delivery_" + product) if product in StoreLedger.STARTERS else tr("crate_for") % tr("p_" + product)
		if ledger.depot[product] > 0:
			caption.text += "  ×%d" % ledger.depot[product]
	else:
		caption.text = tr("till")
	queue_redraw()

func _process(delta: float) -> void:
	if not highlighted or calm:
		set_process(false)
		return
	pulse = fmod(pulse+delta*4.0,TAU)
	queue_redraw()

func _draw() -> void:
	if highlighted:
		var point := work_point()
		var arrow := point+Vector2(0,-31+(0.0 if calm else sin(pulse)*5.0))
		draw_colored_polygon(PackedVector2Array([arrow+Vector2(-10,-8),arrow+Vector2(10,-8),arrow+Vector2(0,5)]),Color("#ad6538"))
		draw_arc(point, 18, 0, TAU, 32, Color("#a86b34"), 5, true)
		draw_circle(point, 13, Color("#ffd884"), true, -1, true)
		draw_colored_polygon(PackedVector2Array([point+Vector2(-7,2), point+Vector2(0,-5), point+Vector2(7,2), point+Vector2(0,6)]), Color("#9a602d"))
	elif empty:
		draw_circle(Vector2(77, -101), 10, Color("#f3c169"), true, -1, true)
		draw_line(Vector2(77,-106), Vector2(77,-101), Color("#78512f"), 2.5)
		draw_circle(Vector2(77,-97), 1.4, Color("#78512f"))

func work_point() -> Vector2:
	return Vector2(-62, 39) if kind == Kind.TILL else APPROACH

func in_reach(feet: Vector2, radius: float) -> bool:
	var local_feet := feet - position
	var point := APPROACH
	if kind == Kind.TILL:
		point = Geometry2D.get_closest_point_to_segment(local_feet, work_point(), APPROACH)
	return local_feet.distance_squared_to(point) <= radius * radius

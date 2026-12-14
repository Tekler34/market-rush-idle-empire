class_name ShopFixture
extends StaticBody2D

enum Kind { DELIVERY, SHELF, TILL }
var kind: Kind
var product: String
var caption := Label.new()
var plate := Panel.new()
var art: Sprite2D
var highlighted := false
var calm := false
var pulse := 0.0
var visual := Node2D.new()
var display: StockDisplay
var lane := 0
var plate_text := ""
var category_sign: Label
var lane_sign: Label
var receiving_tray: Sprite2D
var delivery_icon: Sprite2D
const FINISH := {
	"bread":"gold", "fruit":"green", "vegetables":"green", "chocolate":"purple",
	"coffee":"gold", "juice":"teal", "electronics":"teal"
}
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
	add_child(visual)
	lane = DepartmentLayout.department(at)
	_build_art(ledger)
	plate.size = Vector2(90, 29)
	plate.add_theme_stylebox_override("panel", ManagementSheet.surface("card_cream",10))
	visual.add_child(plate)
	plate.scale = Vector2.ONE * 0.77
	caption.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size", 19)
	caption.add_theme_color_override("font_color", Color("#32594d"))
	plate.add_child(caption)
	ledger.changed.connect(refresh.bind(ledger))
	refresh(ledger)

func _build_art(ledger: StoreLedger) -> void:
	if kind == Kind.SHELF:
		display = StockDisplay.new()
		visual.add_child(display)
		display.configure(product, ledger.catalog)
		# Mount the printed strip on the leading edge, clear of the stock slots.
		category_sign = Label.new()
		var finish: String = FINISH.get(product,"blue")
		category_sign.add_theme_stylebox_override("normal",ManagementSheet.surface("header_"+finish,16))
		category_sign.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		category_sign.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		category_sign.add_theme_font_override("font",ManagementSheet.heavy_font())
		category_sign.add_theme_color_override("font_outline_color",Color("#43291c"))
		category_sign.add_theme_constant_override("outline_size",3)
		category_sign.position = Vector2(-43,-23)
		category_sign.rotation = -0.22
		category_sign.scale = Vector2.ONE * 0.565
		category_sign.size = Vector2(185,40)
		visual.add_child(category_sign)
		return
	art = Sprite2D.new()
	art.texture = preload("res://assets/premium/interior/checkout.webp") if kind == Kind.TILL else preload("res://assets/premium/interior/receiving.webp")
	art.centered = false
	art.offset = Vector2(-art.texture.get_width()*0.5,-art.texture.get_height()+4)
	art.scale = Vector2.ONE * (143.0 if kind == Kind.TILL else 127.0) / art.texture.get_width()
	visual.add_child(art)
	if kind == Kind.TILL:
		var rail := Sprite2D.new()
		rail.texture = preload("res://assets/premium/decorations/barrier_rope.png")
		rail.scale = Vector2.ONE*46.0/rail.texture.get_width()
		rail.position = Vector2(-41,-2)
		visual.add_child(rail)
		var basket := Sprite2D.new()
		basket.texture = preload("res://assets/premium/decorations/basket_hand.png")
		basket.scale = Vector2.ONE*26.0/basket.texture.get_width()
		basket.position = Vector2(46,-20)
		visual.add_child(basket)
		lane_sign = Label.new()
		lane_sign.text = "%02d" % (lane+1)
		lane_sign.add_theme_font_override("font",ManagementSheet.heavy_font())
		lane_sign.add_theme_font_size_override("font_size",17)
		lane_sign.add_theme_stylebox_override("normal",ShopTheme.box("#326244",4))
		lane_sign.position = Vector2(-9,-51)
		visual.add_child(lane_sign)
	if kind == Kind.DELIVERY:
		var carton := Sprite2D.new()
		carton.texture = load(ledger.catalog.products[product].crate) as Texture2D
		carton.scale = Vector2.ONE * 45.0 / carton.texture.get_width()
		carton.position = Vector2(18,-91)
		visual.add_child(carton)
		delivery_icon = Sprite2D.new()
		delivery_icon.texture = load(ledger.catalog.products[product].icon) as Texture2D
		delivery_icon.scale = Vector2.ONE * 39.0/delivery_icon.texture.get_width()
		delivery_icon.position = Vector2(-28,-77)
		visual.add_child(delivery_icon)
		receiving_tray = Sprite2D.new()
		receiving_tray.texture = load(ledger.catalog.products[product].tray) as Texture2D
		receiving_tray.scale = Vector2.ONE * 49.0 / receiving_tray.texture.get_width()
		receiving_tray.position = Vector2(-8,-34)
		visual.add_child(receiving_tray)

func _label_shelf(ledger: StoreLedger) -> void:
	var title := tr("p_"+product)
	if category_sign.text != title:
		category_sign.text = title
		var font := category_sign.get_theme_font("font")
		var width := font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,24).x
		category_sign.add_theme_font_size_override("font_size",mini(24,floori(24.0*168/maxf(1,width))))
	caption.text = "%d/%d" % [ledger.stock[product],ledger.capacity[product]]
	display.refresh(ledger.stock[product],ledger.capacity[product],calm)

func refresh(ledger: StoreLedger) -> void:
	calm = ledger.reduced_motion
	set_process(highlighted and not calm)
	if kind == Kind.SHELF:
		_label_shelf(ledger)
	elif kind == Kind.DELIVERY:
		receiving_tray.visible = ledger.depot[product] > 0
		caption.text = tr("delivery_" + product) if product in StoreLedger.STARTERS else tr("crate_for") % tr("p_" + product)
		if ledger.depot[product] > 0:
			caption.text += "  ×%d" % ledger.depot[product]
	else:
		caption.text = tr("till") + "  %02d" % (lane+1)
	if plate_text != caption.text:
		plate_text = caption.text
		var font := caption.get_theme_font("font")
		var text_width := font.get_string_size(plate_text,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x
		plate.size.x = maxf(61,text_width+20)
		plate.position.x = -plate.size.x*plate.scale.x*0.5
		if kind == Kind.SHELF:
			plate.position.y = -4
		elif kind == Kind.TILL:
			plate.position = Vector2(-27,-52)
		else:
			plate.position.y = -12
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

func work_point() -> Vector2:
	return Vector2(-62, 39) if kind == Kind.TILL else APPROACH

func in_reach(feet: Vector2, radius: float) -> bool:
	var local_feet := feet - position
	var point := APPROACH
	if kind == Kind.TILL:
		point = Geometry2D.get_closest_point_to_segment(local_feet, work_point(), APPROACH)
	return local_feet.distance_squared_to(point) <= radius * radius

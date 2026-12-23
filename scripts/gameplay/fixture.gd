class_name ShopFixture
extends StaticBody2D

enum Kind { DELIVERY, SHELF, TILL }
var kind: Kind
var product: String
var caption := Label.new()
var plate := Panel.new()
var art: Sprite2D
var ground_shade: Sprite2D
var light: CabinetLight
var highlighted := false
var editing := false:
	set(value):
		editing = value
		if belt: belt.visible = not value
var calm := false
var pulse := 0.0
var marker: Sprite2D
var visual := Node2D.new()
var display: StockDisplay
var belt: CheckoutBelt
var lane := 0
var plate_text := ""
var label_locale := ""
var last_depot := -1
var last_lane := -1
var scarce := false
static var urgent_plate: StyleBoxFlat
static var normal_plate: StyleBoxFlat
var inlay: Sprite2D
var category_sign: Label
var lane_sign: Label
var receiving_tray: Sprite2D
var delivery_icon: Sprite2D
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
	if kind==Kind.TILL or (display and display.cabinet in ["bakery","cooler","freezer","electronics"]):
		light = CabinetLight.new()
		light.mount(self)
	plate.size = Vector2(90,33)
	if not normal_plate:
		normal_plate = ManagementSheet.slab("#163766","#ffda6b",15,4)
		urgent_plate = ManagementSheet.slab("#a9361b","#ffe58a",15,4)
	plate.add_theme_stylebox_override("panel",normal_plate)
	visual.add_child(plate)
	plate.scale = Vector2.ONE*0.82
	caption.add_theme_font_override("font",ManagementSheet.heavy_font())
	caption.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size", 18)
	caption.add_theme_color_override("font_color", Color("#fff6cf"))
	plate.add_child(caption)
	ledger.changed.connect(refresh.bind(ledger))
	refresh(ledger)

func _build_art(ledger: StoreLedger) -> void:
	var style := BayFinish.Style.LANE if kind==Kind.TILL else BayFinish.Style.DOCK
	if kind==Kind.SHELF: style = BayFinish.PRODUCTS[product]
	inlay = BayFinish.inlay(style)
	visual.add_child(inlay)
	if kind == Kind.SHELF:
		display = StockDisplay.new()
		visual.add_child(display)
		display.configure(product, ledger.catalog)
		if product in BayFinish.FRIDGES: display.add_child(BayFinish.crown(product))
		category_sign = BayFinish.nameplate(style,ledger.catalog.products[product].icon)
		visual.add_child(category_sign)
		return
	art = Sprite2D.new()
	art.texture = load("res://assets/premium/interior/checkout.webp") if kind == Kind.TILL else MarketKit.piece(MarketKit.CART)
	art.centered = false
	art.offset = Vector2(-art.texture.get_width()*0.5,-art.texture.get_height()+4)
	art.scale = Vector2.ONE * (143.0 if kind == Kind.TILL else 127.0) / art.texture.get_width()
	visual.add_child(art)
	if kind == Kind.TILL:
		belt = CheckoutBelt.new()
		belt.position = art.offset
		art.add_child(belt)
		var rail := Sprite2D.new()
		rail.texture = load("res://assets/premium/decorations/barrier_rope.png")
		rail.scale = Vector2.ONE*46.0/rail.texture.get_width()
		rail.position = Vector2(-41,-2)
		visual.add_child(rail)
		var basket := Sprite2D.new()
		basket.texture = load("res://assets/premium/decorations/basket_hand.png")
		basket.scale = Vector2.ONE*26.0/basket.texture.get_width()
		basket.position = Vector2(46,-20)
		visual.add_child(basket)
		lane_sign = Label.new()
		lane_sign.text = "%02d" % (lane+1)
		lane_sign.add_theme_font_override("font",ManagementSheet.heavy_font())
		lane_sign.add_theme_font_size_override("font_size",18)
		lane_sign.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lane_sign.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var number_plate := BayFinish.fitting(BayFinish.Style.LANE,0,75,Vector2(18.5,14.5),0.57)
		number_plate.show_behind_parent = true
		lane_sign.add_child(number_plate)
		lane_sign.position = Vector2(-18,-41)
		lane_sign.size = Vector2(37,29)
		visual.add_child(lane_sign)
	if kind == Kind.DELIVERY:
		var dock_tag := BayFinish.fitting(BayFinish.Style.LANE,79,124,Vector2(0,-9),0.39)
		dock_tag.rotation = -0.13
		visual.add_child(dock_tag)
		var carton := Sprite2D.new()
		carton.texture = load(ledger.catalog.products[product].crate) as Texture2D
		carton.scale = Vector2.ONE * 45.0 / carton.texture.get_width()
		carton.position = Vector2(18,-81)
		visual.add_child(carton)
		delivery_icon = Sprite2D.new()
		delivery_icon.texture = load(ledger.catalog.products[product].icon) as Texture2D
		delivery_icon.scale = Vector2.ONE * 39.0/delivery_icon.texture.get_width()
		delivery_icon.position = Vector2(-28,-68)
		visual.add_child(delivery_icon)
		receiving_tray = Sprite2D.new()
		receiving_tray.texture = load(ledger.catalog.products[product].tray) as Texture2D
		receiving_tray.scale = Vector2.ONE * 49.0 / receiving_tray.texture.get_width()
		receiving_tray.position = Vector2(-8,-29)
		visual.add_child(receiving_tray)

## Tint only the casing. Inventory, signs and guidance retain their own contrast.
func illuminate(ambient: Color, cast: Vector2, night: float, daylight: float, blackout: bool) -> void:
	inlay.self_modulate = ambient
	var shell := display.rack if display else art
	shell.self_modulate = Color.WHITE.lerp(ambient,0.68 if light and not blackout else 0.92)
	if light: light.expose(night,daylight,blackout)
	# Offset expands the existing feathered footprint away from the window.
	# Keep the actual anchor free for the floor planner and committed moves.
	var reach := cast * (0.62 if kind==Kind.TILL else 1.0)
	ground_shade.scale = (Vector2(193,101)+reach.abs()*1.55)/ground_shade.texture.get_size()
	ground_shade.offset = reach/ground_shade.scale
	ground_shade.modulate = Color(0.22,0.13,0.17,0.38+daylight*0.105)

func _label_shelf(ledger: StoreLedger, localize: bool) -> void:
	if localize:
		var title := tr("p_"+product)
		category_sign.text = title
		var font := category_sign.get_theme_font("font")
		var width := font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,24).x
		category_sign.add_theme_font_size_override("font_size",mini(24,floori(24.0*134/maxf(1,width))))
	var alert := ledger.sales>0 and ledger.available(product)*4<=ledger.capacity[product]
	if scarce!=alert or display.last_count!=ledger.stock[product] or display.last_capacity!=ledger.capacity[product]:
		caption.text = ("! " if alert else "") + "%d/%d" % [ledger.stock[product],ledger.capacity[product]]
	if scarce!=alert:
		scarce = alert
		plate.add_theme_stylebox_override("panel",urgent_plate if scarce else normal_plate)
	display.refresh(ledger.stock[product],ledger.capacity[product],calm)

func refresh(ledger: StoreLedger) -> void:
	calm = ledger.reduced_motion
	set_process(highlighted and not calm)
	var locale := TranslationServer.get_locale()
	var localize := label_locale != locale
	label_locale = locale
	if kind == Kind.SHELF:
		_label_shelf(ledger,localize)
	elif kind == Kind.DELIVERY:
		if not localize and last_depot==ledger.depot[product]: return
		last_depot = ledger.depot[product]
		receiving_tray.visible = ledger.depot[product] > 0
		caption.text = tr("delivery_" + product) if product in StoreLedger.STARTERS else tr("crate_for") % tr("p_" + product)
		if ledger.depot[product] > 0:
			caption.text += "  ×%d" % ledger.depot[product]
	else:
		belt.refresh(ledger)
		if not localize and last_lane==lane: return
		last_lane = lane
		caption.text = tr("till") + "  %02d" % (lane+1)
	if plate_text != caption.text:
		plate_text = caption.text
		var font := caption.get_theme_font("font")
		var text_width := font.get_string_size(plate_text,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
		plate.size.x = maxf(61,text_width+20)
		plate.position.x = -plate.size.x*plate.scale.x*0.5
		if kind == Kind.SHELF:
			plate.position = Vector2(73-plate.size.x*plate.scale.x,-display.rack.texture.get_height()*display.scale.y+5)
			# Keep even the low-stock warning clear of the cooler medallion.
			if display.cabinet=="cooler": plate.position.x = maxf(30,plate.position.x)
			if display.cabinet in ["produce","freezer","electronics"]:
				plate.position.y -= 20.0
		elif kind == Kind.TILL:
			plate.position.y = -art.texture.get_height()*art.scale.y-4
		else:
			plate.position.y = -133

# A single upright marker moves with the current objective, away from the work point.
func point_to(enabled: bool, reduced: bool) -> void:
	calm = reduced
	if enabled and not marker:
		marker = Sprite2D.new()
		marker.texture = PlayHud.icon(PlayHud.Motif.ARROW)
		marker.scale = Vector2.ONE*0.43
		marker.position = Vector2(0,_marker_top())
		marker.z_index = 5
		visual.add_child(marker)
	if highlighted != enabled:
		highlighted = enabled
		queue_redraw()
	if marker:
		marker.visible = enabled
		if calm: marker.position.y = _marker_top()
	set_process(enabled and not reduced)

func _marker_top() -> float:
	if kind==Kind.SHELF: return -display.rack.texture.get_height()*display.scale.y-31.0
	return -art.texture.get_height()*art.scale.y-(44.0 if kind==Kind.DELIVERY else 41.0)

func _process(delta: float) -> void:
	pulse = fmod(pulse+delta*4.0,TAU)
	marker.position.y = _marker_top()+sin(pulse)*5.0

func _draw() -> void:
	if highlighted and not editing:
		draw_circle(work_point(),19,Color("#133457cc"),true,-1,true)
		draw_arc(work_point(),16,0,TAU,32,Color("#ffdf69"),4,true)

func work_point() -> Vector2:
	return Vector2(-62, 39) if kind == Kind.TILL else APPROACH

func in_reach(feet: Vector2, radius: float) -> bool:
	var local_feet := feet - position
	var point := APPROACH
	if kind == Kind.TILL:
		point = Geometry2D.get_closest_point_to_segment(local_feet, work_point(), APPROACH)
	return local_feet.distance_squared_to(point) <= radius * radius

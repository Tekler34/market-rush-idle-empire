class_name NeighborhoodPanel
extends VBoxContainer

## Only the open Records page owns portraits. Each person has a distinct
## visit history even when two shoppers share a character design.
const ATLAS := "res://assets/premium/hud/neighbors.png"
const CAST := ["regular", "impatient", "bargain", "vip", "millionaire", "influencer", "bulk", "mischief", "confused", "golden"]
const PAGE_SIZE := 3
const INK := ManagementSheet.INK
const NOTE := ManagementSheet.SECONDARY
const CREAM := Color("#fff5df")

class Visitor:
	var card: PanelContainer
	var portrait: TextureRect
	var name: Label
	var basket: Label
	var product: TextureRect
	var count: Label
	var id := ""

var score: Label
var service: ProgressBar
var returns: ProgressBar
var service_total: Label
var loyalty_total: Label
var hint: Label
var regulars: Label
var trips: Label
var empty: HBoxContainer
var guests: Array[Visitor] = []
var people: Array[String] = []
var first := 0
var pager: HBoxContainer
var earlier: Button
var later: Button
var range_label: Label
var last_repeats := -1
var last_service := -1
var paper := ManagementSheet.slab("#fffbef", "#e7bb77", 24, 5, 13)

func _text(parent: Control, value: String, px: int, tint: Color, expand := false, heavy := true) -> Label:
	var label := Label.new()
	ManagementSheet.letter(label, px, tint, heavy)
	label.text = value
	if expand: label.size_flags_horizontal = SIZE_EXPAND_FILL
	else: label.autowrap_mode = TextServer.AUTOWRAP_OFF
	parent.add_child(label)
	return label

func _art(parent: Control, bounds: Vector2) -> TextureRect:
	var icon := TextureRect.new()
	ManagementSheet.illustration(icon)
	icon.custom_minimum_size = bounds
	icon.size_flags_vertical = SIZE_SHRINK_CENTER
	parent.add_child(icon)
	return icon

func _row(parent: Control, gap: int) -> HBoxContainer:
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", gap)
	parent.add_child(line)
	return line

func _meter(parent: Control, key: String, tint: String, cap: int) -> ProgressBar:
	var meter := ProgressBar.new()
	meter.max_value = cap
	meter.custom_minimum_size.y = 17
	meter.size_flags_horizontal = SIZE_EXPAND_FILL
	meter.size_flags_vertical = SIZE_SHRINK_CENTER
	meter.accessibility_name = tr(key)
	meter.mouse_filter = MOUSE_FILTER_IGNORE
	PlayHud.gauge(meter, tint)
	parent.add_child(meter)
	return meter

func build() -> void:
	add_theme_constant_override("separation", 10)
	var banner := PanelContainer.new()
	# Let the enclosing journal handle swipes starting over the artwork.
	banner.mouse_filter = MOUSE_FILTER_PASS
	banner.add_theme_stylebox_override("panel", ManagementSheet.slab("#214979", "#83dfff", 27, 5, 17))
	add_child(banner)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 9)
	banner.add_child(content)
	var top := _row(content, 13)
	_art(top, Vector2(106, 106)).texture = PlayHud.icon(PlayHud.Motif.LINE)
	var board := VBoxContainer.new()
	board.size_flags_horizontal = SIZE_EXPAND_FILL
	board.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_child(board)
	var headline := _row(board, 4)
	_text(headline, tr("neighbor_rating"), 27, Color.WHITE, true)
	score = _text(headline, "", 32, Color("#ffdc72"))
	ManagementSheet.shadow(score, Color("#152d55"), 4)
	for loyalty: bool in [false, true]:
		var row := _row(board, 9)
		var key := "neighbor_loyalty" if loyalty else "neighbor_service"
		_text(row, tr(key), 21, Color("#d3efff")).custom_minimum_size.x = 104
		var cap := StoreLedger.RETURN_POINTS_CAP if loyalty else 100 - StoreLedger.RETURN_POINTS_CAP
		var gauge := _meter(row, key, "#ffbd38" if loyalty else "#56e5c2", cap)
		var count := _text(row, "", 21, Color.WHITE)
		count.custom_minimum_size.x = 87
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		if loyalty:
			returns = gauge
			loyalty_total = count
		else:
			service = gauge
			service_total = count
	hint = _text(content, "", 20, CREAM, true, false)
	var strip := _row(self, 10)
	regulars = _text(strip, "", 25, Color("#ffe291"), true)
	trips = _text(strip, "", 21, Color("#c9edff"), true)
	trips.size_flags_stretch_ratio = 1.35
	trips.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	empty = _row(self, 12)
	_art(empty, Vector2(88, 88)).texture = PlayHud.icon(PlayHud.Motif.GUIDE)
	_text(empty, tr("neighbor_empty"), 22, Color.WHITE, true)

func _new_visitor() -> Visitor:
	var guest := Visitor.new()
	guest.card = PanelContainer.new()
	guest.card.mouse_filter = MOUSE_FILTER_PASS
	guest.card.add_theme_stylebox_override("panel", paper)
	add_child(guest.card)
	var row := _row(guest.card, 10)
	var tile := PanelContainer.new()
	tile.mouse_filter = MOUSE_FILTER_PASS
	tile.add_theme_stylebox_override("panel", ManagementSheet.slab("#c8efff", "#83c9e2", 17, 3))
	tile.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(tile)
	guest.portrait = _art(tile, Vector2(100, 78))
	var detail := VBoxContainer.new()
	detail.alignment = BoxContainer.ALIGNMENT_CENTER
	detail.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(detail)
	guest.name = _text(detail, "", 25, INK, true)
	guest.basket = _text(detail, "", 20, NOTE, true, false)
	guest.product = _art(row, Vector2(63, 63))
	guest.count = _text(row, "", 20, Color("#164c45"), true)
	guest.count.size_flags_stretch_ratio = 0.42
	guest.count.size_flags_vertical = SIZE_SHRINK_CENTER
	guest.count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	guest.count.add_theme_stylebox_override("normal", ManagementSheet.slab("#d7f8e6", "#8fdbba", 16, 3, 7))
	guests.append(guest)
	return guest

static func portrait(id: String) -> AtlasTexture:
	var slot := CAST.find(id)
	assert(slot >= 0)
	var face := AtlasTexture.new()
	face.atlas = load(ATLAS)
	face.region = Rect2(slot % 5 * 112, floori(slot / 5.0) * 88, 112, 88)
	face.filter_clip = true
	return face

func sync(s: StoreLedger) -> void:
	var book := s.visits
	var changed := last_repeats != book.repeat_visits()
	if not changed and last_service == s.neighborhood_service(): return
	last_service = s.neighborhood_service()
	score.text = "%d / 100" % s.neighborhood_reputation()
	score.accessibility_name = tr("neighbor_rating") + " " + score.text
	service.value = last_service
	service_total.text = "%d / %d" % [last_service, int(service.max_value)]
	if not changed: return
	last_repeats = book.repeat_visits()
	returns.value = s.return_points()
	loyalty_total.text = "%d / %d" % [s.return_points(), int(returns.max_value)]
	hint.text = tr("neighbor_full" if returns.value == returns.max_value else "neighbor_tip") % StoreLedger.RETURN_POINTS_CAP
	regulars.text = tr("neighbor_regulars") % book.regular_count()
	trips.text = tr("neighbor_trips") % last_repeats
	empty.visible = book.regular_count() == 0
	people = book.recent_regulars(book.regular_count())
	if people.size() > PAGE_SIZE and not pager:
		pager = _row(self, 10)
		earlier = _turn_button(s, -PAGE_SIZE)
		range_label = _text(pager, "", 21, CREAM, true)
		range_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		later = _turn_button(s, PAGE_SIZE)
	_show_page(s)

func _turn_button(s: StoreLedger, step: int) -> Button:
	var button := Button.new()
	ManagementSheet.action_style(button)
	ManagementSheet.action_color(button, "team")
	button.text = "‹" if step < 0 else "›"
	button.accessibility_name = tr("neighbor_prev" if step < 0 else "neighbor_next")
	button.add_theme_font_size_override("font_size", 34)
	button.pressed.connect(func() -> void:
		first += step
		_show_page(s))
	pager.add_child(button)
	return button

func _show_page(s: StoreLedger) -> void:
	var book := s.visits
	if first < 0 or first >= people.size(): first = 0
	var last := mini(first + PAGE_SIZE, people.size())
	for index in last - first:
		var id := people[first + index]
		var guest := guests[index] if index < guests.size() else _new_visitor()
		guest.card.show()
		var kind := id.get_slice("/", 0)
		if guest.id != id:
			guest.id = id
			guest.portrait.texture = portrait(kind)
		# Two regulars can share an appearance, product and visit count. Use the
		# stable slot across pages, even if the other regular just joined.
		var caption := tr("neighbor_visitor" if kind == "regular" else "who_" + kind)
		for slot in range(1, VisitBook.PER_PERSONALITY + 1):
			var peer := VisitBook.identity(kind, slot)
			if peer != id and book.count_for(peer) >= 2:
				caption = tr("neighbor_profile") % [caption, int(id.get_slice("/", 1))]
				break
		guest.name.text = caption
		var product := book.last_product_for(id)
		guest.basket.text = tr("neighbor_basket") % tr("p_" + product)
		guest.product.texture = load(s.catalog.products[product].icon)
		guest.count.text = tr("neighbor_visits") % book.count_for(id)
		guest.card.accessibility_name = " · ".join([guest.name.text, guest.count.text, guest.basket.text])
	for i in range(last - first, guests.size()): guests[i].card.hide()
	if pager:
		pager.visible = people.size() > PAGE_SIZE
		move_child(pager, -1)
		earlier.disabled = first == 0
		later.disabled = last == people.size()
		var span := str(last) if last == first + 1 else "%d–%d" % [first + 1, last]
		range_label.text = "%s  ·  %s / %d" % [tr("neighbor_recent"), span, people.size()]

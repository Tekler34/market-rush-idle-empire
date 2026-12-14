class_name TradeReport
extends VBoxContainer
## Instantiated only inside the open journal. Reuse the same rows for live sales.
const METRICS := {
	"revenue":["off_revenue","coin"], "cost":["order_expense","depot"],
	"sales":["off_customers","traffic"], "units":["off_items","carry"],
	"orders":["order_orders","scan"], "best":["order_streak","crew_medal"]
}
var totals: Dictionary[String,Label] = {}
var leaders: Array[HBoxContainer] = []
var empty: Label
var last_number := -1
var last_sales := -1
var last_partial := false
var summary: Label

func _label(parent: Control, caption: String, px: int, tint: Color) -> Label:
	var label := Label.new()
	ManagementSheet.letter(label,px,tint)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.text = caption
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	parent.add_child(label)
	return label

func _illustration(parent: Control, width: int) -> TextureRect:
	var image := TextureRect.new()
	ManagementSheet.illustration(image)
	image.custom_minimum_size = Vector2(width,width)
	parent.add_child(image)
	return image

func _band(parent: Control, fill: String, edge: String, pad: int) -> HBoxContainer:
	var shell := PanelContainer.new()
	shell.add_theme_stylebox_override("panel",ManagementSheet.slab(fill,edge,24,5,pad))
	shell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(shell)
	var band := HBoxContainer.new()
	band.add_theme_constant_override("separation",12)
	band.alignment = BoxContainer.ALIGNMENT_CENTER
	shell.add_child(band)
	return band

func build(subheading: Label) -> void:
	summary = subheading
	add_theme_constant_override("separation",10)
	var hero := _band(self,"#254477","#82dbff",10)
	_illustration(hero,88).texture = load(PremiumUI.DISTRICT+"coin.webp")
	var profit := VBoxContainer.new()
	hero.add_child(profit)
	_label(profit,tr("order_margin"),22,Color.WHITE)
	totals["profit"] = _label(profit,"",36,Color("#ffdb75"))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation",10)
	grid.add_theme_constant_override("v_separation",10)
	add_child(grid)
	for key: String in METRICS:
		var data: Array = METRICS[key]
		var tile := _band(grid,"#fff9e9","#dfb880",10)
		_illustration(tile,64).texture = load(ManagementSheet.ART+String(data[1])+".png")
		var text := VBoxContainer.new()
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile.add_child(text)
		_label(text,tr(data[0]),20,ManagementSheet.SECONDARY)
		totals[key] = _label(text,"",26,ManagementSheet.INK)
	var lower := _band(self,"#183461","#5986be",15)
	var board := VBoxContainer.new()
	board.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lower.add_child(board)
	_label(board,tr("order_top"),24,Color("#ffdb75"))
	empty = _label(board,"",20,Color.WHITE)
	for i in 3:
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation",10)
		board.add_child(line)
		leaders.append(line)
		_illustration(line,49)
		_label(line,"",20,Color.WHITE).custom_minimum_size.x = 192
		var gauge := ProgressBar.new()
		ManagementSheet.meter(gauge,["#ffb642","#54d6ae","#6cbefc"][i])
		gauge.show_percentage = false
		gauge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		gauge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		gauge.custom_minimum_size.y = 18
		line.add_child(gauge)
		var value := _label(line,"",22,Color.WHITE)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		value.custom_minimum_size.x = 60
	var tip := _label(self,tr("order_hint")%TradeDay.GAP,20,Color("#e2f3ff"))
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func sync(store: StoreLedger, archive: bool) -> void:
	var row := store.trade.previous if archive else store.trade.today
	if row.is_empty() or (last_number==row.number and last_sales==row.sales and last_partial==row.partial): return
	last_number = int(row.number)
	last_sales = int(row.sales)
	last_partial = row.partial
	summary.text = tr("order_partial" if last_partial else "order_day")%last_number
	totals.profit.text = str(int(row.revenue)-int(row.cost))
	for key: String in METRICS: totals[key].text = str(int(row[key]))
	var keys: Array = row.items.keys()
	keys.sort_custom(func(a: String,b: String) -> bool:
		return a<b if row.items[a]==row.items[b] else row.items[a]>row.items[b])
	empty.visible = keys.is_empty()
	empty.text = tr("order_quiet" if archive else "order_empty")
	for i in leaders.size():
		var line := leaders[i]
		line.visible = i<keys.size()
		if not line.visible: continue
		var id := String(keys[i])
		(line.get_child(0) as TextureRect).texture = load(store.catalog.products[id].icon)
		(line.get_child(1) as Label).text = tr("p_"+id)
		(line.get_child(2) as ProgressBar).value = 100.0*int(row.items[id])/int(row.items[keys[0]])
		(line.get_child(3) as Label).text = str(int(row.items[id]))

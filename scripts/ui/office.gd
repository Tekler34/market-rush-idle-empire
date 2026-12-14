class_name MarketOffice
extends ManagementSheet

signal visit(index: int)
signal journal_requested
signal arrange_requested
signal dismissed
signal settings_changed
const TABS := ["staff","upgrade","wing","product","settings","journal"]
const HEADERS := {"staff":"blue","upgrade":"gold","wing":"green","product":"green","settings":"teal","customize":"purple"}
var spread: GridContainer
var ledger: StoreLedger
var tab := "staff"
var offers: Dictionary[Button, Array] = {}
var wait_until := 0
var confirmation := ""
var training := false
var seen_level := -1
var seen_money := -1
var previews: Dictionary[String, Label] = {}
var gauges: Dictionary[String, ProgressBar] = {}
var duties: Dictionary[String, Label] = {}
var assignment: Callable

func setup(store: StoreLedger) -> void:
	ledger = store
	build_shell(func() -> void: dismiss_animated(ledger.reduced_motion,dismissed.emit))

func release_page() -> void:
	clear_offers()
	clear_tabs()
	pin.texture = null

func clear_offers() -> void:
	spread = null
	offers.clear()
	previews.clear()
	gauges.clear()
	duties.clear()
	for c in rows.get_children():
		rows.remove_child(c)
		c.queue_free()

func open(page: String) -> void:
	tab = page
	training = false
	confirmation = ""
	begin_page()
	refresh(true)
	reveal_cards()

func set_training(enabled: bool) -> void:
	training = enabled
	confirmation = ""
	scroll.scroll_vertical = 0
	refresh(true)
	reveal_cards()

func _tabs() -> void:
	clear_tabs()
	match tab:
		"staff":
			add_tab(tr("tab_staff"),not training,set_training.bind(false))
			add_tab(tr("mg_training"),training,set_training.bind(true))
		"wing","product":
			for id: String in ["wing","product"]:
				add_tab(tr("tab_"+id),tab==id,open.bind(id))
			add_tab(tr("plan_tab"),false,arrange_requested.emit)
		"settings","customize":
			add_tab(tr("tab_settings"),tab=="settings",open.bind("settings"))
			add_tab(tr("wardrobe"),tab=="customize",open.bind("customize"))
	buttons.visible = buttons.get_child_count()>0

func refresh(force := false) -> void:
	if not visible: return
	reduced_motion = ledger.reduced_motion
	if not force and ledger.level()==seen_level:
		if ledger.money!=seen_money:
			for b in offers: _state(b,offers[b][0],offers[b][1])
			seen_money = ledger.money
		_update_live_rows()
		return
	seen_level = ledger.level()
	seen_money = ledger.money
	clear_offers()
	_tabs()
	var page_name := tr("wardrobe") if tab=="customize" else tr("tab_"+tab)
	var intro := tr("mg_intro_"+tab)
	match tab:
		"staff": intro = tr("crew_count")%[ledger.staff.size(),ShopRules.ROLES.size()]
		"upgrade":
			var total := 0
			for rank: int in ledger.upgrades.values(): total += rank
			intro = tr("gear_count")%[total,ShopRules.MAX_UPGRADE*ShopRules.UPGRADES.size()]
		"wing": intro = tr("wing_count")%[ledger.wings,ShopRules.WINGS.size()]
		"product": intro = tr("goods_count")%[ledger.stock.size(),ledger.catalog.products.size()]
	header(HEADERS[tab],tr("nav_team") if tab=="staff" else page_name,intro)
	match tab:
		"staff":
			for role: String in ShopRules.ROLES:
				if not training or ledger.staff.has(role): _offer(role)
			if rows.get_child_count()==0:
				var empty := _card(tr("mg_no_staff"),tr("mg_train_hint"),ART+"crew_medal.png")
				empty.text = tr("tab_staff")
				empty.pressed.connect(set_training.bind(false))
		"upgrade":
			for id: String in ShopRules.UPGRADES: _offer(id)
		"wing":
			var plan := DepartmentPlan.new()
			plan.purchased = ledger.wings
			plan.layout = ledger.layout
			plan.custom_minimum_size.y = 295
			rows.add_child(plan)
			_offer("east")
			for i in range(ledger.wings):
				var b := _card(tr("dept_%d"%i),tr("wing_open"),ledger.catalog.products[ShopRules.WINGS[i][0]].icon)
				b.text = tr("visit")
				b.pressed.connect(visit.emit.bind(i))
		"product":
			for group: Array in ShopRules.WINGS:
				for id: String in group: _offer(id)
		"customize":
			ledger.style.sync(ledger)
			for kind: String in ["theme","outfit","decor"]:
				for id: String in MarketPresentation.options(kind): _cosmetic(kind,id)
		"settings":
			for channel: String in ["master","music","effects"]: _volume(channel)
			_setting("haptics",tr("on") if ledger.book.haptics else tr("off"))
			var quality := _card(tr("quality"),"")
			quality.text = tr("quality_low" if ledger.style.values.quality=="low" else String(ledger.style.values.quality))
			quality.pressed.connect(_quality)
			_setting("reduce_motion",tr("on") if ledger.reduced_motion else tr("off"))
			_setting("language",tr("language_name"))
			for key: String in ["sound","skip"]: _setting(key,tr("on") if ledger.book.get(key) else tr("off"))

func _card(heading: String,body: String,icon := "") -> Button:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel",slab("#fff9ed","#deb88d",26,6,15))
	card.custom_minimum_size.y = 131
	rows.add_child(card)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",12)
	card.add_child(row)
	if not icon.is_empty():
		var art := TextureRect.new()
		illustration(art)
		art.texture = load(icon)
		art.custom_minimum_size.x = 105
		row.add_child(art)
	var details := VBoxContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(details)
	var name_label := Label.new()
	label_style(name_label,24,INK)
	name_label.add_theme_font_override("font",heavy_font())
	name_label.text = heading
	details.add_child(name_label)
	var description := Label.new()
	label_style(description,20,SECONDARY)
	description.text = body
	description.visible = not body.is_empty()
	details.add_child(description)
	var rail := VBoxContainer.new()
	rail.custom_minimum_size.x = 149
	rail.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(rail)
	var b := Button.new()
	rail.add_child(b)
	action_style(b)
	b.set_meta("details",details)
	b.set_meta("description",description)
	return b

func _price(b: Button,cost: int) -> void:
	if cost<0: return
	var pill: Control
	if b.has_meta("tile"):
		pill = b.get_meta("details")
	else:
		pill = PanelContainer.new()
		pill.custom_minimum_size.y = 44
		pill.add_theme_stylebox_override("panel",slab("#ffe6a6","#f3bf56",19,3))
		b.get_parent().add_child(pill)
		b.get_parent().move_child(pill,0)
	var line := HBoxContainer.new()
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	pill.add_child(line)
	pill.move_child(line,0)
	var coin := TextureRect.new()
	illustration(coin)
	coin.texture = load("res://assets/premium/district/coin.webp")
	coin.custom_minimum_size = Vector2(37,37)
	line.add_child(coin)
	var number := Label.new()
	number.text = str(cost)
	label_style(number,24,Color("#723908"))
	number.autowrap_mode = TextServer.AUTOWRAP_OFF
	number.add_theme_font_override("font",heavy_font())
	line.add_child(number)
	b.set_meta("price",cost)

func _update_live_rows() -> void:
	for id in previews:
		previews[id].text = _product_detail(id)
		gauges[id].max_value = maxi(1,ledger.capacity.get(id,0))
		gauges[id].value = ledger.stock.get(id,0)
	if assignment.is_valid():
		for role in duties: duties[role].text = assignment.call(role)

func _performance(id: String,rank: int) -> int:
	if rank==0: return 0
	match id:
		"cashier": return roundi((1.0+0.24*(rank-1)+0.18*ledger.upgrades.get("efficiency",0))*(1.0+0.25*ledger.upgrades.get("scan",0))*100)
		"stocker": return 3+rank+ledger.upgrades.get("efficiency",0)
		"warehouse": return 2+rank+ledger.upgrades.get("efficiency",0)
		_: return 3+3*rank

func _product_detail(id: String) -> String:
	return tr("mg_stock") % [ledger.stock.get(id,0),ledger.capacity.get(id,0),int(ledger.catalog.products[id].sale)]

func _small_label(parent: Control,value: String,px: int,tint: Color,strong := true) -> Label:
	var caption := Label.new()
	letter(caption,px,tint,strong)
	caption.text = value
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(caption)
	return caption

func _tile(id: String,rank: int,caption: String,graphic: String) -> Button:
	if not spread:
		spread = GridContainer.new()
		spread.columns = 2
		spread.add_theme_constant_override("h_separation",12)
		spread.add_theme_constant_override("v_separation",13)
		rows.add_child(spread)
	var tile := PanelContainer.new()
	tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tile.add_theme_stylebox_override("panel",slab("#fffbef","#f4c897",26,7,10))
	spread.add_child(tile)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",5)
	tile.add_child(stack)
	var face := Panel.new()
	stack.add_child(face)
	var employee := tab=="staff"
	face.custom_minimum_size.y = 153 if employee else 138
	var tones := ["#b5ebff","#ccf6db","#ffe19f","#e4dcff"]
	var tint: String = tones[(tile.get_index()+int(tab=="product"))%tones.size()]
	face.add_theme_stylebox_override("panel",slab(tint,tint,19,2))
	var art := TextureRect.new()
	illustration(art)
	art.texture = load(graphic)
	face.add_child(art)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if employee:
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		art.clip_contents = true
	else:
		art.offset_top = 5
		art.offset_bottom = -5
	if tab!="product":
		var badge := Label.new()
		badge.position = Vector2(5,5)
		badge.size = Vector2(88,33)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		badge.add_theme_font_override("font",heavy_font())
		badge.add_theme_font_size_override("font_size",18)
		badge.add_theme_stylebox_override("normal",slab("#203865","#53749e",15,3))
		badge.text = tr("mg_rank")%rank
		if employee and rank==0:
			badge.text = tr("mg_locked") if ledger.level()<ledger.required_level(tab,id) else tr("vacancy")
		face.add_child(badge)
	if employee:
		var name_plate := _small_label(face,caption,28,Color.WHITE)
		name_plate.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		name_plate.offset_top = -46
		shadow(name_plate,Color("#102850"),8)
	else:
		_small_label(stack,caption,24,INK)
	if tab=="upgrade":
		var track := HBoxContainer.new()
		track.add_theme_constant_override("separation",5)
		stack.add_child(track)
		for step in range(ShopRules.MAX_UPGRADE):
			var mark := Panel.new()
			mark.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			mark.custom_minimum_size.y = 14
			mark.mouse_filter = MOUSE_FILTER_IGNORE
			mark.add_theme_stylebox_override("panel",slab("#55d979","#26935b",7,3) if step < rank else slab("#d4def0","#afbfda",7,2))
			track.add_child(mark)
	var info := VBoxContainer.new()
	info.size_flags_vertical = Control.SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.add_theme_constant_override("separation",2)
	stack.add_child(info)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation",7)
	stack.add_child(actions)
	var receipt := VBoxContainer.new()
	receipt.alignment = BoxContainer.ALIGNMENT_CENTER
	receipt.custom_minimum_size.x = 137
	receipt.add_theme_constant_override("separation",0)
	actions.add_child(receipt)
	var b := Button.new()
	actions.add_child(b)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	action_style(b)
	b.set_meta("details",receipt)
	b.set_meta("tile",tile)
	b.set_meta("info",info)
	b.set_meta("description",_small_label(info,"",20,SECONDARY,false))
	b.set_meta("caption",caption)
	return b

func _offer(id: String) -> void:
	var rank := ledger.rank_of(tab,id)
	var cost := ledger.price(tab,id)
	var name_key := "p_"+id if tab=="product" else "item_"+id
	var graphic := ART+"shelf.png"
	var detail := ""
	var metric := ""
	match tab:
		"staff":
			graphic = ART+id+".png"
			detail = tr("desc_"+id)
			metric = tr("mg_rate_"+id) % [_performance(id,rank),_performance(id,mini(ShopRules.MAX_SKILL,rank+1))]
		"upgrade":
			graphic = ART+id+".png"
			metric = tr("benefit_"+id) % [_benefit(id,rank),_benefit(id,mini(ShopRules.MAX_UPGRADE,rank+1))]
		"wing":
			var next := mini(ledger.wings,4)
			name_key = "dept_%d"%next
			var products := PackedStringArray()
			for product: String in ShopRules.WINGS[next]: products.append(tr("p_"+product))
			detail = ", ".join(products)
			metric = tr("mg_expands") % [next+1,5+next*2]
		"product":
			graphic = ledger.catalog.products[id].tray
			detail = _product_detail(id)
			metric = tr("dept_%d"%ShopRules.wing_for(id))
	var tile := tab in ["staff","upgrade","product"]
	var b := _tile(id,rank,tr(name_key),graphic) if tile else _card(tr(name_key),detail,graphic)
	var details := b.get_meta("info" if tile else "details") as VBoxContainer
	var description := b.get_meta("description") as Label
	description.visible = not detail.is_empty()
	description.text = detail
	var info := Label.new()
	letter(info,20,Color("#086455"))
	if tile: info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.add_theme_font_override("font",heavy_font())
	info.text = metric
	details.add_child(info)
	var status := Label.new()
	letter(status,18,SECONDARY,false)
	if tile:
		status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		(b.get_meta("details") as VBoxContainer).add_child(status)
	else:
		details.add_child(status)
	b.set_meta("status",status)
	if tab=="product":
		previews[id]=b.get_meta("description")
		var fill := ProgressBar.new()
		fill.show_percentage = false
		fill.custom_minimum_size.y = 15
		fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		meter(fill,"#23bda3")
		details.add_child(fill)
		fill.visible = ledger.stock.has(id)
		gauges[id] = fill
		fill.max_value = maxi(1,ledger.capacity.get(id,0))
		fill.value = ledger.stock.get(id,0)
	elif tab=="staff" and rank > 0:
		var duty := Label.new()
		label_style(duty,18,Color("#19558a"))
		duty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		duty.add_theme_font_override("font",heavy_font())
		details.add_child(duty)
		duties[id] = duty
		if assignment.is_valid(): duty.text = assignment.call(id)
	_price(b,cost)
	offers[b]=[id,rank]
	_state(b,id,rank)
	b.pressed.connect(_purchase.bind(tab,id,rank))

func _state(b: Button,id: String,rank: int) -> void:
	var cost := ledger.price(tab,id)
	var level := ledger.required_level(tab,id)
	var gate := ledger.level()<level
	b.disabled = not ledger.can_buy(tab,id,rank)
	b.tooltip_text = ""
	var status := b.get_meta("status") as Label
	status.text = tr("mg_store_level") % level
	if tab=="staff" and gate: status.text = tr("staff_price")
	if cost<0:
		b.text = tr("mg_max") if tab in ["staff","upgrade"] else tr("mg_licensed" if tab=="product" else "mg_built")
	elif gate: b.text = tr("need_level") % level
	elif tab=="product" and ShopRules.wing_for(id)>=ledger.wings: b.text=tr("need_wing")
	elif b.disabled:
		b.text=tr("mg_funds")
		status.text = tr("shortfall") % maxi(0,cost + ShopRules.FLOAT_CASH - ledger.money)
		b.tooltip_text = tr("budget_hint") % ShopRules.FLOAT_CASH
	elif confirmation=="%s/%s/%d"%[tab,id,rank]: b.text=tr("confirm_offer")
	else: b.text=tr("mg_hire" if tab=="staff" and rank==0 else ("mg_license" if tab=="product" else ("mg_expand" if tab=="wing" else "mg_train")))
	b.add_theme_font_size_override("font_size",20 if b.text.length()>10 else 22)
	var confirming := confirmation=="%s/%s/%d"%[tab,id,rank] and not b.disabled
	action_color(b,"upgrade" if confirming else ("team" if b.disabled else "market"))
	if b.has_meta("tile"):
		var tile := b.get_meta("tile") as PanelContainer
		var skin := "pending" if confirming else ("locked" if b.disabled and cost>=0 else "open")
		if tile.get_meta("state","open")!=skin:
			tile.set_meta("state",skin)
			match skin:
				"pending": tile.add_theme_stylebox_override("panel",slab("#fff1ba","#ffac28",26,7,10))
				"locked": tile.add_theme_stylebox_override("panel",slab("#eef5ff","#adc7e2",26,7,10))
				_: tile.add_theme_stylebox_override("panel",slab("#fffbef","#f4c897",26,7,10))
		b.accessibility_name = "%s · %s%s" % [b.get_meta("caption"),b.text," · "+str(cost) if cost>=0 else ""]

func _benefit(id: String, rank: int) -> int:
	match id:
		"stride": return 100 + 12 * rank
		"carry": return 4 + 2 * rank
		"shelf": return 8 + 4 * rank
		"scan": return 100 + 25 * rank
		"staff_stride", "efficiency": return 100 + 18 * rank
		"traffic": return 100 + 20 * rank
	return 4 + 4 * rank

func _purchase(kind: String, id: String, expected: int) -> void:
	if Time.get_ticks_msec() < wait_until:
		return
	var key := "%s/%s/%d" % [kind,id,expected]
	if kind in ["staff","wing"] and key != confirmation:
		confirmation = key
		for button in offers:
			_state(button,offers[button][0],offers[button][1])
		return
	confirmation = ""
	if ledger.buy(kind, id, expected):
		wait_until = Time.get_ticks_msec() + 400
		feedback.text = tr("purchase_ok") % tr(("p_" if kind == "product" else "item_") + id)
		refresh(true)
		celebrate(ledger.reduced_motion)
		for button in offers:
			if offers[button][0]==id: pulse(button)

func _setting(id: String, value: String) -> void:
	var btn := _card(tr(id), tr("desc_" + id))
	btn.text = value
	if id!="language":
		btn.toggle_mode=true
		btn.set_pressed_no_signal(value==tr("on"))
		action_color(btn,"team" if value==tr("off") else "market")
	btn.pressed.connect(_switch.bind(id))

func _switch(id: String) -> void:
	if id == "language":
		ledger.language = "tr" if ledger.language == "en" else "en"
	elif id in ["skip","sound","haptics"]:
		ledger.book.set(id,not bool(ledger.book.get(id)))
	else:
		ledger.reduced_motion = not ledger.reduced_motion
	settings_changed.emit()
	refresh(true)

func _cosmetic(kind: String,id: String) -> void:
	var art := "res://assets/art/outfits/%s.tres" % id
	if kind == "theme":
		art = "res://assets/art/floor_0.webp" if id == "classic" else "res://assets/art/interiors/%s/floor_0.webp" % id
	elif kind == "decor":
		art = "res://assets/art/decor/%s.tres" % id
	var action := _card(tr(id),tr(kind),art)
	var gate := int(MarketPresentation.options(kind)[id])
	var owned := gate <= int(ledger.style.values.unlocks)
	var selected: bool = ledger.style.values[kind] == id
	action.disabled = selected or not owned
	action.text = tr("selected_style") if selected else (tr("choose_style") if owned else tr("stamp_need") % gate)
	action.pressed.connect(func() -> void:
		if ledger.style.select(kind,id,ledger):
			settings_changed.emit()
			refresh(true))

func _quality() -> void:
	var qualities := MarketPresentation.QUALITIES
	ledger.style.values.quality = qualities[(qualities.find(ledger.style.values.quality)+1)%qualities.size()]
	settings_changed.emit()
	refresh(true)

func _volume(channel: String) -> void:
	var b := _card(tr(channel),"")
	b.text = "%d%%" % int(ledger.style.values[channel])
	var slider := HSlider.new()
	var panel := b.get_meta("details") as VBoxContainer
	panel.add_child(slider)
	slider.custom_minimum_size.y = 46
	slider.focus_mode=Control.FOCUS_ALL
	slider.accessibility_name=tr(channel)
	var track := ShopTheme.box("#c4d5ec",9)
	track.content_margin_top=9
	track.content_margin_bottom=9
	slider.add_theme_stylebox_override("slider",track)
	slider.add_theme_stylebox_override("grabber_area",ShopTheme.box("#3b95ee",9))
	slider.add_theme_icon_override("grabber",load("res://assets/premium/management/slider_knob.png"))
	slider.add_theme_icon_override("grabber_highlight",load("res://assets/premium/management/slider_knob.png"))
	slider.step = 5
	slider.value = ledger.style.values[channel]
	action_color(b,"team")
	b.disabled = true
	slider.value_changed.connect(func(v: float) -> void:
		ledger.style.values[channel] = roundi(v)
		b.text = "%d%%" % roundi(v)
		settings_changed.emit())

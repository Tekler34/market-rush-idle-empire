class_name MarketOffice
extends ManagementSheet

signal visit(index: int)
signal journal_requested
signal dismissed
signal settings_changed
const TABS := ["staff","upgrade","wing","product","settings","journal"]
const HEADERS := {"staff":["blue","crew_medal"],"upgrade":["gold","efficiency"],"wing":["green","shelf"],"product":["green","carry"],"settings":["teal","efficiency"],"customize":["purple","carry"]}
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

func set_training(enabled: bool) -> void:
	training = enabled
	confirmation = ""
	scroll.scroll_vertical = 0
	refresh(true)

func _tabs() -> void:
	clear_tabs()
	match tab:
		"staff":
			add_tab(tr("tab_staff"),not training,set_training.bind(false))
			add_tab(tr("mg_training"),training,set_training.bind(true))
		"wing","product":
			for id: String in ["wing","product"]:
				add_tab(tr("tab_"+id),tab==id,open.bind(id))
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
	var h: Array = HEADERS[tab]
	var page_name := tr("wardrobe") if tab=="customize" else tr("tab_"+tab)
	header(h[0],ART+h[1]+".png",tr("nav_team") if tab=="staff" else page_name,tr("mg_intro_"+tab))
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
			var quality := _card(tr("quality"),"",ART+"shelf.png")
			quality.text = tr("quality_low" if ledger.style.values.quality=="low" else String(ledger.style.values.quality))
			quality.pressed.connect(_quality)
			_setting("reduce_motion",tr("on") if ledger.reduced_motion else tr("off"))
			_setting("language",tr("language_name"))
			for key: String in ["sound","skip"]: _setting(key,tr("on") if ledger.book.get(key) else tr("off"))

func _card(heading: String,body: String,icon := "") -> Button:
	var card := PanelContainer.new()
	var skin := surface("card_cream",13).duplicate() as StyleBoxTexture
	for side: Side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]: skin.set_content_margin(side,13)
	card.add_theme_stylebox_override("panel",skin)
	card.custom_minimum_size.y = 172 if tab=="staff" else 134
	rows.add_child(card)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",12)
	card.add_child(row)
	var portrait: Panel
	if not icon.is_empty():
		var art := TextureRect.new()
		illustration(art)
		art.texture = load(icon)
		if tab == "staff":
			portrait = Panel.new()
			portrait.custom_minimum_size = Vector2(176,112)
			portrait.size_flags_vertical=Control.SIZE_SHRINK_CENTER
			var rim := ShopTheme.box("#d1b98c",17)
			rim.set_border_width_all(2)
			rim.border_color=Color("#fff6d8")
			portrait.add_theme_stylebox_override("panel",rim)
			row.add_child(portrait)
			portrait.add_child(art)
			art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			art.offset_left=3
			art.offset_right=-3
		else:
			art.custom_minimum_size.x=100
			row.add_child(art)
	var details := VBoxContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(details)
	var name_label := Label.new()
	label_style(name_label,25,INK)
	name_label.add_theme_font_override("font",heavy_font())
	name_label.text = heading
	details.add_child(name_label)
	var description := Label.new()
	label_style(description,19,SECONDARY)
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
	if tab=="staff" and is_instance_valid(portrait): b.set_meta("portrait",portrait)
	b.set_meta("details",details)
	b.set_meta("description",description)
	return b

func _price(b: Button,cost: int) -> void:
	if cost<0: return
	var pill := PanelContainer.new()
	pill.custom_minimum_size.y = 44
	pill.add_theme_stylebox_override("panel",surface("price_gold",15))
	var line := HBoxContainer.new()
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	pill.add_child(line)
	var coin := TextureRect.new()
	illustration(coin)
	coin.texture = preload("res://assets/premium/district/coin.webp")
	coin.custom_minimum_size = Vector2(30,30)
	line.add_child(coin)
	var number := Label.new()
	number.text = str(cost)
	label_style(number,23,Color.WHITE)
	number.autowrap_mode = TextServer.AUTOWRAP_OFF
	number.add_theme_font_override("font",heavy_font())
	line.add_child(number)
	b.get_parent().add_child(pill)
	b.get_parent().move_child(pill,0)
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
	var b := _card(tr(name_key),detail,graphic)
	if tab=="staff":
		var badge := Label.new()
		var portrait := b.get_meta("portrait") as Panel
		portrait.add_child(badge)
		badge.position = Vector2(100,84)
		badge.size = Vector2(76,29)
		badge.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		badge.add_theme_stylebox_override("normal",ShopTheme.box("#293f63",13))
		label_style(badge,17,Color.WHITE)
		badge.add_theme_font_override("font",heavy_font())
		badge.text=tr("mg_rank")%rank
	var details := b.get_meta("details") as VBoxContainer
	var info := Label.new()
	label_style(info,18,Color("#176342"))
	info.add_theme_font_override("font",heavy_font())
	info.text = metric
	details.add_child(info)
	var status := Label.new()
	label_style(status,16,Color("#47506b"))
	details.add_child(status)
	b.set_meta("status",status)
	if tab=="product":
		previews[id]=b.get_meta("description")
		var fill := ProgressBar.new()
		fill.show_percentage = false
		fill.custom_minimum_size.y = 10
		fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		PremiumUI.meter(fill)
		details.add_child(fill)
		fill.visible = ledger.stock.has(id)
		gauges[id] = fill
		fill.max_value = maxi(1,ledger.capacity.get(id,0))
		fill.value = ledger.stock.get(id,0)
	elif tab=="staff" and rank > 0:
		var duty := Label.new()
		label_style(duty,18,Color("#19558a"))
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
	var status := b.get_meta("status") as Label
	var rank_text := tr("mg_rank") % rank if tab in ["staff","upgrade"] else ""
	if tab=="staff": rank_text = (tr("mg_employed") if rank>0 else tr("mg_vacant"))
	status.text = (rank_text+"  ·  " if not rank_text.is_empty() else "")+tr("mg_store_level") % level
	if cost<0:
		b.text = tr("mg_max") if tab in ["staff","upgrade"] else tr("mg_licensed" if tab=="product" else "mg_built")
	elif gate: b.text = tr("need_level") % level
	elif tab=="product" and ShopRules.wing_for(id)>=ledger.wings: b.text=tr("need_wing")
	elif b.disabled:
		b.text=tr("mg_funds")
		status.text += " · " + tr("budget_hint") % ShopRules.FLOAT_CASH
	elif confirmation=="%s/%s/%d"%[tab,id,rank]: b.text=tr("confirm_offer")
	else: b.text=tr("mg_hire" if tab=="staff" and rank==0 else ("mg_license" if tab=="product" else ("mg_expand" if tab=="wing" else "mg_train")))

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

func _setting(id: String, value: String) -> void:
	var btn := _card(tr(id), tr("desc_" + id))
	btn.text = value
	if id!="language":
		btn.toggle_mode=true
		btn.set_pressed_no_signal(value==tr("on"))
		btn.add_theme_stylebox_override("normal",surface("header_teal",16) if value==tr("off") else surface("action_green",17))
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
	var track := ShopTheme.box("#aa9982",6)
	track.content_margin_top=5
	track.content_margin_bottom=5
	slider.add_theme_stylebox_override("slider",track)
	slider.add_theme_stylebox_override("grabber_area",ShopTheme.box("#3a9894",6))
	slider.add_theme_icon_override("grabber",preload("res://assets/premium/management/slider_knob.png"))
	slider.add_theme_icon_override("grabber_highlight",preload("res://assets/premium/management/slider_knob.png"))
	slider.step = 5
	slider.value = ledger.style.values[channel]
	b.disabled = true
	slider.value_changed.connect(func(v: float) -> void:
		ledger.style.values[channel] = roundi(v)
		b.text = "%d%%" % roundi(v)
		settings_changed.emit())

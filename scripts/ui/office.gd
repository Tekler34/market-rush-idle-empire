class_name MarketOffice
extends Panel

signal visit(index: int)
signal journal_requested
signal dismissed
signal settings_changed
const TABS := ["staff", "upgrade", "wing", "product", "settings","journal"]
const ICONS := ["employees","upgrades","expansions","products","auto","sales"]
var pin: TextureRect
var ledger: StoreLedger
var tab := "staff"
var tabs: Array[Button] = []
var heading := Label.new()
var summary := Label.new()
var feedback := Label.new()
var close := Button.new()
var scroll := ScrollContainer.new()
var rows := VBoxContainer.new()
var offers: Dictionary[Button, Array] = {}
var seen_money := -1
var seen_level := -1
var wait_until := 0
var confirmation := ""

func setup(store: StoreLedger) -> void:
	ledger = store
	add_theme_stylebox_override("panel", PremiumUI.skin("panels/light_dialog",37))
	size = Vector2(680, 1190)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var fascia := Panel.new()
	add_child(fascia)
	fascia.size = Vector2(680, 146)
	fascia.add_theme_stylebox_override("panel", PremiumUI.skin("panels/dialog"))
	ShopTheme.canopy(fascia,141)
	pin = ShopTheme.emblem(fascia,Rect2(10,10,111,110))
	_label(self, heading, Rect2(130, 10, 300, 65), 34)
	heading.add_theme_color_override("font_color", Color("#fff6de"))
	_button(self, close, Rect2(435, 20, 220, 72), "#dce7d7")
	close.pressed.connect(func() -> void: dismissed.emit())
	_label(self, summary, Rect2(130, 77, 520, 47), 22)
	summary.add_theme_color_override("font_color", Color("#e9d89e"))
	for i in range(TABS.size()):
		var button := Button.new()
		_button(self, button, Rect2(20 + (i % 3) * 214, 156 + floori(i / 3.0) * 80, 207, 72), "#e4e5cc")
		button.icon = load("res://assets/art/badges/%s.tres" % ICONS[i]) as Texture2D
		button.add_theme_constant_override("icon_max_width", 40)
		if TABS[i] == "journal": button.pressed.connect(journal_requested.emit)
		else: button.pressed.connect(open.bind(TABS[i]))
		tabs.append(button)
	_label(self, feedback, Rect2(27, 319, 630, 53), 22)
	add_child(scroll)
	scroll.position = Vector2(20, 387)
	scroll.size = Vector2(640, 780)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.add_child(rows)
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 12)
	hide()

func _label(parent: Control, node: Label, rect: Rect2, font_size: int) -> void:
	parent.add_child(node)
	node.position = rect.position
	node.size = rect.size
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.add_theme_font_size_override("font_size", font_size)
	node.add_theme_color_override("font_color", Color("#31584b"))

func _button(parent: Control, button: Button, rect: Rect2, fill: String) -> void:
	parent.add_child(button)
	button.position = rect.position
	button.size = rect.size
	button.add_theme_font_size_override("font_size", 22)
	for state: String in ["normal", "hover", "pressed", "disabled"]:
		button.add_theme_stylebox_override(state, ShopTheme.box("#d9d8c7" if state == "disabled" else fill, 16))
	for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_disabled_color"]:
		button.add_theme_color_override(state, Color("#355748"))

func open(page: String) -> void:
	confirmation = ""
	tab = page
	show()
	scroll.scroll_vertical = 0
	feedback.text = tr("budget_hint") % ShopRules.FLOAT_CASH
	refresh(true)
	if not ledger.reduced_motion:
		modulate.a = 0.82
		create_tween().tween_property(self, "modulate:a", 1.0, 0.16)

func refresh(force := false) -> void:
	if not visible or (not force and seen_money == ledger.money and seen_level == ledger.level()):
		return
	seen_money = ledger.money
	summary.text = tr("office_summary") % [ledger.level(), ledger.xp, ledger.money]
	if not force and seen_level == ledger.level():
		for button in offers:
			var offer := offers[button]
			button.disabled = not ledger.can_buy(tab, offer[0], offer[1])
		return
	seen_level = ledger.level()
	offers.clear()
	pin.texture = load("res://assets/art/badges/%s.tres" % ("happy" if tab == "customize" else ICONS[maxi(TABS.find(tab),0)])) as Texture2D
	heading.text = tr("wardrobe") if tab == "customize" else tr("tab_"+tab)
	summary.text = tr("office_summary") % [ledger.level(), ledger.xp, ledger.money]
	close.text = tr("back_shop")
	for i in range(tabs.size()):
		tabs[i].text = tr("tab_" + TABS[i])
		tabs[i].add_theme_stylebox_override("normal", ShopTheme.box("#a9c8aa" if tab == TABS[i] else "#e4e5cc", 16))
	for child in rows.get_children():
		rows.remove_child(child)
		child.queue_free()
	match tab:
		"staff":
			for id: String in ShopRules.ROLES:
				_offer(id)
		"upgrade":
			for id: String in ShopRules.UPGRADES:
				_offer(id)
		"wing":
			var plan := DepartmentPlan.new()
			plan.purchased = ledger.wings
			plan.custom_minimum_size.y = 180
			plan.mouse_filter = Control.MOUSE_FILTER_IGNORE
			rows.add_child(plan)
			_offer("east")
			for index in range(ledger.wings):
				var btn := _card(tr("stage_%d" % index), tr("wing_open"))
				btn.text = tr("visit")
				btn.pressed.connect(visit.emit.bind(index))
		"product":
			for group: Array in ShopRules.WINGS:
				for id: String in group:
					_offer(id)
		"customize":
			ledger.style.sync(ledger)
			for kind: String in ["theme","outfit","decor"]:
				for id: String in MarketPresentation.options(kind):
					_cosmetic(kind,id)
		"settings":
			var studio := _card(tr("wardrobe"),tr("dress_desc"),"res://assets/art/outfits/baker.tres")
			studio.text = tr("choose_style")
			studio.pressed.connect(open.bind("customize"))
			var quality := _card(tr("quality"),tr("quality_low" if ledger.style.values.quality=="low" else String(ledger.style.values.quality)))
			quality.text = tr("choose_style")
			quality.pressed.connect(_quality)
			for channel: String in ["master","music","effects"]: _volume(channel)
			_setting("language", tr("language_name"))
			_setting("reduce_motion", tr("on") if ledger.reduced_motion else tr("off"))
			for key: String in ["skip","sound","haptics"]:
				_setting(key,tr("on") if ledger.book.get(key) else tr("off"))

func _card(title: String, body: String, icon := "") -> Button:
	var card := PanelContainer.new()
	rows.add_child(card)
	card.custom_minimum_size.y = 151
	var skin := PremiumUI.skin("panels/card").duplicate() as StyleBoxTexture
	skin.content_margin_left = 16
	skin.content_margin_right = 16
	skin.content_margin_top = 15
	skin.content_margin_bottom = 15
	card.add_theme_stylebox_override("panel",skin)
	var row := HBoxContainer.new()
	card.add_child(row)
	row.add_theme_constant_override("separation",12)
	if not icon.is_empty():
		var image := TextureRect.new()
		image.texture = load(icon)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.custom_minimum_size.x = 78
		row.add_child(image)
	var copy := VBoxContainer.new()
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(copy)
	for i in range(2):
		var label := Label.new()
		label.text = title if i == 0 else body
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_color_override("font_color",Color("#fff4dc") if i==0 else Color("#ebeedf"))
		label.add_theme_font_size_override("font_size",25 if i==0 else 20)
		copy.add_child(label)
	var action := Button.new()
	action.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	action.custom_minimum_size = Vector2(174,79)
	action.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(action)
	PremiumUI.button(action,"market" if tab=="staff" else "upgrade")
	action.add_theme_font_size_override("font_size",21)
	action.set_meta("details",copy)
	return action

func _offer(id: String) -> void:
	var rank := ledger.rank_of(tab, id)
	var title_key := "p_" + id if tab == "product" else "item_" + id
	var cost := ledger.price(tab, id)
	var body := ""
	if tab == "staff":
		body = tr("desc_" + id) + "  " + tr("rank_change") % [rank, mini(ShopRules.MAX_SKILL, rank + 1)]
	elif tab == "upgrade":
		body = tr("benefit_" + id) % [_benefit(id, rank), _benefit(id, mini(ShopRules.MAX_UPGRADE, rank + 1))]
		body += "  " + tr("rank_change") % [rank, mini(ShopRules.MAX_UPGRADE, rank + 1)]
	elif tab == "wing":
		var next := mini(ledger.wings, ShopRules.WINGS.size() - 1)
		body = tr("wing_detail") % [tr("stage_%d" % next), tr("p_" + String(ShopRules.WINGS[next][0]))]
	else:
		var product := ledger.catalog.products[id]
		body = tr("product_detail") % [tr("stage_%d" % ShopRules.wing_for(id)), int(product.purchase), int(product.sale)]
	var graphic := "res://assets/art/badges/expansions.tres" if tab == "wing" else "res://assets/art/badges/upgrades.tres"
	if tab == "staff":
		graphic = "res://assets/art/people/%s.tres" % id
	elif tab == "upgrade" and id in ["carry","shelf","depot"]:
		graphic = ledger.catalog.products.bread.crate if id == "depot" else ledger.catalog.products.bread.icon
	elif tab == "product":
		graphic = ledger.catalog.products[id].icon
	if cost > 0 and ledger.level() < ledger.required_level(tab, id):
		body += "  ·  " + tr("coin_cost") % cost
	var btn := _card(tr(title_key), body, graphic)
	offers[btn] = [id, rank]
	btn.disabled = not ledger.can_buy(tab, id, rank)
	if cost < 0:
		btn.text = tr("owned")
	elif ledger.level() < ledger.required_level(tab, id):
		btn.text = tr("need_level") % ledger.required_level(tab, id)
	elif tab == "product" and ShopRules.wing_for(id) >= ledger.wings:
		btn.text = tr("need_wing")
	else:
		btn.text = tr("hire_cost") % cost if tab == "staff" and rank == 0 else tr("coin_cost") % cost
	btn.pressed.connect(_purchase.bind(tab, id, rank))

func _benefit(id: String, rank: int) -> int:
	match id:
		"stride": return roundi(268 * (1.0 + 0.12 * rank))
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
			if offers[button][0] == id: button.text = tr("confirm_offer")
		return
	confirmation = ""
	if ledger.buy(kind, id, expected):
		wait_until = Time.get_ticks_msec() + 400
		feedback.text = tr("purchase_ok") % tr(("p_" if kind == "product" else "item_") + id)
		refresh(true)

func _setting(id: String, value: String) -> void:
	var btn := _card(tr(id), tr("desc_" + id))
	btn.text = value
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
	slider.step = 5
	slider.value = ledger.style.values[channel]
	b.disabled = true
	slider.value_changed.connect(func(v: float) -> void:
		ledger.style.values[channel] = roundi(v)
		b.text = "%d%%" % roundi(v)
		settings_changed.emit())

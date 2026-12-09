class_name MarketJournal
extends Panel

signal dismissed
signal message(key: String,detail: String)
var store: StoreLedger
var saves: ShopSave
var page := ""
var pin: TextureRect
var title := Label.new()
var subtitle := Label.new()
var scroll := ScrollContainer.new()
var rows := VBoxContainer.new()
var buttons := HBoxContainer.new()
var close := Button.new()
var watchers: Array[Callable] = []
var seen := -1
var image: Image
var image_path := ""
var page_generation := 0
var last_date := ""

func setup(s: StoreLedger,persistence: ShopSave) -> void:
	store = s
	saves = persistence
	size = Vector2(680,1190)
	add_theme_stylebox_override("panel",PremiumUI.skin("panels/light_dialog",37))
	var head := Panel.new()
	head.size = Vector2(680,165)
	head.add_theme_stylebox_override("panel",PremiumUI.skin("panels/dialog"))
	add_child(head)
	ShopTheme.canopy(head,161)
	pin = ShopTheme.emblem(head,Rect2(8,13,117,122))
	title.position = Vector2(135,31)
	_style(title,36,"#fff7df")
	add_child(title)
	subtitle.position = Vector2(136,95)
	_style(subtitle,23,"#e9d299")
	add_child(subtitle)
	close.position = Vector2(498,35)
	close.size = Vector2(155,78)
	_action(close)
	add_child(close)
	close.pressed.connect(func() -> void: dismissed.emit())
	buttons.position = Vector2(17,181)
	buttons.size = Vector2(646,77)
	buttons.add_theme_constant_override("separation",6)
	add_child(buttons)
	for tab: String in ["missions","badges","stats","cards"]:
		var b := Button.new()
		_action(b)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(open.bind(tab))
		buttons.add_child(b)
	scroll.position = Vector2(20,280)
	scroll.size = Vector2(640,886)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	scroll.add_child(rows)
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation",12)
	hide()

func _style(label: Label,font_size: int,color: String) -> void:
	label.add_theme_font_size_override("font_size",font_size)
	label.add_theme_color_override("font_color",Color(color))

func _action(b: Button) -> void:
	b.custom_minimum_size.y = 70
	b.add_theme_font_size_override("font_size",22)
	for state: String in ["normal","hover","pressed","disabled"]:
		b.add_theme_stylebox_override(state,ShopTheme.box("#d9e3cd" if state == "disabled" else "#efcf90",16))
		b.add_theme_color_override("font_"+(state+"_" if state != "normal" else "")+"color",Color("#305446"))

func _clear() -> void:
	watchers.clear()
	for c in rows.get_children():
		c.hide()
		c.queue_free()

func open(tab: String) -> void:
	_clear()
	page_generation += 1
	image = null
	image_path = ""
	show()
	page = tab
	scroll.scroll_vertical = 0
	seen = -1
	last_date = store.book.day
	var seal: String = {"missions":"sales","badges":"golden","stats":"revenue","cards":"rare","preview":"rare","offline":"offline"}[tab]
	pin.texture = load("res://assets/art/badges/%s.tres" % seal) as Texture2D
	title.text = tr("j_"+tab)
	subtitle.text = tr("card_totals") % [store.sales,store.stock.size()]
	close.text = tr("j_back")
	close.visible = tab != "offline"
	buttons.visible = tab != "offline"
	for i in range(4):
		var b := buttons.get_child(i) as Button
		var key: String = ["missions","badges","stats","cards"][i]
		b.text = tr("j_"+key)
		b.disabled = key == tab
	match tab:
		"offline": _offline()
		"missions":
			for group: String in ["tutorial","daily","main","challenge","expansion","event"]:
				_heading(tr("group_"+group))
				for id: String in ShiftBook.MISSIONS:
					if ShiftBook.MISSIONS[id][0] == group: _mission(id)
		"badges":
			for metric: String in ShiftBook.SERIES:
				for tier in range(3): _badge(metric,tier)
		"stats":
			for key: String in ShiftBook.STAT_KEYS:
				var number := _row(tr("stat_"+key),"","")
				number.disabled = true
				watchers.append(func() -> void: number.text = format_count(key))
		"cards":
			for id: String in ["team","wing","revenue","rare","rush","compare"]:
				var b := _row(MarketStory.title_for(id),"","")
				b.text = tr("preview")
				b.pressed.connect(preview.bind(id))
				watchers.append(func() -> void: b.disabled = not card_available(id))
	refresh()

func card_available(id: String) -> bool:
	match id:
		"team": return store.staff.size() > 0
		"wing","compare": return store.wings > 1
		"rare": return store.book.counts.rare > 0
		"rush": return store.book.counts.friday > 0
	return store.book.counts.revenue >= 1000

func format_count(key: String) -> String:
	if key == "playtime": return tr("minutes_count") % floori(float(store.book.counts[key])/60)
	if key == "highest": return "%d / 100" % int(store.book.counts[key])
	return str(int(store.book.counts[key]))

func _heading(value: String) -> void:
	var h := Label.new()
	_style(h,25,"#617565")
	h.text = value
	rows.add_child(h)

func _row(name_text: String,body: String,icon: String,metal := "") -> Button:
	var panel := PanelContainer.new()
	var plate := ShopTheme.box("#fffbed",18)
	if metal != "":
		plate.border_width_left = 9
		plate.border_color = Color(metal)
	panel.add_theme_stylebox_override("panel",plate if metal != "" else PremiumUI.skin("panels/light_dialog",37))
	rows.add_child(panel)
	var pad := MarginContainer.new()
	for side: String in ["left","right","top","bottom"]: pad.add_theme_constant_override("margin_"+side,14)
	panel.add_child(pad)
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation",12)
	pad.add_child(line)
	if icon != "":
		var art := TextureRect.new()
		art.texture = load(icon if icon.begins_with("res://") else "res://assets/ui/"+icon+".svg") as Texture2D
		art.custom_minimum_size = Vector2(75,88)
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		line.add_child(art)
	var copy := VBoxContainer.new()
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(copy)
	var name_label := Label.new()
	_style(name_label,25,"#315747")
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.text = name_text
	copy.add_child(name_label)
	if body != "":
		var detail := Label.new()
		_style(detail,20,"#68755f")
		detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		detail.text = body
		copy.add_child(detail)
	var b := Button.new()
	_action(b)
	PremiumUI.button(b,"missions")
	b.custom_minimum_size.x = 137
	line.add_child(b)
	return b

func _progress_bar(action: Button) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.anchor_top = 1.0
	bar.anchor_bottom = 1.0
	bar.anchor_right = 1.0
	bar.offset_left = 12
	bar.offset_right = -12
	bar.offset_top = -11
	bar.offset_bottom = -5
	bar.add_theme_stylebox_override("fill",ShopTheme.box("#448969",3))
	bar.add_theme_stylebox_override("background",ShopTheme.box("#c9d1bc",3))
	action.add_child(bar)
	return bar

func _mission(id: String) -> void:
	var row: Array = ShiftBook.MISSIONS[id]
	var art := String(store.catalog.products.bread.icon) if id in ["load","fill","shelf","fifty","basket"] else "route"
	var b := _row(tr("m_"+id),tr("one_coin") if row[3] == 1 else tr("coins_reward") % int(row[3]),art)
	var bar := _progress_bar(b)
	bar.max_value = int(row[2])
	var token := store.book.day
	b.pressed.connect(_claim.bind(id,token))
	watchers.append(func() -> void:
		var value := store.book.progress(id)
		bar.value = value
		b.disabled = store.book.claimed(id) or value < row[2]
		b.text = tr("collected") if store.book.claimed(id) else (tr("claim") if not b.disabled else "%d / %d" % [value,row[2]]))

func _badge(metric: String,tier: int) -> void:
	var id := "%s_%d" % [metric,tier]
	var secret := metric in ["chicken","golden"] and not store.book.badges.has(id)
	var goal := int(ShiftBook.SERIES[metric][tier])
	var heading := tr("secret_stamp") if secret else MarketStory.title_for("stamp/"+id)
	var emblem := "res://assets/art/badges/"+metric+".tres"
	if metric in ["units","products"]: emblem = store.catalog.products.milk.icon
	var b := _row(heading,tr("hint_"+metric) if secret else tr("stat_"+metric)+" · "+tr("stamp_goal") % [goal,2+2*tier],"route" if secret else emblem,["#b5794b","#98a7ad","#d9a334"][tier])
	var bar := _progress_bar(b)
	bar.max_value = goal
	b.pressed.connect(func() -> void:
		if not store.book.claimed(id): _claim(id,store.book.day)
		else: preview("stamp/"+id))
	watchers.append(func() -> void:
		bar.value = int(store.book.counts[metric])
		b.disabled = not store.book.badges.has(id)
		b.text = "%d / %d" % [mini(goal,int(store.book.counts[metric])),goal] if b.disabled else (tr("preview") if store.book.claimed(id) else tr("claim")))

func _claim(id: String,token: String) -> void:
	if store.claim(id,token,saves):
		refresh()
	else:
		message.emit("save_failed","")

func _offline() -> void:
	var data := store.book.pending
	if data.is_empty(): return
	var seal := TextureRect.new()
	seal.texture = preload("res://assets/art/badges/offline.tres")
	seal.custom_minimum_size.y = 182
	seal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	seal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rows.add_child(seal)
	subtitle.text = tr("away_minutes") % maxi(1,int(data.away)/60)
	for key: String in ["customers","items","revenue","costs","net"]:
		var b := _row(tr("off_"+key),"","coin" if key == "net" else "")
		b.disabled = true
		b.add_theme_stylebox_override("disabled",StyleBoxEmpty.new())
		b.add_theme_constant_override("outline_size",0)
		b.add_theme_color_override("font_disabled_color",Color("#244934"))
		b.text = str(int(data[key]))
	var claim_button := Button.new()
	_action(claim_button)
	PremiumUI.button(claim_button,"market")
	claim_button.text = tr("claim_net") % int(data.net)
	rows.add_child(claim_button)
	claim_button.pressed.connect(func() -> void:
		if store.claim_offline(saves): dismissed.emit()
		else: message.emit("save_failed",""))

func refresh() -> void:
	if not visible or seen == store.book.revision: return
	if page == "missions" and last_date != store.book.day:
		open(page)
		return
	seen = store.book.revision
	for callback in watchers: callback.call()

func preview(topic: String) -> void:
	open("preview")
	var request := page_generation
	var result := await MarketStory.render(self,store,topic)
	if not is_inside_tree() or not visible or request != page_generation: return
	if not result:
		message.emit("card_failed","")
		return
	image = result
	var art := TextureRect.new()
	art.texture = ImageTexture.create_from_image(image)
	art.custom_minimum_size = Vector2(370,675)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rows.add_child(art)
	var b := Button.new()
	_action(b)
	b.text = tr("export_card")
	rows.add_child(b)
	var status := Label.new()
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_style(status,21,"#3e634e")
	rows.add_child(status)
	b.pressed.connect(func() -> void:
		if image_path == "": image_path = CardExport.save_image(image)
		if image_path == "": status.text = tr("card_failed")
		elif CardExport.share(image_path): status.text = tr("shared_card")
		else: status.text = tr("saved_card") % image_path)

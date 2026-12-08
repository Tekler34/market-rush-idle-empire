extends Control

@onready var world: ShopWorld = $ShopView/Store
var sheet := Control.new()
var camera_button := Button.new()
var wing_picker := HBoxContainer.new()
var stick := FloorStick.new()
var display_font := SystemFont.new()
var body_font := SystemFont.new()
var title: Label
var balance: Label
var mission_title: Label
var mission: Label
var progress: Label
var bar := ProgressBar.new()
var order_icon: TextureRect
var event_visible := ""
var bag_icon: TextureRect
var bag_art := ""
var carrying: Label
var queued: Label
var sold: Label
var language := Button.new()
var tip: Label
var tip_detail: Label
var store_name: Label
var office := MarketOffice.new()
var office_button: Button
@export var start_at_menu := false
var front := MarketFront.new()
var at_front := false
var returning := false
var navigation: Array[Button] = []
var xp_bar := ProgressBar.new()
var cash_display := -1
var xp_tween: Tween
var goal_xp := -1.0
var cash_tween: Tween
var reputation_label: Label
var level_label: Label
@export var save_prefix := "user://market"
var saves: ShopSave
var journal := MarketJournal.new()
var ticker := Label.new()
var audio := MarketAudio.new()
var toast_time := 0.0
var celebration := ""
var suspended := false
var dirty := true
var save_timer := 0.0
var stats_labels: Array[Label] = []
var stats_values: Array[Label] = []

func _enter_tree() -> void:
	var session := get_node("ShopView/Store") as ShopWorld
	if not save_prefix.is_empty():
		saves = ShopSave.new(save_prefix)
		returning = saves.restore(session.ledger)
	TranslationServer.set_locale(session.ledger.language)

func _ready() -> void:
	get_viewport().disable_3d = true
	display_font.font_names = PackedStringArray(["Nunito", "Segoe UI", "Avenir Next", "Roboto"])
	display_font.font_weight = 800
	body_font.font_names = display_font.font_names
	body_font.font_weight = 600
	if not TranslationServer.get_locale().begins_with("tr"):
		TranslationServer.set_locale("en")
	add_child(sheet)
	sheet.size = Vector2(720, 1250)
	sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build()
	get_viewport().size_changed.connect(_layout)
	world.ledger.changed.connect(_refresh)
	stick.moved.connect(_steer)
	stick.zoomed.connect(_zoom_camera)
	language.pressed.connect(_toggle_language)
	shop_services()
	world.ledger.book.rotate_day(Time.get_date_string_from_system())
	world.ledger.book.notice.connect(_notice)
	world.ledger.checkpoint.connect(save_now)
	add_child(audio)
	audio.setup(world.ledger)
	world.sound_cue.connect(audio.play)
	add_child(front)
	front.hide()
	front.play.connect(_enter_shop)
	front.language_changed.connect(_toggle_language)
	front.settings.connect(_front_settings)
	_layout()
	_returned()
	if start_at_menu: _show_front()
	_refresh()

func _place(parent: Control, child: Control, x: int, y: int, w: int, h: int) -> void:
	parent.add_child(child)
	child.position = Vector2(x, y)
	child.size = Vector2(w, h)
	child.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _panel(parent: Control, x: int, y: int, w: int, h: int, fill: String, radius: int) -> Panel:
	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel", ShopTheme.box(fill, radius))
	_place(parent, panel, x, y, w, h)
	return panel

func _text(parent: Control, x: int, y: int, w: int, h: int, font_size: int, ink: String, heavy := false) -> Label:
	var label := Label.new()
	label.add_theme_font_override("font", display_font if heavy else body_font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color(ink))
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_place(parent, label, x, y, w, h)
	return label

func _icon(parent: Control, id: String, x: int, y: int, side: int) -> void:
	var image := TextureRect.new()
	image.texture = load(id if id.begins_with("res://") else "res://assets/ui/%s.svg" % id) as Texture2D
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_place(parent, image, x, y, side, side)

func _build() -> void:
	var mast := _panel(sheet,20,17,680,112,"#174c3b",25)
	_icon(mast,"res://assets/art/badges/expansions.tres",8,9,87)
	store_name = _text(mast,98,13,250,46,31,"#fff5db",true)
	level_label = _text(mast,99,60,153,27,16,"#ffe1a0",true)
	reputation_label = _text(mast,253,60,87,27,18,"#ffe1a0",true)
	reputation_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	xp_bar.show_percentage = false
	xp_bar.add_theme_stylebox_override("background",ShopTheme.box("#486e58",4))
	xp_bar.add_theme_stylebox_override("fill",ShopTheme.box("#ffcc59",4))
	_place(mast,xp_bar,99,94,236,6)
	var wallet := _panel(mast,356,19,136,74,"#ffdfa1",23)
	_icon(wallet,"coin",7,16,40)
	balance = _text(wallet,40,5,88,64,26,"#674923",true)
	balance.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	MarketFront.make_button(mast,language,Rect2(503,20,75,72),"#dcebd1",Color("#234f3d"),23)
	var gear := Button.new()
	MarketFront.make_button(mast,gear,Rect2(585,20,75,72),"#dcebd1",Color("#234f3d"),20)
	gear.icon = preload("res://assets/ui/settings.svg")
	gear.expand_icon = true
	gear.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gear.add_theme_constant_override("icon_max_width",45)
	gear.tooltip_text = tr("tab_settings")
	gear.pressed.connect(_open_office.bind("settings"))
	var order := _panel(sheet, 21, 139, 678, 118, "#346558", 24)
	var patch := _panel(order, 17, 19, 70, 71, "#497b67", 19)
	_icon(patch, "res://assets/art/badges/sales.tres", 2, 2, 67)
	order_icon = patch.get_child(0) as TextureRect
	mission_title = _text(order, 104, 10, 415, 34, 21, "#d5e8c7", true)
	mission = _text(order, 104, 42, 562, 42, 24, "#fff5dc", true)
	progress = _text(order, 538, 10, 115, 32, 20, "#f4dfae")
	progress.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	bar.show_percentage = false
	bar.add_theme_stylebox_override("background", ShopTheme.box("#527e69", 4))
	bar.add_theme_stylebox_override("fill", ShopTheme.box("#ebc77b", 4))
	_place(order, bar, 105, 91, 545, 7)
	var journal_link := Button.new()
	_place(order,journal_link,0,0,678,118)
	journal_link.mouse_filter = Control.MOUSE_FILTER_STOP
	journal_link.flat = true
	for state: String in ["normal","hover","pressed","focus"]:
		journal_link.add_theme_stylebox_override(state,StyleBoxEmpty.new())
	journal_link.pressed.connect(_open_journal.bind("missions"))
	var shop_image := TextureRect.new()
	shop_image.texture = $ShopView.get_texture()
	shop_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_place(sheet, shop_image, 20, 276, 680, 740)
	_place(sheet, stick, 20, 276, 680, 740)
	stick.mouse_filter = Control.MOUSE_FILTER_STOP
	var camera_controls := Control.new()
	_place(sheet,camera_controls,32,948,656,65)
	MarketFront.make_button(camera_controls,camera_button,Rect2(492,0,164,56),"#fff2ce",Color("#234f3d"),18)
	camera_button.pressed.connect(_toggle_camera)
	camera_controls.add_child(wing_picker)
	wing_picker.add_theme_constant_override("separation",5)
	for i in range(5):
		var select := Button.new()
		MarketFront.make_button(wing_picker,select,Rect2(0,0,58,56),"#e1edda",Color("#234f3d"),22)
		select.custom_minimum_size = Vector2(58,56)
		select.text = str(i+1)
		select.pressed.connect(_map_visit.bind(i))
	var ledger_bar := _panel(sheet, 23, 1032, 674, 91, "#fffaeb", 22)
	var icons := ["basket", "queue", "receipt"]
	for i in range(3):
		var left := 12 + i * 221
		if i > 0:
			_panel(ledger_bar, left - 8, 20, 2, 50, "#e4e1cf", 1)
		_icon(ledger_bar, icons[i], left + 7, 19, 50)
		if i == 0: bag_icon = ledger_bar.get_child(-1) as TextureRect
		stats_labels.append(_text(ledger_bar, left + 66, 10, 127, 32, 20, "#647970"))
		stats_values.append(_text(ledger_bar, left + 65, 38, 140, 43, 30, "#305749", true))
	carrying = stats_values[0]
	queued = stats_values[1]
	sold = stats_values[2]
	var dock := _panel(sheet,20,1140,680,101,"#254f3f",22)
	var pins := ["expansions","employees","upgrades","sales"]
	for i in range(4):
		var button := Button.new()
		MarketFront.make_button(dock,button,Rect2(7+166*i,7,163,86),"#fff0cc" if i == 0 else "#d8e7cc",Color("#294e3e"),20)
		button.icon = load("res://assets/art/badges/%s.tres" % pins[i]) as Texture2D
		button.add_theme_constant_override("icon_max_width",44)
		button.pressed.connect(_visit_tab.bind(i))
		navigation.append(button)
	sheet.add_child(office)
	office.position = Vector2(20, 25)
	office.setup(world.ledger)
	office_button = navigation[1]
	office.dismissed.connect(_close_office)
	office.visit.connect(_visit_wing)
	office.settings_changed.connect(_settings_changed)
	office.journal_requested.connect(_open_journal.bind("missions"))
	sheet.add_child(journal)
	journal.position = Vector2(20,25)
	journal.setup(world.ledger,saves)
	journal.dismissed.connect(_close_office)
	journal.message.connect(_message)
	sheet.add_child(ticker)
	ticker.mouse_filter = Control.MOUSE_FILTER_PASS
	ticker.position = Vector2(46,285)
	ticker.size = Vector2(628,56)
	ticker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ticker.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ticker.add_theme_font_size_override("font_size",22)
	ticker.add_theme_color_override("font_color",Color("#fff5da"))
	ticker.add_theme_stylebox_override("normal",ShopTheme.box("#865837",16))
	ticker.hide()
	ticker.gui_input.connect(_read_celebration)

func _visit_tab(index: int) -> void:
	match index:
		0: _open_office("wing")
		1: _open_office("staff")
		2: _open_office("upgrade")
		3: _open_journal("missions")

func _show_front() -> void:
	at_front = true
	front.calm = world.ledger.reduced_motion
	front.localize(returning)
	front.show()
	sheet.hide()
	world.process_mode = Node.PROCESS_MODE_DISABLED
	$ShopView.render_target_update_mode = SubViewport.UPDATE_DISABLED

func _front_settings() -> void:
	front.hide()
	sheet.show()
	_open_office("settings")

func _enter_shop() -> void:
	audio.play("press")
	at_front = false
	front.hide()
	sheet.show()
	_close_office()
	if not world.ledger.book.pending.is_empty():
		world.process_mode = Node.PROCESS_MODE_DISABLED
		_open_journal("offline")

func _open_office(page := "staff") -> void:
	audio.play("open")
	stick.release()
	for child in sheet.get_children():
		if child != office:
			child.hide()
	$ShopView.render_target_update_mode = SubViewport.UPDATE_DISABLED
	office.open(page)

func _close_office() -> void:
	if at_front:
		_show_front()
		return
	$ShopView.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for child in sheet.get_children():
		child.visible = child != office and child != journal and child != ticker
	world.process_mode = Node.PROCESS_MODE_INHERIT
	journal.image = null
	journal._clear()

func _visit_wing(index: int) -> void:
	if at_front: return
	if index >= 0 and index < world.ledger.wings:
		world.keeper.position = Vector2(680 * index + 335, 546)
		world.keeper.velocity = Vector2.ZERO
		_close_office()
		world.welcome(index)

func shop_services() -> void:
	world.ledger.changed.connect(_mark_dirty)
	world.ledger.investment.connect(_on_investment)

func _mark_dirty() -> void:
	dirty = true

func _on_investment(kind: String, _id: String) -> void:
	audio.play("expansion" if kind == "wing" else ("hire" if kind == "staff" else "upgrade"),true)
	world.keeper.avatar.gesture("celebrate",0.65)
	_mark_dirty()
	if (kind == "staff" and world.ledger.book.counts.employees == 1 and world.ledger.staff[_id] == 1) or kind == "wing":
		var topic := "team" if kind == "staff" else "wing"
		_message("card_"+topic,"   ›")
		celebration = topic
	save_now()

func save_now() -> void:
	if saves and not saves.read_only:
		if saves.save(world.ledger):
			dirty = false
		else:
			dirty = true
			push_warning("Could not save current shift")
			office.feedback.text = tr("save_failed")

func _process(delta: float) -> void:
	toast_time = maxf(0,toast_time-delta)
	if toast_time == 0 and ticker.visible: ticker.hide()
	save_timer += delta
	if save_timer >= 5.0:
		save_timer = 0.0
		if dirty:
			save_now()

func _exit_tree() -> void:
	if is_instance_valid(world) and dirty:
		save_now()

func _layout() -> void:
	var area := Rect2(Vector2.ZERO, size)
	if OS.has_feature("mobile"):
		var safe := DisplayServer.get_display_safe_area()
		if safe.has_area():
			var inv := get_viewport().get_screen_transform().affine_inverse()
			var screen_area := Rect2(inv * Vector2(safe.position), Vector2.ZERO)
			screen_area.end = inv * Vector2(safe.end)
			area = area.intersection(screen_area)
	var factor := minf(area.size.x / sheet.size.x, area.size.y / sheet.size.y)
	sheet.scale = Vector2.ONE * factor
	sheet.position = area.position + (area.size - sheet.size * factor) * 0.5
	front.scale = sheet.scale
	front.position = sheet.position
	front.frame_background(size)

func _toggle_camera() -> void:
	world.room.overview = not world.room.overview
	stick.release()
	_camera_controls()

func _map_visit(wing: int) -> void:
	world.room.overview = false
	_visit_wing(wing)
	_camera_controls()

func _zoom_camera(factor: float) -> void:
	world.room.zoom_by(factor)
	_camera_controls()

func _camera_controls() -> void:
	camera_button.text = tr("view_follow" if world.room.overview else "view_overview")
	wing_picker.visible = world.room.overview
	for i in range(wing_picker.get_child_count()):
		wing_picker.get_child(i).visible = i < world.ledger.wings

func _steer(direction: Vector2) -> void:
	world.keeper.stick = direction

func _toggle_language() -> void:
	var next := "en" if TranslationServer.get_locale().begins_with("tr") else "tr"
	world.ledger.language = next
	_settings_changed()

func _settings_changed() -> void:
	audio.refresh()
	front.calm = world.ledger.reduced_motion
	TranslationServer.set_locale(world.ledger.language)
	world._update_guide()
	for fixture in world.fixtures:
		fixture.refresh(world.ledger)
	_refresh()
	save_now()

func _display_cash(value: int) -> void:
	var formatted := str(value)
	if value >= 10000000:
		formatted = "%.1f M" % (value/1000000.0)
		if value >= 10000000000: formatted = "%d G" % (value/1000000000)
	balance.add_theme_font_size_override("font_size",26 if formatted.length() < 5 else (22 if formatted.length() <= 6 else 17))
	balance.text = formatted

func _refresh() -> void:
	_camera_controls()
	var ledger := world.ledger
	if ledger.money != cash_display:
		var start := cash_display if cash_display >= 0 else ledger.money
		cash_display = ledger.money
		if cash_tween: cash_tween.kill()
		if ledger.reduced_motion or start == cash_display: _display_cash(cash_display)
		else:
			cash_tween = create_tween()
			cash_tween.tween_method(_display_cash,start,cash_display,0.22)
	var level := ledger.level()
	var xp_floor: int = ShopRules.LEVEL_XP[level-1]
	var cap: int = ShopRules.LEVEL_XP[mini(level,ShopRules.LEVEL_XP.size()-1)]
	level_label.text = tr("office_level") % level
	reputation_label.text = "★".repeat(ledger.book.stars())+"☆".repeat(5-ledger.book.stars())
	var xp_fill := 100.0 if cap == xp_floor else 100.0*(ledger.xp-xp_floor)/(cap-xp_floor)
	if goal_xp != xp_fill:
		if xp_tween: xp_tween.kill()
		if ledger.reduced_motion or goal_xp < 0: xp_bar.value = xp_fill
		else:
			xp_tween = create_tween()
			xp_tween.tween_property(xp_bar,"value",xp_fill,0.22)
		goal_xp = xp_fill
	if at_front: front.localize(returning)
	Engine.max_fps = 30 if ledger.style.values.quality == "low" else 60
	store_name.text = tr("stage_%d" % (ledger.wings - 1))
	store_name.add_theme_font_size_override("font_size",22 if store_name.text.length()>16 else (26 if store_name.text.length()>12 else 31))
	language.text = "EN" if TranslationServer.get_locale().begins_with("tr") else "TR"
	mission_title.text = tr("first") if ledger.sales == 0 else tr("goal")
	mission.text = tr(world.guide)
	if ledger.sales == 0:
		var step := ["pickup", "restock", "serve"].find(world.guide) + 1
		progress.text = "%d / 3" % step
		bar.value = 100.0 * (step - 1) / 3.0
	else:
		progress.text = "%d / 10" % mini(10, ledger.sales)
		bar.value = 10 * mini(10, ledger.sales)
		if ledger.sales >= 10:
			mission_title.text = tr("office_level") % ledger.level()
			var idx := ledger.level()
			if idx < ShopRules.LEVEL_XP.size():
				var goal: int = ShopRules.LEVEL_XP[idx]
				var base: int = ShopRules.LEVEL_XP[idx - 1]
				mission.text = tr("next_level") % (idx + 1)
				progress.text = "%d / %d" % [ledger.xp, goal]
				bar.value = 100.0 * (ledger.xp - base) / (goal - base)
	var next_art := "res://assets/ui/basket.svg" if ledger.carried.is_empty() else String(ledger.catalog.products[ledger.carried.back()].icon)
	if bag_art != next_art:
		bag_art = next_art
		bag_icon.texture = load(bag_art) as Texture2D
	carrying.text = "%d / %d" % [ledger.carried.size(), ledger.carry_limit()]
	queued.text = str(ledger.line.size())
	sold.text = str(ledger.sales)
	for i in range(3):
		stats_labels[i].text = tr(["trolley", "waiting", "sold"][i])
	for i in range(navigation.size()):
		navigation[i].text = tr(["nav_store","nav_team","nav_tools","nav_journal"][i])
	office.refresh()
	var book := ledger.book
	var active := String(book.event.get("id",""))
	if active != event_visible:
		event_visible = active
		var motif: String = {"friday":"badges/sales","spree":"people/millionaire","social":"people/influencer","chicken":"fixtures/chicken","cart":"fixtures/cart","outage":"goods/electronics","night":"badges/profit","delivery":"fixtures/crates_mixed","robot":"people/robot","mystery":"people/mischief"}.get(active,"badges/sales")
		var art_path := "res://assets/art/"+motif+".tres"
		if active == "delivery": art_path = ledger.catalog.products.fruit.crate
		elif active == "outage": art_path = ledger.catalog.products.electronics.icon
		order_icon.texture = load(art_path) as Texture2D
	if not book.event.is_empty():
		mission_title.text = tr("e_"+String(book.event.id)) + "   ·   %ds" % int(book.event.left)
		mission.text = tr("do_"+String(book.event.id))
		progress.text = ""
		bar.value = 100.0 * float(book.event.left)/float(ShiftEvents.DATA[book.event.id][1])
	elif book.skip and ledger.sales == 0:
		mission_title.text = tr("j_missions")+"   ›"
		mission.text = tr("m_receipt")
	elif not book.skip:
		if book.counts.move == 0:
			mission.text = tr("m_move")
		elif ledger.sales > 0:
			for id: String in ["collect","tools","team","newwing"]:
				if book.progress(id) < int(ShiftBook.MISSIONS[id][2]):
					mission_title.text = tr("j_missions") + "   ›"
					mission.text = tr("guide_"+id)
					progress.text = "%d / 8" % (4 + ["collect","tools","team","newwing"].find(id))
					bar.value = 100.0*(4 + ["collect","tools","team","newwing"].find(id))/8.0
					break
	journal.refresh()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED and is_inside_tree():
		get_tree().paused = false
		if suspended and is_node_ready(): _returned()
		suspended = false
	if not suspended and (what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED):
		if is_instance_valid(stick) and stick.is_inside_tree():
			stick.release()
			if is_node_ready():
				save_now()
				if what == NOTIFICATION_APPLICATION_PAUSED:
					suspended = true
					get_tree().paused = true

func _open_journal(tab: String) -> void:
	audio.play("open")
	stick.release()
	for child in sheet.get_children(): child.hide()
	$ShopView.render_target_update_mode = SubViewport.UPDATE_DISABLED
	journal.open(tab)

func _returned() -> void:
	var s := world.ledger
	s.book.rotate_day(Time.get_date_string_from_system())
	if saves and s.prepare_offline(int(Time.get_unix_time_from_system()),saves):
		world.process_mode = Node.PROCESS_MODE_DISABLED
		_open_journal("offline")

func _message(key: String,detail: String) -> void:
	celebration = ""
	ticker.text = tr(key)+detail
	ticker.show()
	toast_time = 2.8
	if not world.ledger.reduced_motion:
		ticker.modulate.a = 0.65
		create_tween().tween_property(ticker,"modulate:a",1.0,0.18)

func _read_celebration(event: InputEvent) -> void:
	if celebration == "" or not world.ledger.book.pending.is_empty(): return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var topic := celebration
		_open_journal("cards")
		journal.preview(topic)

func _notice(kind: String,key: String) -> void:
	var label := ""
	match kind:
		"badge": label = MarketStory.title_for("stamp/"+key)
		"mission": label = tr("m_"+key)
		"event","complete": label = tr("e_"+key)
		"rare": label = tr("who_"+key)
		"reward": label = "✓"
		"reputation": label = "★".repeat(world.ledger.book.stars())
	_message("notice_"+kind,"  ·  "+label)
	if kind == "badge": celebration = "stamp/"+key
	elif kind == "rare": celebration = "rare"
	elif kind == "complete" and key == "friday": celebration = "rush"
	if celebration != "": ticker.text += "   ›"
	if office.visible or journal.visible or at_front: ticker.hide()
	var clip := "chicken" if key == "chicken" and kind == "complete" else kind
	if key == "offline" and kind == "reward": clip = "offline_reward"
	audio.play(clip,kind in ["badge","reward","complete"])
	if clip == "chicken": world.keeper.avatar.gesture("catch",0.52)

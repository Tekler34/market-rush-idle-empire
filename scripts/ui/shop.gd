extends Control

@onready var world: ShopWorld = $ShopView/Store
var sheet := Control.new()
var world_image := TextureRect.new()
var dock := Control.new()
var camera_controls := Control.new()
var activity := Control.new()
var next_action := Button.new()
var sale_chip: Panel
var reward_badge := Label.new()
var selected_nav := -1
var prizes_page := "missions"
var collect := Button.new()
var flying := Control.new()
var mission_expanded := false
var reward_details: Label
var mission_box := Panel.new()
var journal_link := Button.new()
var event_button := Button.new()
var active_mission := ""
var mission_tween: Tween
var mission_target := -1.0
var camera_button := Button.new()
var wing_picker := HBoxContainer.new()
var stick := FloorStick.new()
var display_font := ManagementSheet.heavy_font()
var body_font := ManagementSheet.body_font()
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
	session.defer_floor = start_at_menu
	if not save_prefix.is_empty():
		saves = ShopSave.new(save_prefix)
		returning = saves.restore(session.ledger)
	TranslationServer.set_locale(session.ledger.language)

func _ready() -> void:
	get_viewport().disable_3d = true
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
	stick.tapped.connect(_floor_tap)
	language.pressed.connect(_toggle_language)
	shop_services()
	world.ledger.book.rotate_day(Time.get_date_string_from_system())
	world.ledger.book.notice.connect(_notice)
	world.ledger.checkpoint.connect(save_now)
	add_child(audio)
	audio.setup(world.ledger)
	world.sound_cue.connect(audio.play)
	front.hide()
	add_child(front)
	front.play.connect(_enter_shop)
	front.language_changed.connect(_toggle_language)
	front.settings.connect(_front_settings)
	if start_at_menu: _show_front()
	_layout()
	_returned()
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
	world_image.texture = $ShopView.get_texture()
	world_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_place(sheet,world_image,0,0,720,1280)
	_place(sheet,stick,0,0,720,1280)
	stick.mouse_filter = Control.MOUSE_FILTER_STOP
	var level := _panel(sheet,20,15,312,77,"#1d3b67",33)
	level.set_meta("management_hud",true)
	level.add_theme_stylebox_override("panel",PremiumUI.enamel("#183465","#b0edff",32))
	_icon(level,PremiumUI.DISTRICT+"market.webp",-11,-6,89)
	store_name = _text(level,80,5,228,35,22,"#ffffff",true)
	level_label = _text(level,81,39,94,29,18,"#ffe68a",true)
	var rep := _panel(sheet,539,109,162,46,"#183465",21)
	rep.add_theme_stylebox_override("panel",PremiumUI.enamel("#172d56","#ffdb84",22))
	reputation_label = _text(rep,0,0,162,46,24,"#ffda72",true)
	reputation_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	xp_bar.show_percentage = false
	ManagementSheet.meter(xp_bar,"#68e656")
	_place(level,xp_bar,180,47,116,15)
	var wallet := _panel(sheet,353,19,198,68,"#254b34",22)
	wallet.set_meta("management_hud",true)
	wallet.add_theme_stylebox_override("panel",PremiumUI.enamel("#1b335b","#ffdb71",33))
	_icon(wallet,PremiumUI.DISTRICT+"coin.webp",-13,-7,82)
	balance = _text(wallet,62,0,128,66,32,"#fff6ca",true)
	balance.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ManagementSheet.shadow(balance,Color("#10203f"),5)
	MarketFront.make_button(sheet,language,Rect2(560,17,66,67),"#fff4d8",Color("#264930"),20)
	var gear := Button.new()
	MarketFront.make_button(sheet,gear,Rect2(635,17,67,67),"#fff4d8",Color("#264930"),20)
	gear.set_meta("management_hud",true)
	for b: Button in [gear,language]:
		b.add_theme_font_override("font",display_font)
		b.add_theme_stylebox_override("normal",ManagementSheet.slab("#fff6da","#eeb967",22,6))
		b.add_theme_stylebox_override("pressed",ManagementSheet.slab("#ffdf82","#da8f40",22,3))
	gear.icon = preload("res://assets/premium/ui/icons/settings.png")
	gear.expand_icon = true
	gear.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gear.add_theme_constant_override("icon_max_width",50)
	gear.pressed.connect(_open_office.bind("settings"))
	_place(sheet,mission_box,14,108,510,116)
	mission_box.add_theme_stylebox_override("panel",PremiumUI.enamel("#fff9e9","#ffc449",26))
	_icon(mission_box,PremiumUI.DISTRICT+"missions.webp",5,11,83)
	order_icon = mission_box.get_child(0)
	mission_title = _text(mission_box,94,4,270,25,18,"#8b4009",true)
	progress = _text(mission_box,364,4,127,25,18,"#17508e",true)
	progress.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	mission = _text(mission_box,94,26,404,58,22,"#193562",true)
	mission.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mission.add_theme_constant_override("line_spacing",-4)
	bar.show_percentage = false
	ManagementSheet.meter(bar,"#2ec390")
	_place(mission_box,bar,94,91,394,13)
	reward_details = _text(mission_box,40,112,430,49,22,"#1b477e",true)
	reward_details.hide()
	_place(mission_box,journal_link,0,0,510,116)
	journal_link.mouse_filter = Control.MOUSE_FILTER_STOP
	for state: String in ["normal","hover","pressed","focus"]:
		journal_link.add_theme_stylebox_override(state,StyleBoxEmpty.new())
	journal_link.pressed.connect(_toggle_mission)
	MarketFront.make_button(sheet,collect,Rect2(540,168,161,68),"#fbb541",Color.WHITE,20)
	ManagementSheet.action_style(collect)
	ManagementSheet.action_color(collect,"upgrade")
	collect.add_theme_font_size_override("font_size",19)
	collect.icon = preload("res://assets/premium/ui/icons/gift.png")
	collect.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	collect.expand_icon = true
	collect.add_theme_constant_override("icon_max_width",41)
	collect.pressed.connect(func() -> void: _open_journal(prizes_page))
	collect.hide()
	_place(sheet,camera_controls,12,0,696,66)
	MarketFront.make_button(camera_controls,camera_button,Rect2(485,0,207,64),"#fff2d2",Color("#304d3e"),18)
	camera_button.icon = preload("res://assets/premium/ui/icons/map.png")
	camera_button.expand_icon = true
	camera_button.add_theme_constant_override("icon_max_width",42)
	camera_button.pressed.connect(_toggle_camera)
	camera_controls.add_child(wing_picker)
	wing_picker.add_theme_constant_override("separation",6)
	for i in range(5):
		var select := Button.new()
		MarketFront.make_button(wing_picker,select,Rect2(0,0,58,60),"#fff2d2",Color("#234f3d"),23)
		select.custom_minimum_size = Vector2(58,60)
		select.text = str(i+1)
		select.pressed.connect(_map_visit.bind(i))
	for i in range(2):
		var zoom := Button.new()
		MarketFront.make_button(camera_controls,zoom,Rect2(627,-143+i*67,64,62),"#fff1d5",Color("#2d4c36"),22)
		zoom.icon = load(PremiumUI.ROOT+"icons/"+("plus" if i == 0 else "minus")+".png")
		zoom.expand_icon = true
		zoom.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		zoom.pressed.connect(_zoom_camera.bind(1.2 if i == 0 else 1.0/1.2))
	_place(sheet,activity,12,0,480,57)
	for i in range(3):
		var left := 129*i
		var chip := _panel(activity,left,2,124,56,"#fff1d7",19)
		chip.add_theme_stylebox_override("panel",PremiumUI.enamel("#fff4df","#fff9e7",20))
		if i == 2: sale_chip = chip
		_icon(chip,["basket","queue","receipt"][i],4,7,36)
		if i == 0: bag_icon = chip.get_child(-1)
		stats_labels.append(_text(chip,40,0,72,23,15,"#4d6652"))
		stats_values.append(_text(chip,40,20,72,30,21,"#244f3b",true))
	carrying = stats_values[0]
	queued = stats_values[1]
	sold = stats_values[2]
	MarketFront.make_button(activity,next_action,Rect2(257,-2,218,64),"#136350",Color.WHITE,20)
	next_action.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	next_action.expand_icon = true
	next_action.add_theme_constant_override("icon_max_width",46)
	next_action.add_theme_font_override("font",display_font)
	next_action.add_theme_stylebox_override("normal",PremiumUI.enamel("#116654","#ffda77",24))
	next_action.pressed.connect(_go_next)
	_place(sheet,dock,10,0,700,126)
	for i in range(4):
		var button := Button.new()
		_place(dock,button,175*i,0,170,126)
		button.mouse_filter = Control.MOUSE_FILTER_STOP
		var key := String(PremiumUI.NAV_KEYS[i])
		PremiumUI.button(button,key,true)
		button.add_theme_font_override("font",display_font)
		var art := ShopTheme.emblem(button,Rect2(34,-17,102,104))
		art.texture = load(PremiumUI.DISTRICT+key+".webp")
		button.add_theme_font_size_override("font_size",24)
		button.add_theme_constant_override("outline_size",6)
		button.pivot_offset = Vector2(85,94)
		button.button_down.connect(_nav_motion.bind(button,0.93))
		button.button_up.connect(_nav_motion.bind(button,1.0))
		button.pressed.connect(_visit_tab.bind(i))
		navigation.append(button)
	ManagementSheet.letter(reward_badge,21,Color.WHITE)
	reward_badge.autowrap_mode = TextServer.AUTOWRAP_OFF
	reward_badge.add_theme_stylebox_override("normal",ManagementSheet.slab("#ff424a","#fff3b3",21,3))
	reward_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_place(navigation[3],reward_badge,126,-4,45,43)
	MarketFront.make_button(sheet,event_button,Rect2(542,167,157,64),"#fff0c2",Color("#4a4d32"),20)
	event_button.icon = preload("res://assets/premium/ui/icons/event.png")
	event_button.expand_icon = true
	event_button.add_theme_constant_override("icon_max_width",44)
	event_button.pressed.connect(func() -> void: _message("e_"+event_visible," · "+tr("do_"+event_visible)))
	sheet.add_child(office)
	office.position = Vector2(20, 25)
	office.setup(world.ledger)
	office.assignment = _staff_duty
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
	journal.shortcut.connect(_open_office)
	journal.collected.connect(_fly_coins)
	_place(sheet,flying,0,0,720,1280)
	sheet.add_child(ticker)
	ticker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ticker.position = Vector2(46,240)
	ticker.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ticker.custom_minimum_size.y = 56
	ticker.size = Vector2(628,56)
	ticker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ticker.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ticker.add_theme_font_size_override("font_size",22)
	ticker.add_theme_color_override("font_color",Color("#fff5da"))
	ticker.add_theme_stylebox_override("normal",ShopTheme.box("#865837",16))
	ticker.hide()
	ticker.gui_input.connect(_read_celebration)

func _fly_coins(at: Vector2) -> void:
	if world.ledger.reduced_motion or flying.get_child_count()>=6: return
	flying.show()
	var start := flying.get_global_transform().affine_inverse()*at-Vector2(22,22)
	for i in range(3):
		_icon(flying,PremiumUI.DISTRICT+"coin.webp",int(start.x),int(start.y),46)
		var coin := flying.get_child(-1) as TextureRect
		var arc := coin.create_tween()
		arc.tween_property(coin,"position",start+Vector2((i-1)*55,-68-20*i),0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		arc.tween_property(coin,"position",Vector2(356,31),0.29+0.05*i).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		arc.tween_callback(coin.queue_free)

func _toggle_mission() -> void:
	if mission_expanded:
		mission_expanded = false
		reward_details.hide()
		mission_box.size.y = 116
		journal_link.size.y = 116
		_open_journal("missions")
		return
	mission_expanded = true
	reward_details.show()
	mission_box.size.y = 171
	journal_link.size.y = mission_box.size.y

func _nav_motion(button: Button, value: float) -> void:
	if button.has_meta("spring"):
		var previous: Tween = button.get_meta("spring")
		if previous: previous.kill()
	if world.ledger.reduced_motion:
		button.scale = Vector2.ONE
		return
	var motion := button.create_tween().set_trans(Tween.TRANS_QUAD)
	motion.tween_property(button,"scale",Vector2.ONE*value,0.105)
	button.set_meta("spring",motion)

func _staff_duty(role: String) -> String:
	var employee: MarketEmployee = world.workers.get(role)
	if not employee: return tr("job_idle")
	match employee.job:
		MarketEmployee.Job.SCAN:
			if employee.buyer: return tr("job_scan") % (employee.buyer.home+1)
		MarketEmployee.Job.INSPECT:
			return tr("job_round") % (employee.round_wing+1)
		MarketEmployee.Job.RECEIVE,MarketEmployee.Job.FILL,MarketEmployee.Job.DELIVER:
			var action := "job_receive"
			if employee.job == MarketEmployee.Job.FILL: action = "job_fill"
			if employee.job == MarketEmployee.Job.DELIVER: action = "job_delivery"
			return tr(action) % tr("p_"+employee.product)
	return tr("job_idle")

func _go_next() -> void:
	if office.visible or journal.visible or world.room.overview: return
	var fixture := world.next_stop()
	if fixture and world.walk_to_station(fixture):
		audio.play("press")

func _refresh_action() -> void:
	var station := world.next_stop()
	next_action.visible = station != null
	sale_chip.visible = station == null
	if not station: return
	if station.kind == ShopFixture.Kind.TILL:
		next_action.text = tr("go_till") % (station.lane+1)
		next_action.icon = preload("res://assets/premium/district/coin.webp")
	else:
		next_action.text = tr("go_fill" if station.kind == ShopFixture.Kind.SHELF else "go_collect")
		next_action.icon = load(world.ledger.catalog.products[station.product].icon)
	next_action.accessibility_name = next_action.text + (" " + tr("p_"+station.product) if station.product != "" else "")

func _select_dock(index: int) -> void:
	selected_nav = index
	for i in range(navigation.size()):
		var b := navigation[i]
		b.modulate = Color.WHITE if index<0 or index==i else Color("#d4dcf8")
		b.position.y = -4 if i==index else 0

func _visit_tab(index: int) -> void:
	if selected_nav == index and (office.visible or journal.visible):
		_dismiss_panel()
		return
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
	$ShopView.size = Vector2i(2,2)
	sheet.hide()
	world.process_mode = Node.PROCESS_MODE_DISABLED
	$ShopView.render_target_update_mode = SubViewport.UPDATE_DISABLED

func _prepare_floor() -> void:
	front.hide()
	_layout()
	world.open_floor()
	_refresh()

func _front_settings() -> void:
	_prepare_floor()
	sheet.show()
	_open_office("settings")

func _enter_shop() -> void:
	audio.play("press")
	at_front = false
	_prepare_floor()
	sheet.show()
	_close_office()
	if not world.ledger.book.pending.is_empty():
		world.process_mode = Node.PROCESS_MODE_DISABLED
		_open_journal("offline")

func _management_backdrop(include_controls: bool) -> void:
	world.manual_enabled = false
	world.keeper.velocity = Vector2.ZERO
	world.keeper.set_physics_process(false)
	world_image.modulate = Color("#5f6987")
	for overlay: ManagementSheet in [office,journal]:
		if overlay.closing: overlay.closing.kill()
	for child in sheet.get_children():
		child.visible = child == world_image or (include_controls and not at_front and (child==dock or child.has_meta("management_hud")))

func _open_office(page := "staff") -> void:
	audio.play("open")
	stick.release()
	world.keeper.route.stop()
	journal.release_page()
	_management_backdrop(true)
	_select_dock(int({"staff":1,"upgrade":2,"wing":0,"product":0}.get(page,-1)))
	$ShopView.render_target_update_mode = SubViewport.UPDATE_ONCE
	office.open(page)
	PremiumUI.enter(office,world.ledger.reduced_motion)

func _close_office() -> void:
	_select_dock(-1)
	if office.visible or journal.visible: audio.play("press")
	office.release_page()
	journal.release_page()
	if at_front:
		_show_front()
		return
	world_image.modulate = Color.WHITE
	world.manual_enabled = true
	world.keeper.set_physics_process(true)
	$ShopView.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for child in sheet.get_children():
		child.visible = child != office and child != journal and child != ticker
	collect.visible = reward_badge.visible
	event_button.visible = not event_visible.is_empty()
	activity.visible = not world.room.overview
	world.process_mode = Node.PROCESS_MODE_INHERIT

func _visit_wing(index: int) -> void:
	if at_front: return
	if index >= 0 and index < world.ledger.wings:
		world.keeper.route.stop()
		world.keeper.position = DepartmentLayout.origin(index) + Vector2(335,546)
		world.keeper.velocity = Vector2.ZERO
		_close_office()
		world.welcome(index)

func shop_services() -> void:
	world.ledger.changed.connect(_mark_dirty)
	world.ledger.investment.connect(_on_investment)

func _mark_dirty() -> void:
	dirty = true

func _on_investment(kind: String, _id: String) -> void:
	if kind == "wing" and office.visible and office.tab == "wing":
		_reveal_purchase.call_deferred(world.ledger.wings-1)
	audio.play("expansion" if kind == "wing" else ("hire" if kind == "staff" else "upgrade"),true)
	world.keeper.avatar.gesture("celebrate",0.65)
	_mark_dirty()
	if (kind == "staff" and world.ledger.book.counts.employees == 1 and world.ledger.staff[_id] == 1) or kind == "wing":
		var topic := "team" if kind == "staff" else "wing"
		_message("card_"+topic,"   ›")
		celebration = topic
		ticker.mouse_filter = Control.MOUSE_FILTER_STOP
	save_now()

func _reveal_purchase(index: int) -> void:
	_visit_wing(index)
	world.room.overview = false
	_camera_controls()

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
	var factor := minf(area.size.x / 720.0, area.size.y / 1240.0)
	sheet.scale = Vector2.ONE * factor
	sheet.size = Vector2(720,area.size.y/factor)
	sheet.position = Vector2(area.get_center().x-360*factor,area.position.y)
	world_image.position = -sheet.position/factor
	world_image.size = size/factor
	stick.position = world_image.position
	stick.size = world_image.size
	$ShopView.size = Vector2i(2,2) if front.visible else Vector2i(world_image.size.ceil())
	dock.position.y = sheet.size.y-131
	camera_controls.position.y = dock.position.y-89
	activity.position.y = camera_controls.position.y+4
	var top := clampf(sheet.size.y*0.087,110,128)
	for overlay: ManagementSheet in [office,journal]:
		overlay.position = Vector2(16,top)
		overlay.available_height = sheet.size.y-top-150
		overlay.size = Vector2(688,overlay.available_height)
		overlay.fit_height()
	for overlay: Control in [office,journal]: overlay.set_meta("rest_y",overlay.position.y)
	front.scale = sheet.scale
	front.position = sheet.position + Vector2(0,(sheet.size.y-1250)*factor/2)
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
	activity.visible = not world.room.overview and not office.visible and not journal.visible
	for i in range(wing_picker.get_child_count()):
		wing_picker.get_child(i).visible = i < world.ledger.wings

func _dismiss_panel() -> bool:
	if not (office.visible or journal.visible): return false
	if journal.visible and journal.page=="offline": return true
	var page: ManagementSheet = office if office.visible else journal
	page.dismiss_animated(world.ledger.reduced_motion,_close_office)
	return true

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and _dismiss_panel():
		get_viewport().set_input_as_handled()
		return
	# The GUI mouse focus can follow only one pointer. Route native floor touches
	# together, retaining each finger until release even if it crosses the HUD.
	if not is_node_ready() or not stick.is_visible_in_tree(): return
	if event is InputEventMagnifyGesture and stick.secondary >= 0:
		_zoom_camera(event.factor)
		get_viewport().set_input_as_handled()
		return
	if not (event is InputEventScreenTouch or event is InputEventScreenDrag): return
	var index: int = event.index
	var owned := index == stick.finger or index == stick.secondary
	if not owned:
		if not (event is InputEventScreenTouch and event.pressed): return
		if stick.secondary >= 0: return
		var screen_point: Vector2 = event.position
		if not stick.get_global_rect().has_point(screen_point): return
		for control: Node in sheet.find_children("*","BaseButton",true,false):
			var button := control as BaseButton
			if button.is_visible_in_tree() and button.get_global_rect().has_point(screen_point): return
		if ticker.visible and not celebration.is_empty() and ticker.get_global_rect().has_point(screen_point): return
	# Godot reports input in viewport coordinates. Convert to the responsive floor.
	var local := event.xformed_by(stick.get_global_transform_with_canvas().affine_inverse())
	stick._gui_input(local)
	get_viewport().set_input_as_handled()

func _floor_tap(point: Vector2) -> void:
	if at_front or office.visible or journal.visible: return
	var pixel := point * Vector2($ShopView.size)/stick.size
	if world.room.overview:
		var ground: Vector2 = $ShopView.canvas_transform.affine_inverse()*pixel
		var wing := DepartmentLayout.department(ground)
		if wing >= 0 and wing < world.ledger.wings: _map_visit(wing)
	elif world.walk_from_screen(pixel):
		audio.play("press")

func _steer(direction: Vector2) -> void:
	if not direction.is_zero_approx(): world.keeper.route.stop()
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
	balance.add_theme_font_size_override("font_size",32 if formatted.length() < 5 else (28 if formatted.length() <= 6 else 20))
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
	level_label.text = tr("need_level") % level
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
	store_name.add_theme_font_size_override("font_size",18 if store_name.text.length()>18 else (20 if store_name.text.length()>12 else 24))
	language.text = "EN" if TranslationServer.get_locale().begins_with("tr") else "TR"
	_update_mission()
	_refresh_action()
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
		event_button.icon = load(art_path) as Texture2D if not active.is_empty() else preload("res://assets/premium/ui/icons/event.png")
	event_button.visible = not active.is_empty() and not office.visible and not journal.visible
	if not active.is_empty():
		event_button.text = "%ds" % int(book.event.left)
		event_button.tooltip_text = tr("e_"+active)
	journal.refresh()

func _update_mission() -> void:
	var book := world.ledger.book
	var selected := ""
	var ready := 0
	var claimable := ""
	for id: String in ShiftBook.MISSIONS:
		if book.claimed(id): continue
		if book.progress(id) >= int(ShiftBook.MISSIONS[id][2]):
			ready += 1
			if claimable.is_empty(): claimable = id
		elif selected.is_empty() and (not book.skip or ShiftBook.MISSIONS[id][0] != "tutorial"):
			selected = id
	if selected.is_empty(): selected = claimable
	for id: String in book.badges:
		if not book.claimed(id): ready += 1
	prizes_page = "missions" if not claimable.is_empty() else "badges"
	reward_badge.text = str(ready)
	reward_badge.visible = ready>0
	collect.text = tr("claim")
	collect.visible = ready>0 and not office.visible and not journal.visible
	event_button.position.y = 246 if ready>0 else 167
	if selected.is_empty():
		if mission_tween: mission_tween.kill()
		mission_target = -1
		active_mission = ""
		order_icon.texture = preload("res://assets/premium/district/missions.webp")
		mission_title.text = tr("j_missions")
		mission.text = tr("collected")
		progress.text = ""
		bar.value = 100
		reward_details.text = tr("collected")
		return
	var row: Array = ShiftBook.MISSIONS[selected]
	var goal := int(row[2])
	var value := mini(book.progress(selected),goal)
	var complete := value >= goal
	mission_title.text = tr("claim") if complete else tr("j_missions")
	mission.text = tr("m_"+selected)
	progress.text = "%d / %d" % [value,goal]
	reward_details.text = (tr("one_coin") if row[3] == 1 else tr("coins_reward") % int(row[3])) + "   ›   " + tr("nav_journal")
	var target := 100.0*value/goal
	if target != mission_target or selected != active_mission:
		if mission_tween: mission_tween.kill()
		if world.ledger.reduced_motion or selected != active_mission: bar.value = target
		else:
			mission_tween = create_tween()
			mission_tween.tween_property(bar,"value",target,0.18)
		var motif: String = MarketJournal.MOTIFS.get(selected,"")
		var path := PremiumUI.DISTRICT+"missions.webp"
		if not motif.is_empty(): path = ManagementSheet.ART+motif+".png"
		elif selected in ["move","load"]: path = world.ledger.catalog.products.bread.crate
		elif selected=="fill": path = world.ledger.catalog.products.bread.tray
		order_icon.texture = load(path)
		mission_target = target
		active_mission = selected

func _trim_spares() -> void:
	# Every visible widget/actor owns the resources it draws. Drop only spare references.
	PremiumUI.skins.clear()
	ManagementSheet.action_surfaces.clear()
	audio.release_spares()
	world.keeper.avatar.release_spares()
	for customer in world.pool:
		customer.avatar.release_spares(not customer.active)
	for worker: MarketEmployee in world.workers.values():
		worker.avatar.release_spares()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_node_ready():
		if not _dismiss_panel():
			save_now()
			get_tree().quit()
	if what == NOTIFICATION_OS_MEMORY_WARNING and is_node_ready():
		_trim_spares()
	if what == NOTIFICATION_APPLICATION_RESUMED and is_inside_tree():
		get_tree().paused = false
		if suspended and is_node_ready(): _returned()
		suspended = false
	if not suspended and (what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED):
		if is_instance_valid(stick) and stick.is_inside_tree():
			stick.release()
			if is_node_ready():
				world.keeper.route.stop()
				save_now()
				if what == NOTIFICATION_APPLICATION_PAUSED:
					_trim_spares()
					suspended = true
					get_tree().paused = true

func _open_journal(tab: String) -> void:
	audio.play("open")
	stick.release()
	world.keeper.route.stop()
	office.release_page()
	_management_backdrop(tab!="offline")
	_select_dock(3 if tab!="offline" else -1)
	$ShopView.render_target_update_mode = SubViewport.UPDATE_ONCE
	journal.open(tab)
	PremiumUI.enter(journal,world.ledger.reduced_motion)

func _returned() -> void:
	var s := world.ledger
	s.book.rotate_day(Time.get_date_string_from_system())
	if saves and s.prepare_offline(int(Time.get_unix_time_from_system()),saves):
		world.process_mode = Node.PROCESS_MODE_DISABLED
		if not at_front: _open_journal("offline")

func _message(key: String,detail: String) -> void:
	celebration = ""
	ticker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ticker.text = tr(key)+detail
	ticker.size.y = 56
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
	if celebration != "":
		ticker.text += "   ›"
		ticker.mouse_filter = Control.MOUSE_FILTER_STOP
	if office.visible or journal.visible or at_front: ticker.hide()
	var clip := "chicken" if key == "chicken" and kind == "complete" else kind
	if key == "offline" and kind == "reward": clip = "offline_reward"
	audio.play(clip,kind in ["badge","reward","complete"])
	if clip == "chicken": world.keeper.avatar.gesture("catch",0.52)

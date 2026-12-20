extends Control

@onready var world: ShopWorld = $ShopView/Store
var sheet := Control.new()
var world_image: TextureRect
var dock: Control
var camera_controls: Control
var activity: Control
var signals_layer: ShopFeedback
var advice: Button
var hint_key := ""
var hint_id := ""
var hint_count := -1
var hint_locale := ""
var next_action: Button
var sale_chip: Panel
var reward_badge: Label
var selected_nav := -1
var prizes_page := "missions"
var collect: Button
var flying: Control
var report_notice := false
var reward_details: Label
var mission_box: GoalCard
var journal_link: Button
var event_button: Button
var active_mission := ""
var mission_tween: Tween
var mission_target := -1.0
var camera_button: Button
var wing_picker: HBoxContainer
var stick: FloorStick
var display_font := ManagementSheet.heavy_font()
var body_font := ManagementSheet.body_font()
var title: Label
var balance: Label
var mission_title: Label
var mission: Label
var progress: Label
var bar: ProgressBar
var order_icon: TextureRect
var event_visible := ""
var bag_icon: TextureRect
var bag_art := ""
var carrying: Label
var queued: Label
var sold: Label
var language: Button
var tip: Label
var tip_detail: Label
var store_name: Label
var office: MarketOffice
var planner: Control
var office_button: Button
@export var start_at_menu := false
var front := MarketFront.new()
var at_front := false
var returning := false
var navigation: Array[Button] = []
var xp_bar: ProgressBar
var cash_display := -1
var xp_tween: Tween
var goal_xp := -1.0
var cash_tween: Tween
var stars: Array[TextureRect] = []
var neighborhood_button: Button
var last_neighborhood := -1
var watch: Panel
var clock_button: Button
var trade_strip: TradeStrip
var time_label: Label
var sky_icon := AtlasTexture.new()
var previous_time := -1
var zoom_keys: Array[Button] = []
var settings_button: Button
var last_rating := -1
var last_destination: ShopFixture
var action_language := ""
var action_scanner: Texture2D
var empty_basket: Texture2D
var hud_revision := -1
var hud_language := ""
var hud_skip := false
var last_quality := ""
var level_label: Label
@export var save_prefix := "user://market"
var saves: ShopSave
var journal: MarketJournal
var ticker: Label
var audio := MarketAudio.new()
var toast_time := 0.0
var celebration := ""
var suspended := false
var dirty := true
var save_timer := 0.0
# Size/outline pairs already in use by the floor before opening a management sheet.
var floor_sizes: Dictionary = {}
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
	if not start_at_menu: _build()
	get_viewport().size_changed.connect(_layout)
	world.ledger.changed.connect(_refresh)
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

func _build_header() -> void:
	var level := _panel(sheet,19,15,317,80,"#163766",27)
	level.set_meta("management_hud",true)
	PlayHud.plate(level,"#163766","#8bddff",28)
	_icon(level,PremiumUI.DISTRICT+"market.webp",-10,-8,94)
	store_name = _text(level,86,4,224,34,22,"#ffffff",true)
	level_label = _text(level,87,39,91,30,18,"#ffe68a",true)
	PlayHud.gauge(xp_bar,"#8cea52")
	_place(level,xp_bar,182,45,118,18)
	var wallet := _panel(sheet,355,17,193,73,"#163766",33)
	wallet.set_meta("management_hud",true)
	PlayHud.plate(wallet,"#163766","#ffcf54",34)
	_icon(wallet,PremiumUI.DISTRICT+"coin.webp",-16,-5,84)
	balance = _text(wallet,62,0,126,69,32,"#fff6ca",true)
	balance.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ManagementSheet.shadow(balance,Color("#10203f"),5)
	_place(sheet,language,554,14,74,78)
	language.mouse_filter = Control.MOUSE_FILTER_STOP
	PlayHud.control(language,22)
	var gear := Button.new()
	_place(sheet,gear,631,14,78,78)
	gear.set_meta("management_hud",true)
	gear.mouse_filter = Control.MOUSE_FILTER_STOP
	PlayHud.control(gear,22)
	gear.icon = PlayHud.icon(PlayHud.Motif.GEAR)
	gear.add_theme_constant_override("icon_max_width",55)
	gear.pressed.connect(_open_office.bind("settings"))
	settings_button = gear
	var rep := _panel(sheet,535,109,169,50,"#163766",22)
	PlayHud.plate(rep,"#172e55","#ffcf54",23)
	for index in range(5):
		stars.append(PlayHud.picture(rep,PlayHud.Motif.STAR,Rect2(5+index*27,8,31,31)))
	var more := _text(rep,140,-4,21,50,32,"#ffe29a",true)
	more.text = "›"
	more.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	neighborhood_button = Button.new()
	_place(rep,neighborhood_button,-2,-6,173,60)
	PlayHud.quiet(neighborhood_button)
	neighborhood_button.add_theme_stylebox_override("focus",ManagementSheet.slab("#00000000","#fff2ab",26,2))
	neighborhood_button.mouse_filter = Control.MOUSE_FILTER_STOP
	neighborhood_button.pressed.connect(_open_journal.bind("stats"))
	watch = _panel(rep,9,58,151,51,"#163766",25)
	PlayHud.plate(watch,"#173769","#94d9ff",24)
	watch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sky := TextureRect.new()
	_place(watch,sky,-3,-5,59,59)
	sky_icon.atlas = load("res://assets/premium/hud/daylight.png")
	sky_icon.filter_clip = true
	sky.texture = sky_icon
	sky.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	time_label = _text(watch,54,1,84,45,24,"#fff3cd",true)
	time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_place(sheet,mission_box,16,109,506,74)
	order_icon = mission_box.portrait
	mission_title = mission_box.title
	mission = mission_box.caption
	progress = mission_box.fraction
	reward_details = mission_box.reward
	journal_link.pressed.connect(_toggle_mission)
	mission_box.drawer.pressed.connect(_open_journal.bind("missions"))
	mission_box.drawer.visibility_changed.connect(_measure_hud)
	_place(sheet,collect,416,109,106,74)
	collect.mouse_filter = Control.MOUSE_FILTER_STOP
	PlayHud.control(collect,20,"upgrade",true)
	collect.icon = PlayHud.icon(PlayHud.Motif.GIFT)
	collect.add_theme_constant_override("icon_max_width",46)
	collect.add_theme_constant_override("h_separation",3)
	collect.pressed.connect(func() -> void: _open_journal(prizes_page))
	collect.hide()

func _build_controls() -> void:
	_place(sheet,camera_controls,12,0,696,82)
	_place(camera_controls,camera_button,523,0,173,83)
	camera_button.mouse_filter = Control.MOUSE_FILTER_STOP
	PlayHud.control(camera_button,22,"team",true)
	camera_button.icon = PlayHud.icon(PlayHud.Motif.MAP)
	camera_button.add_theme_constant_override("icon_max_width",53)
	camera_button.pressed.connect(_toggle_camera)
	camera_controls.add_child(wing_picker)
	wing_picker.size = Vector2(509,83)
	wing_picker.add_theme_constant_override("separation",4)
	for i in range(5):
		var select := Button.new()
		wing_picker.add_child(select)
		PlayHud.control(select,28,"missions")
		select.custom_minimum_size = Vector2(86,82)
		select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		select.text = str(i+1)
		select.pressed.connect(_map_visit.bind(i))
	for i in range(2):
		var zoom := Button.new()
		_place(camera_controls,zoom,619,-166+i*79,77,77)
		zoom.mouse_filter = Control.MOUSE_FILTER_STOP
		# Keep the exact 38 px Nunito glyphs without two dedicated font pages.
		PlayHud.control(zoom,24)
		var mark := AtlasTexture.new()
		mark.atlas = load("res://assets/premium/hud/zoom.png")
		mark.region = Rect2(48*i,0,48,48)
		mark.filter_clip = true
		zoom.icon = mark
		zoom.expand_icon = false
		zoom.pressed.connect(_zoom_camera.bind(1.2 if i==0 else 1.0/1.2))
		zoom_keys.append(zoom)
	_place(sheet,activity,12,0,517,83)
	var band := _panel(activity,0,3,269,76,"#163766",25)
	PlayHud.plate(band,"#163766","#8bddff",26)
	bag_icon = PlayHud.picture(band,PlayHud.Motif.BAG,Rect2(-3,7,59,59))
	PlayHud.picture(band,PlayHud.Motif.LINE,Rect2(143,5,62,62))
	for i in range(2):
		var x := 57 if i==0 else 207
		stats_labels.append(_text(band,x,8,78,24,16,"#bbecff",true))
		stats_values.append(_text(band,x,30,78,39,24,"#ffffff",true))
	carrying = stats_values[0]
	queued = stats_values[1]
	sale_chip = _panel(activity,281,3,231,76,"#163766",24)
	PlayHud.plate(sale_chip,"#163766","#8bddff")
	PlayHud.picture(sale_chip,PlayHud.Motif.SCAN,Rect2(8,4,67,67))
	stats_labels.append(_text(sale_chip,82,8,130,25,18,"#bbecff",true))
	sold = _text(sale_chip,82,31,130,34,24,"#ffffff",true)
	_place(activity,next_action,274,-2,242,87)
	next_action.mouse_filter = Control.MOUSE_FILTER_STOP
	PlayHud.control(next_action,24,"market",true)
	next_action.add_theme_constant_override("icon_max_width",62)
	next_action.add_theme_constant_override("h_separation",7)
	next_action.pressed.connect(_go_next)
	_place(activity,advice,157,-60,358,55)
	advice.mouse_filter = Control.MOUSE_FILTER_STOP
	advice.add_theme_font_override("font",display_font)
	advice.add_theme_stylebox_override("normal",ManagementSheet.slab("#fff6dd","#efae45",22,4))
	advice.add_theme_stylebox_override("hover",advice.get_theme_stylebox("normal"))
	advice.add_theme_stylebox_override("pressed",ManagementSheet.slab("#ffda89","#be6119",22,4))
	for key: String in ["font_color","font_focus_color","font_hover_color","font_pressed_color"]:
		advice.add_theme_color_override(key,Color("#633216"))
	advice.pressed.connect(_go_next)
	advice.pivot_offset = advice.size*0.5
	advice.button_down.connect(_nav_motion.bind(advice,0.96))
	advice.button_up.connect(_nav_motion.bind(advice,1.0))
	advice.hide()
	for button: Button in [camera_button,next_action,collect,language,settings_button,zoom_keys[0],zoom_keys[1]]:
		button.pivot_offset = button.size*0.5
		button.button_down.connect(_nav_motion.bind(button,0.94))
		button.button_up.connect(_nav_motion.bind(button,1.0))

## Allocate gameplay controls only after the poster and its title have been released.
func _build() -> void:
	world_image = TextureRect.new()
	dock = Control.new()
	camera_controls = Control.new()
	activity = Control.new()
	signals_layer = ShopFeedback.new()
	advice = Button.new()
	next_action = Button.new()
	reward_badge = Label.new()
	collect = Button.new()
	flying = Control.new()
	mission_box = GoalCard.new()
	journal_link = mission_box.toggle
	event_button = Button.new()
	camera_button = Button.new()
	wing_picker = HBoxContainer.new()
	stick = FloorStick.new()
	bar = mission_box.gauge
	language = Button.new()
	xp_bar = ProgressBar.new()
	journal = MarketJournal.new()
	ticker = Label.new()
	stick.moved.connect(_steer)
	stick.zoomed.connect(_zoom_camera)
	stick.tapped.connect(_floor_tap)
	language.pressed.connect(_toggle_language)
	world_image.texture = $ShopView.get_texture()
	world_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_place(sheet,world_image,0,0,720,1280)
	_place(sheet,stick,0,0,720,1280)
	stick.mouse_filter = Control.MOUSE_FILTER_STOP
	_build_header()
	clock_button = Button.new()
	_place(watch,clock_button,-2,-3,155,59)
	PlayHud.quiet(clock_button)
	clock_button.mouse_filter = Control.MOUSE_FILTER_STOP
	clock_button.pressed.connect(_open_journal.bind("report"))
	trade_strip = TradeStrip.new()
	_place(sheet,trade_strip,16,192,506,75)
	trade_strip.mouse_filter = Control.MOUSE_FILTER_STOP
	trade_strip.pressed.connect(_use_strip)
	ticker.visibility_changed.connect(_sync_strip)
	world.closed_day.connect(_day_finished)
	_build_controls()
	world_image.add_child(signals_layer)
	signals_layer.bind(world,$ShopView,balance,sheet)
	action_scanner = PlayHud.icon(PlayHud.Motif.SCAN)
	empty_basket = bag_icon.texture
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
	_place(sheet,event_button,532,174,176,75)
	event_button.mouse_filter = Control.MOUSE_FILTER_STOP
	PlayHud.control(event_button,22,"missions",true)
	event_button.add_theme_constant_override("icon_max_width",51)
	event_button.pressed.connect(func() -> void: _message("e_"+event_visible," · "+tr("do_"+event_visible)))
	_mount_office()
	office_button = navigation[1]
	office.visit.connect(_visit_wing)
	office.arrange_requested.connect(_arrange)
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
	ticker.position = Vector2(16,192)
	ticker.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ticker.add_theme_constant_override("line_spacing",-2)
	ticker.custom_minimum_size.y = 56
	ticker.size = Vector2(506,74)
	ticker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ticker.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ticker.add_theme_font_override("font",display_font)
	ticker.add_theme_font_size_override("font_size",20)
	ticker.add_theme_color_override("font_color",Color("#fff5da"))
	ticker.add_theme_stylebox_override("normal",ManagementSheet.slab("#1b3867","#86dbfc",22,5,10))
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
	mission_box.expand(not mission_box.open,world.ledger.reduced_motion)
	_sync_strip()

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

func _sync_strip() -> void:
	if not is_inside_tree() or not trade_strip or not office or not journal: return
	if world.room.overview or office.visible or journal.visible or at_front or not world.manual_enabled or (ticker.visible and report_notice):
		trade_strip.hide()
	else:
		trade_strip.present(world)
	_measure_hud()

func _measure_hud() -> void:
	if not trade_strip or not office or at_front or office.visible or journal.visible or not world.manual_enabled: return
	# Keep the order target fixed during notices. A day-close report gets
	# its own tap instead of leaving a stale order button underneath it.
	var next_y := mission_box.position.y+mission_box.size.y+GoalCard.GAP
	trade_strip.position.y = next_y
	var busy := trade_strip.visible
	var replace_goal := busy and ticker.visible
	mission_box.visible = not replace_goal
	if ticker.visible:
		ticker.position.y = mission_box.position.y if replace_goal else next_y
		var width := mission_box.size.x if replace_goal else GoalCard.WIDTH
		if ticker.size.x!=width or ticker.get_meta("last_text","")!=ticker.text:
			ticker.set_meta("last_text",ticker.text)
			ticker.size.x = width
			var pixels := 20
			while pixels>16 and display_font.get_multiline_string_size(ticker.text,HORIZONTAL_ALIGNMENT_CENTER,width-20,pixels).y>53:
				pixels -= 1
			ticker.add_theme_font_size_override("font_size",pixels)
			ticker.size.y = maxf(GoalCard.HEIGHT,ticker.get_minimum_size().y)
	var bottom := next_y
	if busy: bottom = trade_strip.get_rect().end.y+GoalCard.GAP
	if ticker.visible: bottom = maxf(bottom,ticker.get_rect().end.y+GoalCard.GAP)
	mission_box.drawer.position.y = bottom-mission_box.position.y
	if mission_box.open and mission_box.visible: bottom += mission_box.drawer.size.y+GoalCard.GAP
	signals_layer.order_space = busy
	signals_layer.order_middle = trade_strip.get_rect().get_center().y
	signals_layer.header_end = maxf(bottom,258 if event_button.visible else 227)

func _use_strip() -> void:
	if trade_strip.guest_id==0:
		_open_journal("report")
		return
	var target := world.order_stop(world.find_customer(trade_strip.guest_id))
	if target and world.walk_to_station(target): audio.play("press")

func _day_finished() -> void:
	if at_front or office.visible or journal.visible: return
	_message("order_closed","   ›")
	celebration = "yesterday"
	ticker.mouse_filter = Control.MOUSE_FILTER_STOP
	toast_time = 5.0

func _go_next() -> void:
	if office.visible or journal.visible or world.room.overview: return
	var fixture := world.next_stop()
	if fixture and world.walk_to_station(fixture):
		audio.play("press")

func _show_need(station: ShopFixture) -> void:
	advice.visible = station!=null and station.product!="" and world.ledger.sales>0
	if not advice.visible: return
	var stock := world.ledger
	var id := station.product
	var waiting := int(world.requests.get(id,0))
	var key := ""
	if waiting>0: key = "hud_demand"
	elif station.kind==ShopFixture.Kind.SHELF: key = "hud_batch"
	elif stock.stock[id]==0: key = "hud_out"
	elif stock.available(id)==0: key = "hud_taken"
	elif stock.available(id)*4<=stock.capacity[id]: key = "hud_low"
	else:
		advice.hide()
		return
	var locale := TranslationServer.get_locale()
	if key==hint_key and id==hint_id and waiting==hint_count and hint_locale==locale: return
	hint_key = key
	hint_locale = locale
	hint_id = id
	hint_count = waiting
	var product := tr("p_"+id)
	advice.text = tr(key)%[product,waiting] if waiting>0 else tr(key)%product
	var width := display_font.get_string_size(advice.text,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x
	advice.add_theme_font_size_override("font_size",clampi(floori(21*330/maxf(width,1)),15,21))

func _refresh_action() -> void:
	var station := world.next_stop()
	_show_need(station)
	next_action.visible = station != null
	sale_chip.visible = station == null
	if station==last_destination and action_language==TranslationServer.get_locale(): return
	last_destination = station
	action_language = TranslationServer.get_locale()
	if not station: return
	if station.kind == ShopFixture.Kind.TILL:
		next_action.text = tr("go_till") % (station.lane+1)
		next_action.icon = action_scanner
	else:
		next_action.text = tr("go_fill" if station.kind == ShopFixture.Kind.SHELF else "go_collect")
		next_action.icon = load(world.ledger.catalog.products[station.product].tray)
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
	var from_title := front.visible
	front.hide()
	if from_title:
		# The title's play and language labels have their own glyph pages.
		var server := TextServerManager.get_primary_interface()
		var face := display_font.get_rids()[0]
		for size_key in server.font_get_size_cache_list(face):
			if size_key.x in [26,35]:
				server.font_remove_size_cache(face,size_key)
		# The title is the only user of the version caption at this point.
		var fallback := ThemeDB.fallback_font.get_rids()[0]
		for size_key in server.font_get_size_cache_list(fallback):
			if size_key.x==16: server.font_remove_size_cache(fallback,size_key)
	if not world_image: _build()
	_layout()
	world.open_floor()
	_refresh()

func _mount_office() -> void:
	office = MarketOffice.new()
	sheet.add_child(office)
	office.setup(world.ledger)
	office.assignment = _staff_duty
	office.dismissed.connect(_close_office)
	office.settings_changed.connect(_settings_changed)

func _front_settings() -> void:
	if office: return
	# Use the already visible poster. Opening preferences needs no shop render,
	# navigation bake, gameplay HUD, or active characters.
	audio.play("open")
	_record_glyphs()
	front.behind_settings(true)
	move_child(sheet,-1)
	_mount_office()
	sheet.show()
	_layout()
	office.open("settings")
	PremiumUI.enter(office,world.ledger.reduced_motion)

func _enter_shop() -> void:
	audio.play("press")
	at_front = false
	_prepare_floor()
	sheet.show()
	_close_office()
	if not world.ledger.book.pending.is_empty():
		world.process_mode = Node.PROCESS_MODE_DISABLED
		_open_journal("offline")

func _record_glyphs() -> void:
	if floor_sizes.is_empty():
		var server := TextServerManager.get_primary_interface()
		for font: Font in [display_font,body_font]:
			var face := font.get_rids()[0]
			floor_sizes[face] = server.font_get_size_cache_list(face)

func _management_backdrop(include_controls: bool) -> void:
	mission_box.expand(false)
	_record_glyphs()
	signals_layer.hide()
	world.manual_enabled = false
	world.keeper.velocity = Vector2.ZERO
	world.keeper.set_physics_process(false)
	world_image.modulate = Color("#5f6987")
	for overlay: ManagementSheet in [office,journal]:
		if overlay.closing: overlay.closing.kill()
	for child in sheet.get_children():
		child.visible = child == world_image or (include_controls and not at_front and (child==dock or child.has_meta("management_hud")))

func _arrange() -> void:
	if planner or at_front: return
	stick.release()
	office.release_page()
	_select_dock(-1)
	world.process_mode = Node.PROCESS_MODE_DISABLED
	for node in sheet.get_children(): node.visible = node==world_image
	world_image.modulate = Color.WHITE
	# Load this page only during editing. No duplicate store, actors or viewport.
	planner = load("res://scripts/ui/floor_editor.gd").new()
	sheet.add_child(planner)
	# Both the close button and Android Back can end a layout. Keep the input
	# target in the tree until the viewport finishes dispatching either one.
	planner.finished.connect(_end_layout, CONNECT_DEFERRED)
	planner.begin(world,world_image,saves)
	audio.play("open")

func _end_layout(applied: bool) -> void:
	sheet.remove_child(planner)
	planner.queue_free()
	planner = null
	_close_office()
	if applied:
		audio.play("upgrade",true)
		_message("plan_saved","")
	else: audio.play("press")
	_refresh()
	if not world.ledger.book.pending.is_empty():
		world.process_mode = Node.PROCESS_MODE_DISABLED
		_open_journal("offline")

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

func _release_menu_caches() -> void:
	if floor_sizes.is_empty(): return
	ManagementSheet.release_card_art()
	# Never evict shared floor glyphs or the live sheet. Reopening shapes at the original size.
	var server := TextServerManager.get_primary_interface()
	for face: RID in floor_sizes:
		for size_key in server.font_get_size_cache_list(face):
			if not floor_sizes[face].has(size_key):
				server.font_remove_size_cache(face,size_key)
	floor_sizes.clear()

func _close_office() -> void:
	if at_front:
		audio.play("press")
		office.release_page()
		sheet.remove_child(office)
		office.queue_free()
		office = null
		_release_menu_caches()
		front.behind_settings(false)
		_show_front()
		return
	_select_dock(-1)
	if office.visible or journal.visible: audio.play("press")
	office.release_page()
	journal.release_page()
	_release_menu_caches()
	signals_layer.show()
	world_image.modulate = Color.WHITE
	world.manual_enabled = true
	world.keeper.set_physics_process(true)
	$ShopView.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for child in sheet.get_children():
		child.visible = child != office and child != journal and child != ticker
	collect.visible = reward_badge.visible
	event_button.visible = not event_visible.is_empty()
	activity.visible = not world.room.overview
	_sync_strip()
	world.process_mode = Node.PROCESS_MODE_INHERIT

func _visit_wing(index: int) -> void:
	if at_front: return
	if index >= 0 and index < world.ledger.wings:
		world.keeper.route.stop()
		world.keeper.position = world.aisles.clear_position(DepartmentLayout.origin(index) + Vector2(335,546))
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
			if office: office.feedback.text = tr("save_failed")

func _process(delta: float) -> void:
	toast_time = maxf(0,toast_time-delta)
	if toast_time == 0 and ticker and ticker.visible: ticker.hide()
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
	_fit_safe_area(area)

func _fit_safe_area(area: Rect2) -> void:
	var factor := minf(area.size.x / 720.0, area.size.y / 1240.0)
	sheet.scale = Vector2.ONE * factor
	sheet.size = Vector2(720,area.size.y/factor)
	sheet.position = Vector2(area.get_center().x-360*factor,area.position.y)
	front.scale = sheet.scale
	front.position = sheet.position + Vector2(0,(sheet.size.y-1250)*factor/2)
	front.frame_background(size)
	if office:
		var top := clampf(sheet.size.y*0.087,110,128)
		_size_sheet(office,top,28 if at_front else 150)
		if journal: _size_sheet(journal,top,150)
	if not world_image: return
	world_image.position = -sheet.position/factor
	world_image.size = size/factor
	stick.position = world_image.position
	stick.size = world_image.size
	$ShopView.size = Vector2i(2,2) if front.visible or suspended else Vector2i(world_image.size.ceil())
	dock.position.y = sheet.size.y-131
	camera_controls.position.y = dock.position.y-108
	activity.position.y = camera_controls.position.y
	if planner and not suspended: planner.frame()

func _size_sheet(overlay: ManagementSheet, top: float, bottom: float) -> void:
	overlay.position = Vector2(16,top)
	overlay.available_height = sheet.size.y-top-bottom
	overlay.size = Vector2(688,overlay.available_height)
	overlay.fit_height()
	overlay.set_meta("rest_y",overlay.position.y)

func _toggle_camera() -> void:
	mission_box.expand(false)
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
	camera_button.text = tr("hud_follow" if world.room.overview else "hud_map")
	camera_button.accessibility_name = tr("view_follow" if world.room.overview else "view_overview")
	wing_picker.visible = world.room.overview
	_sync_strip()
	activity.visible = not world.room.overview and not office.visible and not journal.visible
	for i in range(wing_picker.get_child_count()):
		wing_picker.get_child(i).visible = i < world.ledger.wings

func _dismiss_panel() -> bool:
	if planner:
		planner.back()
		return true
	if mission_box and mission_box.open:
		mission_box.expand(false)
		return true
	if not office or not (office.visible or (journal and journal.visible)): return false
	if journal and journal.visible and journal.page=="offline": return true
	var page: ManagementSheet = office if office.visible else journal
	page.dismiss_animated(world.ledger.reduced_motion,_close_office)
	return true

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and _dismiss_panel():
		get_viewport().set_input_as_handled()
		return
	# The GUI mouse focus can follow only one pointer. Route native floor touches
	# together, retaining each finger until release even if it crosses the HUD.
	if not is_node_ready() or not stick or not stick.is_visible_in_tree(): return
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
	if world.room.district and world.ledger.reduced_motion: world._animate_street(0.0)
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
	if planner: return
	if not world_image:
		front.localize(returning)
		var quality: String = world.ledger.style.values.quality
		Engine.max_fps = 30 if quality=="low" else 60
		return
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
	var rating := ledger.book.stars()
	var locale := TranslationServer.get_locale()
	var localize := hud_language!=locale
	var local_score := ledger.neighborhood_reputation()
	if rating!=last_rating or localize or local_score!=last_neighborhood:
		last_neighborhood = local_score
		neighborhood_button.accessibility_name = tr("hud_rate") % rating + " · " + tr("neighbor_rating") + " %d / 100" % local_score
		neighborhood_button.accessibility_description = tr("neighbor_open")
		neighborhood_button.tooltip_text = tr("neighbor_open")
	if rating!=last_rating or localize:
		last_rating = rating
		for i in range(stars.size()):
			stars[i].modulate = Color.WHITE if i<rating else Color(1,1,1,0.25)
		stars[0].get_parent().accessibility_name = tr("hud_rate") % rating
	var xp_fill := 100.0 if cap == xp_floor else 100.0*(ledger.xp-xp_floor)/(cap-xp_floor)
	if goal_xp != xp_fill:
		if xp_tween: xp_tween.kill()
		if ledger.reduced_motion or goal_xp < 0: xp_bar.value = xp_fill
		else:
			xp_tween = create_tween()
			xp_tween.tween_property(xp_bar,"value",xp_fill,0.22)
		goal_xp = xp_fill
	if at_front: front.localize(returning)
	if last_quality!=ledger.style.values.quality:
		last_quality = ledger.style.values.quality
		Engine.max_fps = 30 if last_quality=="low" else 60
	store_name.text = tr("stage_%d" % (ledger.wings - 1))
	store_name.add_theme_font_size_override("font_size",18 if store_name.text.length()>18 else (20 if store_name.text.length()>12 else 24))
	if localize:
		hud_language = locale
		language.text = "EN" if TranslationServer.get_locale().begins_with("tr") else "TR"
		settings_button.accessibility_name = tr("tab_settings")
		zoom_keys[0].accessibility_name = tr("hud_zoom_in")
		zoom_keys[1].accessibility_name = tr("hud_zoom_out")
		for i in range(5): wing_picker.get_child(i).accessibility_name = tr("hud_zone")%(i+1)
		for i in range(3): stats_labels[i].text = tr(["trolley", "waiting", "sold"][i])
		for i in range(navigation.size()):
			navigation[i].text = tr(["nav_store","nav_team","nav_tools","nav_journal"][i])
	if hud_revision!=ledger.book.revision or localize or ledger.book.skip!=hud_skip or (mission_box.intro and ledger.sales>0):
		hud_revision = ledger.book.revision
		hud_skip = ledger.book.skip
		_update_mission()
	_refresh_action()
	var next_art := "" if ledger.carried.is_empty() else String(ledger.catalog.products[ledger.carried.back()].icon)
	if bag_art != next_art:
		bag_art = next_art
		bag_icon.texture = empty_basket if bag_art.is_empty() else load(bag_art) as Texture2D
	carrying.text = "%d / %d" % [ledger.carried.size(), ledger.carry_limit()]
	queued.text = str(ledger.line.size())
	sold.text = str(ledger.sales)
	office.refresh()
	var book := ledger.book
	var active := String(book.event.get("id",""))
	if active != event_visible:
		event_visible = active
		var art_path := PlayHud.event_icon(active,ledger)
		event_button.icon = load(art_path) as Texture2D if not active.is_empty() else null
	_clock(int(book.counts.playtime),active,localize)
	event_button.visible = not active.is_empty() and not office.visible and not journal.visible
	if not active.is_empty():
		event_button.text = "%ds" % int(book.event.left)
		event_button.tooltip_text = tr("e_"+active)
		event_button.accessibility_name = event_button.tooltip_text+" · "+event_button.text
	_measure_hud()
	journal.refresh()

func _clock(play: int, event: String, localize: bool) -> void:
	# A live event takes precedence over the decorative clock.
	watch.visible = event.is_empty()
	var stamp := play%int(MarketDistrict.DAY)
	if stamp==previous_time and not localize: return
	previous_time = stamp
	var minutes := (360+stamp*6)%1440
	time_label.text = "%02d:%02d"%[minutes/60,minutes%60]
	time_label.accessibility_name = tr("hud_shop_clock")%time_label.text
	clock_button.accessibility_name = time_label.accessibility_name+" · "+tr("j_report")
	var phase := 0 if stamp<35 else (1 if stamp<112 else (2 if stamp<147 else 3))
	sky_icon.region = Rect2(phase%2*72,floori(phase/2.0)*72,72,72)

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
	collect.text = str(ready)
	collect.accessibility_name = tr("claim")+" · "+str(ready)
	collect.visible = ready>0 and not office.visible and not journal.visible
	if selected.is_empty():
		if mission_tween: mission_tween.kill()
		mission_target = -1
		active_mission = ""
		journal_link.accessibility_name = tr("j_missions")
		mission_title.text = tr("j_missions")
		mission_box.expand(false)
		progress.text = ""
		bar.value = 100
		reward_details.text = tr("collected")+"   ›   "+tr("nav_journal")
		mission_box.present("",false,ready>0)
		return
	var row: Array = ShiftBook.MISSIONS[selected]
	var goal := int(row[2])
	var value := mini(book.progress(selected),goal)
	var complete := value >= goal
	mission_title.text = tr("claim") if complete else tr("hud_goal")
	if active_mission!=selected: mission_box.expand(false)
	progress.text = "%d / %d" % [value,goal]
	reward_details.text = (tr("one_coin") if row[3] == 1 else tr("coins_reward") % int(row[3])) + "   ›   " + tr("nav_journal")
	var first_steps := not book.skip and world.ledger.sales==0 and selected in ["move","load","fill","receipt"]
	mission_box.present(selected,first_steps,ready>0)
	var target := 100.0*value/goal
	if target != mission_target or selected != active_mission:
		if mission_tween: mission_tween.kill()
		if world.ledger.reduced_motion or selected != active_mission: bar.value = target
		else:
			mission_tween = create_tween()
			mission_tween.tween_property(bar,"value",target,0.18)
		if selected!=active_mission and not world.ledger.reduced_motion and not at_front:
			order_icon.pivot_offset = order_icon.size*0.5
			order_icon.create_tween().tween_property(order_icon,"scale",Vector2.ONE,0.26).from(Vector2.ONE*0.88).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		mission_target = target
		active_mission = selected

func _trim_spares() -> void:
	# Every visible widget/actor owns the resources it draws. Drop only spare references.
	PremiumUI.skins.clear()
	ManagementSheet.action_surfaces.clear()
	audio.release_spares()
	if stick and stick.finger<0:
		stick.base = null
		stick.thumb = null
	if world.room.district: world.room.district.traffic.trim()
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
		if suspended and is_node_ready():
			suspended = false
			_layout()
			if not front.visible:
				$ShopView.render_target_update_mode = SubViewport.UPDATE_ONCE if office.visible or journal.visible or planner else SubViewport.UPDATE_ALWAYS
			_returned()
	if not suspended and (what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED):
		if planner: planner.cancel_drag()
		if is_instance_valid(stick) and stick.is_inside_tree():
			stick.release()
		if is_node_ready():
			world.keeper.route.stop()
			save_now()
			if what == NOTIFICATION_APPLICATION_PAUSED:
				_trim_spares()
				suspended = true
				$ShopView.render_target_update_mode = SubViewport.UPDATE_DISABLED
				$ShopView.size = Vector2i(2,2)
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
		if planner: return
		world.process_mode = Node.PROCESS_MODE_DISABLED
		if not at_front: _open_journal("offline")

func _message(key: String,detail: String) -> void:
	celebration = ""
	ticker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ticker.text = tr(key)+detail
	report_notice = key=="order_closed"
	mission_box.expand(false)
	ticker.show()
	_sync_strip()
	toast_time = 2.8
	if not world.ledger.reduced_motion:
		ticker.modulate.a = 0.65
		create_tween().tween_property(ticker,"modulate:a",1.0,0.18)

func _read_celebration(event: InputEvent) -> void:
	if celebration == "" or not world.ledger.book.pending.is_empty(): return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var topic := celebration
		if topic=="yesterday":
			_open_journal("yesterday")
			return
		_open_journal("cards")
		journal.preview(topic)

func _notice(kind: String,key: String) -> void:
	if not ticker: return
	var label := ""
	match kind:
		"badge": label = MarketStory.title_for("stamp/"+key)
		"mission": label = tr(("goal_" if trade_strip.visible else "m_")+key)
		"event","complete": label = tr("e_"+key)
		"rare": label = tr("who_"+key)
		"reward": label = "✓"
		"reputation": label = "★".repeat(world.ledger.book.stars())
	var separator := "\n" if kind=="mission" and trade_strip.visible else "  ·  "
	_message("notice_"+kind,separator+label)
	if kind == "badge": celebration = "stamp/"+key
	elif kind == "rare": celebration = "rare"
	elif kind == "complete" and key == "friday": celebration = "rush"
	if celebration != "":
		ticker.text += "   ›"
		_measure_hud()
		ticker.mouse_filter = Control.MOUSE_FILTER_STOP
	if office.visible or journal.visible or at_front: ticker.hide()
	var clip := "chicken" if key == "chicken" and kind == "complete" else kind
	if key == "offline" and kind == "reward": clip = "offline_reward"
	audio.play(clip,kind in ["badge","reward","complete"])
	if clip == "chicken": world.keeper.avatar.gesture("catch",0.52)

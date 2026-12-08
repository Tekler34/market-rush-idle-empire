extends Control

@onready var world: ShopWorld = $ShopView/Store
var sheet := Control.new()
var stick := FloorStick.new()
var display_font := SystemFont.new()
var body_font := SystemFont.new()
var title: Label
var balance: Label
var mission_title: Label
var mission: Label
var progress: Label
var bar := ProgressBar.new()
var carrying: Label
var queued: Label
var sold: Label
var language := Button.new()
var tip: Label
var tip_detail: Label
var store_name: Label
var office := MarketOffice.new()
var office_button := Button.new()
@export var save_prefix := "user://market"
var saves: ShopSave
var dirty := true
var save_timer := 0.0
var stats_labels: Array[Label] = []
var stats_values: Array[Label] = []

func _enter_tree() -> void:
	var session := get_node("ShopView/Store") as ShopWorld
	if not save_prefix.is_empty():
		saves = ShopSave.new(save_prefix)
		saves.restore(session.ledger)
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
	language.pressed.connect(_toggle_language)
	shop_services()
	_layout()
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
	image.texture = load("res://assets/ui/%s.svg" % id) as Texture2D
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_place(parent, image, x, y, side, side)

func _build() -> void:
	_icon(sheet, "icon", 28, 36, 74)
	store_name = _text(sheet, 117, 28, 315, 37, 23, "#587467")
	title = _text(sheet, 114, 54, 342, 63, 48, "#254d43", true)
	title.text = "Market Rush"
	var wallet := _panel(sheet, 459, 46, 142, 56, "#f2dfad", 28)
	_icon(wallet, "coin", 9, 8, 41)
	balance = _text(wallet, 55, 1, 84, 53, 29, "#77542e", true)
	_place(sheet, language, 609, 30, 88, 88)
	language.mouse_filter = Control.MOUSE_FILTER_STOP
	language.add_theme_stylebox_override("normal", ShopTheme.box("#e2e5d5", 18))
	language.add_theme_stylebox_override("hover", ShopTheme.box("#d3ddca", 18))
	language.add_theme_stylebox_override("pressed", ShopTheme.box("#c6d9c7", 18))
	language.add_theme_font_size_override("font_size", 22)
	language.add_theme_font_override("font", display_font)
	for color_name: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		language.add_theme_color_override(color_name, Color("#365d51"))
	var order := _panel(sheet, 21, 139, 678, 118, "#346558", 24)
	var patch := _panel(order, 17, 19, 70, 71, "#497b67", 19)
	_icon(patch, "route", 12, 13, 45)
	mission_title = _text(order, 104, 10, 415, 34, 21, "#d5e8c7", true)
	mission = _text(order, 104, 42, 562, 42, 24, "#fff5dc", true)
	progress = _text(order, 538, 10, 115, 32, 20, "#f4dfae")
	progress.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	bar.show_percentage = false
	bar.add_theme_stylebox_override("background", ShopTheme.box("#527e69", 4))
	bar.add_theme_stylebox_override("fill", ShopTheme.box("#ebc77b", 4))
	_place(order, bar, 105, 91, 545, 7)
	var shop_image := TextureRect.new()
	shop_image.texture = $ShopView.get_texture()
	shop_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_place(sheet, shop_image, 20, 276, 680, 740)
	_place(sheet, stick, 20, 276, 680, 740)
	stick.mouse_filter = Control.MOUSE_FILTER_STOP
	var ledger_bar := _panel(sheet, 23, 1032, 674, 91, "#fffaeb", 22)
	var icons := ["basket", "queue", "receipt"]
	for i in range(3):
		var left := 12 + i * 221
		if i > 0:
			_panel(ledger_bar, left - 8, 20, 2, 50, "#e4e1cf", 1)
		_icon(ledger_bar, icons[i], left + 7, 19, 50)
		stats_labels.append(_text(ledger_bar, left + 66, 10, 127, 32, 20, "#647970"))
		stats_values.append(_text(ledger_bar, left + 65, 38, 140, 43, 30, "#305749", true))
	carrying = stats_values[0]
	queued = stats_values[1]
	sold = stats_values[2]
	var help := _panel(sheet, 26, 1151, 665, 79, "#e5e8d8", 21)
	_icon(help, "stick", 12, 12, 53)
	tip = _text(help, 76, 5, 570, 35, 23, "#385e50", true)
	tip_detail = _text(help, 76, 39, 395, 31, 19, "#536e60")
	_place(help, office_button, 426, -4, 238, 88)
	office_button.mouse_filter = Control.MOUSE_FILTER_STOP
	office_button.add_theme_stylebox_override("normal", ShopTheme.box("#346558", 19))
	office_button.add_theme_stylebox_override("hover", ShopTheme.box("#49806a", 19))
	office_button.add_theme_stylebox_override("pressed", ShopTheme.box("#315849", 19))
	office_button.add_theme_font_size_override("font_size", 24)
	office_button.add_theme_font_override("font", display_font)
	sheet.add_child(office)
	office.position = Vector2(20, 25)
	office.setup(world.ledger)
	office_button.pressed.connect(_open_office)
	office.dismissed.connect(_close_office)
	office.visit.connect(_visit_wing)
	office.settings_changed.connect(_settings_changed)

func _open_office() -> void:
	stick.release()
	for child in sheet.get_children():
		if child != office:
			child.hide()
	$ShopView.render_target_update_mode = SubViewport.UPDATE_DISABLED
	office.open("staff")

func _close_office() -> void:
	$ShopView.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for child in sheet.get_children():
		child.visible = child != office

func _visit_wing(index: int) -> void:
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

func _on_investment(_kind: String, _id: String) -> void:
	_mark_dirty()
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

func _steer(direction: Vector2) -> void:
	world.keeper.stick = direction

func _toggle_language() -> void:
	var next := "en" if TranslationServer.get_locale().begins_with("tr") else "tr"
	world.ledger.language = next
	_settings_changed()

func _settings_changed() -> void:
	TranslationServer.set_locale(world.ledger.language)
	for fixture in world.fixtures:
		fixture.refresh(world.ledger)
	_refresh()
	save_now()

func _refresh() -> void:
	var ledger := world.ledger
	balance.text = str(ledger.money)
	store_name.text = tr("stage_%d" % (ledger.wings - 1))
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
	carrying.text = "%d / %d" % [ledger.carried.size(), ledger.carry_limit()]
	queued.text = str(ledger.line.size())
	sold.text = str(ledger.sales)
	for i in range(3):
		stats_labels[i].text = tr(["trolley", "waiting", "sold"][i])
	office_button.text = tr("office")
	office.refresh()
	tip.text = tr("move") if OS.has_feature("mobile") else tr("short_move")
	tip_detail.text = tr("hint")

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED and is_inside_tree():
		get_tree().paused = false
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		if is_instance_valid(stick) and stick.is_inside_tree():
			stick.release()
			if is_node_ready():
				save_now()
				if what == NOTIFICATION_APPLICATION_PAUSED:
					get_tree().paused = true

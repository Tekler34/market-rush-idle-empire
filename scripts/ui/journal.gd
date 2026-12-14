class_name MarketJournal
extends ManagementSheet

signal dismissed
signal message(key: String,detail: String)
var store: StoreLedger
var saves: ShopSave
var page := ""
var watchers: Array[Callable] = []
var seen := -1
var image: ImageTexture
var image_path := ""
var page_generation := 0
var last_date := ""

func setup(s: StoreLedger,persistence: ShopSave) -> void:
	store = s
	saves = persistence
	build_shell(func() -> void: dismiss_animated(store.reduced_motion,dismissed.emit))

func _style(label: Label,font_size: int,color: String) -> void:
	label.add_theme_font_size_override("font_size",font_size)
	label.add_theme_color_override("font_color",Color(color))

func _action(b: Button) -> void:
	action_style(b)

func _clear() -> void:
	watchers.clear()
	for c in rows.get_children():
		rows.remove_child(c)
		c.queue_free()

func release_page() -> void:
	_clear()
	clear_tabs()
	pin.texture = null
	page_generation += 1
	image = null
	image_path = ""

func open(tab: String) -> void:
	release_page()
	reduced_motion=store.reduced_motion
	begin_page()
	page = tab
	scroll.scroll_vertical = 0
	seen = -1
	last_date = store.book.day
	var seal: String = {"missions":"sales","badges":"golden","stats":"revenue","cards":"rare","preview":"rare","offline":"offline"}[tab]
	header("gold" if tab=="offline" else "purple","res://assets/art/badges/%s.tres"%seal,tr("j_"+tab),tr("card_totals") % [store.sales,store.stock.size()])
	close.visible = tab != "offline"
	buttons.visible = tab != "offline"
	for key: String in ["missions","badges","stats","cards"]:
		add_tab(tr("j_"+key),key==tab,open.bind(key))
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
	panel.add_theme_stylebox_override("panel",surface("card_cream",13))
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
		art.custom_minimum_size = Vector2(90,96)
		if metal != "":
			var backing := ShopTheme.box(metal,20)
			backing.set_border_width_all(2)
			backing.border_color=Color("#ffedce")
			var mount := PanelContainer.new()
			mount.add_theme_stylebox_override("panel",backing)
			mount.size_flags_vertical=Control.SIZE_SHRINK_CENTER
			line.add_child(mount)
			mount.add_child(art)
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if not art.get_parent(): line.add_child(art)
	var copy := VBoxContainer.new()
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(copy)
	var name_label := Label.new()
	_style(name_label,25,"#315747")
	name_label.add_theme_font_override("font",heavy_font())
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
	b.set_meta("details",copy)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.custom_minimum_size.x = 137
	line.add_child(b)
	return b

func _progress_bar(action: Button) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.custom_minimum_size.y = 15
	bar.add_theme_stylebox_override("fill",ShopTheme.box("#a569c5",7))
	bar.add_theme_stylebox_override("background",ShopTheme.box("#d6c7b4",7))
	(action.get_meta("details") as VBoxContainer).add_child(bar)
	return bar

func _mission(id: String) -> void:
	var row: Array = ShiftBook.MISSIONS[id]
	var art := String(store.catalog.products.bread.icon) if id in ["load","fill","shelf","fifty","basket"] else "res://assets/art/badges/%s.tres"%({"event":"events","expansion":"expansions","tutorial":"sales","daily":"profit","challenge":"rare"}.get(row[0],"sales"))
	var b := _row(tr("m_"+id),tr("one_coin") if row[3] == 1 else tr("coins_reward") % int(row[3]),art)
	var bar := _progress_bar(b)
	bar.max_value = int(row[2])
	var token := store.book.day
	b.pressed.connect(_claim.bind(id,token))
	watchers.append(func() -> void:
		var value := store.book.progress(id)
		_fill(bar,value)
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
		_fill(bar,int(store.book.counts[metric]))
		b.disabled = not store.book.badges.has(id)
		b.text = "%d / %d" % [mini(goal,int(store.book.counts[metric])),goal] if b.disabled else (tr("preview") if store.book.claimed(id) else tr("claim")))

func _claim(id: String,token: String) -> void:
	if store.claim(id,token,saves):
		feedback.text=tr("collected")
		celebrate(store.reduced_motion)
		refresh()
	else:
		message.emit("save_failed","")

func _offline() -> void:
	var data := store.book.pending
	if data.is_empty(): return
	subtitle.text = tr("away_minutes") % maxi(1,int(data.away)/60)
	var reward := PanelContainer.new()
	var gold := surface("header_gold",16).duplicate() as StyleBoxTexture
	gold.content_margin_top = 15
	gold.content_margin_bottom = 19
	reward.add_theme_stylebox_override("panel",gold)
	rows.add_child(reward)
	var stack := VBoxContainer.new()
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	reward.add_child(stack)
	var seal := TextureRect.new()
	illustration(seal)
	seal.texture = load("res://assets/art/badges/offline.tres")
	seal.custom_minimum_size.y = 180
	stack.add_child(seal)
	var result := Label.new()
	label_style(result,37,Color.WHITE)
	result.text = tr("off_net")+"  ·  "+str(int(data.net))
	result.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(result)
	var receipt := GridContainer.new()
	receipt.columns = 2
	receipt.add_theme_constant_override("h_separation",9)
	receipt.add_theme_constant_override("v_separation",9)
	rows.add_child(receipt)
	for key: String in ["customers","items","revenue","costs"]:
		var tile := PanelContainer.new()
		tile.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		tile.custom_minimum_size.y=136
		tile.add_theme_stylebox_override("panel",surface("card_cream",13))
		receipt.add_child(tile)
		var box := VBoxContainer.new()
		box.alignment=BoxContainer.ALIGNMENT_CENTER
		tile.add_child(box)
		for value: String in [tr("off_"+key),str(int(data[key]))]:
			var label := Label.new()
			label_style(label,21 if box.get_child_count()==0 else 30,INK)
			label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			label.text=value
			box.add_child(label)
	var claim_button := Button.new()
	_action(claim_button)
	claim_button.custom_minimum_size.y = 76
	claim_button.text = tr("claim_net") % int(data.net)
	rows.add_child(claim_button)
	claim_button.pressed.connect(func() -> void:
		if store.claim_offline(saves):
			# Keep the touch target in the tree until the release event finishes dispatching.
			call_deferred("emit_signal",&"dismissed")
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
	image = ImageTexture.create_from_image(result)
	var art := TextureRect.new()
	art.texture = image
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
		if image_path == "": image_path = CardExport.save_image(image.get_image())
		if image_path == "": status.text = tr("card_failed")
		elif CardExport.share(image_path): status.text = tr("shared_card")
		else: status.text = tr("saved_card") % image_path)

func _fill(bar: ProgressBar,target: float) -> void:
	var value := clampf(target,0,bar.max_value)
	if float(bar.get_meta("target",-1))==value: return
	bar.set_meta("target",value)
	if bar.has_meta("motion"):
		var old: Tween = bar.get_meta("motion")
		old.kill()
	if store.reduced_motion or is_zero_approx(value):
		bar.value=value
	else:
		var tween := bar.create_tween()
		bar.set_meta("motion",tween)
		tween.tween_property(bar,"value",value,0.18)

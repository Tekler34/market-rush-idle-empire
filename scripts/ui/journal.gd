class_name MarketJournal
extends ManagementSheet

signal dismissed
signal shortcut(destination: String)
signal collected(at: Vector2)
const PATHS := {"tools":"upgrade","shelf":"upgrade","team":"staff","newwing":"wing","branch":"wing","range":"product"}
const MOTIFS := {"receipt":"scan","collect":"coin","tools":"efficiency","team":"crew_medal","shelf":"shelf","ten":"traffic","fifty":"carry","basket":"carry","thousand":"coin","shift":"scan","range":"depot"}
# One set of static surfaces per open page. Content margins replace a separate
# layout node on every card without changing the 14 px inset.
var paper: StyleBoxFlat
var gold_paper: StyleBoxFlat
var metals: Dictionary[String,StyleBoxFlat] = {}
var rails: StyleBox
var ink: StyleBox
var tickets: Dictionary[String,Button] = {}
var payable: Array[String] = []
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
	paper = null
	gold_paper = null
	metals.clear()
	rails = null
	ink = null
	tickets.clear()
	payable.clear()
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
	if tab == "stats":
		header("green",tr("neighbor_title"),tr("stage_%d" % (store.wings - 1)))
	else:
		header("purple",tr("j_"+tab),tr("card_totals") % [store.sales,store.stock.size()])
	close.visible = tab != "offline"
	buttons.visible = tab != "offline"
	if tab in ["report","yesterday"]:
		add_tab(tr("order_today"),tab=="report",open.bind("report"))
		if not store.trade.previous.is_empty():
			add_tab(tr("order_last"),tab=="yesterday",open.bind("yesterday"))
		add_tab(tr("j_stats"),false,open.bind("stats"))
		var report := TradeReport.new()
		rows.add_child(report)
		report.build(subtitle)
		watchers.append(report.sync.bind(store,tab=="yesterday"))
	else:
		for key: String in ["missions","badges","stats","cards"]:
			add_tab(tr("j_"+key),key==tab,open.bind(key))
	match tab:
		"offline": _offline()
		"missions":
			for id: String in ShiftBook.MISSIONS:
				if store.book.reward(id,store.book.day)>0: payable.append(id)
			if not payable.is_empty():
				_heading(tr("mg_rewards"))
				for id in payable: _mission(id)
			for group: String in ["tutorial","daily","main","challenge","expansion","event"]:
				var first := true
				for id: String in ShiftBook.MISSIONS:
					if ShiftBook.MISSIONS[id][0] != group or id in payable: continue
					if first: _heading(tr("group_"+group))
					first = false
					_mission(id)
		"badges":
			for collectable in [true,false]:
				for metric: String in ShiftBook.SERIES:
					for tier in range(3):
						var available := store.book.reward("%s_%d"%[metric,tier],store.book.day)>0
						if collectable==available: _badge(metric,tier)
		"stats":
			var neighbors := NeighborhoodPanel.new()
			rows.add_child(neighbors)
			neighbors.build()
			watchers.append(neighbors.sync.bind(store))
			var links := HBoxContainer.new()
			rows.add_child(links)
			var heading := Label.new()
			letter(heading,25,Color("#ffe291"))
			heading.text = tr("j_stats")
			heading.size_flags_horizontal = SIZE_EXPAND_FILL
			links.add_child(heading)
			var report_link := Button.new()
			_action(report_link)
			report_link.custom_minimum_size.x = 262
			report_link.icon = load(ART+"scan.png")
			report_link.expand_icon = true
			report_link.add_theme_constant_override("icon_max_width",39)
			report_link.text = tr("j_report") + "  ›"
			links.add_child(report_link)
			bind_navigation(report_link,open.bind("report"))
			for key: String in ShiftBook.STAT_KEYS:
				var number := _row(tr("stat_"+key),"","")
				number.disabled = true
				watchers.append(func() -> void: number.text = format_count(key))
		"cards":
			for id: String in ["team","wing","revenue","rare","rush","compare"]:
				var b := _row(MarketStory.title_for(id),"","")
				b.text = tr("preview")
				bind_navigation(b,preview.bind(id))
				watchers.append(func() -> void: b.disabled = not card_available(id))
	refresh()
	reveal_cards()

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
	letter(h,24,Color("#ffe888"))
	h.text = value
	rows.add_child(h)

func _row(name_text: String,body: String,icon: String,metal := "") -> Button:
	var panel := PanelContainer.new()
	if not paper: paper = slab("#fffbf0","#e4c79e",25,6,14)
	panel.add_theme_stylebox_override("panel",paper)
	rows.add_child(panel)
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation",12)
	panel.add_child(line)
	if icon != "":
		var art := TextureRect.new()
		art.texture = load(icon if icon.begins_with("res://") else "res://assets/ui/"+icon+".svg") as Texture2D
		art.custom_minimum_size = Vector2(107,106)
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if metal != "":
			if not metals.has(metal):
				var band := ShopTheme.box(metal,20)
				band.set_border_width_all(2)
				band.border_color = Color("#ffedce")
				metals[metal] = band
			var backing := metals[metal]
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
	copy.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_child(copy)
	var name_label := Label.new()
	letter(name_label,24,INK)
	name_label.add_theme_font_override("font",heavy_font())
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.text = name_text
	copy.add_child(name_label)
	if body != "":
		var detail := Label.new()
		letter(detail,20,SECONDARY,false)
		detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		detail.text = body
		copy.add_child(detail)
	var b := Button.new()
	_action(b)
	b.set_meta("card",panel)
	b.set_meta("details",copy)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.custom_minimum_size.x = 137
	line.add_child(b)
	return b

func _progress_bar(action: Button) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.custom_minimum_size.y = 17
	if not rails:
		meter(bar,"#9c69ef")
		rails = bar.get_theme_stylebox("background")
		ink = bar.get_theme_stylebox("fill")
	else:
		bar.add_theme_stylebox_override("background",rails)
		bar.add_theme_stylebox_override("fill",ink)
	(action.get_meta("details") as VBoxContainer).add_child(bar)
	return bar

func _mission(id: String) -> void:
	var row: Array = ShiftBook.MISSIONS[id]
	var art := ART+String(MOTIFS[id])+".png" if MOTIFS.has(id) else "res://assets/art/badges/%s.tres"%({"event":"events","expansion":"expansions","tutorial":"sales","daily":"profit","challenge":"rare"}.get(row[0],"sales"))
	if id in ["move","load","fill"]: art = store.catalog.products.bread.tray if id=="fill" else store.catalog.products.bread.crate
	if id in ["newwing","branch"]: art = PremiumUI.DISTRICT+"market.webp"
	var b := _row(tr("m_"+id),"",art)
	tickets[id] = b
	# Keep the real reward and progress readable even when the button is a shortcut.
	var meta := HBoxContainer.new()
	(b.get_meta("details") as VBoxContainer).add_child(meta)
	var coin := TextureRect.new()
	illustration(coin)
	coin.texture = load("res://assets/premium/district/coin.webp")
	coin.custom_minimum_size = Vector2(32,32)
	meta.add_child(coin)
	var prize := Label.new()
	letter(prize,22,Color("#935309"))
	prize.autowrap_mode = TextServer.AUTOWRAP_OFF
	prize.text = "+%d"%row[3]
	meta.add_child(prize)
	var count := Label.new()
	letter(count,20,SECONDARY)
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meta.add_child(count)
	var bar := _progress_bar(b)
	bar.max_value = int(row[2])
	var token := store.book.day
	b.pressed.connect(func() -> void:
		if store.book.reward(id,token)>0: _claim(id,token)
		elif PATHS.has(id) and not store.book.claimed(id): shortcut.emit(PATHS[id]))
	watchers.append(func() -> void:
		var value := store.book.progress(id)
		_fill(bar,value)
		var done := store.book.claimed(id)
		var can_claim := store.book.reward(id,token)>0
		var can_visit := PATHS.has(id) and not done and not can_claim
		action_color(b,"market" if can_claim else "team")
		b.disabled = not (can_visit or can_claim)
		count.text = "%d / %d"%[value,row[2]]
		b.text = tr("collected") if done else (tr("claim") if can_claim else (tr("go_mission") if can_visit else ""))
		b.visible = done or can_claim or can_visit
		_highlight(b,can_claim))

func _highlight(b: Button,active: bool) -> void:
	var mount := b.get_meta("card") as PanelContainer
	if mount.get_meta("ready",false)==active: return
	mount.set_meta("ready",active)
	if not gold_paper: gold_paper = slab("#fff3c9","#ffb42e",25,6,14)
	mount.add_theme_stylebox_override("panel",gold_paper if active else paper)

func _badge(metric: String,tier: int) -> void:
	var id := "%s_%d" % [metric,tier]
	var secret := metric in ["chicken","golden"] and not store.book.badges.has(id)
	var goal := int(ShiftBook.SERIES[metric][tier])
	var heading := tr("secret_stamp") if secret else MarketStory.title_for("stamp/"+id)
	var emblem := "res://assets/art/badges/"+metric+".tres"
	if metric in ["units","products"]: emblem = store.catalog.products.milk.icon
	var b := _row(heading,tr("hint_"+metric) if secret else tr("stat_"+metric)+" · "+tr("stamp_goal") % [goal,2+2*tier],"route" if secret else emblem,["#b5794b","#98a7ad","#d9a334"][tier])
	var bar := _progress_bar(b)
	tickets[id] = b
	bar.max_value = goal
	b.pressed.connect(func() -> void:
		if not store.book.claimed(id): _claim(id,store.book.day)
		else: preview("stamp/"+id))
	watchers.append(func() -> void:
		_fill(bar,int(store.book.counts[metric]))
		b.disabled = not store.book.badges.has(id)
		_highlight(b,not b.disabled and not store.book.claimed(id))
		action_color(b,"team" if b.disabled or store.book.claimed(id) else "market")
		b.text = "%d / %d" % [mini(goal,int(store.book.counts[metric])),goal] if b.disabled else (tr("preview") if store.book.claimed(id) else tr("claim")))

func _claim(id: String,token: String) -> void:
	var amount := store.book.reward(id,token)
	if amount<=0: return
	var source := tickets[id]
	var at := source.get_global_rect().get_center()
	if store.claim(id,token,saves):
		collected.emit(at)
		feedback.text = tr("collected")+"    +%d"%amount
		celebrate(store.reduced_motion)
		refresh()
	else:
		message.emit("save_failed","")

func _offline() -> void:
	var data := store.book.pending
	if data.is_empty(): return
	subtitle.text = tr("away_minutes") % maxi(1,int(data.away)/60)
	var reward := PanelContainer.new()
	var gold := slab("#492482","#8b56ca",26,5,12)
	gold.content_margin_top = 15
	gold.content_margin_bottom = 19
	reward.add_theme_stylebox_override("panel",gold)
	rows.add_child(reward)
	var stack := VBoxContainer.new()
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	reward.add_child(stack)
	var seal := TextureRect.new()
	illustration(seal)
	seal.texture = load("res://assets/premium/district/coin.webp")
	seal.custom_minimum_size.y = 196
	stack.add_child(seal)
	var result := Label.new()
	letter(result,37,Color.WHITE)
	shadow(result,Color("#462681"))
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
		tile.custom_minimum_size.y=159
		tile.add_theme_stylebox_override("panel",slab("#fffbf0","#e4c79e",25,6))
		receipt.add_child(tile)
		var box := VBoxContainer.new()
		box.alignment=BoxContainer.ALIGNMENT_CENTER
		tile.add_child(box)
		for value: String in [tr("off_"+key),str(int(data[key]))]:
			var label := Label.new()
			letter(label,22 if box.get_child_count()==0 else 32,SECONDARY if box.get_child_count()==0 else INK)
			label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			label.text=value
			box.add_child(label)
	var claim_button := Button.new()
	_action(claim_button)
	claim_button.custom_minimum_size.y = 92
	claim_button.add_theme_font_size_override("font_size",30)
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
	if page=="report" and buttons.get_child_count()==2 and not store.trade.previous.is_empty():
		open(page)
		return
	if buttons.visible and buttons.get_child_count()==4:
		_reward_tabs()
	for callback in watchers: callback.call()
	if page in ["missions","badges"]:
		var taken := 0
		var available := 0
		for id: String in tickets:
			if store.book.claimed(id): taken += 1
			elif store.book.reward(id,store.book.day)>0: available += 1
		subtitle.text = (tr("one_ready") if available==1 else tr("ready_count") % available) if available>0 else tr("book_count") % [taken,tickets.size()]

func _reward_tabs() -> void:
	var counts := [0,0]
	for id: String in ShiftBook.MISSIONS:
		if store.book.reward(id,store.book.day)>0: counts[0] += 1
	for id: String in store.book.badges:
		if not store.book.claimed(id): counts[1] += 1
	for i in range(2):
		var b := buttons.get_child(i) as Button
		b.text = tr("j_missions" if i==0 else "j_badges")+(" (%d)"%counts[i] if counts[i]>0 else "")
		b.add_theme_font_size_override("font_size",20 if counts[i]>0 else 22)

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
	_style(status,21,"#ffffff")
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

extends "res://tests/management_ui.gd"

func fits(label: Label) -> bool:
	var font := label.get_theme_font("font")
	var px := label.get_theme_font_size("font_size")
	if label.autowrap_mode==TextServer.AUTOWRAP_OFF:
		return font.get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x<=label.size.x
	return label.get_line_count()<=2 and label.get_line_height()*label.get_line_count()<=label.size.y+3

func run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(720,1280)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	var game := preload("res://scenes/main/start.tscn").instantiate()
	game.save_prefix = ""
	var world := game.get_node("ShopView/Store") as ShopWorld
	world.seed_override = 93
	root.add_child(game)
	await layout_frames()
	check(not game.mission_box,"no goal card on title")
	game._enter_shop()
	world.set_physics_process(false)
	var s := world.ledger
	var card: GoalCard = game.mission_box
	s.reduced_motion = true
	for lang in ["en","tr"]:
		s.language = lang
		game._settings_changed()
		await layout_frames()
		check(card.intro and card.caption.text==tr("m_move") and fits(card.caption),"tutorial "+lang)
		check(card.caption.get_rect().end.y<=card.gauge.position.y,"intro progress clearance")
	s.sales = 1
	s.book.skip = true
	s.book.add("sales")
	var guest := world.pool[0]
	guest.enter(false,"regular")
	guest.set_physics_process(false)
	s.book.event = {"id":"friday","left":51,"wing":0}
	s.changed.emit()
	game.ticker.hide()
	var strip: TradeStrip = game.trade_strip
	var funds := s.money
	for lang in ["tr","en"]:
		s.language = lang
		game._settings_changed()
		for display: Vector2i in [Vector2i(720,1280),Vector2i(1080,1920),Vector2i(1080,2400)]:
			root.size = display
			await layout_frames()
			var safe := Rect2(Vector2(6,41),game.size-Vector2(12,73))
			game._fit_safe_area(safe)
			await layout_frames()
			check(card.visible and not card.intro and card.size.y==74 and strip.visible,"compact order")
			check(game.event_button.visible and game.collect.visible,"event and rewards")
			var row := strip.get_global_rect()
			var timer: Rect2 = game.event_button.get_global_rect()
			var parts: Array[Control] = [card.toggle,strip,game.event_button,game.collect]
			for item in parts:
				var box := item.get_global_rect()
				check(safe.encloses(box) and box.size.y>=66,"safe tap "+item.name)
				for peer in parts:
					if item!=peer: check(not box.intersects(peer.get_global_rect()),"no overlap "+item.name)
			game._notice("mission","receipt")
			await layout_frames()
			check(game.ticker.visible and not card.visible and strip.visible and row==strip.get_global_rect(),"order stays during notice")
			check(not row.intersects(game.ticker.get_global_rect()) and timer==game.event_button.get_global_rect(),"timer stable")
			tap(strip)
			check(world.keeper.route.active() and game.stick.finger==-1,"order input during notice")
			world.keeper.route.stop()
			game.ticker.hide()
			tap(card.toggle)
			await layout_frames()
			check(card.open and card.drawer.visible and card.drawer.modulate.a==1.0,"calm drawer")
			check(card.drawer.get_global_rect().position.y>row.end.y and safe.encloses(card.drawer.get_global_rect()),"details below order")
			check(game.signals_layer.header_end>card.position.y+card.drawer.get_rect().end.y,"feedback clearance")
			check(game._dismiss_panel() and not card.open,"back closes details")
			tap(card.toggle)
			card._process(6.2)
			check(not card.open and not card.is_processing(),"timer sleeps")
			tap(card.toggle)
			tap(card.drawer)
			await layout_frames()
			check(game.journal.visible and game.journal.page=="missions" and not card.visible and not strip.visible,"details to missions")
			game._close_office()
			tap(card.toggle)
			game._toggle_camera()
			check(not card.open and not strip.visible,"overview resets details")
			game._toggle_camera()
			check(row==strip.get_global_rect() and strip.visible,"order restored")
		for id: String in ShiftBook.MISSIONS:
			card.fraction.text = "1000 / 1000"
			card.present(id,false,true)
			check(card.caption.text!=("goal_"+id) and fits(card.caption) and fits(card.description),"copy "+id+" "+lang)
			check(card.fraction.get_rect().end.x<=card.size.x and fits(card.fraction),"count "+id)
			game._notice("mission",id)
			check(game.ticker.get_rect().end.y<strip.position.y,"notice height "+id+" "+lang)
			game.ticker.hide()
		for id in ["friday","spree","social","chicken","cart","outage","night","delivery","robot","mystery"]:
			game._message("e_"+id," · "+tr("do_"+id))
			await layout_frames()
			check(game.ticker.get_rect().end.y<strip.position.y,"event "+id+" "+lang)
			game.ticker.hide()
		game._update_mission()
		game._sync_strip()
	check(funds==s.money and not s.book.claimed("receipt"),"viewing does not claim")
	check(await preload("res://tests/fixtures/shop_teardown.gd").release(self,game),"release")
	print("Compact HUD: %d passed, %d failed"%[passed,failed])
	quit(int(failed>0))

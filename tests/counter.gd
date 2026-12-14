extends "res://tests/management_ui.gd"

# Drive the actual shop, using isolated ledgers and Godot's input routing.
func run() -> void:
	for language: String in ["en","tr"]:
		var game := preload("res://scenes/main/shop.tscn").instantiate()
		game.save_prefix = ""
		root.add_child(game)
		var ledger: StoreLedger = game.world.ledger
		var office: MarketOffice = game.office
		var journal: MarketJournal = game.journal
		ledger.language = language
		ledger.reduced_motion = true
		game._settings_changed()
		for resolution: Vector2i in [Vector2i(720,1280),Vector2i(1080,2400)]:
			root.size = resolution
			await layout_frames()
			game._layout()
			check(game.level_label.get_global_rect().end.x<=game.xp_bar.get_global_rect().position.x,"level clear of XP")
			tap(game.navigation[1])
			await layout_frames()
			check(office.visible and office.spread.columns==2 and office.spread.get_child_count()==4,"staff grid")
			check(office.pin.texture and office.pin.texture.get_size()==Vector2(820,200),"on-demand banner")
			check(office.get_global_rect().end.y<=game.dock.get_global_rect().position.y,"safe sheet bottom")
			for action: Button in office.offers:
				var tile: Control = action.get_meta("tile")
				var face: Control = tile.get_child(0).get_child(0)
				var tag := face.get_child(1) as Label
				check(tag.size.y<face.size.y/3 and face.get_rect().size.x>250,"rank tag avoids full height")
				var status := action.get_meta("status") as Label
				check(not status.text.contains("%d") and not status.text.contains("staff_price"),"no raw format placeholders")
				check(tile.get_global_rect().encloses(action.get_global_rect()),"touch action inside")
			tap(game.navigation[1])
			check(not office.visible and not office.pin.texture and game.world.manual_enabled,"same control closes and releases")
		ledger.book.add("sales",10)
		game._refresh()
		var expected := 0
		for id: String in ShiftBook.MISSIONS:
			if ledger.book.reward(id,ledger.book.day)>0: expected += 1
		check(expected==3 and game.collect.visible and game.reward_badge.text=="4","missions and stamps ready")
		tap(game.collect)
		await layout_frames()
		check(journal.page=="missions" and journal.tickets.size()==20,"gift opens missions")
		check(journal.tickets.keys().slice(0,3)==["receipt","ten","shift"],"ready rewards first")
		check(journal.buttons.get_child(0).text.ends_with("(3)") and journal.buttons.get_child(1).text.ends_with("(1)"),"split counts")
		var start := ledger.money
		tap(journal.tickets.shift)
		await layout_frames()
		check(ledger.book.claimed("shift") and ledger.money==start+int(ShiftBook.MISSIONS.shift[3]),"exact reward")
		check(game.flying.get_child_count()==0 and journal.feedback.scale==Vector2.ONE,"no motion")
		journal._claim("shift",ledger.book.day)
		check(ledger.money==start+int(ShiftBook.MISSIONS.shift[3]),"repeat claim ignored")
		journal.tickets.team.pressed.emit()
		await layout_frames()
		check(office.visible and office.tab=="staff" and journal.tickets.is_empty(),"shortcut releases old page")
		game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		check(not office.visible and game.selected_nav==-1,"back returns to floor")
		for id: String in ShiftBook.MISSIONS:
			if ledger.book.reward(id,ledger.book.day)>0: ledger.claim(id,ledger.book.day,null)
		game._refresh()
		check(game.prizes_page=="badges","badges only shortcut")
		ledger.reduced_motion=false
		game.collect.pressed.emit()
		await layout_frames()
		check(journal.page=="badges" and journal.tickets.size()==48,"all stamps")
		journal.tickets.sales_0.pressed.emit()
		check(game.flying.get_child_count()==3,"coin feedback")
		for i in range(54): await process_frame
		check(game.flying.get_child_count()==0 and ledger.book.claimed("sales_0"),"coins freed")
		game._close_office()
		game.queue_free()
		await layout_frames()
	print("Counter: %d passed, %d failed"%[passed,failed])
	quit(int(failed>0))

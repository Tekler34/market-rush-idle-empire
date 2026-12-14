extends "res://tests/management_ui.gd"

func verify_pack() -> void:
	var icons := {}
	var atlas := PlayHud.icon(PlayHud.Motif.GUIDE).atlas
	for i in range(PlayHud.Motif.size()):
		var part := PlayHud.icon(i)
		check(atlas == part.atlas and not icons.has(part.region),"unique shared region %d"%i)
		var used := part.atlas.get_image().get_region(Rect2i(part.region)).get_used_rect()
		check(used.has_area() and Rect2i(1,1,118,118).encloses(used),"artwork padding %d"%i)
		icons[part.region] = true
	for family: String in PremiumUI.NAV_KEYS:
		for state: String in ["normal","pressed","disabled"]:
			var id := family+"_"+state
			var image := (load(PremiumUI.ROOT+"buttons/"+id+".png") as Texture2D).get_image()
			var strip := PremiumUI.skin("buttons/"+id,39).texture.get_image()
			check(strip.get_width()==84 and strip.get_height()==150,"strip "+id)
			var restored := image.duplicate() as Image
			restored.fill(Color.TRANSPARENT)
			restored.blit_rect(strip,Rect2i(0,0,42,150),Vector2i.ZERO)
			restored.blit_rect(strip,Rect2i(42,0,42,150),Vector2i(278,0))
			for x in range(42,278):
				restored.blit_rect(strip,Rect2i(41,0,1,150),Vector2i(x,0))
			check(restored.get_data()==image.get_data(),"lossless "+id)
	const Compare = preload("res://tests/memory.gd")
	for name: String in ["fixtures/chicken","fixtures/cart","people/millionaire","people/influencer","people/robot","people/mischief","badges/sales","badges/profit"]:
		var source := load("res://assets/art/"+name+".tres") as AtlasTexture
		var cell := load("res://assets/premium/hud/"+name.get_file()+".png") as Texture2D
		check(Compare.same_art(source.atlas.get_image().get_region(Rect2i(source.region)),cell.get_image()),"event "+name)

func run() -> void:
	for language: String in ["en","tr"]:
		var game := preload("res://scenes/main/shop.tscn").instantiate()
		game.save_prefix = ""
		root.add_child(game)
		var view := game.get_node("ShopView") as SubViewport
		var s: StoreLedger = game.world.ledger
		s.language = language
		s.reduced_motion = true
		game._settings_changed()
		for resolution: Vector2i in [Vector2i(720,1280),Vector2i(1080,2400)]:
			root.size = resolution
			await layout_frames()
			game._layout()
			await layout_frames()
			check(game.stars.size()==5 and game.last_rating==s.book.stars(),"reputation")
			check(game.mission.get_line_count()<=2 and game.mission.get_rect().end.y<=game.bar.position.y,"goal fits")
			for b: Button in [game.next_action,game.collect,game.camera_button,game.event_button]:
				check(b.icon_alignment == HORIZONTAL_ALIGNMENT_LEFT and b.get_combined_minimum_size().x <= b.size.x,"separate icon and label")
			check(not game.activity.get_global_rect().intersects(game.camera_button.get_global_rect()),"button gap")
			var first: ShopFixture = game.world.fixtures[0]
			check(first.marker.visible and not first.is_processing(),"stationary guidance")
			tap(game.camera_button)
			await layout_frames()
			check(game.world.room.overview and game.wing_picker.visible and not game.activity.visible and not first.marker.visible,"map")
			tap(game.camera_button)
			await layout_frames()
			check(not game.world.room.overview and game.activity.visible and first.marker.visible,"follow")
			var target := view.size
			game.notification(NOTIFICATION_APPLICATION_PAUSED)
			check(paused and view.size==Vector2i(2,2) and view.render_target_update_mode==SubViewport.UPDATE_DISABLED,"suspended surface")
			game.notification(NOTIFICATION_APPLICATION_RESUMED)
			check(not paused and view.size==target and view.render_target_update_mode==SubViewport.UPDATE_ALWAYS,"restore exact size")
			tap(game.navigation[1])
			await layout_frames()
			game.notification(NOTIFICATION_APPLICATION_PAUSED)
			game.notification(NOTIFICATION_APPLICATION_RESUMED)
			check(game.office.visible and view.size==target and view.render_target_update_mode==SubViewport.UPDATE_ONCE,"resume frozen backdrop")
			game._close_office()
		TranslationServer.set_locale("tr" if language=="en" else "en")
		game._refresh()
		await layout_frames()
		var matched := false
		for bay: MarketFacadeBay in game.world.room.district.bays:
			if bay.dept==0: matched = bay.sign_text==TranslationServer.translate("dept_0")
		check(matched,"live department sign")
		check(game.camera_button.text==TranslationServer.translate("hud_map") and game.next_action.text==TranslationServer.translate("go_collect"),"live translations")
		check(game.mission_title.text==TranslationServer.translate("hud_goal") and game.stats_labels[0].text==TranslationServer.translate("trolley"),"live counters")
		game._settings_changed()
		for id: String in ShiftEvents.DATA:
			s.book.event = {"id":id,"left":10,"wing":0}
			game._refresh()
			check(game.event_button.visible and game.event_button.icon!=null and game.event_button.text=="10s",id+" countdown")
			check(not ResourceLoader.has_cached("res://assets/art/fixtures.webp") and not ResourceLoader.has_cached("res://assets/art/people.webp"),id+" deferred sheets")
		s.book.event.clear()
		game._refresh()
		check(not game.event_button.visible and game.event_button.icon==null,"event released")
		game.queue_free()
		await layout_frames()
	verify_pack()
	print("Play HUD: %d passed, %d failed"%[passed,failed])
	quit(int(failed>0))

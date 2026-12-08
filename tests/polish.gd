extends SceneTree

var passed := 0
var failed := 0

func check(ok: bool,message: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error(message)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var s := StoreLedger.new()
	var save := ShopSave.new("user://qa-studio-%d" % OS.get_process_id())
	s.money = 1400
	s.sales = 125
	s.xp = 125
	s.units_sold = 170
	s.buy("staff","cashier",0)
	s.buy("staff","stocker",0)
	s.stock.bread = 8
	s.last_active_utc = int(Time.get_unix_time_from_system())-3600
	s.prepare_offline(int(Time.get_unix_time_from_system()),null)
	var old := save.snapshot(s)
	old.erase("style")
	old.version = 3
	var body := JSON.stringify(old)
	var path := save.base+".0"
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify({"generation":1,"body":body,"digest":("1|"+body).sha256_text()}))
	file.close()
	var restored := StoreLedger.new()
	check(save.restore(restored),"migrate the v3 envelope")
	check(restored.money == s.money and restored.staff == s.staff and restored.sales == s.sales,"trade state preserved")
	check(int(restored.book.pending.get("net",-1)) == int(s.book.pending.get("net",-2)) and not restored.book.pending.is_empty(),"offline receipt survives migration")
	check(not restored.style.select("outfit","director",restored),"locked outfit")
	restored.book.add("units",2500)
	check(restored.style.select("theme","garden",restored),"stamp unlock")
	check(restored.style.select("outfit","baker",restored),"outfit selection")
	check(not restored.style.select("outfit","missing",restored),"unknown costume rejected")
	restored.style.values.master = 50
	restored.style.values.effects = 30
	restored.style.values.music = 0
	restored.style.values.quality = "low"
	restored.book.haptics = false
	restored.reduced_motion = true
	check(save.save(restored),"write studio preferences")
	var next := StoreLedger.new()
	check(save.restore(next),"reopen studio save")
	check(next.style.values == restored.style.values,"cosmetics and audio roundtrip")
	check(is_equal_approx(next.style.gain("effects"),0.15) and next.style.gain("music")==0,"independent mixer gains")
	check(next.reduced_motion and not next.book.haptics,"accessibility preferences")
	var bad := next.style.values.duplicate()
	bad.master = -1
	check(not MarketPresentation.valid(bad),"malformed volume")
	for group: String in ["people","fixtures","outfits","goods","badges","poses","decor"]:
		for name in DirAccess.get_files_at("res://assets/art/"+group):
			if name.ends_with(".tres"):
				var tex := load("res://assets/art/%s/%s" % [group,name]) as AtlasTexture
				check(tex != null and tex.atlas != null and tex.get_width() >= 128,name)
	for lang: String in ["en","tr"]:
		TranslationServer.set_locale(lang)
		for key: String in ["wardrobe","front_play","front_continue","nav_tools","nav_team","master","effects","theme","outfit","decor","confirm_offer"]:
			check(TranslationServer.translate(key) != key,lang+"/"+key)
	var main := preload("res://scenes/main/start.tscn").instantiate()
	main.save_prefix = ""
	root.add_child(main)
	await process_frame
	check(main.front.visible and not main.sheet.visible,"boot at storefront")
	main._front_settings()
	check(main.office.visible and main.office.tab=="settings","settings at boot")
	main._close_office()
	check(main.front.visible and main.at_front,"return to storefront")
	main._enter_shop()
	check(main.sheet.visible and not main.front.visible,"play enters tutorial")
	main._visit_tab(2)
	check(main.office.tab=="upgrade" and main.office.visible,"bottom navigation")
	main.office.open("customize")
	check(main.office.rows.get_child_count()==16,"all themes outfits and decor choices")
	main._close_office()
	var avatar: ShopAvatar = main.world.keeper.avatar
	# Exercise the original stride renderer still used by customers and optional outfits.
	avatar.apply_pack(null)
	avatar.animate(0.016,Vector2(100,0))
	check(avatar.pose=="walk","walking transition")
	check(avatar.portrait.region_enabled,"gait atlas selected")
	avatar.animate(0.12,Vector2(0,-180))
	check(avatar.variant=="back" and avatar.portrait.region_rect.size==Vector2(128,128),"aligned rear gait")
	avatar.gesture("celebrate",0.5)
	avatar.animate(0.016,Vector2.ZERO)
	check(avatar.pose=="celebrate","celebrate transition")
	avatar.calm = true
	avatar.animate(0.016,Vector2.ZERO)
	check(is_zero_approx(avatar.portrait.rotation) and is_zero_approx(avatar.portrait.position.y),"reduced motion pose")
	main.world.ledger.style.values.quality = "low"
	main._refresh()
	check(Engine.max_fps==30,"low quality cap")
	main.queue_free()
	await process_frame
	for suffix: String in [".0",".1"]: DirAccess.remove_absolute(save.base+suffix)
	print("Studio: %d passed, %d failed" % [passed,failed])
	quit(int(failed>0))

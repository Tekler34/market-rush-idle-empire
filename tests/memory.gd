extends SceneTree

var passed := 0
var failures := 0
var tiles := 0
var old_pixels := 0
var new_pixels := 0

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failures += 1
		if failures <= 12: printerr("FAIL "+label)

func _initialize() -> void:
	run.call_deferred()

# Transparent RGB padding can differ across image codecs. Every visible RGBA sample must match.
static func same_art(a: Image, b: Image) -> bool:
	if a.get_size() != b.get_size(): return false
	a.convert(Image.FORMAT_RGBA8)
	b.convert(Image.FORMAT_RGBA8)
	if a.get_data() == b.get_data(): return true
	for y in range(a.get_height()):
		for x in range(a.get_width()):
			var c := a.get_pixel(x,y)
			var d := b.get_pixel(x,y)
			if c != d and (c.a != 0 or d.a != 0): return false
	return true

func verify_cast() -> void:
	var wardrobe := ShopAvatar.WARDROBE
	for id: String in wardrobe.look_paths:
		if id == "outfits/classic": continue
		var name: String = wardrobe.look_paths[id].get_file().get_basename()
		var path := ("customers/%s.webp" if CustomerTypes.DATA.has(name) else "characters/%s.png") % name
		var source := (load("res://assets/premium/"+path) as Texture2D).get_image()
		var movie := wardrobe.lookup(id).frames
		var seen := {}
		var packed: Image
		for clip in movie.get_animation_names():
			for i in range(movie.get_frame_count(clip)):
				var tile := movie.get_frame_texture(clip,i) as AtlasTexture
				if seen.has(tile): continue
				seen[tile] = true
				if not packed:
					packed = tile.atlas.get_image()
					old_pixels += source.get_width()*source.get_height()
					new_pixels += packed.get_width()*packed.get_height()
				var original: Rect2i = tile.get_meta("source_rect")
				var copy := Image.create(original.size.x,original.size.y,false,Image.FORMAT_RGBA8)
				copy.blit_rect(packed,Rect2i(tile.region),Vector2i(tile.margin.position))
				check(tile.get_size() == Vector2(original.size) and tile.filter_clip,id+" pivot canvas")
				check(same_art(source.get_region(original),copy),id+" original pixels "+str(original))
				tiles += 1
	check(tiles == 373,"all unique cast cells")
	check(new_pixels < old_pixels*0.65,"transparent padding removed")
	print("Cast ",tiles," original_texels=",old_pixels," packed_texels=",new_pixels)
	var strip := (load("res://assets/art/stride.webp") as Texture2D).get_image()
	var avatar := ShopAvatar.new()
	root.add_child(avatar)
	avatar.setup(0)
	for id: String in MarketPresentation.OUTFITS:
		if id=="classic": continue
		avatar.dress(id,"outfits")
		avatar.animate(0.1,Vector2(150,0))
		var n := wardrobe.stride_order.find("outfits/"+id)
		var rect := Rect2i((n%4)*512,floori(n/4.0)*128,512,128)
		check(same_art(strip.get_region(rect),avatar.gait_sheet.get_image()),id+" stride strip")
		avatar.release_spares()
		check(avatar.portrait.texture == avatar.gait_sheet,id+" visible stride retained")
	avatar.free()
	var decor := (load("res://assets/art/decor.webp") as Texture2D).get_image()
	for key: String in ["herbs","citrus","festival","marquee","receipt","switch"]:
		var n: int = {"herbs":0,"citrus":1,"festival":2,"marquee":3,"receipt":10,"switch":9}[key]
		var tex := load("res://assets/art/decor/"+key+".tres") as AtlasTexture
		var rect := Rect2i(n%4*224,floori(n/4.0)*224,224,224)
		check(same_art(decor.get_region(rect),tex.atlas.get_image().get_region(Rect2i(tex.region))),key+" cell")

func run() -> void:
	var game := preload("res://scenes/main/start.tscn").instantiate()
	check(game.get_node("ShopView").size == Vector2i(2,2),"no temporary store render target before entering the tree")
	game.save_prefix = ""
	var world := game.get_node("ShopView/Store") as ShopWorld
	world.seed_override = 17
	root.add_child(game)
	await process_frame
	check(world.fixtures.is_empty() and world.pool.is_empty() and world.built_wings==0,"no floor at title")
	check(game.get_node("ShopView").size==Vector2i(2,2),"hidden target is idle")
	check(not ResourceLoader.has_cached("res://assets/premium/packed/player.png"),"actor deferred")
	check(not ResourceLoader.has_cached("res://assets/art/fixtures.webp"),"event atlas deferred")
	game._toggle_language()
	game._enter_shop()
	check(world.built_wings==1 and world.fixtures.size()==5,"floor opened")
	check(game.get_node("ShopView").size.x>=720 and game.front.poster.texture==null,"restore full viewport")
	var customer := world.pool[0]
	customer.enter(false,"vip")
	game.notification(NOTIFICATION_OS_MEMORY_WARNING)
	check(customer.avatar.pack!=null and world.keeper.avatar.pack!=null,"protect active actors")
	world.ledger.abandon(customer.ticket_id)
	customer.deactivate()
	for i in range(8): customer.trim_idle_costume()
	check(customer.avatar.pack==null and customer.avatar.animated.sprite_frames==null,"return dormant costume")
	customer.enter(false,"vip")
	check(customer.avatar.pack!=null and customer.avatar.animated.sprite_frames!=null,"same costume rebound")
	world.ledger.abandon(customer.ticket_id)
	customer.deactivate()
	game._open_office("staff")
	game.notification(NOTIFICATION_OS_MEMORY_WARNING)
	check(customer.avatar.pack==null and game.office.rows.get_child_count()>0,"drop spares under pressure")
	game._close_office()
	for cycle in range(2):
		game._open_journal("badges")
		await process_frame
		check(not ManagementSheet.action_surfaces.is_empty() and game.journal.rows.get_child_count() > 0,"live cards regain shared surfaces")
		check(ResourceLoader.has_cached(ManagementSheet.ART+"tab_selected.png"),"active tab artwork is loaded")
		game._close_office()
		await process_frame
		await process_frame
		check(ManagementSheet.action_surfaces.is_empty(),"closed journal releases action skin variants")
		check(not ResourceLoader.has_cached(ManagementSheet.ART+"tab_selected.png"),"closed tab art returns to the loader")
		check(not ResourceLoader.has_cached(ManagementSheet.ART+"action_green.png"),"closed action art returns to the loader")
	for id: String in ["chicken","cart","delivery","outage","robot"]:
		world.ledger.book.event = {"id":id,"left":5,"wing":0}
		world.event_art.update_moment(world.ledger,Vector2.ZERO,0)
		check(world.event_art.visible and (world.event_art.artwork!=null or world.event_art.assistant_avatar!=null),id+" live")
		world.ledger.book.event.clear()
		world.event_art.update_moment(world.ledger,Vector2.ZERO,0)
		check(not world.event_art.visible and world.event_art.artwork==null and world.event_art.assistant_avatar==null,id+" cleared")
	game.queue_free()
	await process_frame
	await process_frame
	verify_cast()
	print("Memory: %d checks, %d failures" % [passed+failures,failures])
	quit(int(failures>0))

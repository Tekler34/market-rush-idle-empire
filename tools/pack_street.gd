extends SceneTree
## Development-only. Pass the optional original transparent car sheet after --.
const ROOT := "res://assets/premium/district/"
const CELL := Vector2i(96,128)

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.has("--hud"):
		_icons.call_deferred(args[-1])
		return
	if not args.is_empty():
		var original := Image.load_from_file(args[0])
		original.convert(Image.FORMAT_RGBA8)
		var half := original.get_size()/2
		var traffic := Image.create(384,384,false,Image.FORMAT_RGBA8)
		for i in 4:
			var grid := Vector2i(i%2,i/2)
			var tile := original.get_region(Rect2i(grid*half,half))
			for y in tile.get_height():
				for x in tile.get_width():
					if tile.get_pixel(x,y).a < 0.07: tile.set_pixel(x,y,Color.TRANSPARENT)
			tile = tile.get_region(tile.get_used_rect())
			tile.fix_alpha_edges()
			var scale := 186.0/maxi(tile.get_width(),tile.get_height())
			tile.resize(roundi(scale*tile.get_width()),roundi(scale*tile.get_height()),Image.INTERPOLATE_LANCZOS)
			traffic.blit_rect(tile,Rect2i(Vector2i.ZERO,tile.get_size()),grid*192+(Vector2i(192,192)-tile.get_size())/2)
		traffic.fix_alpha_edges()
		assert(traffic.save_png(ROOT+"traffic.png")==OK)
	# Preserve original pixels and 128 px anchors. Only two directions per path.
	bake_walk("regular","front_right","back_left")
	bake_walk("bargain","back_right","front_left")
	quit()

func bake_walk(person: String,forward: String,reverse: String) -> void:
	var sheet := Image.create(CELL.x*4,CELL.y*2,false,Image.FORMAT_RGBA8)
	var frames := ShopAvatar.WARDROBE.lookup("people/"+person).frames
	for row in 2:
		var heading := forward if row==0 else reverse
		for col in 4:
			var clip := ("idle_" if col==0 else "walk_")+heading
			var sprite := frames.get_frame_texture(clip,maxi(0,col-1)) as AtlasTexture
			var dst := Vector2i(sprite.margin.position)-Vector2i(16,0)
			assert(Rect2i(Vector2i.ZERO,CELL).encloses(Rect2i(dst,Vector2i(sprite.region.size))))
			sheet.blit_rect(sprite.atlas.get_image(),Rect2i(sprite.region),Vector2i(col,row)*CELL+dst)
	assert(sheet.save_png(ROOT+"walk_"+person+".png")==OK)


func _icons(skies: String) -> void:
	# Bake only the two universal symbols at the actual game font size and weight.
	var viewport := SubViewport.new()
	viewport.size = Vector2i(96,48)
	viewport.transparent_bg = true
	viewport.disable_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	for i in 2:
		var mark := Label.new()
		mark.add_theme_font_override("font",ManagementSheet.heavy_font())
		mark.add_theme_font_size_override("font_size",38)
		mark.add_theme_color_override("font_color",Color.WHITE)
		mark.add_theme_constant_override("outline_size",5)
		mark.add_theme_color_override("font_outline_color",Color("#163571"))
		mark.text = "+" if i==0 else "−"
		mark.size = Vector2(48,78)
		mark.position = Vector2(48*i,-15)
		mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		viewport.add_child(mark)
	await process_frame
	await RenderingServer.frame_post_draw
	var stamp := viewport.get_texture().get_image()
	assert(stamp.get_used_rect().has_area())
	stamp.fix_alpha_edges()
	assert(stamp.save_png("res://assets/premium/hud/zoom.png")==OK)
	if skies!="--hud":
		var source := Image.load_from_file(skies)
		source.convert(Image.FORMAT_RGBA8)
		var page := Image.create(144,144,false,Image.FORMAT_RGBA8)
		var half := source.get_size()/2
		for i in 4:
			var cell := Vector2i(i%2,i/2)
			var tile := source.get_region(Rect2i(cell*half,half))
			for y in tile.get_height():
				for x in tile.get_width():
					if tile.get_pixel(x,y).a < 0.06: tile.set_pixel(x,y,Color.TRANSPARENT)
			tile = tile.get_region(tile.get_used_rect())
			tile.fix_alpha_edges()
			var ratio := 68.0/maxi(tile.get_width(),tile.get_height())
			tile.resize(roundi(tile.get_width()*ratio),roundi(tile.get_height()*ratio),Image.INTERPOLATE_LANCZOS)
			page.blit_rect(tile,Rect2i(Vector2i.ZERO,tile.get_size()),cell*72+(Vector2i(72,72)-tile.get_size())/2)
		page.fix_alpha_edges()
		assert(page.save_png("res://assets/premium/hud/daylight.png")==OK)
	quit()

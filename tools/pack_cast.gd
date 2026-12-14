extends SceneTree
## Editor-side lossless packing. Source sheets stay in Git for pixel verification.
const TARGET := "res://assets/premium/packed/"

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(TARGET))
	if "--accessories" in OS.get_cmdline_user_args():
		pack_accessories()
		quit()
		return
	for kind in ["characters","customers"]:
		var folder := "res://assets/premium/%s/" % kind
		for file in DirAccess.get_files_at(folder):
			if file.get_extension() not in ["webp","png"]: continue
			var name := file.get_basename()
			var look := "res://resources/characters/" + ("customers/" if kind=="customers" else "") + name + ".tres"
			pack_sheet(folder+file, look, TARGET+name+".png")
	pack_accessories()
	quit()

func pack_accessories() -> void:
	# Keep the original 224 px ornament cells and 128 px stride frames, including transparent padding.
	var decor := (load("res://assets/art/decor.webp") as Texture2D).get_image()
	var motifs := ["herbs","citrus","festival","marquee","receipt","switch"]
	for i in range(6):
		var cell := [0,1,2,3,10,9][i] as int
		var rect := Rect2i((cell%4)*224,floori(cell/4.0)*224,224,224)
		var err := decor.get_region(rect).save_png(TARGET+"decor_"+motifs[i]+".png")
		assert(err==OK)
	var strides := (load("res://assets/art/stride.webp") as Texture2D).get_image()
	var order := (load("res://resources/characters/cast.tres") as CharacterWardrobe).stride_order
	for id: String in MarketPresentation.OUTFITS:
		if id == "classic": continue
		var row := order.find("outfits/"+id)
		assert(row >= 0)
		var start := Vector2i((row%4)*512,floori(row/4.0)*128)
		var strip := strides.get_region(Rect2i(start,Vector2i(512,128)))
		assert(strip.save_png(TARGET+"stride_"+id+".png")==OK)

func pack_sheet(path: String, look: String, out: String) -> void:
	var tex := load(path) as Texture2D
	var source := tex.get_image()
	source.convert(Image.FORMAT_RGBA8)
	var data := FileAccess.get_file_as_string(look).replace("\r\n","\n").replace(path,out)
	var regex := RegEx.create_from_string("region = Rect2[(]([0-9]+), ([0-9]+), ([0-9]+), ([0-9]+)[)](?:\\nmargin = Rect2[(][^\\n]+\\nmetadata/source_rect = Rect2i[(]([0-9]+), ([0-9]+), ([0-9]+), ([0-9]+)[)])?")
	var matches := regex.search_all(data)
	assert(not matches.is_empty())
	var frames: Array[Rect2i] = []
	var crop: Array[Rect2i] = []
	var tile_data: Array[PackedByteArray] = []
	var slots: Array[int] = []
	var indices: Array[int] = []
	for i in range(matches.size()):
		var m := matches[i]
		var start := 5 if m.get_string(5) != "" else 1
		var frame := Rect2i(int(m.get_string(start)),int(m.get_string(start+1)),int(m.get_string(start+2)),int(m.get_string(start+3)))
		assert(Rect2i(Vector2i.ZERO,source.get_size()).encloses(frame))
		var visible := source.get_region(frame).get_used_rect()
		assert(visible.has_area())
		# Retain two transparent edge pixels around each pose for the same linear filtering.
		var content := visible.grow(2).intersection(Rect2i(Vector2i.ZERO,frame.size))
		frames.append(frame)
		crop.append(content)
		# Index identical poses once while retaining every frame, timing and pivot.
		var data_bytes := source.get_region(Rect2i(content.position+frame.position,content.size)).get_data()
		var slot := tile_data.find(data_bytes)
		if slot < 0 or crop[indices[slot]].size != content.size:
			slot = indices.size()
			indices.append(i)
			tile_data.append(data_bytes)
		slots.append(slot)
	var area := 2147483647
	var width := 0
	var height := 0
	var destinations: Array[Vector2i] = []
	for columns in range(1,indices.size()+1):
		var row := 0
		var cursor := Vector2i.ZERO
		var span := 0
		var places: Array[Vector2i] = []
		for j in indices.size():
			if j%columns==0:
				cursor = Vector2i(0,cursor.y+row)
				row = 0
			places.append(cursor)
			var size := crop[indices[j]].size
			cursor.x += size.x
			span = maxi(span,cursor.x)
			row = maxi(row,size.y)
		var depth := cursor.y+row
		if maxi(span,depth)<=1024 and span*depth<area:
			width = span
			height = depth
			area = width*height
			destinations = places
	assert(not destinations.is_empty())
	var packed := Image.create(width,height,false,Image.FORMAT_RGBA8)
	for i in range(matches.size()-1,-1,-1):
		var rect := crop[i]
		var original := frames[i]
		var src := Rect2i(rect.position+original.position,rect.size)
		packed.blit_rect(source,src,destinations[slots[i]])
		var lines := "region = Rect2%s\nmargin = Rect2%s\nmetadata/source_rect = Rect2i%s" % [
			fields(Rect2i(destinations[slots[i]],rect.size)),fields(Rect2i(rect.position,original.size-rect.size)),fields(original)]
		data = data.left(matches[i].get_start())+lines+data.substr(matches[i].get_end())
	assert(packed.save_png(out)==OK)
	var writer := FileAccess.open(look,FileAccess.WRITE)
	writer.store_string(data)
	writer.close()
	print(path.get_file()," frames=",frames.size()," size=",packed.get_size())

func fields(rect: Rect2i) -> String:
	return "(%d, %d, %d, %d)" % [rect.position.x,rect.position.y,rect.size.x,rect.size.y]

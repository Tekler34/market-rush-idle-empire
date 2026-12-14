extends SceneTree
## Optional external source after -- is the original transparent reaction sheet.
const STREET := "res://assets/premium/environment/"
const LAYOUT := {
	"plaster":Vector2i(2,2), "timber":Vector2i(88,2), "blue_car":Vector2i(202,2),
	"interior_wall":Vector2i(2,28), "shutter":Vector2i(360,2), "letterboard":Vector2i(2,141),
	"delivery_truck":Vector2i(2,213), "canvas":Vector2i(2,437), "gallery":Vector2i(242,213),
	"yellow_car":Vector2i(242,325), "clerestory":Vector2i(236,464), "stone":Vector2i(391,325)
}

func _initialize() -> void:
	if not OS.get_cmdline_user_args().is_empty():
		symbols(OS.get_cmdline_user_args()[0])
	pack_district()
	quit()

func symbols(path: String) -> void:
	var source := Image.load_from_file(path)
	assert(source.get_size()==Vector2i(1254,1254))
	source.convert(Image.FORMAT_RGBA8)
	var page := Image.create(216,216,false,Image.FORMAT_RGBA8)
	for i in range(9):
		var row := floori(i/3.0)
		var edges := [0,413,814 if row==1 else 835,1254]
		var top := [0,417,844,1254]
		var rect := Rect2i(edges[i%3],top[row],edges[i%3+1]-edges[i%3],top[row+1]-top[row])
		var frame := source.get_region(rect)
		for y in frame.get_height():
			for x in frame.get_width():
				if frame.get_pixel(x,y).a < 0.08: frame.set_pixel(x,y,Color.TRANSPARENT)
		frame = frame.get_region(frame.get_used_rect())
		frame.fix_alpha_edges()
		var ratio := 68.0/maxi(frame.get_width(),frame.get_height())
		frame.resize(roundi(frame.get_width()*ratio),roundi(frame.get_height()*ratio),Image.INTERPOLATE_LANCZOS)
		page.blit_rect(frame,Rect2i(Vector2i.ZERO,frame.get_size()),Vector2i(i%3,row)*72+(Vector2i(72,72)-frame.get_size())/2)
	page.fix_alpha_edges()
	var err := page.save_png("res://assets/premium/hud/reactions.png")
	assert(err==OK)

func pack_district() -> void:
	var source := Image.new()
	var err := source.load_png_from_buffer(FileAccess.get_file_as_bytes(STREET+"district.png"))
	assert(err==OK)
	var page := Image.create(427,502,false,source.get_format())
	var regions: Array[Rect2i] = []
	var edits := {}
	for key: String in LAYOUT:
		var path := STREET+key+".tres"
		var original := Rect2i((load(path) as AtlasTexture).region)
		var cell := Rect2i(LAYOUT[key],original.size)
		assert(Rect2i(Vector2i.ZERO,page.get_size()).encloses(cell.grow(2)))
		for previous in regions: assert(not previous.grow(2).intersects(cell.grow(2)))
		regions.append(cell)
		page.blit_rect(source,original,cell.position)
		assert(page.get_region(cell).get_data()==source.get_region(original).get_data())
		var data := FileAccess.get_file_as_string(path)
		var line := "region = Rect2(%d, %d, %d, %d)" % [cell.position.x,cell.position.y,cell.size.x,cell.size.y]
		edits[path] = RegEx.create_from_string("region = Rect2[(][^)]+[)]").sub(data,line)
	err = page.save_png(STREET+"district.png")
	assert(err==OK)
	for path: String in edits:
		var file := FileAccess.open(path,FileAccess.WRITE)
		file.store_string(edits[path])
		file.close()

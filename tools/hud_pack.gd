extends SceneTree
## Run in the editor checkout. Optional argument after -- is the original square icon sheet.
const ART := "res://assets/premium/"
const OUTPUT := ART+"hud/"

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
	for family: String in ["market","team","upgrade","missions"]:
		for state: String in ["normal","pressed","disabled"]:
			pack_button(family+"_"+state+".png")
	# Event art is infrequent. Decode exactly one sprite per event in the game.
	for name: String in ["fixtures/chicken","fixtures/cart","people/millionaire","people/influencer","people/robot","people/mischief","badges/sales","badges/profit"]:
		var part := load("res://assets/art/"+name+".tres") as AtlasTexture
		var texels := part.atlas.get_image().get_region(Rect2i(part.region))
		var err := texels.save_png(OUTPUT+name.get_file()+".png")
		assert(err==OK)
	if OS.get_cmdline_user_args().size()>0:
		pack_icons(OS.get_cmdline_user_args()[0])
	quit()

func pack_button(filename: String) -> void:
	var source := Image.new()
	var error := source.load_png_from_buffer(FileAccess.get_file_as_bytes(ART+"ui/buttons/"+filename))
	assert(error==OK)
	assert(source.get_size()==Vector2i(320,150))
	# Each 39px end and its three sampling neighbours stay unchanged.
	var strip := source.get_region(Rect2i(0,0,84,150))
	strip.blit_rect(source,Rect2i(278,0,42,150),Vector2i(42,0))
	for x in range(39,281):
		assert(source.get_region(Rect2i(x,0,1,150)).get_data()==source.get_region(Rect2i(39,0,1,150)).get_data())
	var err := strip.save_png(OUTPUT+filename)
	assert(err==OK)

func pack_icons(path: String) -> void:
	var source := Image.load_from_file(path)
	assert(source.get_size()==Vector2i(1254,1254))
	var packed := Image.create(360,360,false,Image.FORMAT_RGBA8)
	var x_edges := [0,393,840,1254]
	var y_edges := [0,426,835,1254]
	for i in range(9):
		var x := i%3
		var y := floori(i/3.0)
		var cell := source.get_region(Rect2i(x_edges[x],y_edges[y],x_edges[x+1]-x_edges[x],y_edges[y+1]-y_edges[y]))
		cell = cell.get_region(cell.get_used_rect())
		cell.fix_alpha_edges()
		var ratio := 114.0/maxi(cell.get_width(),cell.get_height())
		cell.resize(roundi(cell.get_width()*ratio),roundi(cell.get_height()*ratio),Image.INTERPOLATE_LANCZOS)
		packed.blit_rect(cell,Rect2i(Vector2i.ZERO,cell.get_size()),Vector2i(x,y)*120+(Vector2i(120,120)-cell.get_size())/2)
	packed.fix_alpha_edges()
	var err := packed.save_png(OUTPUT+"symbols.png")
	assert(err==OK)

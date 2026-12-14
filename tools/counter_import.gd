extends SceneTree
# --script res://tools/counter_import.gd -- <original 1254 square art sheet>
# Pack independent regions to avoid loading three invisible banners on phones.
func _initialize() -> void:
	var source := Image.load_from_file(OS.get_cmdline_user_args()[0])
	assert(source and source.get_size()==Vector2i(1254,1254))
	var folder := "res://assets/premium/counter/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	var ids := ["crew","workshop","store","prizes"]
	var inks := ["#08458e","#9d3b0e","#006652","#462089"]
	for i in range(4):
		var strip := source.get_region(Rect2i(2,4+i*313,1250,304))
		strip.convert(Image.FORMAT_RGBA8)
		strip.resize(820,200,Image.INTERPOLATE_LANCZOS)
		var ink := Color(inks[i])
		for x in range(820):
			var fade := 1.0-smoothstep(270.0,575.0,float(x))
			for y in range(200):
				var pixel := strip.get_pixel(x,y).lerp(ink,fade*lerpf(0.76,0.96,y/200.0))
				var corner := Vector2(maxi(0,33-mini(x,819-x)),maxi(0,33-mini(y,199-y)))
				pixel.a = 1.0-smoothstep(32.0,33.5,corner.length())
				strip.set_pixel(x,y,pixel)
		var err := strip.save_webp(folder+ids[i]+".webp",false,0.94)
		assert(err == OK)
	quit()

extends SceneTree

# Slice the original 1254 px illustrated district sheet. Only the small transparent
# runtime cutouts ship. The source lives outside the export tree.
func _initialize() -> void:
	var source := Image.load_from_file(OS.get_environment("MR_DISTRICT_SOURCE"))
	if source == null or source.get_size() != Vector2i(1254,1254):
		quit(1)
		return
	var cells := ["market","team","upgrade","missions","coin","bicycle","cherry","terrace","flowers"]
	var columns := [0,420,831,1254]
	var rows := [0,396,816,1254]
	var out := "res://assets/premium/district/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	for i in range(cells.size()):
		var x := i % 3
		var y := floori(i/3.0)
		var part := source.get_region(Rect2i(columns[x],rows[y],columns[x+1]-columns[x],rows[y+1]-rows[y]))
		part.convert(Image.FORMAT_RGBA8)
		# The generated sheet has a translucent matte across the gutters.
		for j in range(part.get_height()):
			for k in range(part.get_width()):
				var pixel := part.get_pixel(k,j)
				pixel.a = smoothstep(0.58,0.83,pixel.a)
				part.set_pixel(k,j,pixel)
		part = part.get_region(part.get_used_rect())
		part.fix_alpha_edges()
		var extent := 192 if i < 5 else 248
		var ratio := float(extent)/maxi(part.get_width(),part.get_height())
		part.resize(roundi(part.get_width()*ratio),roundi(part.get_height()*ratio),Image.INTERPOLATE_LANCZOS)
		if part.save_webp(out+cells[i]+".webp",false,0.93) != OK:
			quit(1)
			return
		print(cells[i]," ",part.get_size())
	quit()

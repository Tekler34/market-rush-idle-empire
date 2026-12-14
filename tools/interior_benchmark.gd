extends SceneTree

## Start in a new engine process. The first pass may still hit the operating system file cache.
## Time the synchronous loader only. References stay live throughout the reuse pass.
func _initialize() -> void:
	var groups := {
		"fixtures": "res://assets/premium/interior/",
		"management": "res://assets/premium/management/",
		"opening_cast": "res://resources/characters/"
	}
	for group: String in groups:
		var folder: String = groups[group]
		var paths := PackedStringArray()
		if group == "opening_cast":
			paths.append(folder + "player.tres")
			paths.append(folder + "customers/regular.tres")
		else:
			for entry in DirAccess.get_files_at(folder):
				if entry.get_extension() in ["webp", "png"]:
					paths.append(folder + entry)
		if paths.is_empty() or not measure(group, paths):
			quit(1)
			return
	quit()

func measure(group: String, paths: PackedStringArray) -> bool:
	var held: Array[Resource] = []
	for pass_name: String in ["first", "reuse"]:
		var start := Time.get_ticks_usec()
		for path in paths:
			var item := load(path)
			if item == null:
				push_error("Missing benchmark resource " + path)
				return false
			held.append(item)
		var elapsed := Time.get_ticks_usec() - start
		print("%s %s resources=%d time_us=%d" % [group, pass_name, paths.size(), elapsed])
	return true

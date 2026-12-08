class_name CardExport
extends RefCounted

static func save_image(img: Image) -> String:
	if not img or img.is_empty(): return ""
	var directory := "user://cards" if OS.has_feature("mobile") else OS.get_system_dir(OS.SYSTEM_DIR_PICTURES).path_join("Market Rush")
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		directory = "user://cards"
		if DirAccess.make_dir_recursive_absolute(directory) != OK: return ""
	var name := "MarketRush-%d-%d.png" % [int(Time.get_unix_time_from_system()),Time.get_ticks_msec()]
	var path := directory.path_join(name)
	return ProjectSettings.globalize_path(path) if img.save_png(path) == OK else ""

# Android 10+ uses a content URI with a temporary, read-only share grant.
static func share(path: String) -> bool:
	if not Engine.has_singleton("AndroidRuntime") or not Engine.has_singleton("JavaClassWrapper"):
		if Engine.has_singleton("MarketShare"):
			return bool(Engine.get_singleton("MarketShare").call("share_png",path))
		return false
	var bridge = Engine.get_singleton("JavaClassWrapper")
	var runtime = Engine.get_singleton("AndroidRuntime")
	if int(bridge.wrap("android.os.Build$VERSION").SDK_INT) < 29: return false
	var activity = runtime.getActivity()
	var resolver = activity.getContentResolver()
	var values_type = bridge.wrap("android.content.ContentValues")
	var values = values_type.ContentValues()
	values.put("_display_name",path.get_file())
	values.put("mime_type","image/png")
	values.put("relative_path","Pictures/Market Rush")
	var media = bridge.wrap("android.provider.MediaStore$Images$Media")
	var uri = resolver.insert(media.getContentUri("external_primary"),values)
	if uri == null: return false
	var stream = resolver.openOutputStream(uri)
	if stream == null:
		resolver.delete(uri,null,null)
		return false
	var file_class = bridge.wrap("java.io.File")
	var file = file_class.File(path)
	var copied = bridge.wrap("java.nio.file.Files").copy(file.toPath(),stream)
	stream.close()
	if copied == null or int(copied) <= 0:
		resolver.delete(uri,null,null)
		return false
	var intent_type = bridge.wrap("android.content.Intent")
	var intent = intent_type.Intent()
	intent.setAction("android.intent.action.SEND")
	intent.setType("image/png")
	intent.putExtra("android.intent.extra.STREAM",uri)
	intent.setClipData(bridge.wrap("android.content.ClipData").newRawUri("Market Rush",uri))
	intent.addFlags(1)
	activity.startActivity(intent_type.createChooser(intent,"Market Rush"))
	return true

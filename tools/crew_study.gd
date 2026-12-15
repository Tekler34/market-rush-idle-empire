extends SceneTree
## Pose inspection only. The gameplay capture uses the real shop scene.
const CAST := ["keeper","cashier","stocker","warehouse","manager","robot"]
const ACTIONS := ["idle","walk","pickup","fill","scan","celebrate"]
var folder := OS.get_environment("MARKET_CAPTURE_DIR")
var cast: Array[ShopAvatar] = []

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	assert(not folder.is_empty() and DisplayServer.get_name() != "headless")
	DirAccess.make_dir_recursive_absolute(folder)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(1080,1430)
	RenderingServer.set_default_clear_color(Color("#bbdedc"))
	var profiles := "--profile" in OS.get_cmdline_user_args()
	for row in ACTIONS.size():
		for i in CAST.size():
			var a := ShopAvatar.new()
			root.add_child(a)
			a.position = Vector2(90+i*180,224+row*236)
			a.scale = Vector2.ONE * 2.38
			a.setup(i,CAST[i])
			a.gesture(ACTIONS[row],0.5)
			cast.append(a)
	for frame in range(1,33):
		for i in cast.size():
			var a := cast[i]
			a.rig.blink_in = 0.18 if i<6 else 2.0
			if i<6 and frame>=14 and frame<=20: a.rig.blink_in = 0.0
			if profiles:
				if frame == 1: a.rig.phase = (i / 6) * TAU/6.0
				a.animate(1.0/60.0,PremiumRoom.VIEW.basis_xform_inv(Vector2.LEFT*130))
			else:
				a.animate(1.0/60.0,PremiumRoom.VIEW.basis_xform_inv(Vector2.DOWN*132) if i>=6 and i<12 else Vector2.ZERO)
		await RenderingServer.frame_post_draw
		if frame in [1,10,17,25]:
			var name := "side" if profiles else "poses"
			assert(root.get_texture().get_image().save_png(folder.path_join("%s_%02d.png"%[name,frame])) == OK)
	quit()

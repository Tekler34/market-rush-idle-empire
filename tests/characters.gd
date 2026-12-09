extends SceneTree

var passed := 0
var failed := 0

func check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL ",label)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	for role: String in ["keeper","cashier","stocker","warehouse","manager","robot"]:
		var actor := ShopAvatar.new()
		root.add_child(actor)
		actor.setup(0 if role=="keeper" else 1,role)
		if role=="keeper": actor.dress("classic","outfits")
		var look := actor.pack
		check(look!=null and actor.animated.visible,role+" look loaded")
		if not look:
			actor.free()
			continue
		check(look.feet_pivot==Vector2(0.5,0.94) and look.source_height==224.0,role+" pivot and scale")
		for name in look.frames.get_animation_names():
			for i in range(look.frames.get_frame_count(name)):
				var tile := look.frames.get_frame_texture(name,i) as AtlasTexture
				check(tile!=null and tile.atlas!=null and tile.get_size()==Vector2(256,256),role+"/"+name)
		for direction: Vector2 in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN,Vector2(1,-1)]:
			var motion := PremiumRoom.VIEW.basis_xform_inv(direction*160)
			actor.animate(0.016,motion)
			var expected: String = {Vector2.LEFT:"walk_left",Vector2.RIGHT:"walk_right",Vector2.UP:"walk_back",Vector2.DOWN:"idle_front",Vector2(1,-1):"walk_back_right"}[direction]
			check(actor.animated.animation==expected,role+" projected direction "+expected)
			check(actor.animated.offset.is_equal_approx(-Vector2(256,256)*look.feet_pivot),role+" anchored frame")
		actor.animate(0.016,PremiumRoom.VIEW.basis_xform_inv(Vector2.LEFT*160))
		actor.animated.set_frame_and_progress(1,0.35)
		actor.animate(0.016,PremiumRoom.VIEW.basis_xform_inv(Vector2.UP*160))
		check(actor.animated.frame==1 and is_equal_approx(actor.animated.frame_progress,0.35),role+" preserves stride")
		var goods: Array[String] = ["bread","milk"]
		actor.display_goods(goods)
		actor.animate(0.016,PremiumRoom.VIEW.basis_xform_inv(Vector2.UP*160))
		check(actor.animated.animation=="walk_back" and actor.parcel_sprites[1].get_index()<actor.animated.get_index(),role+" real cargo behind")
		actor.animate(0.016,Vector2.ZERO)
		check(actor.animated.animation=="idle_front" and actor.parcel_sprites[0].visible and actor.parcel_sprites[0].get_index()>actor.animated.get_index(),role+" stationary real cargo")
		for action: String in ["scan","fill"]:
			actor.gesture(action)
			actor.animate(0.016,Vector2.ZERO,true)
			check(actor.pose==action and actor.animated.visible,role+" working "+action)
		actor.calm = true
		actor.animate(0.016,Vector2.ZERO,true)
		check(not actor.animated.is_playing() and actor.animated.frame==0 and is_zero_approx(actor.animated.rotation),role+" reduced motion")
		actor.calm = false
		actor.animate(0.016,Vector2.ZERO,true)
		check(actor.animated.is_playing(),role+" resumes")
		actor.display_goods([])
		check(not actor.parcel_sprites[0].visible,role+" release")
		if role=="keeper":
			actor.dress("baker","outfits")
			check(actor.pack==null and actor.portrait.visible,"earned outfit preserved")
		actor.free()
	var buyer := ShopAvatar.new()
	root.add_child(buyer)
	buyer.setup(1,"vip")
	buyer.apply_pack(null)
	check(buyer.pack==null and buyer.portrait.visible,"legacy customer comparison renderer")
	buyer.free()
	print("Characters: ",passed," passed, ",failed," failed")
	quit(int(failed>0))

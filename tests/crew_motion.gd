extends SceneTree
## Uses the actual cast, transforms, frame resolver and projected movement.
var passed := 0
var failed := 0

func check(ok: bool, message: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		printerr("FAIL ",message)

func _initialize() -> void:
	run.call_deferred()

func exercise(role: String) -> void:
	var actor := ShopAvatar.new()
	root.add_child(actor)
	actor.setup(0 if role == "keeper" else 1,role)
	var rig := actor.rig
	check(rig != null, role+" joint model")
	if not rig:
		actor.free()
		return
	var dt := 1.0/60.0
	var fwd := PremiumRoom.VIEW.basis_xform_inv(Vector2.DOWN*148)
	var side := PremiumRoom.VIEW.basis_xform_inv(Vector2.RIGHT*148)
	var rear := PremiumRoom.VIEW.basis_xform_inv(Vector2.UP*148)
	var tile := actor.pack.frames.get_frame_texture("idle_front",0) as AtlasTexture
	actor.animate(dt,Vector2.ZERO)
	check(rig.body.texture == tile.atlas and rig.profile == null,role+" no extra sheet or premature profile")
	check(rig.front.position == tile.margin.position - tile.get_size()*actor.pack.feet_pivot,role+" source pivot")
	var foot := rig.right_foot.position
	var chest := rig.body.position
	for i in 31: actor.animate(dt,Vector2.ZERO)
	check(rig.visible and rig.body.position != chest and rig.right_foot.position == foot,role+" planted breath")
	rig.blink_in = 0.01
	actor.animate(dt,Vector2.ZERO)
	check(rig.lids.is_visible_in_tree(),role+" blink")
	for i in 12: actor.animate(dt,Vector2.ZERO)
	check(not rig.lids.visible,role+" eyes open")
	var raised := Vector2.ZERO
	for i in 60:
		actor.animate(dt,fwd)
		raised.x = maxf(raised.x,foot.y-rig.left_foot.position.y)
		raised.y = maxf(raised.y,foot.y-rig.right_foot.position.y)
	check(raised.x>5 and raised.y>5 and rig.front.visible,role+" alternates both feet")
	actor.animate(dt,side)
	check(rig.profile.visible and not rig.front.visible and rig.profile.scale.x<0,role+" right profile")
	var profile := rig.profile
	actor.animate(dt,-side)
	check(rig.profile == profile and rig.profile.scale.x>0 and rig.near_leg.rotation != rig.far_leg.rotation,role+" left profile reuses joints")
	actor.animate(dt,rear)
	check(not rig.visible and actor.animated.self_modulate.a == 1.0 and actor.animated.animation == "walk_back",role+" authored rear walk")
	actor.display_goods(["bread"])
	actor.gesture("pickup")
	actor.animate(dt,-side)
	check(actor.animated.animation == "walk_left" and actor.parcel_sprites[0].visible,role+" no frozen pickup while travelling")
	for i in 10: actor.animate(dt,Vector2.ZERO)
	check(rig.bend>0.6 and rig.body.position.y>rig.waist.y,role+" reaches down")
	actor.display_goods([])
	actor.gesture("fill")
	for i in 12: actor.animate(dt,Vector2.ZERO)
	check(rig.left_arm.rotation > 0.65,role+" shelf reach toward projected rack")
	for i in 18:
		actor.gesture("scan",0.18)
		actor.animate(dt,Vector2.ZERO)
	check(rig.beat > 0.28 and rig.left_arm.rotation > 0.0,role+" sustained sweep")
	if role == "keeper" or role == "cashier":
		check(rig.scanner.is_visible_in_tree() and rig.scanner.get_parent() == rig.left_hand,role+" scanner stays in grip")
		actor.gesture("thanks",0.38)
		for i in 10: actor.animate(dt,Vector2.ZERO)
		check(rig.bend>0.4 and not rig.scanner.visible and rig.right_hand.rotation>0.6,role+" receipt nod clears scanner")
	actor.gesture("celebrate",0.65)
	for i in 16: actor.animate(dt,Vector2.ZERO)
	check(rig.lift>0.7 and actor.shadow_width<1.0 and actor.position == Vector2.ZERO,role+" grounded celebration")
	actor.calm = true
	actor.animate(dt,side)
	check(not rig.visible and actor.animated.frame==0 and not actor.animated.is_playing() and actor.shadow_width==1.0,role+" reduced motion")
	actor.calm = false
	actor.gesture_time = 0.0
	actor.animate(dt,side)
	check(rig.profile.is_visible_in_tree() and actor.animated.is_playing(),role+" restored")
	actor.dress("baker","outfits")
	check(not is_instance_valid(rig) and actor.portrait.visible,role+" no hidden rig after outfit change")
	actor.free()

func run() -> void:
	for role: String in ["keeper","cashier","stocker","warehouse","manager","robot"]:
		exercise(role)
	var guest := ShopAvatar.new()
	root.add_child(guest)
	guest.setup(2,"regular")
	var owner := ShopAvatar.new()
	root.add_child(owner)
	owner.setup(0)
	check(guest.contact == owner.contact and guest.contact.get_size()==Vector2(64,32), "one soft contact texture for all actors")
	owner.free()
	for id: String in CustomerTypes.DATA:
		guest.dress(id)
		guest.gesture("celebrate")
		guest.animate(0.02,PremiumRoom.VIEW.basis_xform_inv(Vector2.RIGHT*130))
		check(guest.rig == null and guest.animated.animation == "walk_right",id+" pooled walk after payment")
	guest.free()
	print("Crew motion: %d passed, %d failed" % [passed,failed])
	quit(int(failed>0))

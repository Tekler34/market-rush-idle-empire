class_name ShopAvatar
extends Node2D

var portrait: Sprite2D
var parcel_sprites: Array[Sprite2D] = []
var basket: CarryBasket
var shown: Array[String] = []
var icons: Dictionary[String, Texture2D] = {}
var costume := ""
var variant := ""
var poses: Dictionary[String,Texture2D] = {}
var pose := "idle"
var appearance: Texture2D
var gait_sheet: Texture2D
var gait_row := 0
var outfit_strip := ""
var last_tile := -1
const WARDROBE: CharacterWardrobe = preload("res://resources/characters/cast.tres")
var pack: MarketCharacterLook
var animated: AnimatedSprite2D
var rig: CrewMotion
var shadow_width := 1.0
var contact: Texture2D
var striding := false
var external_state := ""
var external_direction := "front"
var last_calm := false
const DIRECTIONS := ["front","back","side","rear"]
var gesture_time := 0.0
var gesture_name := ""
var steps := 0.0
var facing := 1.0
var is_keeper := false
var calm := false
var carrying := false

func setup(index: int, uniform := "", wait_for_dress := false) -> void:
	contact = load("res://resources/characters/contact.tres")
	portrait = Sprite2D.new()
	is_keeper = index == 0
	portrait.offset.y = -105
	add_child(portrait)
	if not wait_for_dress: dress(uniform if uniform != "" else ("keeper" if is_keeper else "regular"))
	portrait.scale = Vector2.ONE * 0.40

func release_spares(inactive := false) -> void:
	icons.clear()
	if inactive: display_goods([])
	poses.clear()
	for parcel in parcel_sprites:
		if inactive or not parcel.visible: parcel.texture = null
	if portrait and portrait.texture != gait_sheet: gait_sheet = null
	if not inactive or not portrait: return
	# Pool the nodes, but let an unused personality's texture leave the resource cache.
	costume = ""
	pack = null
	appearance = null
	gait_sheet = null
	portrait.texture = null
	if animated and animated.sprite_frames:
		animated.stop()
		animated.sprite_frames = null

func dress(id: String, group := "people") -> void:
	var path := "res://assets/art/%s/%s.tres" % [group,id]
	if path != costume:
		variant = ""
		gait_sheet = null
		costume = path
		appearance = null
		portrait.region_enabled = false
		portrait.texture = appearance
		last_tile = -1
		gait_row = maxi(0, WARDROBE.stride_order.find(group+"/"+id))
		outfit_strip = id if group=="outfits" and id!="classic" and MarketPresentation.OUTFITS.has(id) else ""
		apply_pack(WARDROBE.lookup(group+"/"+id))

func apply_pack(look: MarketCharacterLook) -> void:
	if look and pack == look and rig: return
	if rig:
		rig.free()
		rig = null
		animated.self_modulate = Color.WHITE
		_set_shadow(1.0)
	striding = false
	pack = look if look and look.frames and look.clip("idle","front") != &"" else null
	portrait.visible = pack == null
	if animated: animated.visible = pack != null
	if not pack:
		# Load the legacy portrait atlas only when using an outfit without a motion pack.
		if not appearance and not costume.is_empty():
			appearance = load(costume) as Texture2D
			portrait.texture = appearance
		if animated:
			animated.stop()
			animated.sprite_frames = null
		return
	gait_sheet = null
	if not animated:
		animated = AnimatedSprite2D.new()
		add_child(animated)
		move_child(animated,0)
		animated.centered = false
		animated.frame_changed.connect(_align_pack)
	animated.sprite_frames = pack.frames
	animated.scale = Vector2.ONE*89.6/(pack.source_height*pack.texture_density)
	var role := pack.resource_path.get_file().get_basename()
	if not pack.eight_directions and CrewMotion.LANDMARKS.has(role):
		rig = CrewMotion.new()
		animated.add_child(rig)
		rig.build(role,pack)
		rig.hide()
	external_state = ""
	_play_pack("idle","front")

func _align_pack() -> void:
	if not pack or not pack.frames.has_animation(animated.animation): return
	if animated.frame >= pack.frames.get_frame_count(animated.animation): return
	var texture := pack.frames.get_frame_texture(animated.animation,animated.frame)
	if texture: animated.offset = -texture.get_size()*pack.feet_pivot

func _play_pack(action: String, direction: String) -> void:
	if external_state == action and external_direction == direction and last_calm == calm: return
	var keep_stride := striding and action in ["walk","run","carry"] and animated.is_playing()
	striding = action in ["walk","run","carry"]
	var old_frame := animated.frame
	var old_progress := animated.frame_progress
	external_state = action
	external_direction = direction
	last_calm = calm
	var clip_name := pack.clip(action,direction)
	if clip_name == &"": return
	animated.play(clip_name)
	if keep_stride and not calm:
		animated.set_frame_and_progress(old_frame % pack.frames.get_frame_count(clip_name),old_progress)
	if calm:
		animated.pause()
		animated.frame = 0
	_align_pack()

func gesture(action: String, duration := 0.4) -> void:
	# Two consecutive restocks can commit inside the same work pose.
	if action == "fill" and rig and rig.task == action: rig.beat = 0.0
	gesture_name = action
	gesture_time = duration

func display_goods(goods: Array[String]) -> void:
	if shown == goods: return
	shown.assign(goods)
	carrying = not goods.is_empty()
	if not basket:
		basket = CarryBasket.new()
		add_child(basket)
		basket.build(parcel_sprites)
	while parcel_sprites.size() < goods.size():
		var parcel := Sprite2D.new()
		add_child(parcel)
		parcel_sprites.append(parcel)
	for i in range(parcel_sprites.size()):
		var parcel := parcel_sprites[i]
		parcel.visible = i < goods.size()
		if parcel.visible:
			var id := goods[i]
			if not icons.has(id): icons[id] = load("res://assets/premium/products/carry/%s.png" % id) as Texture2D
			parcel.texture = icons[id]
		else:
			parcel.texture = null
	basket.arrange(goods.size(),basket.behind)
	_update_parcels(0.0,basket.behind)

func unit_diameter(item: Sprite2D) -> float:
	var projected := PremiumRoom.VIEW.basis_xform(item.global_transform.x)
	return maxf(item.texture.get_width(),item.texture.get_height())*projected.length()

func receive_from(source: Vector2, first: int) -> void:
	if not basket or calm: return
	basket.collect(source,maxi(0,first))
	_update_parcels(0.0,basket.behind)

func animate(delta: float, movement: Vector2, working := false, job_pose := "work") -> void:
	var speed := movement.length()
	gesture_time = maxf(0,gesture_time-delta)
	pose = job_pose if working else "idle"
	if speed > 3: pose = "carry" if carrying else ("run" if speed > 240 else "walk")
	if gesture_time > 0: pose = gesture_name
	if absf(movement.x) > 3: facing = signf(movement.x)
	if pack:
		var travel := PremiumRoom.VIEW.basis_xform(movement)
		var direction := external_direction
		if speed > 3:
			if absf(travel.x) > 3: facing = signf(travel.x)
			if pack.eight_directions:
				direction = pack.projected_heading(travel,external_direction)
			elif striding and travel.y > 0 and absf(absf(travel.x)-travel.y) < travel.length()*0.075:
				# A sign change must still turn an actor standing on the seam.
				if external_direction != "front":
					direction = "left" if travel.x < 0 else "right"
			elif travel.x > 0 and travel.y < -travel.x*0.55 and travel.y > -travel.x*1.8 and pack.frames.has_animation("walk_back_right"):
				direction = "back_right"
			elif absf(travel.x) > absf(travel.y):
				direction = "right" if travel.x > 0 else "left"
			else:
				direction = "back" if travel.y < 0 else "front"
		if speed <= 3 and not working and gesture_time <= 0:
			# A stationary carrier keeps a neutral front grip under the real inventory.
			direction = "front" if carrying and not pack.eight_directions else direction
		# Picking up an item or finishing a sale must not freeze the legs
		# while the actor is already walking away.
		var travel_pose := "carry" if carrying else ("run" if speed > 240 else "walk")
		_play_pack(travel_pose if speed > 3 else pose,direction)
		if speed > 3 and not calm:
			animated.speed_scale = clampf(speed/175.0,0.65,1.75)
		else:
			animated.speed_scale = 1.0
	if is_keeper and not pack and costume.ends_with("/classic.tres"):
		var frame := "front"
		if speed > 3:
			frame = "back" if movement.y < -absf(movement.x) else ("rear" if movement.y < -15 else ("side" if absf(movement.x)>absf(movement.y) else "front"))
		if pose in ["pickup","fill","scan","celebrate"]: frame = pose
		if pose == "catch": frame = "pickup"
		if variant != frame:
			if not poses.has(frame): poses[frame] = load("res://assets/art/poses/%s.tres" % frame) as Texture2D
			appearance = poses[frame]
			variant = frame
	portrait.flip_h = facing < 0
	var moving := speed > 3
	steps = fmod(steps+delta*(speed*0.051 if moving else (9.0 if working else 1.9)),TAU)
	if pack:
		var pulse := 0.0 if calm else sin(steps)
		var in_task := pose in ["scan","fill","work","pickup"]
		var jointed := rig != null and not calm and (not moving or not external_direction.begins_with("back"))
		if jointed and pose == "work" and rig.has_tool_pose: jointed = false
		if rig:
			if rig.visible != jointed:
				rig.visible = jointed
				animated.self_modulate.a = 0.0 if jointed else 1.0
			if jointed: rig.advance(delta,speed,pose,facing,carrying,external_direction)
			_set_shadow(rig.shadow_scale if jointed else 1.0)
		animated.rotation = (0.042*pulse + 0.045) * facing if in_task and not moving and not calm and not jointed else 0.0
		animated.position.y = -absf(pulse)*1.8 if moving and not calm and not jointed and not pack.eight_directions else 0.0
		_update_parcels(delta,not jointed and external_direction.begins_with("back"))
		return
	var gait := moving and not calm and gesture_time <= 0
	var base_scale := 0.40
	if gait:
		var row := 0 if not outfit_strip.is_empty() else gait_row
		if is_keeper and costume.ends_with("/classic.tres"): row = 24+maxi(0,DIRECTIONS.find(variant))
		var tile := row*4+floori(steps*4/TAU)%4
		if tile != last_tile:
			if not gait_sheet:
				var path := "res://assets/art/stride.webp" if outfit_strip.is_empty() else "res://assets/premium/packed/stride_%s.png" % outfit_strip
				gait_sheet = load(path) as Texture2D
			portrait.texture = gait_sheet
			portrait.region_enabled = true
			portrait.region_rect = Rect2((tile%16)*128,(tile/16)*128,128,128)
			portrait.region_filter_clip_enabled = true
			last_tile = tile
		portrait.offset.y = -60
		base_scale *= 224.0/128.0
	else:
		last_tile = -1
		portrait.region_enabled = false
		portrait.texture = appearance
		portrait.offset.y = -105
	var beat := 0.0 if calm else sin(steps)
	var lift := absf(beat)*(3.8 if moving else 0.7)
	var lean := beat*(0.043 if moving else 0.009)
	if pose in ["scan","fill","pickup","work","browse"]:
		lean += 0.065*beat
	elif pose == "impatient":
		lean += beat*0.09
	elif pose == "disappointed":
		lean -= 0.10 if not calm else 0.0
	elif pose in ["celebrate","catch","rare"]:
		lift += 8.0*absf(beat)
	portrait.position.y = -lift
	portrait.rotation = lean*facing
	portrait.scale = Vector2(base_scale+lift*0.0009,base_scale-lift*0.0006)
	_update_parcels(delta,movement.y < -absf(movement.x))

func _update_parcels(delta: float, behind: bool) -> void:
	if not carrying: return
	var grip := Vector2(16.0*facing,-23.0)
	var tilt := 0.0
	if pack:
		if rig and rig.visible:
			grip = animated.transform * rig.grip()
			tilt = rig.body.rotation*0.45 if rig.front.visible else rig.profile_top.rotation*facing
		else:
			# The authored rear, shopper and paused frames have no separate joints.
			grip.x = facing * (21.0 if behind or pack.eight_directions else 9.0)
			grip.y += animated.position.y
	elif portrait:
		grip.y += portrait.position.y
		tilt = portrait.rotation
	basket.follow(delta,grip,tilt,behind,calm)

func _set_shadow(width: float) -> void:
	var next := snappedf(width,0.05)
	if not is_equal_approx(next,shadow_width):
		shadow_width = next
		queue_redraw()

func _draw() -> void:
	# A single shared radial texture avoids tessellating soft rings per actor.
	if contact:
		var radius := Vector2(25,8.5)*shadow_width
		draw_texture_rect(contact,Rect2(Vector2(0,1)-radius,radius*2.0),false)
	if not is_keeper: return
	draw_set_transform(Vector2(0,1),0,Vector2(1,0.34))
	draw_arc(Vector2.ZERO,28,0,TAU,36,Color("#287959"),3,true)

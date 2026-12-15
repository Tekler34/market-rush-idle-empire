class_name CrewMotion
extends Node2D
## Cutout joints for the six crew sheets. Coordinates are local to the first
## region of idle_front, before the pack's transparent margins and foot pivot.
## Shoulder seam L/R, hand seam L/R, neckline, cuff, wrist end, hem, crotch,
## left and right eye centres, eye radius. These are not gameplay coordinates.
const LANDMARKS := {
	"player":    [43,80,34,84,111,139,177,179,61,Vector2(53,78),Vector2(83,77),8],
	"cashier":   [45,82,39,87,115,144,187,189,65,Vector2(57,82),Vector2(87,81),8],
	"stocker":   [43,81,36,85,110,139,177,179,63,Vector2(55,76),Vector2(85,74),8],
	"warehouse": [42,85,36,88,112,137,170,167,62,Vector2(55,72),Vector2(86,71),7],
	"manager":   [37,80,35,83,101,144,171,165,58,Vector2(53,67),Vector2(84,65),6],
	"robot":     [42,92,37,97,119,155,184,175,65,Vector2(52,68),Vector2(90,67),10],
}
# Boot outlines omit the floor shadow baked into the source.
const BOOTS := {
	"player": Vector3(31,89,217), "stocker": Vector3(31,90,216),
	"cashier": Vector3(35,93,225), "warehouse": Vector3(29,94,217),
	"manager": Vector3(28,88,217), "robot": Vector3(30,103,217)
}
# Profile hip, split under the arm, heel and toe landmarks in walk_left.
const PROFILE := {
	"player":    [78,159,81,185,29,61,217],
	"cashier":   [53,166,55,185,10,43,214],
	"stocker":   [79,163,81,185,26,62,216],
	"warehouse": [80,158,83,182,24,61,214],
	"manager":   [55,156,58,182,8,44,213],
	"robot":     [60,161,60,183,8,44,213],
}

class Eyelids extends Node2D:
	var art: Texture2D
	var eyes: Array[Vector2]
	var radius: int
	var robot: bool
	var origin: Vector2

	func _draw() -> void:
		for eye in eyes:
			var half := Vector2(radius, radius + 2)
			# Two narrow strips of cheek follow the lid, leaving the brows clear.
			var skin := Rect2(origin+eye+Vector2(-radius*0.5,half.y),Vector2(radius,2))
			draw_texture_rect_region(art,Rect2(eye-half+Vector2(0,2),half*2-Vector2(0,4)),skin)
			draw_texture_rect_region(art,Rect2(eye-half+Vector2(2,0),half*2-Vector2(4,0)),skin)
			var ink := Color("#62efff") if robot else Color("#44201a")
			draw_polyline(PackedVector2Array([eye+Vector2(-radius+1,0),eye+Vector2(0,2),eye+Vector2(radius-1,0)]),ink,3.0,true)

var body: Polygon2D
var left_arm: Polygon2D
var right_arm: Polygon2D
var left_hand: Polygon2D
var right_hand: Polygon2D
var left_foot: Polygon2D
var right_foot: Polygon2D
var lids: Eyelids
var waist: Vector2
var phase := 0.0
var breath := 0.0
var blink_in := 2.0
var beat := 0.0
var task := ""
var bend := 0.0
var reach := 0.0
var lift := 0.0
var step_length := 0.0
var focus := 1.0
var shadow_scale := 1.0
var shoulder_origins: Vector2
var has_tool_pose := false
var scanner: Sprite2D
var role_id: String
var front: Node2D
var profile: Node2D
var near_leg: Polygon2D
var far_leg: Polygon2D
var profile_top: Polygon2D
var hips: Vector2
var side_tile: AtlasTexture
var palm: Vector2

# Vertices and UVs are built once. Only local joint transforms change at run time.
static func _piece(parent: Node2D, tile: AtlasTexture, pivot: Vector2, points: PackedVector2Array) -> Polygon2D:
	var piece := Polygon2D.new()
	piece.texture = tile.atlas
	piece.texture_repeat = CanvasItem.TEXTURE_REPEAT_DISABLED
	piece.uv = Transform2D(0.0, tile.region.position) * points
	piece.polygon = Transform2D(0.0, -pivot) * points
	piece.position = pivot
	parent.add_child(piece)
	return piece

func build(role: String, look: MarketCharacterLook) -> void:
	role_id = role
	var tile := look.frames.get_frame_texture("idle_front",0) as AtlasTexture
	side_tile = look.frames.get_frame_texture("walk_left",0) as AtlasTexture
	var mark: Array = LANDMARKS[role]
	var w := tile.region.size.x - 0.5
	var l: float = mark[0]
	var r: float = mark[1]
	var a: float = mark[2]
	var b: float = mark[3]
	var neck: float = mark[4]
	var cuff: float = mark[5]
	var tip: float = mark[6]
	palm = Vector2(0,tip-cuff-11)
	var hem: float = mark[7]
	var mid: float = mark[8]
	var boot: Vector3 = BOOTS[role]
	has_tool_pose = role in ["manager","robot"]
	front = Node2D.new()
	add_child(front)
	front.position = tile.margin.position - tile.get_size() * look.feet_pivot
	waist = Vector2(mid,hem-7)
	breath = fposmod(mid*1.37 + neck,TAU)
	blink_in = 1.2 + breath*0.52
	left_foot = _piece(front,tile,Vector2(mid-13,hem),[
		Vector2(a+2,hem-6),Vector2(mid,hem-6),Vector2(mid,boot.z-5),Vector2(mid-5,boot.z),
		Vector2(boot.x+5,boot.z),Vector2(boot.x,boot.z-6),Vector2(boot.x,tip+4)])
	right_foot = _piece(front,tile,Vector2(mid+13,hem),[
		Vector2(mid,hem-6),Vector2(b-2,hem-6),Vector2(boot.y,tip+4),Vector2(boot.y,boot.z-6),
		Vector2(boot.y-5,boot.z),Vector2(mid+5,boot.z),Vector2(mid,boot.z-5)])
	body = _piece(front,tile,waist,[
		Vector2(0.5,0.5),Vector2(w,0.5),Vector2(w,neck),Vector2(r-1,neck),
		Vector2(b,cuff),Vector2(b,hem+1),Vector2(a,hem+1),Vector2(a,cuff),
		Vector2(l+1,neck),Vector2(0.5,neck)])
	left_arm = _piece(body,tile,Vector2(l-3,neck+7),[
		Vector2(1,neck),Vector2(l+1,neck),Vector2(a+1,cuff+3),Vector2(1,cuff+3)])
	right_arm = _piece(body,tile,Vector2(r+2,neck+7),[
		Vector2(r-1,neck),Vector2(w,neck),Vector2(w,cuff+3),Vector2(b-1,cuff+3)])
	left_hand = _piece(left_arm,tile,Vector2(a-7,cuff),[
		Vector2(1,cuff-3),Vector2(a+1,cuff-3),Vector2(a+1,tip),Vector2(1,tip)])
	right_hand = _piece(right_arm,tile,Vector2(b+6,cuff),[
		Vector2(b-1,cuff-3),Vector2(w,cuff-3),Vector2(w,tip),Vector2(b-1,tip)])
	left_hand.position -= left_arm.position
	right_hand.position -= right_arm.position
	left_arm.position -= waist
	right_arm.position -= waist
	shoulder_origins = Vector2(left_arm.position.x,right_arm.position.x)
	if role in ["player","cashier"]:
		scanner = Sprite2D.new()
		scanner.texture = load("res://assets/premium/management/scan.png")
		scanner.scale = Vector2.ONE * 0.28
		scanner.position = Vector2(0,tip-cuff-8)
		scanner.offset = Vector2(-25,-45)
		left_hand.add_child(scanner)
		scanner.hide()
	lids = Eyelids.new()
	lids.art = tile.atlas
	lids.origin = tile.region.position
	lids.eyes = [mark[9],mark[10]]
	lids.radius = mark[11]
	lids.robot = role == "robot"
	lids.position = -waist
	lids.hide()
	body.add_child(lids)

func _build_profile() -> void:
	# Separate the feet and reuse the same illustrated profile for both
	# directions. No second sheet or runtime readback on the GPU.
	profile = Node2D.new()
	add_child(profile)
	var p: Array = PROFILE[role_id]
	hips = Vector2(p[0],p[1])
	var seam := Vector2(p[2],p[3])
	var w := side_tile.region.size.x - (5.0 if role_id == "player" else 1.0)
	# Use the unobstructed leg twice. The far shoe in this cel includes a
	# painted patch of the floor that would otherwise rise with the heel.
	var leg := PackedVector2Array([
		hips+Vector2(-19,-4),hips+Vector2(7,-3),seam,Vector2(p[5],p[6]-5),
		Vector2(p[5]-13,p[6]),Vector2(p[4],202),Vector2(p[4],190)])
	far_leg = _piece(profile,side_tile,hips,leg)
	far_leg.modulate = Color(0.78,0.78,0.82)
	near_leg = _piece(profile,side_tile,hips,leg)
	profile_top = _piece(profile,side_tile,hips,[
		Vector2(1,1),Vector2(w,1),Vector2(w,hips.y+2),hips+Vector2(17,8),
		hips+Vector2(0,13),hips+Vector2(-17,10),Vector2(1,hips.y+3)])

func _side_step(direction: String) -> void:
	if not profile: _build_profile()
	var sign_x := -1.0 if direction == "right" else 1.0
	profile.scale.x = sign_x
	var swing := sin(phase)
	var roll := cos(phase)
	var rise := absf(roll)*5.0
	profile.position = Vector2(-hips.x*sign_x,front.position.y+2.0-rise)
	near_leg.rotation = -0.54 + 0.49*swing
	far_leg.rotation = -0.54 - 0.49*swing
	near_leg.position.y = hips.y - maxf(0.0,roll)*8.0
	far_leg.position.y = hips.y + minf(0.0,roll)*8.0
	profile_top.rotation = -0.025 + 0.035*roll - 0.04*maxf(0.0,step_length-1.0)

## Return a contact in the coordinates of the original animation. A profile
## uses the drawn wrist, a front view uses both articulated palms. While one
## arm reaches for a shelf, the opposite arm supports the remaining goods.
func grip() -> Vector2:
	if profile and profile.visible:
		var wrist := profile_top.transform * Vector2(-23,-5)
		return profile.transform * (wrist + Vector2(-20,4))
	var a := left_arm.transform * (left_hand.transform * palm)
	var b := right_arm.transform * (right_hand.transform * palm)
	var anchor := (a+b)*0.5
	if task in ["scan","fill","work"]:
		anchor = anchor.lerp(b+Vector2(5,0),clampf(reach,0.0,1.0))
	return front.transform * (body.transform * anchor)

func advance(delta: float, speed: float, pose: String, facing: float, held: bool, direction: String) -> void:
	var dt := minf(delta,0.08)
	var mix := 1.0 - exp(-dt*22.0)
	breath = fmod(breath + dt*2.65, TAU)
	blink_in -= dt
	if blink_in <= -0.125: blink_in = 2.65 + 0.8*(1.0+sin(breath))
	lids.visible = blink_in <= 0.0
	# Distance, not elapsed frames, advances the feet. Faster running shortens
	# the ground contact and increases the knee lift.
	phase = fmod(phase + speed*dt*TAU/94.0,TAU)
	step_length = lerpf(step_length,clampf(speed/172.0,0.0,1.35),mix)
	var side := speed > 3 and (direction == "left" or direction == "right")
	front.visible = not side
	if side:
		task = ""
		bend = 0.0
		lift = 0.0
		reach = 0.0
		shadow_scale = 1.0
		_side_step(direction)
		profile.show()
		return
	if profile: profile.hide()
	var stride := sin(phase)*step_length
	var crossing := cos(phase)*step_length
	if task != pose:
		task = pose
		beat = 0.0
		focus = facing
	beat += dt
	var crouch := 0.0
	var extend := 0.0
	var hop := 0.0
	var swing := 0.0
	match pose:
		"pickup","catch":
			crouch = sin(PI*minf(1.0,beat/0.35))
			extend = crouch
		"fill":
			extend = sin(PI*minf(1.0,beat/0.36))
			crouch = 0.38*extend
			if role_id == "stocker" and held:
				# Steady the basket while waiting for the real task to commit.
				extend *= 0.16
				crouch *= 0.45
		"scan","work":
			var sweep := sin(beat*TAU/0.47)
			extend = 0.74 + 0.21*sweep
			crouch = 0.23 + 0.12*sweep
			swing = sweep*0.42
		"thanks":
			crouch = sin(PI*minf(1.0,beat/0.28))*0.62
			extend = crouch*1.4
		"celebrate":
			hop = sin(PI*clampf((beat-0.07)/0.38,0.0,1.0))
			crouch = sin(PI*minf(1.0,beat/0.09))*0.55
			extend = -hop
	bend = lerpf(bend,crouch,mix)
	reach = lerpf(reach,extend,mix)
	lift = lerpf(lift,hop,mix)
	var bob := absf(stride)*3.3
	var crouch_y := bend*11.0
	shadow_scale = 1.0 - lift*0.24 + bend*0.07
	body.position = waist + Vector2(stride*1.8 + bend*focus*5.0,crouch_y-bob-lift*21.0+sin(breath)*1.5)
	body.rotation = -stride*0.032 + focus*(bend*0.093 + swing*0.09 - lift*0.065)
	body.scale.y = 1.0+sin(breath)*0.009
	left_foot.position.y = waist.y+7.0 - maxf(0.0,crossing)*11.0 - lift*20.0
	right_foot.position.y = waist.y+7.0 + minf(0.0,crossing)*11.0 - lift*20.0
	left_foot.rotation = -stride*0.09 + lift*0.18
	right_foot.rotation = -stride*0.09 - lift*0.18
	var pump := crossing*(0.09 if held else 0.34)
	var embrace := 0.24 if held else 0.0
	var elbow := 0.53*reach + embrace
	var shoulder := 0.19*reach + embrace
	var left := pump - shoulder + lift*1.90
	var right := pump + shoulder - lift*1.90
	var fore_l := -elbow
	var fore_r := elbow
	if pose == "fill":
		# All racks are approached from +Y. Their centre projects up-left.
		left = 1.44*reach
		fore_l = 0.65*reach
	elif pose == "thanks":
		right = 0.65*reach
		fore_r = 1.25*reach
	elif pose == "scan" or pose == "work":
		left = 0.42*reach + swing
		fore_l = 0.72*reach
		fore_r += 0.48
	left_arm.rotation = lerpf(left_arm.rotation,left,mix)
	right_arm.rotation = lerpf(right_arm.rotation,right,mix)
	left_hand.rotation = lerpf(left_hand.rotation,fore_l,mix)
	right_hand.rotation = lerpf(right_hand.rotation,fore_r,mix)
	# Keep the sleeve caps overlapping the torso even on a high reach.
	right_arm.position.x = shoulder_origins.y - absf(right_arm.rotation)*3.0
	left_arm.position.x = shoulder_origins.x + absf(left_arm.rotation)*2.0
	if scanner:
		scanner.visible = pose == "scan"
		scanner.rotation = -left_arm.rotation-left_hand.rotation-0.88+swing*0.42

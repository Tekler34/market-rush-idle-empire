class_name CarryBasket
extends Sprite2D

## The rear, real units and front lip share one parent. Keeping the units
## separate also provides the exact departure point for a rack transfer.
const ART := "res://assets/premium/decorations/basket_hand.png"
const CENTER := Vector2(52,46)
const FLIGHT := 0.21
# Use an exact sentinel. The packed ages are single-precision even on PC.
const SETTLED := 1.0
const ARC := 21.0
var rim := Polygon2D.new()
var parcels: Array[Sprite2D]
var count := 0
var behind := false
var packed_size := 0
var sizes := PackedFloat32Array()
var placements := PackedVector2Array()
var angles := PackedFloat32Array()
var origins := PackedVector2Array()
var ages := PackedFloat32Array()

func build(items: Array[Sprite2D]) -> void:
	parcels = items
	texture = load(ART) as Texture2D
	centered = false
	offset = -CENTER
	# Trace the near edge of basket_hand.png. Goods sit behind this rim.
	var edge := PackedVector2Array([Vector2(1,40),Vector2(8,38),Vector2(59,54),
		Vector2(65,54),Vector2(98,33),Vector2(103,34),Vector2(103,98),Vector2(1,98)])
	rim.polygon = Transform2D(0.0,-CENTER)*edge
	rim.uv = edge
	rim.texture = texture
	get_parent().add_child(rim)

func arrange(amount: int, rear: bool) -> void:
	visible = amount > 0
	rim.visible = visible
	if not visible:
		count = 0
		return
	var host := get_parent()
	if packed_size != parcels.size() or rear != behind or count == 0:
		# Only reorder on a turn or when the pool grows.
		if rear:
			host.move_child(rim,0)
			for i in range(parcels.size()-1,-1,-1): host.move_child(parcels[i],0)
			host.move_child(self,0)
		else:
			host.move_child(self,-1)
			for item in parcels: host.move_child(item,-1)
			host.move_child(rim,-1)
		behind = rear
		packed_size = parcels.size()
		sizes.resize(packed_size)
		placements.resize(packed_size)
		angles.resize(packed_size)
		origins.resize(packed_size)
		ages.resize(packed_size)
	# Between one and twelve units, in at most three rows. Back row draws first.
	var cols := mini(3 if amount <= 9 else 4,amount)
	var rows := ceili(float(amount)/cols)
	scale = Vector2.ONE * (0.33 if amount<=3 else (0.37 if amount<=9 else 0.41))
	for i in amount:
		var tex := parcels[i].texture
		var row := floori(float(i)/cols)
		var span := mini(cols,amount-row*cols)
		var x := (i%cols - (span-1)*0.5) * (8.5 if cols==4 else 10.0)
		var length := 21.0 if amount==1 else (18.0 if rows<3 else 14.0)
		sizes[i] = minf(length/tex.get_height(),(length if cols==1 else 14.0)/tex.get_width())
		angles[i] = x*0.012
		placements[i] = Vector2(x,2.0-tex.get_height()*sizes[i]*0.5 - (rows-1-row)*6.0)
		if i>=count or amount<count: ages[i] = SETTLED
	count = amount

func collect(source: Vector2, first: int) -> void:
	for i in range(first,count):
		origins[i] = source
		ages[i] = -0.025*(i-first)

func follow(delta: float, grip: Vector2, tilt: float, rear: bool, calm: bool) -> void:
	if count == 0: return
	if rear != behind: arrange(count,rear)
	position = grip
	rotation = tilt
	rim.transform = transform
	for i in count:
		var item := parcels[i]
		var goal := grip + placements[i].rotated(tilt)
		var size := sizes[i]
		item.rotation = tilt + angles[i]
		if ages[i] != SETTLED:
			ages[i] = SETTLED if calm or ages[i]+delta>=FLIGHT else ages[i]+delta
			if ages[i] != SETTLED:
				var t := maxf(0.0,ages[i]/FLIGHT)
				var arc := 4.0*t*(1.0-t)
				var start: Vector2 = get_parent().to_local(origins[i])
				# Travel outside the head and curve back to the wrist.
				var side := -1.0 if start.x<0 else 1.0
				goal = start.lerp(goal,t) + Vector2(side*24.0,-ARC)*arc
				item.rotation -= arc*0.28
				size *= 1.0 + arc*0.30
		item.z_index = 160 if ages[i] != SETTLED else 0
		item.position = goal
		item.scale = Vector2.ONE*size

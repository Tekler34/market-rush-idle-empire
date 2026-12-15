class_name MarketMoment
extends Node2D

var current := ""
var phase := 0.0
const ART := {
	"chicken":"res://assets/premium/hud/chicken.png",
	"cart":"res://assets/premium/hud/cart.png",
	"delivery":"res://assets/premium/products/crates/fruit.png",
	"outage":"res://assets/art/decor/switch.tres"
}
var artwork: Texture2D
var frozen := false
var assistant_avatar: ShopAvatar

func update_moment(s: StoreLedger,feet: Vector2,fraction: float,delta := 0.0) -> void:
	var e := s.book.event
	var id := String(e.get("id",""))
	if id != current:
		if assistant_avatar and id != "robot":
			assistant_avatar.queue_free()
			assistant_avatar = null
		artwork = load(ART[id]) as Texture2D if ART.has(id) else null
		current = id
		queue_redraw()
	visible = artwork != null or id == "robot"
	if not visible: return
	var elapsed := float(ShiftEvents.DATA[id][1])-float(e.left)+fraction
	frozen = s.reduced_motion
	var target := DepartmentLayout.origin(int(e.wing)) + Vector2(334,342)
	if id == "chicken":
		target += Vector2(sin(elapsed*0.8)*68,cos(elapsed*0.6)*57)
	elif id == "outage": target += Vector2(-130,-197)
	elif id == "delivery": target += Vector2(-140,180)
	elif id == "robot": target.y -= 202
	if id == "robot":
		if not assistant_avatar:
			assistant_avatar = ShopAvatar.new()
			add_child(assistant_avatar)
			assistant_avatar.setup(1,"robot")
			assistant_avatar.scale = Vector2.ONE*0.68
		assistant_avatar.calm = frozen
		assistant_avatar.animate(delta,Vector2.ZERO,true)
	position = target
	if id in ["chicken","outage","delivery"] and feet.distance_squared_to(position)<48*48:
		ShiftEvents.interact(s)
		hide()
		return
	var next := 0.0 if frozen else floorf(elapsed*8)/8.0
	if next != phase or current != previous:
		phase = next
		previous = current
		queue_redraw()

var previous := ""

func _draw() -> void:
	var bounce := 0.0 if frozen else absf(sin(phase*5))*5
	draw_set_transform(Vector2(0,-bounce))
	draw_circle(Vector2.ZERO,33,Color("#f4d98c"),true,-1,true)
	draw_arc(Vector2.ZERO,34,0,TAU,30,Color("#997341"),3,true)
	match current:
		"chicken": draw_texture_rect(artwork,Rect2(-33,-35,66,66),false)
		"cart": draw_texture_rect(artwork,Rect2(-26,-27,52,52),false,Color("#ffbf44"))
		"delivery": draw_texture_rect(artwork,Rect2(-31,-26,62,50),false)
		"outage": draw_texture_rect(artwork,Rect2(-29,-29,58,58),false)

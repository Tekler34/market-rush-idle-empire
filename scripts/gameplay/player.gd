class_name ShopKeeper
extends CharacterBody2D

@export var walk_speed := 268.0
@export var acceleration := 1650.0
var stick := Vector2.ZERO
var avatar := ShopAvatar.new()
var work_time := 0.0
var route := WalkRoute.new()

func _ready() -> void:
	add_child(avatar)
	avatar.setup(0)

func _physics_process(delta: float) -> void:
	var keys := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var wasd := Vector2(
		int(Input.is_physical_key_pressed(KEY_D)) - int(Input.is_physical_key_pressed(KEY_A)),
		int(Input.is_physical_key_pressed(KEY_S)) - int(Input.is_physical_key_pressed(KEY_W)))
	var drag := stick
	if not drag.is_zero_approx():
		var screen := get_viewport().canvas_transform
		screen.origin = Vector2.ZERO
		drag = (screen.affine_inverse()*stick).normalized()*stick.length()
	var direction := (keys + wasd + drag).limit_length(1)
	if not direction.is_zero_approx(): route.stop()
	if route.active():
		velocity = route.velocity_to_next(position,walk_speed,delta)
	else:
		velocity = velocity.move_toward(direction * walk_speed, acceleration * delta)
	move_and_slide()
	work_time = maxf(0, work_time - delta)
	avatar.animate(delta, velocity, work_time > 0)

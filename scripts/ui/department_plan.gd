class_name DepartmentPlan
extends Control

var purchased := 1
var layout := ShopLayout.new()
var selected := -1
var cells: Dictionary[int,PackedVector2Array] = {}
var floor_art := load("res://assets/premium/floors/surface_cream.png")
var shelf_art := load("res://assets/premium/interior/gondola.webp")
var till_art := load("res://assets/premium/interior/checkout.webp")
var coin_art := load("res://assets/premium/management/coin.png")
var crate_art := load("res://assets/premium/delivery/cartons_stacked.png")
var store_art := load("res://assets/premium/decorations/storefront_market_rush.png")

func _ready() -> void:
	selected = mini(purchased,4)
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		for i: int in cells:
			if Geometry2D.is_point_in_polygon(event.position,cells[i]):
				selected=i
				queue_redraw()
				accept_event()
				break
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("ui_left"):
		selected=wrapi(selected+(1 if event.is_action_pressed("ui_right") else -1),0,5)
		queue_redraw()
		accept_event()

func _draw() -> void:
	draw_style_box(ManagementSheet.surface("header_green",16),Rect2(Vector2.ZERO,size))
	var bounds := DepartmentLayout.projected_bounds(5,PremiumRoom.VIEW)
	var factor := minf(size.x*0.64/bounds.size.x,(size.y-32)/bounds.size.y)
	var offset := Vector2(size.x*0.35,size.y*0.52)-bounds.get_center()*factor
	var font := get_theme_default_font()
	cells.clear()
	for i in [4,3,1,2,0]:
		var at := DepartmentLayout.origin(i)
		var poly := PackedVector2Array()
		for corner: Vector2 in [Vector2.ZERO,Vector2(DepartmentLayout.CELL.x,0),DepartmentLayout.CELL,Vector2(0,DepartmentLayout.CELL.y)]:
			poly.append(offset+PremiumRoom.VIEW*(at+corner)*factor)
		cells[i]=poly
		var tint := Color("#fff0d5") if i<purchased else (Color("#f7c06c") if i==purchased else Color("#77918a"))
		draw_polygon(poly,PackedColorArray([tint]),PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]),floor_art)
		for k in range(4): draw_line(poly[k],poly[(k+1)%4],Color("#ffe17b") if selected==i else Color("#456454"),4 if selected==i else 2,true)
		var fixtures: Array[Texture2D]=[crate_art,shelf_art,till_art]
		var id: String = ShopRules.WINGS[i][0]
		var locations := [layout.at(ShopLayout.DOCK+id)-at,layout.at(ShopLayout.RACK+id)-at,layout.head(i)-at-ShopFixture.APPROACH]
		for j in range(3):
			var point := offset+PremiumRoom.VIEW*(at+Vector2(locations[j]))*factor
			var art := fixtures[j]
			var extent := art.get_size()*32.0/art.get_width()
			draw_texture_rect(art,Rect2(point-extent*Vector2(0.5,1),extent),false,Color.WHITE if i<=purchased else Color("#a8b8ad"))
		if i==0:
			var entrance := offset+PremiumRoom.VIEW*Vector2(DepartmentLayout.ENTRY.x,DepartmentLayout.CELL.y)*factor
			draw_texture_rect(store_art,Rect2(entrance-Vector2(19,24),Vector2(38,26)),false)
	var left := size.x*0.71
	var width := size.x-left-12
	var current := maxi(selected,0)
	var status := "mg_built" if current<purchased else ("mg_next" if current==purchased else "mg_locked")
	draw_multiline_string(font,Vector2(left,58),tr("dept_%d"%current),HORIZONTAL_ALIGNMENT_LEFT,width,22,2,Color.WHITE)
	draw_string(font,Vector2(left,133),tr(status),HORIZONTAL_ALIGNMENT_LEFT,width,19,Color("#ffe498"))
	draw_multiline_string(font,Vector2(left,173),tr("mg_store_level")%ShopRules.WING_LEVEL[current],HORIZONTAL_ALIGNMENT_LEFT,width,18,2,Color.WHITE)
	if current>=purchased:
		draw_texture_rect(coin_art,Rect2(left,201,26,26),false)
		draw_string(font,Vector2(left+32,223),str(ShopRules.WING_COST[current]),HORIZONTAL_ALIGNMENT_LEFT,width-32,21,Color.WHITE)

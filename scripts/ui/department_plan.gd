class_name DepartmentPlan
extends Control

var purchased := 1

func _draw() -> void:
	var map := DepartmentLayout.bounds(5)
	var factor := minf((size.x-32)/map.size.x,(size.y-18)/map.size.y)
	var offset := (size-map.size*factor)*0.5
	var font := get_theme_default_font()
	for index in range(5):
		var area := Rect2(offset + (DepartmentLayout.origin(index)-map.position)*factor,DepartmentLayout.CELL*factor).grow(-2)
		var acquired := index < purchased
		var next := index == purchased
		draw_rect(area,Color("#32664d") if acquired else (Color("#ffc65c") if next else Color("#e0d9bc")))
		draw_rect(area,Color("#614b28") if next else Color("#718573"),false,3)
		draw_string(font,area.position+Vector2(0,area.size.y*0.64),str(index+1)+(" +" if next else ""),HORIZONTAL_ALIGNMENT_CENTER,area.size.x,22,Color.WHITE if acquired else Color("#443b26"))

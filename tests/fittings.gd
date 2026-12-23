extends "res://tests/management_ui.gd"

func run() -> void:
	var catalog := ProductCatalog.new()
	var surfaces := {}
	for id: String in catalog.products:
		var d := StockDisplay.new()
		root.add_child(d)
		d.configure(id,catalog)
		for capacity: int in [8,12,28,8]:
			d.refresh(capacity,capacity,true)
			var key := d.cabinet
			if surfaces.has(key):
				check(surfaces[key]==d.rack.texture, id+" reuses "+key)
			surfaces[key] = d.rack.texture
			var texture := d.rack.texture.get_image()
			var cols := ceili(capacity/3.0)
			var offset := d.facings[cols].position-d.facings[0].position
			var stepped := key in ["produce","electronics","freezer"]
			check(offset.y>39 and (offset.x>17 if stepped else is_zero_approx(offset.x)),key+" row spacing")
			var aligned := true
			var on_deck := true
			for index in capacity:
				var unit := d.facings[index]
				var point := unit.position-d.rack.offset
				if not Rect2(Vector2.ZERO,d.rack.texture.get_size()).has_point(point) or texture.get_pixelv(Vector2i(point)).a<0.99:
					on_deck = false
				if index%cols != 0:
					var step := unit.position-d.facings[index-1].position
					var slope := 0.231 if stepped else 0.202
					if step.x<=0 or absf(step.y/step.x+slope)>0.003: aligned = false
			check(aligned and on_deck,key+" feet land on the projected rails")
			var idle := d.facings[0]
			for n: int in [capacity-1,capacity,1,0,3]:
				d.refresh(n,capacity,true)
				var shown := 0
				for sprite in d.facings: shown += int(sprite.visible)
				check(shown==n and idle==d.facings[0] and not d.is_processing(),id+" incremental stock")
		d.free()
	surfaces.checkout = load("res://assets/premium/interior/checkout.webp")
	var pixels := 0
	for key: String in surfaces:
		var tex: Texture2D = surfaces[key]
		pixels += tex.get_width()*tex.get_height()
		var im := tex.get_image()
		var used := im.get_used_rect()
		check(not im.has_mipmaps() and Rect2i(Vector2i.ONE,im.get_size()-Vector2i(2,2)).encloses(used),key+" clear edge and single level")
	check(surfaces.size()==9 and pixels<684900,"smaller than the nine 0.4.28 fittings")
	var belt := CheckoutBelt.new()
	root.add_child(belt)
	var path := (surfaces.checkout as Texture2D).get_image()
	for i in 6:
		belt.pictures.append(surfaces.cooler)
		belt.starts.append(Vector2.ZERO)
	belt.progress = 0.22
	for i in 6:
		var p := belt.point(i)
		check(p.x>=51 and p.x<=139 and path.get_pixelv(Vector2i(p)).v<0.45,"rubber lane")
		belt.calm = true
		belt.progress = 0.98
		check(belt.point(i)==p,"calm scan keeps its place")
		belt.calm = false
		belt.progress = 0.22+0.34*i/5.0+0.44*0.6
		check(belt.point(i).distance_to(CheckoutBelt.SCANNER)<0.01,"scan on reader")
		belt.progress = 1
		check(belt.point(i).distance_to(CheckoutBelt.BAGGING)<30,"roller exit")
		belt.progress = 0.22
	belt.free()
	print("Fittings: %d passed, %d failed"%[passed,failed])
	quit(int(failed>0))

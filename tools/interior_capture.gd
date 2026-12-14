extends "res://tools/department_capture.gd"

# The parent visits all five stages through the live scene. Frame each new sales bay
# before resuming the standard customer, checkout and camera walkthrough.
func visit(index: int) -> void:
	await super.visit(index)
	for id: String in ShopRules.WINGS[index]:
		if not world.shelf_points.has(id): continue
		world.keeper.position = world.shelf_points[id] + Vector2(-56,34)
		await step(65)
		await photograph(id)
	await super.visit(index)

func stock_licenses() -> void:
	super.stock_licenses()
	var writer := ShopSave.new(folder.path_join("stage%d" % store.wings))
	writer.save(store)

func photograph(id: String, wing := -1) -> void:
	await super.photograph(id,wing)
	if id == "stocked":
		var start := world.keeper.position
		for product: String in ["bread","milk"]:
			world.keeper.position = world.shelf_points[product] + Vector2(-65,48)
			await step(85)
			await super.photograph(product)
		store.buy("upgrade","shelf",0)
		world.keeper.position = world.shelf_points.bread + Vector2(-65,48)
		await step(85)
		await super.photograph("bakery-case")
		world.keeper.position = start
	elif id == "black-friday":
		var start := world.keeper.position
		# Find the liveliest checkout without moving or replacing any shoppers.
		var busiest := 0
		var best := -1
		for wing_index in range(store.wings):
			var count := 0
			for customer in world.pool:
				if customer.active and customer.position.distance_to(ShopRules.lane_head(wing_index)) < 285:
					count += 1
			if count > best:
				busiest = wing_index
				best = count
		world.keeper.position = ShopRules.lane_head(busiest) + Vector2(-124, 65)
		await step(95)
		await super.photograph("rush-queue")
		world.keeper.position = start
		await step(55)
	elif id == "overview" and "--evening" in OS.get_cmdline_user_args():
		ShiftEvents.finish(store,false)
		assert(ShiftEvents.begin(store,"night",0))
		await step(210)
		await super.photograph("evening-map")
		game.call("_toggle_camera")
		world.keeper.position = DepartmentLayout.ENTRY-Vector2(0,99)
		await step(90)
		await super.photograph("evening")
		game.call("_toggle_camera")
		ShiftEvents.finish(store,false)
		await step(90)
	elif id == "automation":
		# Wait for the existing employee transaction instead of posing the stocker.
		var prev := store.stock.duplicate()
		for frame in range(2400):
			await physics_frame
			world.keeper.position = world.workers["stocker"].position+Vector2(-105,64)
			for product: String in store.stock:
				if store.stock[product] > prev[product]:
					await super.photograph("restock")
					return
			prev = store.stock.duplicate()

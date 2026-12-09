extends SceneTree
## Compare the same established automated store across two physical floor plans.
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game := preload("res://scenes/main/shop.tscn").instantiate()
	game.save_prefix = ""
	var world := game.get_node("ShopView/Store") as ShopWorld
	world.seed_override = 17
	var store := world.ledger
	store.money = 80000
	store.sales = 500
	store.units_sold = 800
	store.xp = 600
	for index in range(1,5): assert(store.buy("wing","east",index))
	for id: String in store.catalog.products:
		if not store.stock.has(id): assert(store.buy("product",id,0))
	for id: String in store.stock: store.stock[id] = store.capacity[id]
	for role: String in ShopRules.ROLES: assert(store.buy("staff",role,0))
	root.add_child(game)
	world.keeper.position = Vector2(330,355)
	for i in range(60*450): await physics_frame
	var available := 0
	for id: String in store.stock: available += store.available(id)
	var auto_sales := int(store.book.counts.auto)
	var revenue := int(store.book.counts.revenue)
	store.last_active_utc = 1700000000
	store.prepare_offline(1700003600,null)
	print("seed=17 time=450 auto_receipts=%d revenue=%d available=%d offline_1h=%d" % [auto_sales,revenue,available,int(store.book.pending.get("net",0))])
	quit()

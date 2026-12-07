extends SceneTree

var passed := 0
var failed := 0

func check(ok: bool, name: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		printerr("FAIL  ", name)

func _initialize() -> void:
	var store := StoreLedger.new()
	check(store.catalog.products.size() == 11, "eleven validated product definitions")
	check(store.money == 250, "starting balance")
	check(not store.pickup("electronics"), "locked products stay locked")
	for i in range(4):
		check(store.pickup("bread"), "paid bread pickup %d" % i)
	check(store.money == 242 and store.carried.size() == 4, "integer procurement")
	check(not store.pickup("milk") and store.money == 242, "full carry stack costs nothing")
	check(not store.restock("milk"), "correct shelf category")
	for i in range(4):
		check(store.restock("bread"), "transfer one loaf")
	for i in range(4):
		store.pickup("bread")
		store.restock("bread")
	check(store.stock.bread == 8 and not store.pickup("bread"), "shelf capacity")
	check(not store.restock("bread"), "empty stack cannot restock")
	var poor := store.open_ticket(4)
	check(not store.reserve(poor, "bread"), "shopper budget")
	var buyers: Array[int] = []
	for i in range(8):
		var buyer := store.open_ticket(9)
		buyers.append(buyer)
		check(store.reserve(buyer, "bread"), "reserve each physical unit")
	check(not store.reserve(store.open_ticket(20), "bread"), "last unit is exclusive")
	check(not store.reserve(buyers[0], "bread"), "one active hold per customer")
	store.abandon(buyers[7])
	check(store.available("bread") == 1 and not store.collect(buyers[7]), "cancel releases hold")
	for i in range(3):
		check(store.collect(buyers[i]), "collect reserved good")
		check(not store.collect(buyers[i]), "prevent duplicate collection")
		check(store.enqueue(buyers[i]), "enqueue")
		check(not store.enqueue(buyers[i]), "prevent duplicate queuing")
	check(store.checkout(buyers[1]) == 0, "FIFO checkout")
	var before := store.money
	check(store.checkout(buyers[0]) == 5 and store.money == before + 5, "atomic payment")
	check(store.checkout(buyers[0]) == 0 and store.sales == 1, "duplicate payment")
	store.abandon(buyers[1])
	check(store.returns.bread == 1 and store.line == [buyers[2]], "abandoned goods return to depot")
	before = store.money
	check(store.pickup("bread") and store.money == before, "returned goods already paid for")
	store.money = 0
	check(not store.pickup("milk") and store.money == 0, "insufficient operating cash")
	_locales(store)
	print("Model and localization: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func _locales(store: StoreLedger) -> void:
	var file := FileAccess.open("res://localization/shop.csv", FileAccess.READ)
	check(file.get_csv_line() == PackedStringArray(["keys", "en", "tr"]), "CSV locale header")
	var seen: Dictionary[String, bool] = {}
	while not file.eof_reached():
		var cols := file.get_csv_line()
		if cols.size() == 1 and cols[0].is_empty():
			continue
		check(cols.size() == 3 and not seen.has(cols[0]), "unique bilingual row " + cols[0])
		seen[cols[0]] = true
		for i in range(1, 3):
			TranslationServer.set_locale("en" if i == 1 else "tr")
			check(not cols[i].is_empty() and TranslationServer.translate(cols[0]) == cols[i], "imported translation " + cols[0])
	for data: Dictionary in store.catalog.products.values():
		check(seen.has(data.name_key), "localized product " + String(data.id))

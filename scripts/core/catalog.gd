class_name ProductCatalog
extends RefCounted

var products: Dictionary[String, Dictionary] = {}

func _init() -> void:
	var rows: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://resources/products/catalog.json"))
	if not rows is Array:
		push_error("Unreadable product catalog")
		return
	for row: Dictionary in rows:
		var id := String(row.get("id", ""))
		if id.is_empty() or products.has(id) or not _valid(row):
			push_error("Invalid product: " + id)
			products.clear()
			return
		products[id] = row

func _valid(row: Dictionary) -> bool:
	for key: String in ["purchase", "sale", "stack_size", "unlock_level", "demand"]:
		var value: Variant = row.get(key)
		if not (value is int or value is float) or value != int(value) or int(value) <= 0:
			return false
	return (int(row.sale) > int(row.purchase) and float(row.get("restock_time", 0)) > 0
		and not String(row.get("category", "")).is_empty()
		and not String(row.get("name_key", "")).is_empty()
		and ResourceLoader.exists(String(row.get("icon", ""))))

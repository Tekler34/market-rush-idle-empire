class_name VisitBook
extends RefCounted

## Stable local identities are independent of pooled actors and transient tickets.
## Only paid visits need a row. No receipt history, timestamps or personal data.
const PER_PERSONALITY := 2
enum Field { VISITS, LAST_SALE, PRODUCT }

var _rows: Dictionary[String, Array] = {}
var _last_sale := 0
# Rebuilt from validated rows on restore. The HUD can read them in constant time.
var _regulars := 0
var _repeats := 0
# A ticket keeps its identity until the actor has walked out, including after
# payment or abandonment. This small index is deliberately absent from saves.
var _present: Dictionary[String, int] = {}

static func identity(personality: String, slot: int) -> String:
	if not CustomerTypes.DATA.has(personality) or slot < 1 or slot > PER_PERSONALITY:
		return ""
	return "%s/%d" % [personality, slot]

static func _known(id: String) -> bool:
	if id.is_empty() or id.get_slice_count("/") != 2: return false
	var slot := id.get_slice("/", 1)
	return slot.length() == 1 and slot.is_valid_int() and id == identity(id.get_slice("/", 0), slot.to_int())

func size() -> int:
	return _rows.size()

## Distinct customers who have made at least two purchases on separate trips.
func regular_count() -> int:
	return _regulars

## Number of attributed receipts beyond the first for each customer.
func repeat_visits() -> int:
	return _repeats

## Read only when the journal needs fresh portraits. The sale ordinals are unique.
func recent_regulars(limit: int) -> Array[String]:
	var ids: Array[String] = []
	if limit <= 0: return ids
	for id: String in _rows:
		if count_for(id) >= 2: ids.append(id)
	ids.sort_custom(func(a: String, b: String) -> bool: return last_sale_for(a) > last_sale_for(b))
	if ids.size() > limit: ids.resize(limit)
	return ids

func count_for(id: String) -> int:
	return int(_rows[id][Field.VISITS]) if _rows.has(id) else 0

func last_sale_for(id: String) -> int:
	return int(_rows[id][Field.LAST_SALE]) if _rows.has(id) else 0

func last_product_for(id: String) -> String:
	return _rows[id][Field.PRODUCT] if _rows.has(id) else ""

## The normal spawn has already chosen a personality. Prefer a known customer
## who has been away longest, then a free new identity. Overflow is anonymous.
func arrive(personality: String, ticket: int) -> String:
	if ticket <= 0 or not CustomerTypes.DATA.has(personality): return ""
	var chosen := ""
	var oldest := 0
	for slot in range(1, PER_PERSONALITY + 1):
		var id := identity(personality, slot)
		if _present.has(id):
			if _present[id] == ticket: return id
			continue
		var sale := last_sale_for(id)
		if chosen.is_empty() or (sale > 0 and (oldest == 0 or sale < oldest)):
			chosen = id
			oldest = sale
	if not chosen.is_empty(): _present[chosen] = ticket
	return chosen

func depart(id: String, ticket: int) -> void:
	if ticket > 0 and _present.get(id, 0) == ticket:
		_present.erase(id)

## Use the ledger's lifetime sale number. Anonymous and offline receipts may
## leave gaps. A repeated or older sale must never advance another identity.
func record(id: String, product: String, sale: int, licensed: Dictionary) -> bool:
	if sale <= _last_sale or not ShiftBook.whole(sale): return false
	if not _known(id) or not licensed.has(product): return false
	if _rows.has(id):
		var row := _rows[id]
		row[Field.VISITS] += 1
		_repeats += 1
		if row[Field.VISITS] == 2: _regulars += 1
		row[Field.LAST_SALE] = sale
		row[Field.PRODUCT] = product
	else:
		_rows[id] = [1, sale, product]
	_last_sale = sale
	return true

func snapshot() -> Dictionary:
	return _rows.duplicate(true)

static func decode(data: Variant, licensed: Dictionary, sales: int) -> VisitBook:
	if not data is Dictionary or data.size() > CustomerTypes.DATA.size() * PER_PERSONALITY:
		return null
	var result := VisitBook.new()
	if data.is_empty(): return result
	var by_sale: Dictionary[int, int] = {}
	for id: Variant in data:
		if not id is String or not _known(id): return null
		var row: Variant = data[id]
		if not row is Array or row.size() != 3: return null
		if not ShiftBook.whole(row[Field.LAST_SALE], sales): return null
		var last := int(row[Field.LAST_SALE])
		if by_sale.has(last) or not ShiftBook.whole(row[Field.VISITS], last): return null
		var visits := int(row[Field.VISITS])
		var product: Variant = row[Field.PRODUCT]
		if visits == 0 or not product is String or not licensed.has(product): return null
		# JSON numbers may be floats. Keep only normalized integer counters.
		result._rows[id] = [visits, last, product]
		if visits >= 2: result._regulars += 1
		by_sale[last] = visits
	# Every profile ending by sale N must fit in those first N receipts.
	var stamps := by_sale.keys()
	stamps.sort()
	var total := 0
	for stamp: int in stamps:
		total += by_sale[stamp]
		if total > stamp: return null
	result._repeats = total - result.size()
	result._last_sale = stamps[-1]
	return result

class_name MarketPresentation
extends RefCounted

const THEMES := {"classic":0,"garden":1,"luxury":7,"neon":14}
const OUTFITS := {"classic":0,"baker":1,"garden":2,"courier":3,"berry":5,"midnight":8,"golden":12,"director":18}
const DECOR := {"herbs":0,"citrus":2,"festival":6,"marquee":11}
const QUALITIES := ["low","standard","high"]
const DEFAULTS := {"theme":"classic","outfit":"classic","decor":"herbs","quality":"standard","master":80,"music":40,"effects":75,"unlocks":0}
var values := DEFAULTS.duplicate()

static func options(kind: String) -> Dictionary:
	match kind:
		"theme": return THEMES
		"outfit": return OUTFITS
		"decor": return DECOR
	return {}

func sync(store: StoreLedger) -> void:
	values.unlocks = maxi(int(values.unlocks),store.book.badges.size())

func select(kind: String,id: String,store: StoreLedger) -> bool:
	sync(store)
	var choices := options(kind)
	if not choices.has(id) or int(choices[id]) > int(values.unlocks): return false
	values[kind] = id
	return true

static func valid(data: Variant) -> bool:
	if not data is Dictionary or data.size() != DEFAULTS.size(): return false
	if not ShiftBook.whole(data.get("unlocks"),48) or not QUALITIES.has(data.get("quality")): return false
	for kind: String in ["theme","outfit","decor"]:
		var choices := options(kind)
		if not choices.has(data.get(kind)) or choices[data[kind]] > data.unlocks: return false
	for key: String in ["master","music","effects"]:
		if not ShiftBook.whole(data.get(key),100): return false
	return true

func gain(channel: String) -> float:
	return float(values.master)*float(values[channel])/10000.0

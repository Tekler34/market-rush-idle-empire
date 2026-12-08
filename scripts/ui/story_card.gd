class_name MarketStory
extends Node2D

var subject := ""
var store: StoreLedger
const MINT := Color("#376654")
const PAPER := Color("#fff4d8")
const GOLD := Color("#edbd70")

static func render(parent: Node,s: StoreLedger,topic: String) -> Image:
	if DisplayServer.get_name() == "headless": return null
	var view := SubViewport.new()
	view.disable_3d = true
	view.size = Vector2i(1080,1920)
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	var card := MarketStory.new()
	card.store = s
	card.subject = topic
	view.add_child(card)
	parent.add_child(view)
	await RenderingServer.frame_post_draw
	var result := view.get_texture().get_image()
	view.queue_free()
	return result

func words(value: String,y: float,font_size: int,color: Color,width := 920.0) -> void:
	draw_multiline_string(ThemeDB.fallback_font,Vector2((1080-width)/2,y),value,HORIZONTAL_ALIGNMENT_CENTER,width,font_size,3,color)

func picture(path: String,rect: Rect2) -> void:
	draw_texture_rect(load("res://assets/"+path+".svg") as Texture2D,rect,false)

func _draw() -> void:
	draw_rect(Rect2(0,0,1080,1920),MINT)
	draw_rect(Rect2(48,48,984,1824),PAPER)
	for i in range(12):
		draw_circle(Vector2(93+i*82,48),25,MINT,true,-1,true)
	picture("ui/icon",Rect2(450,102,180,180))
	words("MARKET RUSH",357,83,MINT)
	words("IDLE EMPIRE",418,40,Color("#866742"))
	words(title_for(subject),570,63,MINT)
	draw_rect(Rect2(92,736,896,602),Color("#e7e7c9"))
	if subject == "compare":
		for i in range(2):
			var wings := 1 if i == 0 else store.wings
			draw_map(115,790+i*263,850,wings,i==0)
			words(tr("before") if i == 0 else tr("after"),1010+i*263,39,MINT)
	else:
		picture("world/shelf",Rect2(121,868,345,337))
		picture("world/register",Rect2(617,902,319,267))
		var art := "people/cashier" if subject == "team" else ("people/shopper_4" if subject == "rare" else "people/keeper")
		picture(art,Rect2(402,856,276,346))
		for i in range(5):
			picture("products/"+String(store.stock.keys()[i%store.stock.size()]),Rect2(142+i%3*76,904+floori(i/3.0)*87,70,70))
		for i in range(store.book.stars()): draw_circle(Vector2(410+i*62,1270),17,GOLD,true,-1,true)
	words(tr("stage_%d" % (store.wings-1)),1462,58,MINT)
	var caption := tr("card_totals") % [store.sales,store.stock.size()]
	match subject:
		"team": caption = tr("stat_employees")+"  ·  %d" % store.staff.size()
		"revenue": caption = tr("stat_revenue")+"  ·  %d" % int(store.book.counts.revenue)
		"rare":
			if store.book.last_rare != "": caption = tr("who_"+store.book.last_rare)
		"rush": caption = tr("e_friday")+"  ×  %d" % int(store.book.counts.friday)
	words(caption,1588,43,MINT)
	words("★".repeat(store.book.stars()),1740,70,Color("#a66b36"))

func draw_map(x: float,y: float,width: float,wings: int,opening_day: bool) -> void:
	var side := minf(180,width/wings)
	var start := x+(width-side*wings)*0.5
	for i in range(wings):
		var left := start+i*side
		picture("world/shop_floor",Rect2(left,y,side,180))
		var assortment: Array = StoreLedger.STARTERS if opening_day else ShopRules.WINGS[i]
		var shelf_index := 0
		for id: String in assortment:
			if not store.stock.has(id): continue
			var offset := shelf_index*28
			picture("world/shelf",Rect2(left+side*0.53,y+25+offset,side*0.36,31))
			picture("products/"+id,Rect2(left+side*0.62,y+25+offset,side*0.14,17))
			shelf_index += 1
		picture("world/register",Rect2(left+side*0.45,y+113,side*0.42,46))

static func title_for(id: String) -> String:
	if id.begins_with("stamp/"):
		var stamp := id.trim_prefix("stamp/")
		return TranslationServer.translate("stamp_"+stamp.get_slice("_",0))+" · "+TranslationServer.translate("tier_"+stamp.right(1))
	return TranslationServer.translate("card_"+id)

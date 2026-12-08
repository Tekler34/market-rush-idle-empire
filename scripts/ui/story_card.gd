class_name MarketStory
extends Node2D

var subject := ""
var textures: Dictionary[String,Texture2D] = {}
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
	if not textures.has(path): textures[path] = load("res://assets/"+path) as Texture2D
	draw_texture_rect(textures[path],rect,false)

func _draw() -> void:
	draw_rect(Rect2(0,0,1080,1920),MINT)
	draw_rect(Rect2(48,48,984,1824),PAPER)
	for i in range(12):
		draw_circle(Vector2(93+i*82,48),25,MINT,true,-1,true)
	picture("brand/wordmark.webp",Rect2(291,78,498,342))
	words(title_for(subject),570,63,MINT)
	draw_rect(Rect2(92,736,896,602),Color("#e7e7c9"))
	if subject == "compare":
		for side in range(2):
			var wing := 0 if side == 0 else store.wings-1
			var left := 106+side*437
			var finish := "" if side == 0 or store.style.values.theme == "classic" else "interiors/%s/" % store.style.values.theme
			picture("art/%sfloor_%d.webp" % [finish,wing],Rect2(left,764,421,458))
			var product: String = ShopRules.WINGS[wing][0]
			var fixture: String = {"bread":"bakery","fruit":"produce","vegetables":"produce","juice":"shelf","frozen":"freezer"}.get(product,"shelf")
			picture("art/fixtures/"+fixture+".tres",Rect2(left+190,890,182,174))
			if side == 1 and store.stock.has(product):
				for i in range(mini(3,int(store.stock[product]))):
					picture("art/goods/"+product+".tres",Rect2(left+208+39*i,953,40,40))
			picture("art/fixtures/register.tres",Rect2(left+169,1037,180,160))
			var person := "people/keeper" if side == 0 else "outfits/"+String(store.style.values.outfit)
			if side == 1 and not store.staff.is_empty(): person = "people/"+String(store.staff.keys()[0])
			picture("art/"+person+".tres",Rect2(left+53,976,124,124))
			var label := tr("before") if side == 0 else tr("after")
			draw_string(ThemeDB.fallback_font,Vector2(left,1300),label,HORIZONTAL_ALIGNMENT_CENTER,421,46,MINT)
	else:
		var dir := "" if store.style.values.theme == "classic" else "interiors/%s/" % store.style.values.theme
		picture("art/%sfloor_%d.webp" % [dir,store.wings-1],Rect2(93,737,894,600))
		picture("art/fixtures/bakery.tres",Rect2(118,835,270,270))
		picture("art/fixtures/register.tres",Rect2(678,978,265,265))
		for i in range(mini(3,store.stock.size())):
			picture("art/goods/"+String(store.stock.keys()[i])+".tres",Rect2(155+i*61,938,62,62))
		var art: String = {"team":"people/cashier","rare":"people/"+(store.book.last_rare if store.book.last_rare!="" else "golden"),"rush":"badges/events","revenue":"badges/revenue","wing":"badges/expansions"}.get(subject,"outfits/"+String(store.style.values.outfit))
		if subject.begins_with("stamp/"): art = "badges/"+subject.trim_prefix("stamp/").get_slice("_",0)
		picture("art/"+art+".tres",Rect2(356,837,368,368))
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

static func title_for(id: String) -> String:
	if id.begins_with("stamp/"):
		var stamp := id.trim_prefix("stamp/")
		return TranslationServer.translate("stamp_"+stamp.get_slice("_",0))+" · "+TranslationServer.translate("tier_"+stamp.right(1))
	return TranslationServer.translate("card_"+id)

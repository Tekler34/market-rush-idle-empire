class_name MarketStory
extends Node2D

var subject := ""
var textures: Dictionary[String,Texture2D] = {}
var moment: Texture2D
var opening: Texture2D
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
	var host := parent
	while host and not host.has_node("ShopView"): host = host.get_parent()
	if host:
		var shop_view := host.get_node("ShopView") as SubViewport
		var mode := shop_view.render_target_update_mode
		shop_view.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		# Draw from the live render target. No full-size readback + re-upload of the shop.
		card.moment = shop_view.get_texture()
		if shop_view.render_target_update_mode == SubViewport.UPDATE_DISABLED:
			shop_view.render_target_update_mode = mode
	if not card.moment or topic == "compare":
		card.opening = load("res://assets/premium/cards/opening.webp")
		if not card.moment: card.moment = card.opening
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
			var left := 106+side*437
			var frame := opening if side == 0 else moment
			draw_texture_rect(frame,Rect2(left,764,421,458),false)
			var label := tr("before") if side == 0 else tr("after")
			draw_string(ThemeDB.fallback_font,Vector2(left,1300),label,HORIZONTAL_ALIGNMENT_CENTER,421,46,MINT)
	else:
		# Crop uniformly to fill the postcard window with the actual shop at share time.
		var height := moment.get_width()*600.0/894.0
		draw_texture_rect_region(moment,Rect2(93,737,894,600),Rect2(0,(moment.get_height()-height)*0.5,moment.get_width(),height))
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

extends SceneTree

var passed := 0
var failed := 0

func check(ok: bool, message: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		printerr("FAIL ",message)

func _initialize() -> void:
	run.call_deferred()

func layout_frames() -> void:
	await process_frame
	await process_frame

func offer(office: MarketOffice, id: String) -> Button:
	for b in office.offers:
		if office.offers[b][0]==id: return b
	return null

func tap(b: Button) -> void:
	for down in [true,false]:
		var e := InputEventMouseButton.new()
		e.position = b.get_global_rect().get_center()
		e.button_index=MOUSE_BUTTON_LEFT
		e.pressed=down
		root.push_input(e,true)

func run() -> void:
	var game := preload("res://scenes/main/shop.tscn").instantiate()
	game.save_prefix=""
	root.add_child(game)
	var s: StoreLedger=game.world.ledger
	var office: MarketOffice=game.office
	s.reduced_motion=true
	for lang: String in ["en","tr"]:
		s.language=lang
		game._settings_changed()
		for display: Vector2i in [Vector2i(720,1280),Vector2i(1080,1920),Vector2i(1080,2400),Vector2i(1179,2556),Vector2i(1440,3200)]:
			root.size=display
			await layout_frames()
			game._layout()
			for page: String in ["staff","upgrade","wing","product","settings","customize","missions","badges","stats","cards"]:
				var panel: ManagementSheet
				if page in ["missions","badges","stats","cards"]:
					game._open_journal(page)
					panel=game.journal
				else:
					game._open_office(page)
					panel=office
				await layout_frames()
				check(panel.visible and game.sheet.get_global_rect().encloses(panel.get_global_rect()),page+" fits safe layout")
				check(panel.scroll.size.x>0 and panel.scroll.size.y>200 and panel.rows.size.x<=panel.scroll.size.x+1,"scroll width "+page)
				check(panel.close.size.x>=60 and panel.modulate.a==1,"accessible close and reduced motion")
				if page=="staff" or page=="upgrade" or page=="product":
					for b: Button in office.offers:
						var id:=String(office.offers[b][0])
						if b.has_meta("price"):
							check(int(b.get_meta("price"))==s.price(page,id),"ledger price")
							var rail := b.get_parent()
							var amount:=rail.get_child(0).get_child(0).get_child(1) as Label
							check(amount.text==str(s.price(page,id)) and amount.get_line_count()==1,"single-line exact price")
							check(rail.get_global_rect().encloses(amount.get_global_rect()),"amount fits")
				if page=="product":
					check(office.offers.size()==11,"all product licenses")
					panel.scroll.scroll_vertical=100000
					await layout_frames()
					check(panel.scroll.scroll_vertical>0 and panel.scroll.get_global_rect().intersects(offer(office,"electronics").get_global_rect()),"last license reachable")
				panel.close.pressed.emit()
				check(not panel.visible,"close returns to market")
	s.xp=0
	s.sales=0
	game._open_office("staff")
	var b:=offer(office,"cashier")
	check(b.disabled and b.text==TranslationServer.translate("need_level")%s.required_level("staff","cashier"),"level lock")
	s.sales=130
	s.xp=130
	s.units_sold=150
	s.money=285
	office.refresh(true)
	b=offer(office,"cashier")
	check(b.disabled and b.text==TranslationServer.translate("mg_funds"),"delivery float protected")
	s.money=10000
	office.refresh()
	await layout_frames()
	check(not b.disabled and b.text==TranslationServer.translate("mg_hire"),"cashier available")
	var balance:=s.money
	tap(b)
	check(b.text==TranslationServer.translate("confirm_offer") and s.money==balance,"first tap confirms")
	tap(b)
	check(s.staff.get("cashier",0)==1 and s.money==balance-285,"real input hires once")
	office.set_training(true)
	b=offer(office,"cashier")
	check(office.offers.size()==1 and int(b.get_meta("price"))==570,"training filters employed staff")
	for rank in [1,2]:
		office.wait_until=0
		b=offer(office,"cashier")
		b.pressed.emit()
		b.pressed.emit()
	check(s.staff.cashier==3 and offer(office,"cashier").disabled and offer(office,"cashier").text==TranslationServer.translate("mg_max"),"max skill")
	office.open("upgrade")
	b=offer(office,"stride")
	check(b.get_meta("price")==45,"first upgrade")
	office.wait_until=0
	b.pressed.emit()
	check(s.upgrades.get("stride",0)==1 and offer(office,"stride").get_meta("price")==90,"next benefit and price")
	office.open("wing")
	await layout_frames()
	var plan:=office.rows.get_child(0) as DepartmentPlan
	plan.queue_redraw()
	var arrow:=InputEventAction.new()
	arrow.action="ui_right"
	arrow.pressed=true
	plan._gui_input(arrow)
	check(plan.selected==2 and s.wings==1,"department selection previews without purchase")
	office.open("settings")
	var slider:=office.find_children("*","HSlider",true,false)[0] as HSlider
	slider.value=35
	check(int(s.style.values.master)==35,"volume uses saved preference")
	var snapshot:=ShopSave.new("user://ui411-%d"%OS.get_process_id())
	var restored:=StoreLedger.new()
	check(snapshot.save(s) and snapshot.restore(restored) and restored.style.values.master==35 and restored.staff==s.staff and restored.money==s.money,"schema round trip")
	for ext: String in [".0",".1"]:
		if FileAccess.file_exists(snapshot.base+ext): DirAccess.remove_absolute(snapshot.base+ext)
	game.queue_free()
	await layout_frames()
	print("Management UI: ",passed," passed, ",failed," failed")
	quit(int(failed>0))

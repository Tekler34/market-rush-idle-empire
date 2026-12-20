extends "res://tests/management_ui.gd"

const BREAD := "rack/bread"
const POS := Vector2(360,252)
const NEW_TILL := Vector2(540,648)
var game: Control
var world: ShopWorld
var book: ShopSave

func fixture(key: String) -> ShopFixture:
	for item in world.fixtures:
		if ShopLayout.key_for(item)==key: return item
	return null

func compatibility(s: StoreLedger) -> void:
	var old := book.snapshot(s)
	old.erase("layout")
	var body := JSON.stringify(old)
	var file := FileAccess.open(book.base+".0",FileAccess.WRITE)
	file.store_string(JSON.stringify({"body":body,"generation":1,"digest":("1|"+body).sha256_text()}))
	file.close()
	var fresh := StoreLedger.new()
	check(book.restore(fresh) and fresh.layout.changes.is_empty() and fresh.stock==s.stock,"legacy 4")
	for json in [{"lane/1":[540,648]},{"rack/eggs":[360,252]},{"rack/bread":[360,0]},
			{"rack/bread":[360,252.1]},{"rack/bread":[360,251]},{"rack/bread":[360]},
			{"lane/0":[126,180]},{"dock/bread":[360,252],"rack/bread":[360,252]},[],null]:
		check(ShopLayout.decode(json,s.stock,1)==null,"reject "+str(json))

func start_editor() -> void:
	tap(game.navigation[0])
	for i in 26: await process_frame
	var layout_tab: Button = game.office.buttons.get_child(2)
	tap(layout_tab)
	check(layout_tab.is_inside_tree() and game.planner == null, "layout tab stays attached while handling input")
	await layout_frames()
	check(game.planner!=null and not world.can_process(),"floor frozen")
	check(game.planner.view==world.get_viewport(),"one shop viewport")
	check(game.planner.save.disabled,"no empty save")
	check(game.planner.footer.get_global_rect().end.y<=game.sheet.get_global_rect().end.y,"safe bottom")

func move_to(key: String, target: Vector2) -> void:
	var editor: Control = game.planner
	for down in [true,false]:
		var e := InputEventMouseButton.new()
		var point: Vector2 = editor.draft.at(key) if down else target
		e.position = editor.get_global_transform()*(editor.focus*point-Vector2(0,46))
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		root.push_input(e,true)
	await layout_frames()

func ui(s: StoreLedger) -> void:
	var start := fixture(BREAD).position
	await start_editor()
	var editor: Control = game.planner
	check(editor.title.text==tr("plan_title") and editor.title.text!="plan_title","localized title")
	await move_to(BREAD,POS)
	check(editor.draft.at(BREAD)==POS and fixture(BREAD).position==start,"draft only")
	check(fixture(BREAD).visual.position==POS-start and s.layout.changes.is_empty(),"render only")
	check(fixture(BREAD).inlay.global_position.is_equal_approx(POS+Vector2(0,-18)),"baked trim follows draft")
	await move_to("rack/milk",POS)
	check(editor.save.disabled and editor.problem=="plan_space" and editor.history.size()==1,"occupied")
	tap(editor.undo)
	check(editor.problem=="" and editor.draft.at(BREAD)==POS,"clear warning")
	tap(editor.undo)
	check(editor.save.disabled and editor.history.is_empty(),"undo")
	check(fixture(BREAD).inlay.global_position.is_equal_approx(start+Vector2(0,-18)),"undo restores trim")
	await move_to(BREAD,POS)
	editor.back()
	check(editor.dim.visible,"check before discard")
	editor.back()
	check(not editor.dim.visible,"continue editing")
	tap(editor.save)
	await layout_frames()
	check(game.planner==null and world.can_process() and fixture(BREAD).position==POS,"applied")
	check(fixture(BREAD).visual.position==Vector2.ZERO and world.shelf_points.bread==POS+ShopFixture.APPROACH,"anchor")
	check(fixture(BREAD).inlay.global_position.is_equal_approx(POS+Vector2(0,-18)),"committed trim")
	check(world.get_viewport().render_target_update_mode==SubViewport.UPDATE_ALWAYS,"resumed")
	root.size = Vector2i(720,1600)
	s.language = "en"
	s.reduced_motion = true
	game._settings_changed()
	await layout_frames()
	await start_editor()
	tap(game.planner.reset)
	check(game.planner.draft.changes.is_empty(),"section defaults")
	game.planner.finish(false)
	await layout_frames()
	check(s.layout.at(BREAD)==POS and fixture(BREAD).position==POS,"cancel preserves layout")
	await start_editor()
	var closing: Control = game.planner
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(is_instance_valid(closing) and closing.is_inside_tree(), "native back keeps editor attached during notification")
	await layout_frames()
	check(game.planner == null and not is_instance_valid(closing) and world.can_process(), "native back releases editor and resumes play")
	check(fixture(BREAD).position == POS and s.layout.at(BREAD) == POS, "native back preserves saved shelf")
	await start_editor()
	var close_button: Button = game.planner.close
	tap(close_button)
	check(close_button.is_inside_tree(), "close target stays attached during dispatch")
	await layout_frames()
	check(game.planner == null and not is_instance_valid(close_button) and world.can_process(), "close releases editor and resumes play")

func route_tests(s: StoreLedger) -> void:
	var guest := world.pool[0]
	if not guest.active: guest.enter(true)
	guest.set_physics_process(false)
	guest.favorite = "bread"
	guest.state = MarketShopper.State.SELECTING
	guest.dwell = 0
	s.stock.bread = 5
	guest.think(0.15)
	var ticket := guest.ticket_id
	check(s.tickets[ticket].hold=="bread","reservation")
	var draft := ShopLayout.new()
	var fault := ShopSave.new(book.base)
	fault.read_only = true
	check(world.commit_layout(draft,fault)=="plan_failed","storage failure")
	check(s.layout.at(BREAD)==POS and world.routes_open(s.layout) and fixture(BREAD).position==POS,"restore graph after failed write")
	check(world.commit_layout(draft,book)=="","restore default with live reservation")
	check(s.tickets[ticket].hold=="bread" and s.stock.bread==5 and guest.route[-1]==world.shelf_points.bread+Vector2((ticket%3-1)*31,0),"fresh route and same reservation")
	check(s.collect(ticket),"collect")
	guest._to_queue()
	guest.state = MarketShopper.State.QUEUEING
	guest.start_payment()
	draft.set_at("lane/0",NEW_TILL)
	var money := s.money
	check(world.commit_layout(draft,book)=="" and s.slot(ticket)==0,"preserve queue")
	check(guest.state==MarketShopper.State.TO_CHECKOUT and guest.route[-1]==s.layout.queue(0,0),"rejoin moved till")
	check(s.money==money and s.stock.bread==4,"no free sale")
	guest.position = guest.route[-1]
	guest.state = MarketShopper.State.QUEUEING
	world.serve(guest,1.0)
	check(s.money==money+5 and s.checkout(ticket)==0,"one receipt")
	s.money = 80000
	s.sales = 500
	s.units_sold = 650
	s.xp = 500
	check(s.buy("staff","stocker",0),"hire")
	var worker: MarketEmployee = world.workers.stocker
	worker._choose()
	var lock := worker.key
	check(worker.job==MarketEmployee.Job.RECEIVE and lock!="","active worker")
	var moved := false
	var station := ShopLayout.DOCK+worker.product
	for y in range(180,540,18):
		var p := Vector2(144,y)
		if draft.issue(station,p)!="" or p==draft.at(station): continue
		draft.set_at(station,p)
		if world.commit_layout(draft,book)!="": continue
		check(worker.key==lock and worker.path[-1]==p+ShopFixture.APPROACH,"same task, moved dock")
		moved = true
		break
	check(moved,"receiving can be moved")
	for i in 5:
		if i>0: check(s.buy("wing","east",i),"expand")
		for id: String in ShopRules.WINGS[i]:
			if not s.stock.has(id): check(s.buy("product",id,0),"license "+id)
		check(world.routes_open(s.layout),"all stations, offsets and queues "+str(i))
		check(world.customer_limit==5+2*i and CustomerTypes.DATA.size()==10,"unchanged customers")
		var area := DepartmentLayout.bounds(i+1).merge(DepartmentLayout.APRON)
		var previous := Vector2i((area.end/12).ceil()-(area.position/12).floor())
		var cells := world.aisles.grid.region.get_area()
		print("stage ",i+1," grid ",previous.x*previous.y," -> ",cells)
		check(cells*2<previous.x*previous.y,"under half as many path nodes")
		for item in world.fixtures:
			check(item.position==s.layout.at(ShopLayout.key_for(item)) and item.z_index==world.room.depth(item.position),"stable feet and depth")
	draft.set_at("rack/frozen",DepartmentLayout.origin(4)+Vector2(360,270))
	check(world.commit_layout(draft,book)=="","cold section")
	var fresh := StoreLedger.new()
	check(ShopSave.new(book.base).restore(fresh) and fresh.layout.changes==draft.changes,"cold restart")
	check(fresh.wings==5 and fresh.stock==s.stock and fresh.money==s.money and fresh.staff==s.staff,"progress")
	check(fresh.layout.head(0)==NEW_TILL+ShopFixture.APPROACH,"lane remains moved")

func run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(720,1280)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(720,1280)
	game = preload("res://scenes/main/start.tscn").instantiate()
	game.save_prefix = ""
	world = game.get_node("ShopView/Store")
	world.seed_override = 17
	root.add_child(game)
	await layout_frames()
	book = ShopSave.new("user://layout-test-"+str(Time.get_ticks_usec()))
	var s := world.ledger
	compatibility(s)
	tap(game.front.preferences)
	await layout_frames()
	check(game.office.visible and game.office.tab=="settings","front settings")
	check(not game.world_image and world.built_wings==0 and world.aisles.grid.region.get_area()==0,"no map allocation")
	check(not game.front.dock.visible and world.get_viewport().size==Vector2i(2,2),"no floor target")
	game.office.open("customize")
	check(game.office.rows.get_child_count()==16,"customization without actors")
	game._close_office()
	await layout_frames()
	check(not game.office and game.front.dock.visible and not game.sheet.visible,"release standalone settings")
	s.language = "tr"
	game._settings_changed()
	game._enter_shop()
	world.next_spawn = 10000
	world.set_physics_process(false)
	await layout_frames()
	await ui(s)
	route_tests(s)
	for suffix in [".0",".1"]:
		if FileAccess.file_exists(book.base+suffix): DirAccess.remove_absolute(book.base+suffix)
	game.queue_free()
	for i in 6: await process_frame
	print("Layout: %d passed, %d failed"%[passed,failed])
	quit(int(failed>0))

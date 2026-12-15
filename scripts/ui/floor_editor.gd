extends Control
## A temporary control over the actual shop. Only the painted children move
## during preview. No ticket, collision or saved position changes until Save.
signal finished(applied: bool)
const K := ShopFixture.Kind
const MAX_UNDO := 20
const MAP := PremiumRoom.VIEW
var world: ShopWorld
var view: SubViewport
var surface: TextureRect
var persistence: ShopSave
var draft: ShopLayout
var history: Array[Dictionary] = []
var wing := 0
var selected: ShopFixture
var candidate := Vector2.ZERO
var problem := ""
var focus := Transform2D.IDENTITY
var pressed_at := Vector2.ZERO
var grab := Vector2.ZERO
var pointer := -1
var dragging := false
var grid := Node2D.new()
var concealed: Array[Node2D] = []
var header := Panel.new()
var footer := Panel.new()
var title := Label.new()
var counter := Label.new()
var hint := Label.new()
var caption := Label.new()
var badge := TextureRect.new()
var save := Button.new()
var undo := Button.new()
var reset := Button.new()
var confirm := Panel.new()
var dim := ColorRect.new()
var idle_icon: Texture2D
var previous := Button.new()
var next := Button.new()
var close := Button.new()
var leaving := false

func _place(parent: Control, control: Control, rect: Rect2) -> void:
	parent.add_child(control)
	control.position = rect.position
	control.size = rect.size
	control.mouse_filter = MOUSE_FILTER_STOP if control is Button else MOUSE_FILTER_IGNORE

func _text(parent: Control, label: Label, rect: Rect2, px: int, tint: String) -> void:
	ManagementSheet.letter(label,px,Color(tint))
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_place(parent,label,rect)

func _button(parent: Control, b: Button, rect: Rect2, text: String, color: String, tap: Callable) -> void:
	_place(parent,b,rect)
	PlayHud.control(b,24,color)
	b.add_theme_stylebox_override("disabled",ManagementSheet.slab("#546d88","#30486e",25,6))
	b.add_theme_color_override("font_disabled_color",Color("#e1edf9"))
	b.text = text
	b.pivot_offset = rect.size*0.5
	b.pressed.connect(tap)
	if not world.ledger.reduced_motion:
		b.button_down.connect(func() -> void: b.scale = Vector2.ONE*0.96)
		b.button_up.connect(func() -> void: b.scale = Vector2.ONE)

func _build() -> void:
	_place(self,header,Rect2(16,16,688,122))
	PlayHud.plate(header,"#163766","#91dfef",32)
	PlayHud.picture(header,PlayHud.Motif.MAP,Rect2(-4,2,115,115))
	_text(header,title,Rect2(120,12,464,45),34,"#ffffff")
	title.text = tr("plan_title")
	_text(header,counter,Rect2(119,59,470,44),23,"#ffd774")
	_place(header,close,Rect2(585,14,89,89))
	close.icon = load(ManagementSheet.ART+"close.png")
	close.expand_icon = true
	close.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	close.accessibility_name = tr("plan_close")
	PlayHud.quiet(close)
	close.pressed.connect(back)
	_button(self,previous,Rect2(14,0,86,85),"‹","team",_visit.bind(-1))
	_button(self,next,Rect2(620,0,86,85),"›","team",_visit.bind(1))
	for b in [previous,next]:
		b.add_theme_font_size_override("font_size",42)
		b.visible = world.ledger.wings>1
	previous.accessibility_name = tr("plan_earlier")
	next.accessibility_name = tr("plan_next")
	_place(self,footer,Rect2(16,0,688,221))
	PlayHud.plate(footer,"#fffae9","#ffc256",32)
	idle_icon = load(ManagementSheet.ART+"shelf.png")
	ManagementSheet.illustration(badge)
	_place(footer,badge,Rect2(14,6,106,106))
	_text(footer,caption,Rect2(132,10,537,46),28,"#153965")
	_text(footer,hint,Rect2(132,54,537,52),21,"#245779")
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_button(footer,undo,Rect2(15,115,191,86),tr("plan_undo"),"team",rewind)
	_button(footer,reset,Rect2(218,115,209,86),tr("plan_reset"),"upgrade",restore_section)
	_button(footer,save,Rect2(439,115,232,86),tr("plan_save"),"market",apply)
	dim.color = Color("#081931ad")
	add_child(dim)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_place(dim,confirm,Rect2(45,0,630,206))
	PlayHud.plate(confirm,"#193b72","#84def5",30)
	var question := Label.new()
	_text(confirm,question,Rect2(10,15,610,64),30,"#ffffff")
	question.text = tr("plan_revert")
	question.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_button(confirm,Button.new(),Rect2(20,94,323,86),tr("plan_keep"),"team",dim.hide)
	_button(confirm,Button.new(),Rect2(355,94,255,86),tr("plan_discard"),"upgrade",finish.bind(false))
	dim.hide()

func begin(shop: ShopWorld, image: TextureRect, saves: ShopSave) -> void:
	world = shop
	surface = image
	view = shop.get_viewport() as SubViewport
	persistence = saves
	draft = shop.ledger.layout.copy()
	wing = clampi(DepartmentLayout.department(shop.keeper.position),0,shop.ledger.wings-1)
	grid.draw.connect(_grid)
	shop.actors.add_child(grid)
	grid.z_index = 5
	for child in shop.get_children():
		if child is Node2D and child.visible and child.has_meta("floor_effect"):
			concealed.append(child)
			child.hide()
	for actor in shop.room.walkers:
		if actor.visible:
			concealed.append(actor)
			actor.hide()
	for pin in shop.room.map_pins: pin.hide()
	for f in shop.fixtures:
		f.editing = true
		f.queue_redraw()
		f.plate.hide()
		if f.marker: f.marker.hide()
		if f.display:
			f.display.settle()
			f.display.modulate.a = 1.0
			f.category_sign.modulate.a = 1.0
			f.category_sign.show()
		if f.delivery_icon: f.delivery_icon.show()
		if f.lane_sign: f.lane_sign.show()
	_build()
	frame()
	_refresh()

func frame() -> void:
	cancel_drag()
	size = get_parent().size
	footer.position.y = size.y-239
	confirm.position.y = (size.y-confirm.size.y)*0.5
	var mid := (footer.position.y+144)*0.5
	previous.position.y = mid-42
	next.position.y = mid-42
	# Fit a single department into the free region, even for a five-cell save.
	var bounds := DepartmentLayout.projected_bounds(1,MAP)
	var factor := minf(674.0/bounds.size.x,(footer.position.y-165)/bounds.size.y)
	var origin := DepartmentLayout.origin(wing)
	focus = Transform2D(MAP.x*factor,MAP.y*factor,Vector2(360,mid)-(MAP*origin+bounds.get_center())*factor)
	var ratio := Vector2(view.size)/surface.size
	view.canvas_transform = Transform2D(focus.x*ratio,focus.y*ratio,(focus.origin-surface.position)*ratio)
	world.room.district.update_road_view(view)
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	counter.text = tr("dept_%d"%wing)+"    ·    "+tr("plan_steps")%[wing+1,world.ledger.wings]
	grid.queue_redraw()
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	queue_redraw()

func _visit(direction: int) -> void:
	if pointer>=0: return
	cancel_drag()
	selected = null
	wing = wrapi(wing+direction,0,world.ledger.wings)
	frame()
	_refresh()

func _paint(f: ShopFixture, feet: Vector2) -> void:
	f.visual.position = feet-f.position
	f.ground_shade.position = feet+Vector2(6,-21)
	f.z_index = world.room.depth(feet)
	view.render_target_update_mode = SubViewport.UPDATE_ONCE

func _refresh(note := "") -> void:
	var dirty := draft.changes!=world.ledger.layout.changes
	var changed := false
	for key: String in draft.changes:
		if ShopLayout.wing_of(key)==wing: changed = true
	undo.disabled = history.is_empty() and problem==""
	reset.disabled = not changed
	save.disabled = not dirty or problem!=""
	if selected:
		var id := selected.product
		if selected.kind==K.TILL:
			caption.text = tr("go_till")%(wing+1)
			badge.texture = selected.art.texture
		else:
			caption.text = tr("p_"+id) if selected.kind==K.SHELF else tr("crate_for")%tr("p_"+id)
			badge.texture = load(world.ledger.catalog.products[id].icon if selected.kind==K.SHELF else world.ledger.catalog.products[id].crate)
	else:
		caption.text = tr("plan_idle")
		badge.texture = idle_icon
	var message := note
	if message=="": message = "plan_guide" if not selected else "plan_place"
	hint.text = tr(problem if problem!="" else message)
	hint.add_theme_color_override("font_color",Color("#ae3021" if problem!="" else "#205875"))
	grid.queue_redraw()
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	queue_redraw()

func _pick(point: Vector2) -> ShopFixture:
	var best: ShopFixture
	for f in world.fixtures:
		if f.lane!=wing: continue
		var sprite := f.display.rack if f.display else f.art
		var pixel := (point-surface.position)*Vector2(view.size)/surface.size
		var local := sprite.get_global_transform_with_canvas().affine_inverse()*pixel
		if sprite.get_rect().has_point(local) and (not best or f.z_index>best.z_index):
			best = f
	return best

func _down(point: Vector2) -> void:
	if pointer>=0: return
	cancel_drag()
	var hit := _pick(point)
	if hit: selected = hit
	if not selected: return
	var feet := draft.at(ShopLayout.key_for(selected))
	pressed_at = point
	grab = focus.affine_inverse()*point-feet if hit else Vector2.ZERO
	candidate = feet
	dragging = not hit
	pointer = 0
	if dragging: _move(point)
	else: _refresh()

func _move(point: Vector2) -> void:
	if pointer<0 or not selected: return
	if not dragging and point.distance_squared_to(pressed_at)<64: return
	dragging = true
	var key := ShopLayout.key_for(selected)
	var target := ShopLayout.snap(key,focus.affine_inverse()*point-grab)
	if candidate==target: return
	candidate = target
	problem = draft.issue(key,target)
	_paint(selected,target)
	_refresh("plan_valid")

func _up() -> void:
	if pointer<0: return
	pointer = -1
	if not selected or not dragging: return
	dragging = false
	var key := ShopLayout.key_for(selected)
	if not problem.is_empty():
		_paint(selected,draft.at(key))
		_refresh()
		return
	if draft.at(key)==candidate:
		_refresh()
		return
	_remember(key)
	draft.set_at(key,candidate)
	_floor()
	_refresh("plan_valid")

func _remember(key: String) -> void:
	if history.size()>=MAX_UNDO: history.pop_front()
	history.append({"values":draft.changes.duplicate(),"wing":wing,"key":key})

func _floor() -> void:
	world.room.layout = draft
	world.room.queue_redraw()
	view.render_target_update_mode = SubViewport.UPDATE_ONCE

func cancel_drag() -> void:
	pointer = -1
	dragging = false
	problem = ""
	if selected:
		candidate = draft.at(ShopLayout.key_for(selected))
		_paint(selected,candidate)
		_refresh()

func _redraw_all() -> void:
	for f in world.fixtures: _paint(f,draft.at(ShopLayout.key_for(f)))
	_floor()

func rewind() -> void:
	if pointer>=0: return
	if problem!="":
		cancel_drag()
		return
	if history.is_empty(): return
	var item: Dictionary = history.pop_back()
	draft.changes = item.values
	wing = int(item.wing)
	selected = null
	for f in world.fixtures:
		if ShopLayout.key_for(f)==item.key: selected = f
	_redraw_all()
	frame()
	_refresh()

func restore_section() -> void:
	if pointer>=0: return
	_remember("")
	selected = null
	problem = ""
	for key: String in draft.changes.keys():
		if ShopLayout.wing_of(key)==wing: draft.changes.erase(key)
	_redraw_all()
	_refresh("plan_original")

func apply() -> void:
	if pointer>=0 or save.disabled: return
	problem = world.commit_layout(draft,persistence)
	if problem!="":
		_refresh()
		return
	finish(true)

func back() -> void:
	if dim.visible:
		dim.hide()
		return
	cancel_drag()
	if draft.changes!=world.ledger.layout.changes:
		dim.show()
	else:
		finish(false)

func finish(applied: bool) -> void:
	if leaving: return
	leaving = true
	for f in world.fixtures:
		f.editing = false
		f.queue_redraw()
		_paint(f,f.position)
	world.room.layout = world.ledger.layout
	world.room.queue_redraw()
	grid.hide()
	grid.queue_free()
	for actor in concealed:
		if is_instance_valid(actor): actor.show()
	for pin in world.room.map_pins: pin.visible = world.room.overview
	world.room.occlusion_timer = 0
	world.room.track(view,world.keeper.position,0.0,true)
	finished.emit(applied)

func _gui_input(event: InputEvent) -> void:
	# The project's mouse emulation supplies the same captured pointer for
	# desktop and Android. Do not process raw touch again as a second move.
	if dim.visible or leaving: return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:
			if event.position.y>141 and event.position.y<footer.position.y: _down(event.position)
		elif event.canceled: cancel_drag()
		else:
			_move(event.position)
			_up()
		accept_event()
	elif event is InputEventMouseMotion and pointer>=0:
		_move(event.position)
		accept_event()

func _grid() -> void:
	if not world: return
	var start := DepartmentLayout.origin(wing)
	var cell := DepartmentLayout.CELL
	var outline := PackedVector2Array()
	for c: Vector2 in [Vector2.ZERO,Vector2(cell.x,0),cell,Vector2(0,cell.y),Vector2.ZERO]:
		outline.append(start+c)
	grid.draw_polyline(outline,Color("#13454a99"),7,true)
	grid.draw_polyline(outline,Color("#fff6a7"),3,true)
	if not selected: return
	if dragging:
		for x in range(54,740,54):
			grid.draw_line(start+Vector2(x,84),start+Vector2(x,900),Color("#eaffe98a"),2,true)
		for y in range(108,900,54):
			grid.draw_line(start+Vector2(30,y),start+Vector2(726,y),Color("#eaffe98a"),2,true)
	var ok := problem==""
	var tone := Color("#28efbc" if ok else "#ff5b4e")
	var target := candidate if dragging else draft.at(ShopLayout.key_for(selected))
	var foot := ShopFixture.FOOTPRINT.grow(14)
	var rim := PackedVector2Array()
	for corner: Vector2 in [foot.position,Vector2(foot.end.x,foot.position.y),foot.end,Vector2(foot.position.x,foot.end.y),foot.position]:
		rim.append(target+corner)
	grid.draw_polyline(rim,Color("#113d57"),13,true)
	grid.draw_polyline(rim,tone,8,true)

func _draw() -> void:
	if not selected: return
	var ok := problem==""
	var tone := Color("#28efbc" if ok else "#ff5b4e")
	var target := candidate if dragging else draft.at(ShopLayout.key_for(selected))
	var at := focus*target+Vector2(0,17)
	draw_circle(at,18,Color("#103454"),true,-1,true)
	if ok:
		draw_polyline(PackedVector2Array([at+Vector2(-9,0),at+Vector2(-2,7),at+Vector2(10,-7)]),tone,5,true)
	else:
		for d in [-1,1]: draw_line(at+Vector2(-8,d*8),at+Vector2(8,-d*8),tone,5,true)

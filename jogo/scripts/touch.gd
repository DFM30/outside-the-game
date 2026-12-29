extends Control
const Catalog=preload("res://scripts/art_catalog.gd")
## Interface multitouch no viewport lógico de 960 x 540.
signal action_pressed(action: String)
var active := false
var stick_id := -1
var axis := Vector2.ZERO
var running := false
var run_id := -1
var special_available := false
var special_ready := false
var radiance_available:=false
var radiance_ready:=false
var lamp_on := true
var stick_center := Vector2(110,435)
const BUTTONS = {"radiance":Vector2(158,230),"attack":Vector2(875,442), "interact":Vector2(760,462), "dash":Vector2(875,340), "run":Vector2(242,468), "lantern":Vector2(72,313), "inventory":Vector2(158,313), "special":Vector2(760,350)}
const RADII = {"radiance":36.0,"attack":48.0,"interact":43.0,"dash":43.0,"run":38.0,"lantern":36.0,"inventory":36.0,"special":40.0}
const CAPTIONS = {"radiance":"PULSO","attack":"GOLPE","interact":"AÇÃO","dash":"ESQUIVA","run":"CORRER","lantern":"LUZ","inventory":"MOCHILA","special":"ESPECIAL"}
var held := {}

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	enable(false)

func reset_contacts() -> void:
	stick_id = -1
	run_id = -1
	axis = Vector2.ZERO
	running = false
	held.clear()
	queue_redraw()

func enable(value: bool) -> void:
	active = value
	visible = value
	set_process_input(value)
	reset_contacts()

func set_context(special: bool, ready_now: bool, light: bool) -> void:
	if special_available != special or special_ready != ready_now or lamp_on != light:
		special_available = special
		special_ready = ready_now
		lamp_on = light
		queue_redraw()

func set_radiance(available:bool,ready_now:bool):
	if radiance_available!=available or radiance_ready!=ready_now:
		radiance_available=available
		radiance_ready=ready_now
		queue_redraw()

func _input(event: InputEvent) -> void:
	if not active: return
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.distance_to(stick_center) <= 78 and stick_id == -1:
				stick_id = event.index
				update_axis(event.position)
				get_viewport().set_input_as_handled()
				return
			for action in BUTTONS:
				if action == "special" and not special_available: continue
				if action=="radiance" and not radiance_available: continue
				if event.position.distance_to(BUTTONS[action]) > RADII[action]: continue
				held[event.index] = action
				get_viewport().set_input_as_handled()
				if action == "run":
					if run_id == -1:
						run_id = event.index
						running = true
				else:
					action_pressed.emit(action)
				queue_redraw()
				return
		else:
			if event.index == stick_id:
				stick_id = -1
				axis = Vector2.ZERO
				get_viewport().set_input_as_handled()
			if held.has(event.index):
				held.erase(event.index)
				if event.index == run_id:
					run_id = -1
					running = false
				get_viewport().set_input_as_handled()
			queue_redraw()
	elif event is InputEventScreenDrag:
		if event.index == stick_id:
			update_axis(event.position)
			get_viewport().set_input_as_handled()
		elif held.has(event.index):
			get_viewport().set_input_as_handled()

func update_axis(p: Vector2) -> void:
	axis = ((p-stick_center)/48.0).limit_length(1.0)
	if axis.length() < 0.12: axis = Vector2.ZERO
	queue_redraw()

func _draw() -> void:
	if not active: return
	var ink := Color(0.85,0.80,0.92,0.77)
	draw_circle(stick_center,72,Color(0.04,0.05,0.09,0.62))
	draw_arc(stick_center,72,0,TAU,48,ink,2,true)
	draw_circle(stick_center+axis*43,28,Color(0.55,0.43,0.72,0.82))
	var font := ThemeDB.fallback_font
	for action in BUTTONS:
		if action == "special" and not special_available: continue
		if action=="radiance" and not radiance_available: continue
		var p: Vector2 = BUTTONS[action]
		var r: float = RADII[action]
		var lit: bool = held.values().has(action) or (action == "lantern" and lamp_on)
		var edge := Color("d8b780") if action == "special" else ink
		if action=="radiance": edge=Color("ffdb81") if radiance_ready else Color("77717a")
		if action == "special" and not special_ready: edge = Color("77717a")
		draw_circle(p,r,Color(0.33,0.22,0.44,0.86) if lit else Color(0.09,0.07,0.14,0.79))
		draw_arc(p,r,0,TAU,40,edge,2,true)
		var caption: String = CAPTIONS[action]
		var w := font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x
		var icon_name:String={"attack":"attack","interact":"interact","dash":"dash","run":"dash","lantern":"lantern","inventory":"backpack","special":"radiance","radiance":"radiance"}.get(action,"")
		var tex:=Catalog.get_texture("v3","ui_"+icon_name)
		if tex!=null:
			draw_texture_rect(tex,Rect2(p+Vector2(-14,-25),Vector2(28,28)),false,Color(1,1,1,1 if action!="radiance" or radiance_ready else 0.5))
			draw_string(font,p+Vector2(-w/2,18),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("f0e7f5"))
		else: draw_string(font,p+Vector2(-w/2,5),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("f0e7f5"))

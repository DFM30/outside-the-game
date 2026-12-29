extends RefCounted
const Catalog=preload("res://scripts/art_catalog.gd")
static func style(g,bg: Color, border: Color, radius: int = 6) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(1)
	s.set_corner_radius_all(radius)
	s.shadow_color=Color(0.02,0.01,0.05,0.35)
	s.shadow_size=3
	s.shadow_offset=Vector2(0,2)
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	return s

static func label(g,parent: Node, text: String, pos: Vector2, size: Vector2, font_size: int = 18, color: Color = Color("e0d9d9")) -> Label:
	var l := Label.new()
	l.position = pos
	l.size = size
	l.text = text
	l.add_theme_font_size_override("font_size",font_size)
	l.add_theme_color_override("font_color",Color.WHITE if g.strong_contrast else color)
	if g.strong_contrast:
		l.add_theme_constant_override("outline_size",4)
		l.add_theme_color_override("font_outline_color",Color.BLACK)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

static func button(g,parent: Node, text: String, pos: Vector2, size: Vector2, callback: Callable) -> Button:
	var b := Button.new()
	b.position = pos
	b.size = size
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size",17)
	b.add_theme_stylebox_override("normal",g.style(Color("2d263a"),Color("8b7255"),8))
	b.add_theme_stylebox_override("hover",g.style(Color("40384b"),Color("b7a3bf")))
	b.add_theme_stylebox_override("pressed",g.style(Color("56465c"),Color("d4bfa4")))
	b.add_theme_color_override("font_color",Color("e9e1e3"))
	var icon_id:String=""
	var low:=text.to_lower()
	if low=="mapa" or low.begins_with("mapa "): icon_id="map"
	elif low=="livro": icon_id="book"
	elif low=="configurações": icon_id="settings"
	elif low=="ii": icon_id="pause"
	if not icon_id.is_empty():
		b.icon=Catalog.get_texture("v3","ui_"+icon_id)
		b.add_theme_constant_override("icon_max_width",22)
	b.pressed.connect(callback)
	parent.add_child(b)
	return b

static func panel(g,parent: Node, pos: Vector2, size: Vector2, bg: Color = Color(0.045,0.05,0.08,0.93)) -> Panel:
	var p := Panel.new()
	p.position = pos
	p.size = size
	p.add_theme_stylebox_override("panel",g.style(bg,Color("78634c"),8))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(p)
	return p

static func overlay(g) -> Control:
	var root := Control.new()
	g.ui.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	var shade := ColorRect.new()
	shade.color = Color(0.018,0.022,0.039,0.82)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return root


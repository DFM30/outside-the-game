extends Control
## Cartelas de abertura: uma por crédito, sem dependências externas.
signal finished
const CARDS = [
	["UM OFERECIMENTO", "Sheeps", Color("a98ae0")],
	["UM OFERECIMENTO", "PG dos Sheeps", Color("bfa1ed")],
	["UM OFERECIMENTO", "Ministério Jovem EV", Color("d3ba83")],
	["UM OFERECIMENTO", "Lions", Color("88b9ac")],
	["UM OFERECIMENTO", "Davizeira.https", Color("a3b6df")],
	["APOIO", "Minha mãe", Color("e1b7c4")],
	["DISTRIBUIÇÃO", "Pega ai", Color("d8c79b")]
]
const DURATION := 2.6
const FADE := 0.32
var index := 0
var clock := 0.0
var done := false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS

func advance() -> void:
	if done: return
	index += 1
	clock = 0.0
	if index >= CARDS.size():
		done = true
		hide()
		set_process(false)
		set_process_input(false)
		finished.emit()
	else: queue_redraw()

func _process(delta: float) -> void:
	if done: return
	clock += delta
	if clock >= DURATION: advance()
	queue_redraw()

func _input(event: InputEvent) -> void:
	if done or not visible: return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_ENTER, KEY_SPACE, KEY_ESCAPE]:
			get_viewport().set_input_as_handled()
			advance()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		get_viewport().set_input_as_handled()
		advance()

func centered(value: String, y: float, font_size: int, color: Color) -> void:
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
	draw_string(font,Vector2((size.x-width)/2.0,y),value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,color)

func _draw() -> void:
	if done or index >= CARDS.size(): return
	var card: Array = CARDS[index]
	var accent: Color = card[2]
	var a := clampf(minf(clock/FADE,(DURATION-clock)/FADE),0.0,1.0)
	var mid := size/2.0
	draw_rect(Rect2(Vector2.ZERO,size),Color("0c0b12"))
	for i in range(12):
		var r := 54.0+float(i)*20.0
		draw_arc(mid,r,0,TAU,96,Color(accent,0.025*a),1.0,true)
	centered("O U T S I D E    •    O  E N I G M A",78,15,Color(0.68,0.64,0.73,a))
	centered(str(card[0]),mid.y-82,19,Color(accent,a))
	draw_line(mid+Vector2(-48,-49),mid+Vector2(48,-49),Color(accent,0.7*a),2.0,true)
	centered(str(card[1]),mid.y+10,48,Color(0.96,0.93,0.90,a))
	for i in range(CARDS.size()):
		draw_circle(Vector2(mid.x+(i-3)*18,size.y-74),3.5,Color(accent,0.95 if i==index else 0.19))
	centered("TOQUE PARA AVANÇAR" if OS.has_feature("mobile") else "ENTER / ESPAÇO / CLIQUE  •  AVANÇAR",size.y-34,12,Color("837d91"))

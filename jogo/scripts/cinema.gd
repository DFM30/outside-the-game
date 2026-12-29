extends Control
const Catalog=preload("res://scripts/art_catalog.gd")
## Cutscenes originais em 2D, desenhadas em camadas e sincronizadas aos diálogos.
var game
const Teams = preload("res://scripts/teams.gd")
var mode := "intro"
var clock := 0.0
const BRUNO_DURATION := 2.4
var bruno_clock := 0.0

func reset_scene(scene_mode: String) -> void:
	mode=scene_mode
	clock=0.0
	bruno_clock=0.0

func bruno_arrived() -> bool:
	return bruno_clock>=BRUNO_DURATION

func update_bruno(delta: float) -> void:
	if mode=="ending" and game.dialogue_index>=3:
		bruno_clock=minf(BRUNO_DURATION,bruno_clock+delta)

func bruno_position() -> Vector2:
	return Vector2(870,249).lerp(Vector2(613,307),clampf(bruno_clock/BRUNO_DURATION,0.0,1.0))

func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _process(delta: float) -> void:
	if not visible: return
	clock+=delta
	update_bruno(delta)
	queue_redraw()

const Gate=preload("res://scripts/gate_art.gd")

# Tempo e distância pertencem à cena, independentes do relógio do mapa.
func arrival(i:int)->float:
	return smoothstep(0.0,1.35+0.12*(i%3),clock-0.105*(7-i))

func position_at(i:int,ending:bool)->Vector2:
	var end:=Vector2(132+i*56,300+(i%2)*17)
	if ending: end.x-=24
	var offset:=Vector2(-82,53) if ending else Vector2(-126,10)
	var t:=arrival(i)
	var bend:=sin(t*PI)*(9.0 if i%2 else -11.0)
	return end+offset*(1.0-t)+Vector2(0,bend)

static func stride(distance:float,walking:bool,side:bool,rear:bool)->int:
	var base:=4 if side else (2 if rear else 0)
	return base+(int(distance/12.0)%2 if walking else 0)

func shade(p:Vector2,r:float)->void:
	draw_set_transform(p,0,Vector2(1,0.28))
	draw_circle(Vector2.ZERO,r,Color(0.025,0.018,0.05,0.48))
	draw_set_transform(Vector2.ZERO)

func light(p:Vector2,r:float,col:Color)->void:
	for j in range(1,11):
		draw_circle(p,r*j/10.0,col)

func actor(tex:Texture2D,p:Vector2,size:float,dir:Vector2,distance:float,walking:bool,seed:int,talking:bool)->void:
	var side:=absf(dir.x)>absf(dir.y)
	var frame:=stride(distance,walking,side,dir.y<0)
	var phase:=distance*PI/12
	var mirror:float=-1 if side and dir.x<0 else 1
	var bounce:=0.0
	var lean:=0.0
	if not game.reduced:
		if walking:
			bounce=absf(sin(phase))*3
			lean=0.04*mirror*sin(phase)
		else:
			bounce=sin(clock*2.7+seed)*0.8
			if talking: lean=sin(clock*6)*0.045
	shade(p,size*0.22)
	var rect:=Rect2(-size/2,-size*0.93,size,size)
	var src:=Rect2(frame*128,0,128,128)
	# A sombra projetada reutiliza a silhueta do quadro atual.
	var dx:=0.37 if mode=="ending" or p.x<700 else -0.37
	draw_set_transform_matrix(Transform2D(Vector2(mirror,0),Vector2(dx,-0.22),p))
	draw_texture_rect_region(tex,rect,src,Color(0.03,0.02,0.08,0.32))
	draw_set_transform(p-Vector2(0,bounce),lean,Vector2(mirror,1))
	var tint:=Color("ffe7ce") if mode=="ending" else Color("cedaff").lerp(Color("ffdda6"),smoothstep(350,660,p.x))
	draw_texture_rect_region(tex,rect,src,Color.WHITE if talking else tint)
	draw_set_transform(Vector2.ZERO)

func member(i:int,ending:bool)->void:
	var team:int=game.team if ending else int(i/2.0)
	var id:=i
	if ending and i>=2:
		team=game.rescue[i-2].team
		id=game.rescue[i-2].identity
	elif not ending: id=i%2 if team==game.team else i+2
	var female:bool=game.female if id==0 else (not game.female if id==1 else id%2==1)
	var key:String=["sheeps","bears","eagles","tigers"][team]
	var tex:Texture2D=game.avatar.atlas(game) if id==0 else Catalog.get_texture("v3","hero_"+key+("_f" if female else ""))
	var t:=arrival(i)
	var walking:=t>0 and t<1
	var line:int=game.dialogue_index
	var dir:=Vector2.RIGHT
	var speaking:=false
	if ending:
		if not walking and line<3: dir=Vector2.UP
		speaking=(line==1 and id==1) or (line in [2,3] and team==(game.team+line-1)%4 and id%2==0)
		if speaking and not walking: dir=Vector2.LEFT
	else:
		speaking=id==1 and line in [3,4]
		if not walking and speaking: dir=Vector2.LEFT
		if not walking and line==2 and id>=2: dir=Vector2.LEFT if team>game.team else Vector2.RIGHT
	actor(tex,position_at(i,ending),84,dir,t*(97.64 if ending else 126.4),walking,i,speaking)

func camp()->void:
	for i in range(7):
		var p:=Vector2(535+i*47,223+12*(i%2))
		shade(p,22)
		draw_texture_rect(Catalog.get_texture("v3","prop_tent"),Gate.bounds(Catalog.get_texture("v3","prop_tent"),p,51),false)
	if game.dialogue_index>=2:
		light(Vector2(744,236),37,Color(1,0.45,0.08,0.06))
		for i in range(12):
			var age:=fposmod((0.0 if game.reduced else clock)*0.55+i*0.15,1.8)
			draw_circle(Vector2(744+age*13+sin(age*4+i)*6,234-age*46),4+age*8,Color(0.17,0.15,0.19,0.47*(1-age/1.8)))
	for i in range(2+game.rescue.size()):
		member(i,true)
	if game.dialogue_index>=3:
		var t:=clampf(bruno_clock/BRUNO_DURATION,0,1)
		var p:=bruno_position()
		actor(Catalog.get_texture("v3","hero_bruno"),p,48+42*t,Vector2.LEFT,t*263.46,not bruno_arrived(),9,bruno_arrived())
		draw_string_outline(ThemeDB.fallback_font,p-Vector2(22,51+42*t),"BRUNO",HORIZONTAL_ALIGNMENT_LEFT,-1,13,4,Color("291820"))
		draw_string(ThemeDB.fallback_font,p-Vector2(22,51+42*t),"BRUNO",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("ffe2ac"))

func prologue()->void:
	# A dupla ainda precisa do tutorial. O mesmo portão do mapa permanece fechado.
	var base:=Vector2(803,248)
	for part in Gate.parts(base,74,true,false):
		shade(part.pos,23)
		draw_texture_rect(part.tex,part.bounds,false)
	var flame:=0.0 if game.reduced else sin(clock*5)*4
	light(Vector2(737,233),126+flame,Color(1,0.55,0.12,0.046))
	actor(Catalog.get_texture("v3","guardian_side"),Vector2(680,307),133,Vector2.LEFT,0,false,10,game.dialogue_index in [1,5])
	light(Vector2(655,205),42+flame,Color(1,0.58,0.09,0.046))
	for i in range(8): member(i,false)
	draw_string_outline(ThemeDB.fallback_font,Vector2(32,82),"A NOITE DO ENIGMA",HORIZONTAL_ALIGNMENT_LEFT,-1,30,5,Color("131628"))
	draw_string(ThemeDB.fallback_font,Vector2(32,82),"A NOITE DO ENIGMA",HORIZONTAL_ALIGNMENT_LEFT,-1,30,Color("e8d8bf"))

func crossing(i:int)->float:
	return smoothstep(0,3.1,clock-0.5-i*0.52)

func passage()->void:
	var pan:=1.0 if game.reduced else smoothstep(0,3.8,clock)
	var gate:=Vector2(702-330*pan,247)
	var bg:=Catalog.get_texture("v3","cinema_intro")
	draw_texture_rect(bg,Rect2(-140*pan,-6,1104,368),false)
	# A mata se move mais rápido no primeiro plano.
	for i in range(9):
		var at:=Vector2(766+i*74-364*pan,205+sin(i*2.4)*25)
		draw_texture_rect(Catalog.get_texture("v3","prop_pine_general"),Gate.bounds(Catalog.get_texture("v3","prop_pine_general"),at,150+i%3*30),false,Color("5d6196"))
	var north:=gate-Vector2(0,67)
	Gate.swing(self,north,134,true,smoothstep(0,0.68,clock))
	draw_texture_rect(Catalog.get_texture("v3","gate_wood_back"),Gate.bounds(Catalog.get_texture("v3","gate_wood_back"),north,121),false)
	for i in range(2):
		var t:=crossing(i)
		var p:=gate+Vector2(-212-i*69+t*470,5+i*29-36*t)
		var key:String=["sheeps","bears","eagles","tigers"][game.team]+("_f" if not game.female else "")
		var tex:Texture2D=game.avatar.atlas(game) if i==0 else Catalog.get_texture("v3","hero_"+key)
		actor(tex,p,87-16*t,Vector2.RIGHT,t*471,t>0 and t<1,i,false)
	draw_texture_rect(Catalog.get_texture("v3","gate_wood_front"),Gate.bounds(Catalog.get_texture("v3","gate_wood_front"),gate+Vector2(0,72),103),false)
	for i in range(5):
		var at:=Vector2(1040+i*106-481*pan,430+sin(i)*23)
		var pine:=Catalog.get_texture("v3","prop_pine_general")
		draw_texture_rect(pine,Gate.bounds(pine,at,140),false,Color("434475"))

func _draw()->void:
	if game==null: return
	var ending:=mode=="ending"
	if mode=="passage": passage()
	else:
		draw_texture(Catalog.get_texture("v3","cinema_"+mode),Vector2(0,15))
		if ending: camp()
		else: prologue()
	if not game.reduced:
		for i in range(33):
			var point:=Vector2(fposmod(i*151+clock*9,960),315-fposmod(i*73+clock*6,195))
			draw_circle(point,1.2,Color(1,0.88,0.49,0.32+0.3*sin(i+clock*2)))
	draw_rect(Rect2(0,0,960,30),Color("0d1015"))
	draw_rect(Rect2(0,335,960,205),Color("0d1015"))
	draw_string(ThemeDB.fallback_font,Vector2(32,21),"OUTSIDE / "+("O AMANHECER" if ending else ("A TRAVESSIA" if mode=="passage" else "PRÓLOGO")),HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("d5c7bf"))

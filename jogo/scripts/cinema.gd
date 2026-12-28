extends Control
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

func _draw() -> void:
	if game==null: return
	var ending:=mode=="ending"
	var sky:=Color("ac856c") if ending else Color("202239")
	draw_rect(Rect2(0,0,960,540),sky)
	for i in range(15):
		var c:=sky.lerp(Color("e3be91") if ending else Color("45425b"),float(i)/15)
		draw_rect(Rect2(0,i*20,960,21),c)
	for i in range(5):
		draw_circle(Vector2(752,102),float(55+15*i),Color(1.0,0.75,0.37,0.045) if ending else Color(0.69,0.71,0.93,0.028))
	if not ending:
		for i in range(55):
			var power:=0.5 if game.reduced else 0.55+0.32*sin(clock*1.5+i)
			draw_rect(Rect2((73*i+5)%952,(37*i+18)%152,2,2),Color(1,0.92,0.74,power))
	draw_circle(Vector2(752,102),44 if ending else 29,Color("eed1a0") if ending else Color("c2c6d6"))
	for i in range(28):
		var x:=float(i*38)-20
		var y:=195+sin(i*1.3)*33
		draw_colored_polygon(PackedVector2Array([Vector2(x-52,300),Vector2(x,y),Vector2(x+52,300)]),Color("5b6358") if ending else Color("222c32"))
	draw_colored_polygon(PackedVector2Array([Vector2(0,300),Vector2(130,258),Vector2(340,272),Vector2(530,309),Vector2(720,280),Vector2(960,248),Vector2(960,540),Vector2(0,540)]),Color("424d43") if ending else Color("182824"))
	if ending:
		for i in range(7):
			var p:=Vector2(510+(i%4)*70,215+int(i/4.0)*37)
			draw_colored_polygon(PackedVector2Array([p,p+Vector2(-25,38),p+Vector2(25,38)]),Color("c0a47e"))
			draw_line(p+Vector2(0,8),p+Vector2(0,38),Color("75634c"),2)
		# Protagonista e Eli, seguidos das três duplas resgatistas.
		for i in range(2+game.rescue.size()):
			var col: Color=game.team_color if i<2 else game.rescue[i-2].color
			var identity: int=i if i<2 else int(game.rescue[i-2].identity)
			figure(Vector2(155+i*57,306+(i%2)*5),col,1.65,true,identity)
		if game.dialogue_index>=2:
			for i in range(7):
				var age:=fposmod(clock*0.65+i*0.24,1.7)
				draw_circle(Vector2(750+sin(age*3+i)*18,246-age*70),9+age*12,Color(0.28,0.28,0.30,0.48*(1-age/1.7)))
		if game.dialogue_index>=3:
			var t: float=smoothstep(0.0,1.0,clampf(bruno_clock/BRUNO_DURATION,0.0,1.0))
			var p: Vector2=bruno_position()
			figure(p,Color("d8b06d"),0.65+t,false,9,not bruno_arrived(),false)
			draw_string(ThemeDB.fallback_font,p+Vector2(-22,-60*t-20),"BRUNO",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("f4d6b3"))
	else:
		var pan:=0.0 if game.reduced else sin(clock*0.24)*13
		for i in range(8):
			var col: Color=Teams.DATA[int(i/2.0)].color
			figure(Vector2(175+i*56+pan,310+(i%2)*12),col,1.55,false,i%2 if int(i/2.0)==game.team else i+2)
		draw_rect(Rect2(690,132,18,205),Color("554644"))
		draw_rect(Rect2(875,132,18,205),Color("554644"))
		draw_rect(Rect2(680,124,223,19),Color("65534a"))
		for i in range(9): draw_rect(Rect2(711+i*18,146,7,175),Color("38373c"))
		for x in [700,884]:
			draw_circle(Vector2(x,171),23,Color(0.9,0.62,0.25,0.15))
			draw_circle(Vector2(x,171),7,Color("e1b87b"))
		draw_string(ThemeDB.fallback_font,Vector2(32,82),"A NOITE DO ENIGMA",HORIZONTAL_ALIGNMENT_LEFT,-1,30,Color("e8d8bf"))
	draw_rect(Rect2(0,0,960,30),Color("0d1015"))
	draw_rect(Rect2(0,335,960,205),Color("0d1015"))
	draw_string(ThemeDB.fallback_font,Vector2(32,21),"OUTSIDE • "+("O AMANHECER" if ending else "PRÓLOGO"),HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("d5c7bf"))

func figure(p: Vector2, c: Color, scale_value: float, back: bool, identity: int=9, running: bool=false, show_badge: bool=true) -> void:
	draw_set_transform(p,0,Vector2.ONE*scale_value)
	var swing:=roundf(sin(clock*15)*3) if running and not game.reduced else 0.0
	draw_rect(Rect2(-8,-3,6,14+swing),Color("272a30"))
	draw_rect(Rect2(2,-3,6,14-swing),Color("272a30"))
	draw_rect(Rect2(-11,-18,22,19),c.darkened(0.25))
	draw_rect(Rect2(-8,-17,16,16),c)
	var badge_team: int=game.team
	for i in range(4):
		if c==Teams.DATA[i].color: badge_team=i
	if show_badge: preload("res://scripts/emblems.gd").paint(self,Vector2(0,-9),badge_team,0.65)
	var skin:=Color(game.SKINS[game.skin_index if identity==0 else (3 if identity==1 else identity%6)])
	var hair:=Color(game.HAIRS[game.hair_color if identity==0 else identity%5])
	var long_hair: bool= (game.female or game.hair_style>=4) if identity==0 else (not game.female if identity==1 else identity%2==1)
	if long_hair: draw_rect(Rect2(-9,-31,18,23),hair)
	draw_rect(Rect2(-7,-31,14,13),skin)
	draw_rect(Rect2(-8,-32,16,8 if not back else 14),hair)
	draw_set_transform(Vector2.ZERO)

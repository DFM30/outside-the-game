extends Control
const Teams=preload("res://scripts/teams.gd")
var game
var mode: String="camp"
func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
func _draw() -> void:
	if game==null: return
	if mode=="camp": draw_camp()
	else: draw_puzzle()
const Catalog=preload("res://scripts/art_catalog.gd")
var time:=0.0
func _process(delta:float)->void:
	if mode!="camp" or not is_visible_in_tree() or game==null or game.reduced: return
	time+=delta
	queue_redraw()

func draw_camp() -> void:
	draw_texture(Catalog.get_texture("v3","menu_camp"),Vector2.ZERO)
	var fire:=Vector2(699,308)
	for j in range(8):
		draw_circle(fire,10+j*9+sin(time*7+j)*2,Color(1,0.44,0.06,0.035))
	for j in range(19):
		var age:=fposmod(time*0.52+j*0.31,1.0)
		draw_circle(fire+Vector2(sin(time+j*11)*17,5-age*83),1.4-age,Color(1,0.83,0.35,1-age))
	for i in range(4):
		var p:Vector2=[Vector2(612,310),Vector2(775,317),Vector2(650,376),Vector2(735,380)][i]
		var key:String=["sheeps","bears_f","eagles_f","tigers"][i]
		var frame:=4 if i<2 else 2
		draw_set_transform(p,0,Vector2(1,0.24))
		draw_circle(Vector2.ZERO,16,Color(0,0,0,0.50))
		draw_set_transform(p-Vector2(0,sin(time*2+i)),0,Vector2(-1 if i==1 else 1,1))
		draw_texture_rect_region(Catalog.get_texture("v3","hero_"+key),Rect2(-32,-60,64,64),Rect2(128*frame,0,128,128),Color("ffdeb8"))
		draw_set_transform(Vector2.ZERO)
func draw_puzzle() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("1a2628"))
	match int(game.stage):
		1:
			var a: bool=(game.puzzle_mask & 1)!=0
			var b: bool=(game.puzzle_mask & 2)!=0
			var p:=Vector2(210,133)
			var q:=Vector2(210,48)
			draw_circle(Vector2(38,133),14,Color("edce83"))
			beam(Vector2(38,133),p)
			beam(p,q if a else Vector2(210,190))
			if a: beam(q,Vector2(635,48) if b else Vector2(15,48))
			for i in range(2):
				var v:=p if i==0 else q
				var up:=a if i==0 else b
				draw_rect(Rect2(v-Vector2(19,19),Vector2(38,38)),Color("34494b"))
				draw_line(v+Vector2(-15,15 if up else -15),v+Vector2(15,-15 if up else 15),Color("c1d2ce"),5)
			draw_circle(Vector2(635,48),20,Color("f9dda1") if a and b else Color("53675e"))
			draw_string(ThemeDB.fallback_font,Vector2(230,140),"A",0,-1,16,Color.WHITE)
			draw_string(ThemeDB.fallback_font,Vector2(230,55),"B",0,-1,16,Color.WHITE)
		2:
			draw_string(ThemeDB.fallback_font,Vector2(15,18),"MARGEM ORIGINAL",0,-1,13,Color("d5e4e5"))
			reflection(Vector2(280,5),false,0,0,0)
			for i in range(6):
				var p:=Vector2(5+i*117,89)
				draw_rect(Rect2(p,Vector2(111,100)),Color("203b48"))
				reflection(p+Vector2(12,7),i!=2,1 if i in [0,4] else 0,1 if i in [1,4] else 0,1 if i==5 else 0)
				draw_string(ThemeDB.fallback_font,p+Vector2(46,91),["A","B","C","D","E","F"][i],0,-1,16,Color.WHITE)
		3:
			var angle:=clampf((game.weight_total()-97)/240.0,-0.35,0.35)
			draw_line(Vector2(355,44),Vector2(355,175),Color("8b7a59"),10)
			draw_line(Vector2(305,175),Vector2(405,175),Color("8b7a59"),8)
			draw_set_transform(Vector2(355,48),angle)
			draw_line(Vector2(-220,0),Vector2(220,0),Color("c5b18a"),8)
			for x in [-220,220]:
				draw_line(Vector2(x,0),Vector2(x-38,72),Color("c5b18a"),2)
				draw_line(Vector2(x,0),Vector2(x+38,72),Color("c5b18a"),2)
				draw_rect(Rect2(x-45,72,90,9),Color("a99570"))
				draw_rect(Rect2(x-26,35,52,36),Color("687a71"))
				draw_string(ThemeDB.fallback_font,Vector2(x-22,59),"9,7" if x<0 else ("%.1f" % (game.weight_total()/10.0)).replace(".",","),0,-1,18,Color.WHITE)
			draw_set_transform(Vector2.ZERO)
		5:
			for i in range(4):
				var p:=Vector2(100+i*170,90)
				var on: bool=(game.puzzle_mask & (1<<i))!=0
				var c: Color=Teams.DATA[i].color
				if on: draw_circle(p,48,Color(c.r,c.g,c.b,0.24))
				draw_rect(Rect2(p-Vector2(24,36),Vector2(48,72)),c if on else Color("333b3c"))
				draw_rect(Rect2(p-Vector2(30,42),Vector2(60,9)),Color("817b65"))
				draw_rect(Rect2(p-Vector2(30,-36),Vector2(60,9)),Color("817b65"))
				draw_line(p-Vector2(0,35),p+Vector2(0,35),Color("716c60"),3)
				draw_circle(p,8,Color("f6e3a5") if on else Color("4a4d4b"))
				draw_string(ThemeDB.fallback_font,p+Vector2(-60,64),str(i+1)+" / "+Teams.DATA[i].name,0,-1,15,Color.WHITE)
func beam(a: Vector2,b: Vector2) -> void:
	draw_line(a,b,Color(0.95,0.82,0.42,0.20),12)
	draw_line(a,b,Color("ffe6a5"),3)
func reflection(p: Vector2, flipped: bool, swap: int, shift: int, size_error: int) -> void:
	var sign_y: float=1.0 if flipped else -1.0
	var base:=p+Vector2(0,29)
	draw_line(base,base+Vector2(85,0),Color("79a5b0"),2)
	var mx:=14.0 if swap==0 else 70.0
	draw_circle(base+Vector2(mx,sign_y*23),5,Color("d8d7bd"))
	var t:=base+Vector2(43+shift*12,0)
	draw_rect(Rect2(t+Vector2(-3,minf(0,sign_y*11)),Vector2(6,11)),Color("9d7e5b"))
	draw_colored_polygon(PackedVector2Array([t+Vector2(-13,sign_y*11),t+Vector2(13,sign_y*11),t+Vector2(0,sign_y*28)]),Color("8aab87"))
	var h:=13.0+size_error*8
	draw_rect(Rect2(base+Vector2(68,minf(0,sign_y*h)),Vector2(12,h)),Color("c1ab83"))

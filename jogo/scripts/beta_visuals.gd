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
func draw_camp() -> void:
	draw_rect(Rect2(0,0,960,540),Color("142321"))
	for i in range(170):
		var p:=Vector2((i*137)%960,(i*89)%540)
		if p.distance_to(Vector2(674,268))<205: continue
		draw_circle(p,19+float(i%5)*3,Color("0c1818"))
		draw_circle(p-Vector2(2,5),15+float(i%4)*3,Color("243a31"))
	draw_circle(Vector2(674,270),201,Color("4c5043"))
	draw_circle(Vector2(674,270),177,Color("3b433a"))
	for i in range(12):
		var p:=Vector2(674,270)+Vector2.from_angle(i*TAU/12)*172
		draw_set_transform(p,i*TAU/12+PI/2)
		draw_rect(Rect2(-26,-18,52,36),Color("1c2425"))
		draw_colored_polygon(PackedVector2Array([Vector2(-25,-18),Vector2(25,-18),Vector2(19,18),Vector2(-19,18)]),Color("857664"))
		draw_line(Vector2(0,-18),Vector2(0,18),Color("c0a689"),2)
		draw_set_transform(Vector2.ZERO)
	for t in range(4):
		var center:=Vector2(674,270)+Vector2.from_angle(t*TAU/4+PI/4)*94
		var c: Color=Teams.DATA[t].color
		draw_circle(center,49,c.darkened(0.55))
		for j in range(8):
			var p:=center+Vector2.from_angle(j*TAU/8)*33
			draw_circle(p+Vector2(2,4),8,Color("232b29"))
			draw_circle(p,6,c)
			draw_circle(p-Vector2(0,4),3,Color(["e2bb96","b47c57","80513a","d1a078"][j%4]))
		draw_string(ThemeDB.fallback_font,center+Vector2(-40,5),Teams.DATA[t].name,HORIZONTAL_ALIGNMENT_CENTER,80,14,Color("f4ead9"))
	draw_circle(Vector2(674,270),18,Color("7a6d58"))
	draw_circle(Vector2(674,270),10,Color("32302b"))
	draw_line(Vector2(650,270),Vector2(698,270),Color("756452"),2)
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

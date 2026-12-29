extends RefCounted
## Internal balance. Do not expose affinity to the player.
const EAGLE_FRAMES = [preload("res://assets/beta21/eagle_emblem.png"),preload("res://assets/beta21/eagle_1.png"),preload("res://assets/beta21/eagle_2.png"),preload("res://assets/beta21/eagle_1.png")]
const KINDS = ["", "wolf", "polar", "harpy", "sabre", "dragon"]
const LIFE = [0, 160, 205, 175, 195, 280]
const TESTIMONIES = [
	"Quando o portão se fechou, ouvi as vozes dos nossos amigos sumirem. Ainda consigo lembrar delas.",
	"Eu achei que conseguiria carregar tudo. Mas aquele silêncio depois do portão foi diferente.",
	"Daqui não consigo mais enxergar as luzes do acampamento. Vamos prestar atenção aos sinais.",
	"Queria chegar primeiro do outro lado. Agora só espero que encontremos a saída."
]
const REACTIONS = ["Esse uivo... fica atento.", "Olha o tamanho das patas dele.", "A sombra passou por cima de nós.", "Não consigo ver onde ele está."]
# type, range to initiate, radius/half-width, damage, windup, recovery
const PATTERNS = {
	"wolf": [["lunge",150.0,35.0,19,0.62,0.85],["bite",85.0,80.0,17,0.48,0.8],["howl",180.0,0.0,0,0.9,1.2]],
	"polar": [["slam",120.0,112.0,25,1.05,1.35],["claw",95.0,92.0,21,0.78,1.1],["rush",160.0,44.0,23,1.0,1.3]],
	"harpy": [["dive",220.0,65.0,22,1.0,1.35],["gust",185.0,54.0,16,0.8,0.95],["talons",100.0,90.0,19,0.65,1.15]],
	"sabre": [["pounce",175.0,62.0,24,0.88,1.15],["slash",90.0,88.0,21,0.55,0.9],["stalk",180.0,42.0,23,1.15,1.25]]
}
static func disadvantaged(team: int, stage: int) -> bool:
	return stage >= 1 and stage <= 4 and team == stage-1

static func outgoing(amount: int, team: int, stage: int, boss: bool) -> int:
	return maxi(1,roundi(amount*0.75)) if boss and disadvantaged(team,stage) and amount>0 else amount

static func incoming(amount: int, team: int, stage: int, boss: bool) -> int:
	return roundi(amount*1.30) if boss and disadvantaged(team,stage) else amount

static func poly(c: Node2D, pts: Array, color: Color) -> void:
	c.draw_colored_polygon(PackedVector2Array(pts),color)

static func ellipse(c: Node2D, center: Vector2, rx: float, ry: float, color: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(24):
		var a := TAU*i/24.0
		pts.append(center+Vector2(cos(a)*rx,sin(a)*ry))
	c.draw_colored_polygon(pts,color)

static func draw_attack(c: Node2D,e: Dictionary) -> void:
	if e.windup<=0 and e.impact<=0: return
	var origin: Vector2=e.attack_origin
	var target: Vector2=e.target
	var r: float=e.get("attack_radius",80.0)
	var edge:=Color("f4d2a0")
	var fill:=Color(0.92,0.55,0.22,0.22 if e.windup>0 else 0.46)
	match str(e.attack_kind):
		"lunge","rush","gust","stalk":
			c.draw_line(origin,target,fill,r*2)
			c.draw_line(origin,target,edge,3)
			c.draw_arc(target,r,0,TAU,32,edge,2)
		"dive","pounce":
			c.draw_circle(target,r,fill)
			c.draw_arc(target,r,0,TAU,48,edge,3)
		"howl":
			c.draw_arc(origin,115,0,TAU,48,edge,2)
		_:
			c.draw_circle(origin,r,fill)
			c.draw_arc(origin,r,0,TAU,48,edge,3)

static func draw_body(c: Node2D,e: Dictionary,stage: int,t: float) -> void:
	var p: Vector2=e.pos
	if stage==3:
		draw_eagle(c,e,t)
		return
	var boss: bool=e.boss
	var s:=1.65 if boss else 0.78
	var face: Vector2=e.face
	var flip:=1.0 if face.x>=0 else -1.0
	var stride:=sin(t*(7.0 if e.recover<=0 and e.windup<=0 else 2.0)+float(e.slot))*4.0
	var lift:=0.0
	if stage==3: lift=12.0+sin(t*5)*5.0+(25.0 if boss and e.windup>0 and e.attack_kind=="dive" else 0.0)
	if stage==5: lift=10.0+sin(t*4)*4.0
	var opacity:=0.4 if boss and e.windup>0 and e.attack_kind=="stalk" else 1.0
	var base:=Color(Color(["20282c","292d33","d0d4d1","555c61","766b59","343b37"][stage]),opacity)
	if e.flash>0: base=Color(Color("d4b9a3"),opacity)
	var shade:=base.darkened(0.38)
	var light:=base.lightened(0.23)
	var ivory:=Color(Color("e9e3cb"),opacity)
	ellipse(c,p+Vector2(0,12),32*s,11*s,Color(0,0,0,0.35))
	c.draw_set_transform(p-Vector2(0,lift),0,Vector2(s*flip,s))
	if stage in [1,2,4]:
		# Quadruped silhouettes: wolf muzzle, polar bear shoulders, sabre fangs.
		var heavy:=stage==2
		var h:=23.0 if heavy else 16.0
		var tail_end:=Vector2(-47,-8+stride)
		if stage==2: tail_end=Vector2(-30,-8)
		c.draw_line(Vector2(-23,-9),tail_end,shade,9 if stage==1 else 6)
		for x in [-21.0,17.0]:
			c.draw_line(Vector2(x,0),Vector2(x-5,19-stride),shade,10 if heavy else 7)
		ellipse(c,Vector2(-4,-7),32 if heavy else 27,h,base)
		for x in [-15.0,22.0]:
			var foot:=Vector2(x+stride,23)
			c.draw_line(Vector2(x,-2),foot,base,12 if heavy else 8)
			c.draw_line(foot,foot+Vector2(5,0),shade,5)
		ellipse(c,Vector2(21,-16),17 if heavy else 13,17 if heavy else 13,light)
		if stage==1:
			poly(c,[Vector2(11,-23),Vector2(12,-44),Vector2(24,-26),Vector2(26,-42),Vector2(33,-21)],base)
			poly(c,[Vector2(22,-18),Vector2(45,-10),Vector2(43,-3),Vector2(25,0)],shade)
		elif stage==2:
			c.draw_circle(Vector2(13,-29),6,shade)
			c.draw_circle(Vector2(30,-29),6,shade)
			ellipse(c,Vector2(34,-8),13,8,light)
			c.draw_circle(Vector2(43,-9),4,shade)
			for x in [-15.0,22.0]: c.draw_line(Vector2(x+stride+3,23),Vector2(x+stride+8,26),shade,3)
		else:
			c.draw_circle(Vector2(13,-28),5,shade)
			c.draw_circle(Vector2(28,-28),5,shade)
			ellipse(c,Vector2(34,-7),10,7,shade)
			poly(c,[Vector2(29,-4),Vector2(35,-4),Vector2(31,18)],ivory)
			poly(c,[Vector2(39,-5),Vector2(44,-5),Vector2(39,15)],ivory)
			for x in [-23.0,-12.0,0.0,12.0]: c.draw_line(Vector2(x,-17),Vector2(x-4,-3),shade,3)
		c.draw_circle(Vector2(29,-19),3,ivory)
	else:
		# Distinct winged silhouettes: harpy crest and draconic shadow.
		var flap:=sin(t*7.0)*12.0
		for side in [-1.0,1.0]:
			var wing: Array=[Vector2(0,-8),Vector2(-15,-15*side),Vector2(-35,-43*side+flap),Vector2(-53,-35*side),Vector2(-43,-12*side),Vector2(-18,0)]
			poly(c,wing,shade if side<0 else base)
			for j in range(4):
				var root:=Vector2(-14-j*8,-8*side)
				c.draw_line(root,root+Vector2(-7,-15*side),light,2)
		ellipse(c,Vector2(-4,0),25,12,base)
		ellipse(c,Vector2(16,-4),13,12,light)
		if stage==3:
			poly(c,[Vector2(9,-12),Vector2(0,-32),Vector2(14,-20),Vector2(17,-35),Vector2(22,-13)],shade)
			poly(c,[Vector2(25,-9),Vector2(36,-4),Vector2(29,5),Vector2(25,1)],ivory)
			for y in [-7.0,7.0]: c.draw_line(Vector2(1,y),Vector2(12,y+6),ivory,3)
		else:
			poly(c,[Vector2(9,-12),Vector2(12,-27),Vector2(18,-12),Vector2(24,-25),Vector2(25,-7)],shade)
			c.draw_line(Vector2(-22,1),Vector2(-48,8+flap),shade,5)
		c.draw_circle(Vector2(22,-8),3,ivory)
	c.draw_set_transform(Vector2.ZERO)
	if boss or e.hp<e.max_hp:
		var bar:=Vector2(75 if boss else 34,5)
		var at:=p+Vector2(-bar.x/2,-75 if boss else -40)
		c.draw_rect(Rect2(at,bar),Color("24252b"))
		c.draw_rect(Rect2(at,Vector2(bar.x*float(e.hp)/float(e.max_hp),bar.y)),Color("b5a078"))

static func draw_eagle(c: Node2D,e: Dictionary,t: float) -> void:
	var p: Vector2=e.pos
	var boss: bool=e.boss
	var s: float=1.55 if boss else 0.85
	var lift:=12.0+sin(t*5.0)*4.0
	if boss and e.windup>0 and e.attack_kind=="dive": lift+=20.0
	ellipse(c,p+Vector2(0,12),31*s,12*s,Color(0,0,0,0.30))
	var angle: float=e.face.angle()+PI/2.0
	c.draw_set_transform(p-Vector2(0,lift),angle,Vector2(s,s))
	var tint:=Color("b9a2a7") if boss else Color.WHITE
	if e.flash>0: tint=Color("ffe3a1")
	c.draw_texture_rect(EAGLE_FRAMES[posmod(int(t*(12.0 if e.windup>0 else 7.0)+float(e.slot)),4)],Rect2(-64,-64,128,128),false,tint)
	c.draw_set_transform(Vector2.ZERO)
	if boss or e.hp<e.max_hp:
		var width:=75.0 if boss else 40.0
		var at:=p+Vector2(-width/2.0,-85.0 if boss else -58.0)
		c.draw_rect(Rect2(at,Vector2(width,5)),Color("24252b"))
		c.draw_rect(Rect2(at,Vector2(width*float(e.hp)/float(e.max_hp),5)),Color("b5a078"))

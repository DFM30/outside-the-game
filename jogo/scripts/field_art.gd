extends RefCounted
const Catalog=preload("res://scripts/art_catalog.gd")
const Trail=preload("res://scripts/trail.gd")
## Cenários de cada enigma: os elementos deixam de ser apenas placas de texto.
const Teams = preload("res://scripts/teams.gd")
const ANIMALS = [preload("res://assets/beta21/sheep.png"),preload("res://assets/beta21/bear.png"),preload("res://assets/beta21/eagle_emblem.png"),preload("res://assets/beta21/tiger.png")]
const MORSE = preload("res://assets/beta2/morse.png")
static var textures:Dictionary={}
static func sprite(c: Node2D,name: String,p: Vector2,s: float=58.0) -> void:
	# Manter o recurso vivo até a execução dos comandos de desenho.
	if not textures.has(name): textures[name]=Catalog.item(name,"beta21")
	var tex:Texture2D=textures[name]
	c.draw_texture_rect(tex,Rect2(p-Vector2(s/2.0,s/2.0),Vector2(s,s)),false)
static func pedestal(c:Node2D,p:Vector2,height:float)->void:
	var tex:=Catalog.get_texture("v3","rc3_pedestal")
	if tex==null: return
	var dimensions:Vector2=tex.get_size()*height/tex.get_height()
	c.draw_texture_rect(tex,Rect2(p-Vector2(dimensions.x/2,dimensions.y),dimensions),false)
static func stone(c: Node2D,p: Vector2,w: float=58,h: float=50) -> void:
	c.draw_rect(Rect2(p-Vector2(w/2.0,h/2.0),Vector2(w,h)),Color("4c444e"))
	c.draw_rect(Rect2(p-Vector2(w/2.0-4,h/2.0-4),Vector2(w-8,h-8)),Color("756c74"))
	c.draw_rect(Rect2(p-Vector2(w/2.0,h/2.0),Vector2(w,h)),Color("a89b87"),false,2)
static func paint(c: Node2D,g,p: Vector2,id: String) -> void:
	c.draw_circle(p,110,Color(0.18,0.15,0.18,0.40))
	c.draw_arc(p,107,0,TAU,72,Color("9a8665"),2,true)
	match id:
		"E02":
			c.draw_rect(Rect2(p+Vector2(-126,-67),Vector2(252,120)),Color("284756"))
			for i in range(4):
				for row in range(2):
					var at:=p+Vector2(-93+i*62,-40+row*66)
					c.draw_rect(Rect2(at-Vector2(27,26),Vector2(54,52)),Teams.DATA[i].color.darkened(0.35))
					c.draw_texture_rect(ANIMALS[i if row==0 else [1,3,0,2][i]],Rect2(at-Vector2(23,23),Vector2(46,46)),false)
		"E05":
			for i in range(3):
				var at:=p+Vector2(-100+i*100,-15)
				pedestal(c,at+Vector2(0,55),65)
				sprite(c,["crown","pastor","rock"][i],at,76)
		"E08":
			stone(c,p+Vector2(0,-35),170,77)
			for i in range(5):
				var at:=p+Vector2(-60+i*30,-35)
				c.draw_rect(Rect2(at-Vector2(11,16),Vector2(22,32)),Color("282532"))
				if g.lantern_on: c.draw_string(ThemeDB.fallback_font,at+Vector2(-7,6),["△","✦","◇","○","□"][i],HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("eac87c"))
		"E10":
			pedestal(c,p+Vector2(0,52),65)
			sprite(c,"book",p,76)

		"E11":
			c.draw_line(p+Vector2(0,-62),p+Vector2(0,25),Color("b48c56"),8)
			c.draw_line(p+Vector2(-75,-40),p+Vector2(75,-40),Color("e1bd83"),6)
			for x in [-75,75]:
				c.draw_line(p+Vector2(x,-40),p+Vector2(x-25,5),Color("bfb094"),2)
				c.draw_line(p+Vector2(x,-40),p+Vector2(x+25,5),Color("bfb094"),2)
				c.draw_rect(Rect2(p+Vector2(x-28,5),Vector2(56,8)),Color("b48c56"))
			for i in range(5): sprite(c,"rock",p+Vector2(-80+i*40,40),37)
		"E14":
			sprite(c,"traveler",p,95)

		"E15":
			pedestal(c,p+Vector2(0,40),72)
			c.draw_string_outline(ThemeDB.fallback_font,p+Vector2(-32,58),"RETORNO",HORIZONTAL_ALIGNMENT_LEFT,-1,14,5,Color("211d25"))
			c.draw_string(ThemeDB.fallback_font,p+Vector2(-32,58),"RETORNO",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("f5e1a0"))

		"E16":
			for i in range(4):
				var at:=p+Vector2(-93+i*62,-23)
				pedestal(c,at+Vector2(0,43),54)
				sprite(c,["flood","birth","creation","exodus"][i],at,58)
		"E18":
			
			c.draw_texture_rect(MORSE,Rect2(p-Vector2(165,36),Vector2(330,72)),false)

		"E19":
			for y in range(3):
				for x in range(4):
					var at:=p+Vector2(-90,-45)+Vector2(x,y)*48.0
					c.draw_rect(Rect2(at-Vector2(23,23),Vector2(46,46)),Color("756c61"))
					if Vector2i(x,y) in [Vector2i(1,0),Vector2i(2,1)]: sprite(c,"rock",at,48)
					if Vector2i(x,y)==Vector2i(3,0): sprite(c,"plate",at,48)
			sprite(c,"rock",g.field_block_position(),56)
			c.draw_line(p+Vector2(-155,125),p+Vector2(-155,103),Color("d6b16b"),5)
			c.draw_circle(p+Vector2(-155,103),6,Color("b64e54"))
		"E21":
			pedestal(c,p+Vector2(0,62),76)
			sprite(c,"verse",p,90)


# Remote puzzle objects must participate in the same depth queue as actors.
static func objects(g,p:Vector2,id:String)->Array[Dictionary]:
	var out:Array[Dictionary]=[]
	match id:
		"E10":
			for i in range(3):
				if not g.field_pages.has(i): out.append({"kind":"field_object","id":"page","index":i,"pos":g.field_page_position(i)})
		"E14":
			if not g.field_remedy: out.append({"kind":"field_object","id":"remedy","pos":p+Vector2(-108,45)})
		"E15":
			out.append({"kind":"field_object","id":"memory_start","pos":g.memory_start_position()})
			for i in range(5): out.append({"kind":"field_object","id":"memory","index":i,"pos":g.memory_object_position(i)})
		"E18": out.append({"kind":"field_object","id":"morse_ref","pos":g.morse_reference_position()})
	return out

static func paint_object(c:Node2D,g,s:Dictionary)->void:
	var at:Vector2=s.pos
	match s.id:
		"page":
			sprite(c,"rock",at+Vector2(16,-9),35)
			Trail.item(c,"page%d"%s.index,at,44,true)
		"remedy": Trail.item(c,"medicine",at,55)
		"memory_start":
			pedestal(c,at+Vector2(0,42),70)
			c.draw_string_outline(ThemeDB.fallback_font,at+Vector2(-55,59),"LEMBRANÇAS",HORIZONTAL_ALIGNMENT_LEFT,-1,15,5,Color("211d25"))
			c.draw_string(ThemeDB.fallback_font,at+Vector2(-55,59),"LEMBRANÇAS",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("f5e1a0"))
		"memory":
			var icons: Array=["chest_open","book","vase_short","candle_off","statue"] if g.field_memory_phase==2 else ["chest_closed","book","vase_tall","candle_on","statue"]
			pedestal(c,at+Vector2(0,54),40)
			sprite(c,icons[s.index],at,87)
			c.draw_string(ThemeDB.fallback_font,at+Vector2(-5,50),str(s.index+1),HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("e5d6a5"))
		"morse_ref":
			pedestal(c,at+Vector2(0,40),72)
			sprite(c,"book",at+Vector2(0,-8),70)
			c.draw_string(ThemeDB.fallback_font,at+Vector2(-57,35),"ALFABETO MORSE",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("fff0ba"))

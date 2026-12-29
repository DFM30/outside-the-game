extends RefCounted
const Catalog=preload("res://scripts/art_catalog.gd")

# Memória apenas visual. Não altera o alvo nem o estado salvo.
var directions:Dictionary={}

static func cardinal(delta:Vector2,previous:Vector2)->Vector2:
	if delta.length_squared()<0.0001: return previous
	var x:=absf(delta.x)
	var y:=absf(delta.y)
	if previous.dot(delta)>0 and minf(x,y)>0.85*maxf(x,y): return previous
	if x>y: return Vector2.RIGHT if delta.x>0 else Vector2.LEFT
	return Vector2.DOWN if delta.y>0 else Vector2.UP

static func pose(id:String,direction:Vector2)->String:
	if direction.x!=0: return id+"_side"
	if direction.y<0: return id+"_rear"
	return "item_traveler" if id=="traveler" else id

func npc(c:Node2D,id:String,feet:Vector2,player:Vector2,size:float)->void:
	var delta:=player-feet
	var face:Vector2=directions.get(id,Vector2.DOWN)
	if delta.length_squared()>64:
		face=cardinal(delta,face)
		directions[id]=face
	var tex:=Catalog.get_texture("v3",pose(id,face))
	if tex==null: tex=Catalog.get_texture("v3",pose(id,Vector2.DOWN))
	if tex==null: return
	# A linha 107 do atlas coincide com o ponto de apoio.
	var area:=Rect2(feet-Vector2(size*0.5,size*107.0/128.0),Vector2.ONE*size)
	if face.x<0: area.size.x=-size
	c.draw_texture_rect(tex,area,false)

func enemy(e:Dictionary)->Vector2:
	var delta:Vector2=e.face
	if not e.boss and e.windup>0 and e.attack_kind in ["ranged","charge"]:
		delta=e.target-e.pos
	var key:int=e.slot
	var face:=cardinal(delta,directions.get(key,Vector2.DOWN))
	directions[key]=face
	return face

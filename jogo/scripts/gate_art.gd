extends RefCounted
const Catalog=preload("res://scripts/art_catalog.gd")

# Retângulo ancorado na base, com escala uniforme. Não altera a colisão.
static func bounds(tex:Texture2D,base:Vector2,height:float)->Rect2:
	var dimensions:Vector2=tex.get_size()*height/tex.get_height()
	return Rect2(base-Vector2(dimensions.x/2,dimensions.y),dimensions)

static func parts(p:Vector2,gap:float,wood:bool,opened:bool,amount:float=1.0)->Array[Dictionary]:
	var prefix:="gate_wood_" if wood else "gate_stone_"
	var entries:Array[Dictionary]=[]
	var back:=p-Vector2(0,gap)
	var front:=p+Vector2(0,gap)
	for spec in [["back",back,92.0],["leaf",front,gap*2.0],["front",front+Vector2(0,2),92.0]]:
		if spec[0]=="leaf" and opened: continue
		var tex:=Catalog.get_texture("v3",prefix+spec[0])
		if tex==null: continue
		var area:=bounds(tex,spec[1],spec[2])
		entries.append({"kind":"gate_part","pos":spec[1],"contact":spec[1].y,"tex":tex,"bounds":area,"part":spec[0],"group":"gate","opened":opened,"amount":amount,"wood":wood,"length":gap*2})
	return entries

static func opacity(entry:Dictionary,actor:Vector2)->float:
	if entry.part!="front" or not entry.opened: return 1.0
	var area:Rect2=entry.bounds
	if actor.y+13>=area.end.y: return 1.0
	var overlap:=area.intersection(Rect2(actor-Vector2(18,50),Vector2(36,63)))
	return 1.0-0.65*clampf(overlap.get_area()/600.0,0.0,1.0)

static func paint(c:Node2D,entry:Dictionary)->void:
	if entry.opened and entry.part=="back":
		swing(c,entry.pos,entry.length,entry.wood,entry.amount)
	var g=c.get("game")
	var alpha:=minf(opacity(entry,g.player_pos),opacity(entry,g.companion_pos))
	c.draw_texture_rect(entry.tex,entry.bounds,false,Color(1,1,1,alpha))

const DURATION:=0.62
var starts:Dictionary={}

func progress(key:String,opened:bool,time:float,reduced:bool)->float:
	if not opened:
		starts[key]=-1.0
		return 0.0
	# Um mapa já aberto no save não deve repetir a abertura.
	if not starts.has(key) or reduced: return 1.0
	if starts[key]<0: starts[key]=time
	return smoothstep(0.0,DURATION,time-float(starts[key]))

static func tip(hinge:Vector2,length:float,t:float)->Vector2:
	var angle:=clampf(t,0.0,1.0)*PI/2
	return hinge+Vector2(-sin(angle),cos(angle))*length

static func swing(c:CanvasItem,hinge:Vector2,length:float,wood:bool,t:float)->void:
	var prefix:="gate_wood_" if wood else "gate_stone_"
	if t<0.055:
		var edge:=Catalog.get_texture("v3",prefix+"leaf")
		c.draw_texture_rect(edge,bounds(edge,hinge+Vector2(0,length),length),false)
		return
	var tex:=Catalog.get_texture("v3",prefix+"swing")
	var end:=tip(hinge,length,t)
	var height:=length/tex.get_size().aspect()
	var up:=Vector2.UP*height
	c.draw_line(hinge,end,Color(0.06,0.04,0.08,0.34),7,true)
	# Projetar o painel vertical em torno do poste norte. UV da dobradiça à direita.
	c.draw_polygon(PackedVector2Array([end+up,hinge+up,hinge,end]),PackedColorArray([Color.WHITE]),PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]),tex)

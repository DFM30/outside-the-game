extends RefCounted
const Catalog=preload("res://scripts/art_catalog.gd")

# Retângulo ancorado na base, com escala uniforme. Não altera a colisão.
static func bounds(tex:Texture2D,base:Vector2,height:float)->Rect2:
	var dimensions:Vector2=tex.get_size()*height/tex.get_height()
	return Rect2(base-Vector2(dimensions.x/2,dimensions.y),dimensions)

static func parts(p:Vector2,gap:float,wood:bool,opened:bool)->Array[Dictionary]:
	var prefix:="gate_wood_" if wood else "gate_stone_"
	var entries:Array[Dictionary]=[]
	var back:=p-Vector2(0,gap)
	var front:=p+Vector2(0,gap)
	for spec in [["back",back,92.0],["leaf",front,gap*2.0],["front",front+Vector2(0,2),92.0]]:
		if spec[0]=="leaf" and opened: continue
		var tex:=Catalog.get_texture("v3",prefix+spec[0])
		if tex==null: continue
		var area:=bounds(tex,spec[1],spec[2])
		entries.append({"kind":"gate_part","pos":spec[1],"contact":spec[1].y,"tex":tex,"bounds":area,"part":spec[0],"group":"gate"})
	return entries

static func paint(c:Node2D,entry:Dictionary)->void:
	c.draw_texture_rect(entry.tex,entry.bounds,false)

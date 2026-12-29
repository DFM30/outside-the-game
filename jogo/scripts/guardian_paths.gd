extends RefCounted
# Coordenadas relativas ao Guardião. A saída fica a leste, em (250,0).
static func branch(x:float,side:float)->Vector2:
	var t:=clampf(x/250.0,0.0,1.0)
	return Vector2(x,side*(68.0+165.0*t+10.0*sin(t*TAU))+6.0*sin(t*PI))

static func margin(p:Vector2,solved:bool)->float:
	var x:=clampf(p.x,0,250)
	var d:=128.0-p.length()
	for side in [-1.0,1.0]:
		d=maxf(d,60.0-p.distance_to(branch(x,side)))
	# A clareira se estreita antes da barreira de árvores.
	if not solved and p.x>40:
		d=minf(d,maxf(61.0-p.x+0.004*p.y*p.y,absf(p.y)-82))
	if solved:
		d=maxf(d,43.0-p.distance_to(Vector2(x,0)))
	return d

extends Control
## Diagrama visual para as instalações de reflexo e equilíbrio.
var mode: String = "balance"
var values: Array = []
func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
func _draw() -> void:
	if mode=="water":
		draw_rect(Rect2(0,0,760,210),Color("223a46"))
		for i in range(14):
			var y:=float(12+i*14)
			draw_line(Vector2(10,y),Vector2(750,y),Color(0.4,0.65,0.71,0.12),1)
		var a:=Vector2(270,54)
		var b:=Vector2(270,155)
		var source:=Vector2(700,54)
		var goal:=Vector2(55,155)
		draw_circle(source,18,Color("eac780"))
		draw_circle(goal,20,Color("535c59"))
		beam(source,a)
		beam(a,b if values[0]==1 else Vector2(270,8))
		if values[0]==1: beam(b,goal if values[1]==1 else Vector2(700,155))
		if values==[1,1]: draw_circle(goal,16,Color("f4de9a"))
		for i in range(2):
			var c:=a if i==0 else b
			draw_rect(Rect2(c-Vector2(22,22),Vector2(44,44)),Color("4c565d"))
			var slant:=-1.0 if values[i]==1 else 1.0
			draw_line(c+Vector2(-17,-17*slant),c+Vector2(17,17*slant),Color("d1e2dd"),5)
			draw_string(ThemeDB.fallback_font,c+Vector2(28,6),"B" if i==0 else "A",HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color.WHITE)
	else:
		var left:=0
		var right:=0
		for i in range(values.size()):
			if values[i]==1: left+=int([1,2,3,4,6][i])
			if values[i]==2: right+=int([1,2,3,4,6][i])
		var center:=Vector2(355,38)
		var tilt:=clampf(float(right-left)*0.045,-0.12,0.12)
		draw_colored_polygon(PackedVector2Array([center,Vector2(320,150),Vector2(390,150)]),Color("9e774b"))
		var l:=center+Vector2(-240,0).rotated(tilt)
		var r:=center+Vector2(240,0).rotated(tilt)
		draw_line(l,r,Color("cbb080"),8,true)
		for point in [l,r]:
			draw_line(point,point+Vector2(-52,58),Color("b0a18c"),2)
			draw_line(point,point+Vector2(52,58),Color("b0a18c"),2)
			draw_rect(Rect2(point+Vector2(-58,58),Vector2(116,13)),Color("b28e56"))
			var total: int=left if point==l else right
			draw_string(ThemeDB.fallback_font,point+Vector2(-12,48),str(total),HORIZONTAL_ALIGNMENT_LEFT,-1,23,Color("f0d5a0"))
		draw_circle(center,9,Color("ebc87f"))
func beam(a: Vector2,b: Vector2) -> void:
	draw_line(a,b,Color(0.95,0.73,0.30,0.19),13,true)
	draw_line(a,b,Color("f0d082"),3,true)

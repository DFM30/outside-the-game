extends RefCounted
const Teams=preload("res://scripts/teams.gd")
static func paint(canvas: CanvasItem,p: Vector2,team: int,scale_value: float=1.0) -> void:
	var c: Color=Teams.DATA[team].color.lightened(0.25)
	canvas.draw_circle(p,8*scale_value,Color("23282d"))
	canvas.draw_arc(p,7.5*scale_value,0,TAU,20,c,1.4*scale_value)
	match team:
		0:
			for v in [Vector2(-3,-1),Vector2(0,-2),Vector2(3,-1),Vector2(0,2)]: canvas.draw_circle(p+v*scale_value,2.8*scale_value,c)
		1:
			for v in [Vector2(-4,-4),Vector2(4,-4),Vector2(0,0)]: canvas.draw_circle(p+v*scale_value,(4.2 if v==Vector2.ZERO else 2.2)*scale_value,c)
		2:
			canvas.draw_colored_polygon(PackedVector2Array([p+Vector2(-6,-4)*scale_value,p+Vector2(0,0)*scale_value,p+Vector2(6,-4)*scale_value,p+Vector2(3,3)*scale_value,p+Vector2(0,5)*scale_value,p+Vector2(-3,3)*scale_value]),c)
		3:
			canvas.draw_circle(p,4.7*scale_value,c)
			for x in [-3,0,3]: canvas.draw_line(p+Vector2(x,-4)*scale_value,p+Vector2(x*0.7,-1)*scale_value,Color("25272b"),1.3*scale_value)

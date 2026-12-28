extends Control
var mask: int=0
func _draw() -> void:
	var palm:=Rect2(75,94,170,65)
	draw_rect(palm,Color("ad8c70"))
	draw_rect(Rect2(128,155,63,20),Color("ad8c70"))
	for i in range(5):
		var active: bool=(mask & (1<<i))!=0
		var x:=float(49+i*44)
		var h:=float([48,81,94,84,65][i]) if active else 35.0
		draw_rect(Rect2(x,108-h,35,h+8),Color("e0bd96") if active else Color("8b7568"))
		draw_circle(Vector2(x+17,108-h),17,Color("e0bd96") if active else Color("8b7568"))
		draw_string(ThemeDB.fallback_font,Vector2(x+12,135),str(i+1),HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("352c29"))

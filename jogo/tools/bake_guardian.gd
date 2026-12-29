extends SceneTree
const Routes=preload("res://scripts/guardian_paths.gd")
func _initialize():
	var m=JSON.parse_string(FileAccess.get_file_as_string("res://maps/regions.json"))[4]
	var origin:=Vector2(m.guardian[0],m.guardian[1])
	for solved in [false,true]:
		var path:="res://assets/terrain/region_4"+("_revealed" if solved else "")+".png"
		var img:=Image.new()
		if img.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK: quit(1);return
		var scale:=Vector2(m.size[0],m.size[1])/Vector2(img.get_size())
		for i in range(ceili(origin.x/scale.x),img.get_width()):
			for j in range(img.get_height()):
				var p:=(Vector2(i,j)+Vector2(0.5,0.5))*scale-origin
				var d:=Routes.margin(p,solved)
				var rough:=sin(p.x*0.19+p.y*0.13)*2+sin(p.y*0.46-p.x*0.37)*1.5
				var ink:=img.get_pixel(i-180,j%36+222)
				ink.a=smoothstep(-7,5,d+rough)
				img.set_pixel(i,j,ink)
		if img.save_png(path)!=OK: quit(1);return
	quit()

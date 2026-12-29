extends Button
var game
func _ready():
	mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	tooltip_text="Abrir mapa do Livro (M)"
	focus_mode=Control.FOCUS_NONE
func _draw():
	if game==null or not is_instance_valid(game.world): return
	var ratio:float=minf(143.0/game.world.size.x,49.0/game.world.size.y)
	var shift:Vector2=Vector2(size.x/2,47)-game.world.size*ratio/2
	var key:String=game.map_key()
	draw_rect(Rect2(4,4,size.x-8,size.y-8),Color("161522"))
	var count:int=0
	for id in game.trail_seen.get(key,{}):
		var point:Vector2=shift+(Vector2(id)+Vector2(0.5,0.5))*100*ratio
		draw_circle(point,1.5,Color("a8926e"))
		count+=1
	var player:Vector2=shift+game.player_pos*ratio
	draw_circle(player,3.8,Color("8de4c0"))
	var target:Vector2=shift+game.current_waypoint()*ratio
	draw_arc(target,4.0,0,TAU,16,Color("e6c27b"),1.5)
	draw_string(ThemeDB.fallback_font,Vector2(10,17),"MAPA / M",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("f1d9a5"))
	var compass:Texture2D=preload("res://scripts/art_catalog.gd").get_texture("v3","ui_compass")
	if compass!=null: draw_texture_rect(compass,Rect2(size.x-26,5,20,20),false)

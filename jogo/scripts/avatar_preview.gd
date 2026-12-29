extends Control
var game
var direction:=0
var original_frames:SpriteFrames
var frame:=0
var clock:=0.0
func _ready():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
func turn():
	direction=(direction+1)%4
	queue_redraw()
func _process(delta):
	if game.reduced: return
	clock+=delta
	var next:=0 if fmod(clock,3.0)<1.0 else int(clock*9)%2
	if frame!=next or (game.team==0 and not game.female and game.illustrated_avatar):
		frame=next
		queue_redraw()
func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),Color("1a1a25"))
	var col:int=[0,4,2,4][direction]
	draw_set_transform(size/2,0,Vector2(-1 if direction==3 else 1,1))
	if game.team==0 and not game.female and game.illustrated_avatar:
		if original_frames==null: original_frames=preload("res://assets/v3/sheeps.gd").build()
		var action:="parado" if fmod(clock,3.0)<1.0 else "corrida"
		var key:String=action+"_"+["baixo","direita","cima","direita"][direction]
		var n:=int(clock*original_frames.get_animation_speed(key))%original_frames.get_frame_count(key)
		draw_texture_rect(original_frames.get_frame_texture(key,n),Rect2(-84,-84,168,168),false)
	else:
		draw_texture_rect_region(game.avatar.atlas(game),Rect2(-84,-84,168,168),Rect2((col+frame)*128,0,128,128))
	draw_set_transform(Vector2.ZERO)

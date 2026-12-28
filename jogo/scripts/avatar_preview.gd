extends Control
var game
const Teams=preload("res://scripts/teams.gd")
func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
func _draw() -> void:
	if game==null: return
	draw_rect(Rect2(Vector2.ZERO,size),Color("1a1a25"))
	var p:=size/2.0+Vector2(0,20)
	draw_set_transform(p,0,Vector2(3.0,3.0))
	var skin:=Color(game.SKINS[game.skin_index])
	var hair:=Color(game.HAIRS[game.hair_color])
	var shirt: Color=Teams.DATA[game.team].color
	if game.female or game.hair_style>=4: draw_rect(Rect2(-11,-26,22,22 if game.hair_style==4 else 17),hair)
	draw_rect(Rect2(-9,4,7,13),Color("242431"))
	draw_rect(Rect2(2,4,7,13),Color("242431"))
	draw_rect(Rect2(-12,-10,24,18),shirt.darkened(0.4))
	draw_rect(Rect2(-8,-10,16,14),shirt)
	preload("res://scripts/emblems.gd").paint(self,Vector2(0,-3),game.team,0.65)
	draw_rect(Rect2(-9,-26,18,17),skin)
	draw_rect(Rect2(-11,-28,22,7),hair)
	if game.hair_style==1: draw_rect(Rect2(-11,-25,5,10),hair)
	if game.hair_style in [2,3]:
		for j in range(5): draw_circle(Vector2(-9+j*4.5,-28+(j%2)*2),4 if game.hair_style==3 else 3,hair)
	if game.hair_style==5: draw_circle(Vector2(9,-30),5,hair)
	draw_rect(Rect2(3,-20,3,3),Color("24212b"))
	draw_set_transform(Vector2.ZERO)

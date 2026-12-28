extends Control
var game
func _draw():
 var ratio:float=minf(770/game.world.size.x,275/game.world.size.y)
 var center:Vector2=Vector2(400,148)-game.world.size*ratio/2
 var key:String=game.map_key()
 for cell in game.trail_seen.get(key,{}):
  var p:Vector2=center+(Vector2(cell)+Vector2(0.5,0.5))*100*ratio
  draw_circle(p,maxf(2.7,ratio*83),Color("b18a65"))
 var here:Vector2=center+game.player_pos*ratio
 draw_circle(here,9,Color("211b31"))
 draw_circle(here,6,Color("69d6ae"))
 draw_line(here,here+game.facing.normalized()*16,Color("fff2bb"),3)

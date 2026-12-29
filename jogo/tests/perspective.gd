extends SceneTree
const Facing=preload("res://scripts/facing_art.gd")
const Gate=preload("res://scripts/gate_art.gd")
var failures:=0
func check(ok:bool):
	if not ok: failures+=1
func _initialize():
	for d in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
		check(Facing.cardinal(d*100,Vector2.DOWN)==d)
		for id in ["guardian","traveler"]:
			var tex:=Facing.Catalog.get_texture("v3",Facing.pose(id,d))
			check(tex!=null and tex.get_size()==Vector2(128,128))
	check(Facing.cardinal(Vector2(99,100),Vector2.RIGHT)==Vector2.RIGHT)
	check(Facing.cardinal(Vector2(65,100),Vector2.RIGHT)==Vector2.DOWN)
	check(Facing.cardinal(Vector2.ZERO,Vector2.UP)==Vector2.UP)
	var hinge:=Vector2(100,50)
	var anim:=Gate.new()
	check(anim.progress("loaded",true,4,false)==1)
	check(anim.progress("main",false,4,false)==0)
	check(anim.progress("main",true,5,false)==0)
	check(is_equal_approx(anim.progress("main",true,5.31,false),0.5))
	check(anim.progress("main",true,6,false)==1)
	for i in range(11):
		var end:=Gate.tip(hinge,130,i/10.0)
		check(is_equal_approx(end.distance_to(hinge),130))
		check(end.x<=hinge.x and end.y<=180)
	check(Gate.tip(hinge,130,1).is_equal_approx(Vector2(-30,50)))
	var art:=Facing.new()
	var e:={"slot":0,"pos":Vector2.ZERO,"target":Vector2(0,-50),"face":Vector2.RIGHT,"windup":1.0,"boss":false,"attack_kind":"charge"}
	for kind in ["charge","ranged"]:
		e.attack_kind=kind
		check(art.enemy(e)==Vector2.UP and e.face==Vector2.RIGHT)
	e.windup=0
	check(art.enemy(e)==Vector2.RIGHT)
	for wood in [true,false]:
		for gap in [52.0,65.0]:
			for opened in [true,false]:
				var parts:=Gate.parts(Vector2.ZERO,gap,wood,opened)
				check(parts.size()==(2 if opened else 3))
				for part in parts:
					check((Gate.opacity(part,Vector2.ZERO)<1)==(opened and part.part=="front"))
					check(Gate.opacity(part,Vector2(0,90))==1)
					check(Gate.opacity(part,Vector2(130,0))==1)
	print("Perspectiva / falhas ",failures)
	quit(int(failures>0))

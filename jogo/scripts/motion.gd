extends RefCounted
static func move_actor(g,p: Vector2, motion: Vector2) -> Vector2:
	var x := p + Vector2(motion.x,0)
	if g.world.walkable(x): p.x = x.x
	var y := p + Vector2(0,motion.y)
	if g.world.walkable(y): p.y = y.y
	return p

static func move_toward_safe(g,pos: Vector2, target: Vector2, amount: float) -> Vector2:
	var step := (target-pos).limit_length(amount)
	if not g.world.clear_line(pos,target):
		var routed: Vector2=g.world.navigation_step(pos,target,amount)
		if routed.length_squared()>0: step=routed
	return g.move_actor(pos,step)


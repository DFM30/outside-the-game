extends RefCounted
## Pockets are additive. The existing gates, water, puzzle barriers and map geometry remain authoritative.
static func pocket(w,stage:int,target_fraction:float=0.42)->Dictionary:
	if stage<1 or stage>5 or w.game.transition: return {}
	var radius:float=70.0 if stage<=2 else 90.0
	var best:Dictionary={}
	var score:=INF
	for path in w.paths:
		for seg in range(3,path.size()-3,6):
			var base:Vector2=path[seg]
			var a:Vector2=path[seg-2]
			var b:Vector2=path[seg+2]
			if a.distance_to(b)<40: continue
			var normal:=a.direction_to(b).orthogonal()
			if base.x<w.size.x*0.12 or base.x>w.gate_position().x-550: continue
			for sign_value in [-1.0,1.0]:
				var pos:Vector2=base+normal*sign_value*168.0
				if w.on_ground(pos) or pos.x<80 or pos.y<100 or pos.y>w.size.y-150: continue
				var safe:bool=true
				for key in ["water","island","house"]:
					if w.region.has(key) and w.rect(w.region[key]).grow(radius+30).has_point(pos): safe=false
				for entry in w.region.get("waters",[]):
					if w.rect(entry).grow(radius+30).has_point(pos): safe=false
				for group in w.region.get("rounds",[]):
					for entry in group:
						if pos.distance_to(w.v(entry))<300: safe=false
				for key in ["learning_sites","memory_sites","page_sites"]:
					for entry in w.region.get(key,[]):
						if pos.distance_to(w.v(entry))<300: safe=false
				if not safe or w.game.puzzle_safe(pos): continue
				var distance:float=absf(base.x-w.size.x*target_fraction)
				if distance<score:
					score=distance
					best={"pos":pos,"radius":radius,"base":base,"item":pos+normal*sign_value*25.0}
	return best

static func beacons(g)->Array[Vector2]:
	var result:Array[Vector2]=[]
	if g.transition or g.stage==0: return result
	result.append(g.world.start_position())
	if g.stage<=2:
		for group in g.world.region.rounds:
			if group.size()>0: result.append(g.world.v(group[0]))
		if g.stage==2:
			for p in g.world.region.learning_sites: result.append(g.world.v(p))
		else: result.append(g.world.third_position())
	else:
		for p in g.world.region.learning_sites: result.append(g.world.v(p))
	return result

static func waypoint(g)->Vector2:
	if g.transition: return g.world.exit_position()
	if g.stage==0: return g.world.exit_position() if g.gate_open else g.Tutorial.TARGETS[mini(g.tutorial_step,8)]
	if g.stage==5 and g.final_mode==2: return g.world.prayer_position()
	if g.boss_announced and not g.predator_defeated: return g.world.boss_position()
	if g.stage==4 and g.guardian_solved: return g.world.exit_position()
	if g.stage==4 and g.predator_defeated: return g.world.guardian_position()
	if g.stage==4 and g.puzzle_round>=3: return g.world.boss_position()
	if g.gate_open: return g.world.gate_position()
	if g.stage==1:
		if g.puzzle_round>=2: return g.world.third_position()
		var pts:Array=g.world.puzzle_positions()
		var mean:=Vector2.ZERO
		for p in pts: mean+=p
		return mean/maxi(1,pts.size())
	return g.learning_position()

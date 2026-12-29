extends RefCounted
static func minion_alive(g) -> int:
	var n:=0
	for e in g.enemies:
		if not e.boss and e.hp>0: n+=1
	return n

static func spawn_candidate(g,offscreen: bool) -> bool:
	var candidates: Array=g.world.branches().duplicate()
	for attempt in range(70):
		var path: PackedVector2Array=candidates.pick_random()
		var i:=randi_range(0,path.size()-2)
		var p: Vector2=path[i].lerp(path[i+1],randf_range(0.12,0.88))
		if not g.world.walkable(p) or g.puzzle_safe(p) or p.x>g.world.gate_position().x-115 or p.distance_to(g.world.boss_position())<230 or p.distance_to(g.world.start_position())<170: continue
		if p.distance_to(g.player_pos)<(650.0 if offscreen else 220.0): continue
		var crowded:=false
		for e in g.enemies:
			if e.hp>0 and p.distance_to(e.pos)<85: crowded=true
		if crowded: continue
		g.spawn_enemy(p,false)
		return true
	return false

static func add_initial_minions(g) -> void:
	var additional:=maxi(0,g.MINION_INITIAL-g.minion_alive())
	for i in range(additional): g.spawn_candidate(false)

static func update_spawns(g,delta: float) -> void:
	g.spawn_clock-=delta
	if g.spawn_clock>0: return
	g.spawn_clock=randf_range(45,110)
	if g.minion_alive()>=g.MINION_CAP: return
	for i in range(g.enemies.size()-1,-1,-1):
		if not g.enemies[i].boss and g.enemies[i].hp<=0 and g.elapsed-float(g.enemies[i].get("defeat_at",-999.0))>=0.85: g.enemies.remove_at(i)
	g.spawn_candidate(true) # 1 por onda, antes eram 2–3 (média 2,5).


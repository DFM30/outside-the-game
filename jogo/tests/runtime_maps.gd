extends SceneTree
var failures:=0
func _initialize(): call_deferred("run")
func check(ok:bool,label:String):
	if not ok:
		failures+=1
		print("FALHA / ",label)
func connected(w,a:Vector2,b:Vector2)->bool:
	w.refresh_navigation()
	var ia:Vector2i=w.nearest_nav_cell(a)
	var ib:Vector2i=w.nearest_nav_cell(b)
	if not w.navigation.region.has_point(ia) or not w.navigation.region.has_point(ib): return false
	return not w.navigation.get_id_path(ia,ib).is_empty()
func run():
	var g=load("res://scenes/main.tscn").instantiate()
	root.add_child(g)
	g.finish_startup_credits()
	g.set_process(false)
	for stage in range(6):
		g.organizer_stage(stage)
		var w=g.world
		g.gate_open=false
		var pts:Array=[]
		if stage in [1,2]:
			for group in w.region.rounds:
				for p in group: pts.append(w.v(p))
		for key in ["learning_sites","memory_sites","page_sites"]:
			for p in w.region.get(key,[]): pts.append(w.v(p))
		for key in ["memory_start","morse_reference"]:
			if w.region.has(key): pts.append(w.v(w.region[key]))
		if stage==0: pts.append(w.guardian_position())
		for p in pts: check(w.walkable(p) and connected(w,w.start_position(),p),"fase %d / ponto %s"%[stage,p])
		check(not connected(w,w.start_position(),w.exit_position()),"saída bloqueada "+str(stage))
		g.gate_open=true
		if stage==4: g.guardian_solved=true
		check(connected(w,w.start_position(),w.exit_position()),"saída aberta "+str(stage))
		print("Região ",stage," / pontos ",pts.size()," / falhas acumuladas ",failures)
	for n in range(2,6):
		g.organizer_stage(n-1)
		g.start_transition(n)
		var w=g.world
		for item in w.region.items: check(connected(w,w.start_position(),w.v(item.pos)),"transição "+str(n)+" / "+item.id)
		check(connected(w,w.start_position(),w.exit_position()),"saída transição "+str(n))
	g.queue_free()
	await create_timer(0.35).timeout
	print("Mapas no motor / falhas ",failures)
	quit(failures)

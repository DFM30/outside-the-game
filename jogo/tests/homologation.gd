extends SceneTree
var failures:=0
func check(ok:bool,label:String):
	if not ok:
		failures+=1
		print("FALHA / ",label)
func _initialize(): call_deferred("run")
func run():
	var g=load("res://scenes/main.tscn").instantiate()
	root.add_child(g)
	g.finish_startup_credits()
	g.set_process(false)
	g.show_menu()
	await process_frame
	var tip:=false
	for child in g.menu_root.get_children():
		if child is Label and "playlist" in child.text:
			tip=true
			check(child.get_minimum_size().x<=504,"Largura da nota")
	check(tip,"Playlist")
	g.organizer_stage(1)
	g.show_cinema("passage")
	g.cinema.set_process(false)
	g.cinema.clock=1.8
	check(g.cinema.crossing(0)>g.cinema.crossing(1),"Passos independentes")
	g.cinema.queue_redraw()
	await process_frame
	g.hide_cinema()
	g.state="play"
	g.companion_pos=g.player_pos
	var e:Dictionary={"pos":g.player_pos,"kind":"wolf","hp":20,"boss":true}
	g.ally_cd=0
	g.eli_support(e)
	g.eli_support(e)
	check(e.hp==16,"Apoio e intervalo")
	g.ally_cd=0
	e.hp=2
	g.eli_support(e)
	check(e.hp==1,"Último golpe reservado")
	g.organizer_stage(4)
	g.gate_open=true
	g.guardian_solved=false
	check(not g.world.walkable(g.world.fork(1)[2]),"Trilha selada")
	g.guardian_solved=true
	for side in [-1,1]:
		var route:PackedVector2Array=g.world.fork(side)
		for j in range(route.size()-1):
			check(g.world.clear_line(route[j],route[j+1]),"Trilha "+str(side))
	g.organizer_stage(5)
	for i in range(20):
		g.spawn_enemy(g.player_pos,false)
		check(g.enemies.back().species<5,"Espécie reservada")
	g.queue_free()
	await create_timer(0.35).timeout
	print("Homologação 2.7.1 / falhas ",failures)
	quit(int(failures>0))

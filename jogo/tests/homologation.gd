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
	g.show_cinema("intro")
	g.cinema.set_process(false)
	g.cinema.clock=0.8
	check(g.cinema.arrival(7)>g.cinema.arrival(0),"Passos independentes")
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
	var start:Vector2=g.world.guardian_position()
	var finish:Vector2=g.world.exit_position()
	g.world.refresh_terrain()
	check(g.world.terrain_key=="region_4" and not g.world.clear_line(start,finish),"Antes do Guardião")
	for solved in [false,true]:
		g.guardian_solved=solved
		for side in [-1.0,1.0]:
			var prev:=start
			for x in range(0,251,10):
				var pos:Vector2=start+g.world.GuardianPaths.branch(x,side)
				check(g.world.clear_line(prev,pos) and pos.distance_to(finish)>65,"Ramal lateral")
				prev=pos
			check(not g.world.clear_line(prev,finish),"Sem atalho lateral")
		check(g.world.walkable(start+Vector2(140,0))==solved,"Centro condicionado ao Guardião")
	g.guardian_solved=true
	g.world.refresh_terrain()
	check(g.world.terrain_key=="region_4_revealed","Terreno após o Guardião")
	for dy in [-30,0,30]:
		var offset:=Vector2(0,dy)
		check(g.world.clear_line(start+offset,finish+offset),"Trilha contínua")
	for dy in [-104,104]:
		check(g.world.walkable(start+Vector2(119,dy)),"Posição de save anterior")
	g.organizer_stage(5)
	for i in range(20):
		g.spawn_enemy(g.player_pos,false)
		check(g.enemies.back().species<5,"Espécie reservada")
	g.queue_free()
	await create_timer(0.35).timeout
	print("Homologação 2.7.1 / falhas ",failures)
	quit(int(failures>0))

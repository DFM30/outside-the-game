extends SceneTree
const Cinema=preload("res://scripts/cinema.gd")
var failures:=0
func check(ok:bool):
	if not ok: failures+=1
func _initialize(): call_deferred("run")
func run():
	var g=load("res://scenes/main.tscn").instantiate()
	root.add_child(g)
	g.finish_startup_credits()
	g.show_creation()
	g.start_new()
	g.set_process(false)
	var scene=g.cinema
	scene.set_process(false)
	check(Cinema.stride(0,true,true,false)==4)
	check(Cinema.stride(13,true,true,false)==5)
	check(Cinema.stride(13,false,true,false)==4)
	for team in range(4):
		g.team=team
		g.rescue=g.make_rescue_party(g.player_pos,team)
		for mode in ["intro","ending"]:
			g.show_cinema(mode)
			check(scene.visible and scene.clock==0 and scene.bruno_clock==0)
			var start:Vector2=scene.position_at(0,mode=="ending")
			for line in range(5 if mode=="ending" else 6):
				g.dialogue_index=line
				scene.clock=0.45+line
				scene.update_bruno(0.7)
				scene.queue_redraw()
				await process_frame
			check(scene.arrival(7)==1.0 and start.x<scene.position_at(0,mode=="ending").x)
			if mode=="ending":
				check(not scene.bruno_arrived())
				scene.update_bruno(1.5)
				check(scene.bruno_arrived() and scene.bruno_position()==Vector2(613,307))
				scene.queue_redraw()
				await process_frame
	g.queue_free()
	await create_timer(0.25).timeout
	print("Cutscenes / falhas ",failures)
	quit(int(failures>0))

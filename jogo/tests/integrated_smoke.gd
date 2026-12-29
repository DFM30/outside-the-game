extends SceneTree
var g
var fails:=0
func _initialize(): call_deferred("run")
func check(ok:bool,detail:String):
	print(detail," / ",ok)
	if not ok: fails+=1
func drain():
	for _i in range(40):
		if g.state!="dialogue": break
		g.next_dialogue()
func route_to(goal:Vector2)->bool:
	g.world.refresh_navigation()
	var a:Vector2i=g.world.nearest_nav_cell(g.player_pos)
	var b:Vector2i=g.world.nearest_nav_cell(goal)
	if not g.world.navigation.region.has_point(a) or not g.world.navigation.region.has_point(b): return false
	var path:PackedVector2Array=g.world.navigation.get_point_path(a,b)
	if path.is_empty():
		print("ROUTE EMPTY ",a,b," goal ",goal," pocket ",g.world.exploration_pocket)
		return false
	# Move with actual collision in small steps, never teleport through a barrier.
	for pt in path:
		for _step in range(28):
			if g.player_pos.distance_to(pt)<2: break
			var before:Vector2=g.player_pos
			g.player_pos=g.move_actor(before,(pt-before).limit_length(8.0))
			if before.distance_to(g.player_pos)<0.05:
				print("BLOCKED ",before,pt," phase ",g.stage," pocket ",g.world.exploration_pocket)
				return false
	for _step in range(20):
		if g.player_pos.distance_to(goal)<8: return true
		var before:Vector2=g.player_pos
		g.player_pos=g.move_actor(before,(goal-before).limit_length(8.0))
		if before.distance_to(g.player_pos)<0.05: break
	return g.player_pos.distance_to(goal)<60
func run():
	g=load("res://scenes/main.tscn").instantiate()
	g.save_path="user://integrated_fixture.cfg"
	g.prefs_path="user://integrated_prefs.cfg"
	root.add_child(g)
	g.finish_startup_credits()
	g.reduced=true
	for i in range(1,6):
		g.organizer_stage(i)
		g.enemies.clear()
		check(g.combat.active(g),"Combo fase "+str(i))
		g.hp=83
		g.battery=50.0
		g.attack()
		check(g.combat.step==1 and is_equal_approx(g.attack_cd,0.43),"Primeiro ataque "+str(i))
		g.attack_pending=0
		g.attack_cd=0
		g.combat.reset()
		check(not g.world.walkable(g.world.gate_position()),"Portão fechado "+str(i))
		var pocket:Dictionary=g.world.exploration_pocket
		check(not pocket.is_empty(),"Área secreta "+str(i))
		if not pocket.is_empty():
			var reached:=route_to(pocket.base)
			if reached:
				for j in range(40):
					if g.player_pos.distance_to(pocket.item)<8: break
					g.player_pos=g.move_actor(g.player_pos,(pocket.item-g.player_pos).limit_length(8.0))
				reached=g.player_pos.distance_to(pocket.item)<60
			check(reached,"Caminhada até o bônus "+str(i))
			if reached:
				var words:int=g.learning_words.size()
				g.interact()
				if i<=4:
					check(g.state=="riddle","Inscrição opcional "+str(i))
					var previous:int=g.hp
					g.answer_riddle("resposta improvável xyz")
					check(g.hp==previous,"Erro não recebe bônus "+str(i))
					g.answer_riddle(str(g.riddle_data.answers[0]))
					check(g.hp>previous and g.pickups.has("riddle_"+str(i+1)),"Recompensa única "+str(i))
					var life:int=g.hp
					g.answer_riddle(str(g.riddle_data.answers[0]))
					check(g.hp==life,"Bônus sem duplicação "+str(i))
					g.close_inventory()
				else: check(g.pickups.has("riddle_6"),"Provisões da fase V")
				check(g.learning_words.size()==words,"Palavras obrigatórias intactas "+str(i))
		g.player_pos=g.world.start_position()
		g.discover_beacons()
		check(g.visited_beacons.get(g.map_key(),[]).has(0),"Marco descoberto "+str(i))
		g.show_learning("DIARY")
		g.open_map()
		check(g.state=="inventory","Mapa acessível no Livro "+str(i))
		g.travel_beacon(0)
		check(g.state=="play" and g.player_pos.distance_to(g.world.start_position())<2,"Retorno a marco "+str(i))
		await process_frame
	# Compare actual enemy windups in both health bands.
	for i in range(1,6):
		g.organizer_arena(i)
		var boss:Dictionary={}
		for e in g.enemies:
			if e.boss:
				boss=e
				break
		check(not boss.is_empty(),"Chefe presente "+str(i))
		if boss.is_empty(): continue
		g.player_pos=boss.pos+Vector2(-55,0)
		g.companion_pos=g.player_pos+Vector2(-220,0)
		boss.cooldown=0.0
		boss.pattern=0
		boss.windup=0.0
		boss.recover=0.0
		if i==5: g.update_dragon(boss,0.01)
		else: g.update_predator(boss,0.01)
		var full:float=boss.windup
		boss.hp=int(boss.max_hp*0.45)
		boss.cooldown=0.0
		boss.pattern=0
		boss.windup=0.0
		boss.recover=0.0
		if i==5: g.update_dragon(boss,0.01)
		else: g.update_predator(boss,0.01)
		check(full>0 and boss.windup>0 and boss.windup<full,"Chefe acelera abaixo de 50% "+str(i))
	g.organizer_stage(5)
	g.final_mode=2
	g.combat.charge=100
	g.attack()
	g.combat.light(g)
	check(g.attack_pending==0 and g.combat.charge==100,"Oração não permite ataque nem pulso")
	g.organizer_stage(3)
	g.organizer_mode=false
	g.journey_id="integrated-test"
	g.puzzle_round=3
	g.gate_open=true
	g.third_solved=true
	g.hp=75
	g.player_pos=g.world.boss_position()
	g.learning_words=g.LearningData.WORDS.duplicate()
	g.save_boss_checkpoint()
	g.boss_announced=true
	g.hp=0
	g.intercession_used=true
	g.bible_used=true
	g.state="defeat"
	g.retry_phase()
	check(g.stage==3 and g.puzzle_round==3 and g.gate_open and g.hp==75 and not g.boss_announced,"Retorno preserva enigmas antes do chefe")
	check(g.intercession_used and g.bible_used,"Repetição não reativa auxílios consumidos")
	check(g.learning_words.size()==12,"Livro preservado no marco")
	var original:=FileAccess.get_file_as_bytes(g.save_path)
	g.organizer_arena(4)
	check(g.stage==4 and g.organizer_mode and g.puzzle_round==3,"Atalho de teste para arena")
	g.organizer_final_cell()
	check(g.final_cell_pending and g.state=="learning" and g.learning_words.size()==12,"Atalho de teste para cela")
	check(FileAccess.get_file_as_bytes(g.save_path)==original,"Atalhos de teste preservam save")
	g.organizer_stage(2)
	g.graphics_quality=2
	g.update_world_lights()
	check(g.world_lights.size()==3 and g.world_lights[0].enabled,"Luzes dinâmicas ativadas")
	g.graphics_quality=0
	g.update_world_lights()
	check(not g.world_lights[0].enabled,"Qualidade baixa desativa luz adicional")
	g.queue_free()
	await create_timer(0.35).timeout
	print("Integração: ",fails," falhas.")
	quit(fails)

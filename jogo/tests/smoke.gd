extends SceneTree
const Predators = preload("res://scripts/predators.gd")
const Dragon = preload("res://scripts/dragon.gd")
const Narrative = preload("res://scripts/narrative.gd")
const Puzzles = preload("res://scripts/puzzles.gd")
const IntercessionLights = preload("res://scripts/intercession_lights.gd")
var game
var failures := 0

func check(result: bool, message: String) -> void:
	if not result:
		failures+=1
		push_error(message)

func _initialize() -> void:
	call_deferred("run_checks")

func drain_dialogue() -> void:
	var count:=0
	while game.state=="dialogue" and count<50:
		game.next_dialogue()
		count+=1

func run_checks() -> void:
	var bank:=Narrative.load_bank()
	for n in range(1,6): check(bank.get(str(n),[]).size()==30,"30 falas fase %d" % n)
	for value in ["Jesus","CRISTO!","O caminho é Cristo","Jseus","O Senhor","Jesus é o caminho","João 14:6"]:
		check(Narrative.correct_answer(value),"Resposta válida: "+value)
	for value in ["esquerda","direita","não é Cristo","Cristiano",""]:
		check(not Narrative.correct_answer(value),"Resposta inválida: "+value)
	for t in range(4):
		for n in range(1,6):
			var weak: bool=n==t+1
			check(Predators.disadvantaged(t,n)==weak,"Correspondência equipe/fase")
			check(Predators.outgoing(20,t,n,true)==(15 if weak else 20),"Dano causado")
			check(Predators.incoming(20,t,n,true)==(26 if weak else 20),"Dano recebido")
			check(Predators.outgoing(20,t,n,false)==20 and Predators.incoming(20,t,n,false)==20,"Inimigo comum sem multiplicador")
	game=load("res://scenes/main.tscn").instantiate()
	game.save_path="user://outside_smoke_checkpoint.cfg"
	root.add_child(game)
	check(game.state=="startup" and game.credits.visible,"Créditos antes do menu")
	var expected: Array = ["Sheeps","PG dos Sheeps","Ministério Jovem EV","Lions","Davizeira.https","Minha mãe","Pega ai"]
	for i in range(expected.size()):
		check(game.credits.index==i and game.credits.CARDS[i][1]==expected[i],"Cartela %d" % i)
		game.credits.advance()
	check(game.state=="menu" and game.menu_root.visible,"Menu após a distribuição")
	game.show_creation()
	game.team=2
	game.start_new()
	check(game.stage==0 and game.state=="dialogue","Início direto na Fase 0")
	check(game.cinema.visible,"Cutscene de abertura")
	drain_dialogue()
	check(not game.cinema.visible and game.state=="play","Abertura entrega controle")
	var prayer_messages: Dictionary={}
	for i in range(30): prayer_messages[IntercessionLights.message(12345,i)]=true
	check(prayer_messages.size()==30,"30 mensagens sem repetição")
	check(game.REFERENCES.size()==9,"Nove referências")
	for n in range(1,6):
		game.begin_stage(n)
		await process_frame
		check(game.world.branches().size()>=2,"Caminhos alternativos %d" % n)
		check(game.world.size.x>1760 and game.world.size.y>960,"Mapa expandido %d" % n)
		check(game.enemies.back().kind==Predators.KINDS[n] and game.enemies.back().max_hp==Predators.LIFE[n],"Boss da fase %d" % n)
		if n==3:
			check(game.world.size==Vector2(4520,1920),"Lago ampliado")
			check(game.world.region.waters.size()==2,"Duas travessias")
			check(game.world.walkable(game.world.third_position()),"Ilha acessível antes da segunda ponte")
		if n==5:
			var families: Dictionary={}
			for e in game.enemies:
				if not e.boss: families[e.species]=true
			for species in range(1,5): check(families.has(species),"Família anterior presente no jardim: %d" % species)
			var next_index: int=game.final_minion_index
			for i in range(5):
				game.spawn_enemy(game.world.start_position(),false)
				check(game.enemies.back().species==1+(next_index+i)%5,"Reforço alterna famílias")
				game.enemies.pop_back()
		check(game.world.walkable(game.world.start_position()),"Entrada livre %d" % n)
		check(not game.world.walkable(game.world.gate_position()),"Portão fechado %d" % n)
		game.world.refresh_navigation()
		var origin: Vector2i=game.world.nearest_nav_cell(game.world.start_position())
		var endpoint: Vector2i=game.world.nearest_nav_cell(game.world.exit_position())
		if game.world.navigation.region.has_point(endpoint):
			check(game.world.navigation.get_id_path(origin,endpoint).is_empty(),"Saída bloqueada no A* %d" % n)
		for round_index in range(2):
			var data: Dictionary=Puzzles.sequence(n,round_index)
			var points: Array=game.world.puzzle_positions()
			check(points.size()==data.names.size(),"Inscrições e posições %d/%d" % [n,round_index])
			for idx in data.order:
				check(game.world.walkable(points[idx]),"Inscrição acessível %d/%d/%d" % [n,round_index,idx])
				game.player_pos=points[idx]
				game.interact()
				drain_dialogue()
			check(game.puzzle_round==round_index+1,"Progresso %d/%d" % [n,round_index])
		if n==4:
			check(not game.gate_open,"Portão exige o Dente-de-Sabre")
			game.player_pos=game.world.boss_position()
			game.update_game(0.01)
			drain_dialogue()
			check(game.boss_announced and game.enemies.back().kind=="sabre","Dente-de-Sabre antes do Guardião")
			game.damage_enemy(game.enemies.back(),999)
			check(game.predator_defeated and game.gate_open,"Boss libera bifurcação")
			game.player_pos=game.world.guardian_position()
			game.interact()
			drain_dialogue()
			check(game.state=="guardian","Guardião abriu")
			game.answer_guardian("esquerda")
			check(not game.guardian_solved,"Esquerda inválida")
			game.answer_guardian("direita")
			check(not game.guardian_solved,"Direita inválida")
			game.answer_guardian("O caminho é Cristo")
			drain_dialogue()
		else:
			game.player_pos=game.world.third_position()
			game.interact()
			check(game.state=="puzzle","Terceiro desafio %d" % n)
			match n:
				1:
					game.third_option(1)
					game.confirm_third()
					check(not game.third_solved,"Espelho errado")
					game.third_option(0)
					game.confirm_third()
				2:
					game.third_option(0)
					check(not game.third_solved,"Reflexo errado")
					game.third_option(3)
				3:
					game.third_option(0)
					game.confirm_third()
					check(not game.third_solved,"Peso insuficiente")
					game.third_option(2)
					game.third_option(3)
					game.confirm_third()
				5:
					game.confirm_third()
					check(not game.third_solved,"Lanternas incompletas")
					game.third_option(0)
					game.third_option(2)
					game.third_option(3)
					game.confirm_third()
		check(game.third_solved and game.puzzle_round==3 and game.gate_open,"Três enigmas fase %d" % n)
		check(game.world.walkable(game.world.gate_position()),"Portão liberado %d" % n)
		game.world.refresh_navigation()
		origin=game.world.nearest_nav_cell(game.world.start_position())
		endpoint=game.world.nearest_nav_cell(game.world.exit_position())
		check(game.world.navigation.region.has_point(endpoint),"Célula de saída %d" % n)
		if game.world.navigation.region.has_point(endpoint):
			check(not game.world.navigation.get_id_path(origin,endpoint).is_empty(),"Saída alcançável no A* %d" % n)
		if n<4:
			game.boss_announced=true
			game.damage_enemy(game.enemies.back(),999)
			drain_dialogue()
			check(game.transition,"Caminho intermediário %d" % n)
			for item in game.transition_items: check(game.world.walkable(item.pos),"Coletável alcançável")
			game.player_pos=game.world.exit_position()
			game.update_game(0.01)
			drain_dialogue()
			check(game.stage==n+1 and not game.transition,"Transição fase %d" % n)
		elif n==4:
			game.player_pos=game.world.exit_position()
			game.update_game(0.01)
			drain_dialogue()
			check(game.transition,"Caminho IV")
			game.player_pos=game.world.exit_position()
			game.update_game(0.01)
			drain_dialogue()
			check(game.stage==5,"Transição ao jardim")
	game.boss_announced=true
	var dragon: Dictionary=game.enemies.back()
	check(dragon.kind=="dragon" and dragon.max_hp==280,"Dragão final")
	check(Dragon.breath_hit(Vector2.ZERO,Vector2.RIGHT,Vector2(100,0)),"Sopro: ponto interno")
	check(not Dragon.breath_hit(Vector2.ZERO,Vector2.RIGHT,Vector2(-100,0)),"Sopro: ponto atrás")
	check(not Dragon.breath_hit(Vector2.ZERO,Vector2.RIGHT,Vector2(250,0)),"Sopro: alcance")
	check(not Dragon.breath_hit(Vector2.ZERO,Vector2.RIGHT,Vector2(80,100)),"Sopro: fora do cone")
	game.damage_enemy(game.enemies.back(),999)
	check(game.state=="scripted_loss","Derrota programada")
	game.rescue_arrives()
	drain_dialogue()
	check(game.rescue.size()==6,"Seis aliados no resgate")
	for t in range(4):
		var party: Array[Dictionary]=game.make_rescue_party(game.world.rescue_position(),t)
		var counts: Array[int]=[0,0,0,0]
		counts[t]=2
		for member in party:
			counts[int(member.team)]+=1
			check(game.world.walkable(member.pos),"Posição inicial do aliado livre")
		check(counts==[2,2,2,2],"Duas pessoas de cada equipe")
	# Cada um dos seis aliados contribui para o combate, sem aumentar o dano total por ciclo.
	var before_hp: int=dragon.hp
	game.player_pos=dragon.pos+Vector2(-100,50)
	for i in range(game.rescue.size()):
		game.rescue[i].pos=dragon.pos+Vector2.from_angle(lerpf(0.12,PI-0.12,float(i)/5.0))*108.0
		game.rescue[i].attack_cd=0.0
	game.update_rescue(0.01)
	check(dragon.hp==before_hp-12,"Seis aliados atacam individualmente")
	for member in game.rescue: check(member.attack_fx>0.0,"Efeito individual de ataque")
	game.damage_enemy(game.enemies.back(),999)
	drain_dialogue()
	check(game.final_mode==2,"Oração coletiva")
	check(dragon.windup==0 and dragon.impact==0,"Ataques cancelados na oração")
	game.player_pos=game.world.prayer_position()
	game.companion_pos=game.world.prayer_position()+Vector2(0,-82)
	for i in range(game.rescue.size()):
		game.rescue[i].pos=game.prayer_ally_target(i)
	check(game.party_at_prayer(),"Todos reunidos para oração")
	var last_pos: Vector2=game.rescue.back().pos
	game.rescue.back().pos+=Vector2(150,0)
	check(not game.party_at_prayer(),"Oração aguarda o último integrante")
	game.rescue.back().pos=last_pos
	game.prayer_progress=4.99
	game.update_game(0.05)
	check(game.dragon_ashes>0 and dragon.hp==0,"Desintegração do dragão")
	var seen_bruno:=false
	var count:=0
	while game.state=="dialogue" and count<50:
		if game.cinema.visible and game.cinema.mode=="ending" and game.dialogue_index==3:
			check(game.rescue.size()+2==8,"Oito amigos no encerramento")
			game.cinema.update_bruno(1.0)
			check(not game.cinema.bruno_arrived(),"Bruno ainda está correndo")
			game.next_dialogue()
			check(game.dialogue_index==3,"Corrida não é cortada")
			game.cinema.update_bruno(2.0)
			var stopped: Vector2=game.cinema.bruno_position()
			game.cinema.update_bruno(30.0)
			check(game.cinema.bruno_arrived() and game.cinema.bruno_position()==stopped,"Bruno chega uma vez e permanece")
		if game.speaker_label.text=="Bruno" and game.speech_label.text=="SOCORRO!!!": seen_bruno=true
		game.next_dialogue()
		count+=1
	check(seen_bruno,"Cutscene com Bruno")
	check(game.state=="final_credits","Tela CONTINUA e créditos")
	game.update_final_credits(3.1)
	check(game.final_credits_started,"Créditos em movimento")
	game.update_final_credits(40.0)
	check(game.state=="complete","Final completo")
	game.show_menu()
	await process_frame
	check(game.state=="menu" and not is_instance_valid(game.credits),"Créditos não reaparecem ao voltar ao menu")
	game.begin_stage(2)
	if not game.prayer_lights.is_empty():
		var light: Dictionary=game.prayer_lights[0]
		game.player_pos=light.pos
		game.hp=60
		game.collect_prayer_light()
		check(game.hp==60+int(light.heal),"Cura da intercessão")
		check(game.prayer_collected.has(light.id),"Luz recolhida persistida")
	game.hp=100
	game.invulnerable=0
	game.enemy_hit(15)
	check(game.hp==85,"Dano elevado")
	game.enemy_hit(15)
	check(game.hp==85,"Janela de invulnerabilidade")
	game.invulnerable=0
	game.hp=1
	game.intercession_used=false
	game.enemy_hit(20)
	check(game.state=="intercession" and game.intercession_used,"Segunda vida")
	game.resume_intercession()
	check(game.hp==100 and game.invulnerable==5.0,"Retorno com proteção")
	game.invulnerable=0
	game.enemy_hit(999)
	check(game.state=="defeat","Segunda morte normal")
	game.show_menu()
	game.show_creation()
	game.name_input.text="Bruno"
	game.start_new()
	check(game.state=="menu" and is_instance_valid(game.modal),"Bruno não inicia")
	game.player_name="Sidney"
	check(game.is_junyor(),"Sidney mantém as dicas")
	game.player_name="Rafinha"
	game.begin_stage(1)
	game.attack()
	check(game.attack_cd==0.8 and game.attack_pending==0.15,"Cooldown e preparação")
	game.kick_ball()
	check(game.balls.size()==1 and game.kick_cd==5.0,"Bola exclusiva")
	# HOTFIX: atalho, PIN e isolamento do salvamento de testes.
	game.begin_stage(1)
	await process_frame
	var before_save:=FileAccess.get_file_as_string(game.save_path)
	var shortcut:=InputEventKey.new()
	shortcut.keycode=KEY_Z
	shortcut.ctrl_pressed=true
	shortcut.pressed=true
	game._input(shortcut)
	check(game.state=="organizer_pin","Ctrl+Z abre PIN em jogo")
	game.check_organizer(game.organizer_code)
	check(game.stage==1 and game.state=="organizer_pin","PIN incorreto não avança")
	game.cancel_organizer()
	check(game.state=="play" and game.stage==1,"Cancelar retorna ao jogo")
	await process_frame
	game._input(shortcut)
	game.check_organizer(game.organizer_code)
	check(game.stage==2 and game.organizer_mode,"PIN avança para fase II em teste")
	check(FileAccess.get_file_as_string(game.save_path)==before_save,"Save preservado no salto")
	check(game.world.region.reflection_pond.symbols.size()==3,"Três desenhos reunidos na entrada")
	check(game.world.start_position()==Vector2(150,480),"Entrada perto da água")
	check(game.healing_reward(0)=="Vida já estava completa.","Não anuncia cura inexistente")
	game.hp=70
	var first: Dictionary=Puzzles.sequence(2,0)
	for idx in first.order:
		game.player_pos=game.world.puzzle_positions()[idx]
		game.interact()
	check(game.hp==100 and game.reward_body.text.contains("+30 HP"),"Cura efetiva anunciada")
	game.collect_reference("Bíblia")
	game.update_rewards(5.1)
	check(game.reward_body.text.contains("Bíblia"),"Bônus da Bíblia na fila")
	game.show_menu()
	await process_frame
	game._input(shortcut)
	check(game.state=="organizer_pin","Ctrl+Z abre PIN no menu")
	game.check_organizer(game.organizer_code)
	check(game.state=="menu" and is_instance_valid(game.modal),"PIN abre seleção de regiões")
	print("SMOKE: ","PASS" if failures==0 else "FAIL (%d)" % failures)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	quit(failures)

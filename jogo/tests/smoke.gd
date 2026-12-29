extends SceneTree
# Executar após importar no Godot 4.3: godot --headless --path . --script res://tests/tutorial_smoke.gd
const Tutorial = preload("res://scripts/tutorial.gd")
var game
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	if not ok:
		failures+=1
		push_error(message)

func drain() -> void:
	for i in range(30):
		if game.state!="dialogue": return
		game.next_dialogue()

func run() -> void:
	game=load("res://scenes/main.tscn").instantiate()
	game.save_path="user://outside_campaign_smoke_checkpoint.cfg"
	root.add_child(game)
	game.finish_startup_credits()
	game.show_creation()
	game.start_new()
	check(game.stage==0 and game.state=="dialogue" and game.cinema.visible,"Início direto e cena original")
	drain()
	check(game.state=="play" and game.tutorial_step==0,"Tutorial começa após a cena")
	check(game.world.paths.size()==1 and not game.world.walkable(game.world.gate_position()),"Trilha única e portão fechado")
	game.player_pos=game.world.guardian_position()
	game.interact()
	check(not game.gate_open,"Não pode pular o tutorial")
	game.player_pos=Tutorial.TARGETS[0]
	game.update_tutorial()
	for i in [1,2]:
		game.player_pos=Tutorial.TARGETS[i]
		game.interact()
		drain()
	check(game.tutorial_step==3 and game.inventory.has("Pilhas"),"Coleta e interação")
	game.show_inventory()
	game.close_inventory()
	check(game.tutorial_step==4 and not game.lantern_on,"Mochila e preparação da luz")
	game.player_pos=Tutorial.TARGETS[4]
	game.handle_action("lantern")
	check(game.tutorial_step==5 and game.lantern_on,"Lanterna")
	game.player_pos=Tutorial.TARGETS[5]
	game.handle_action("dash")
	check(game.tutorial_step==6,"Esquiva")
	game.player_pos=Tutorial.TARGETS[6]-Vector2(40,0)
	game.attack_direction=Vector2.RIGHT
	game.resolve_attack()
	check(game.tutorial_step==7,"Golpe no alvo")
	game.player_pos=Tutorial.RUNES[1]
	game.interact()
	check(game.tutorial_runes==0,"Ordem errada rejeitada")
	for at in Tutorial.RUNES:
		game.player_pos=at
		game.interact()
	check(game.tutorial_step==8,"Sequência correta")
	game.player_pos=game.world.guardian_position()
	game.interact()
	drain()
	check(game.tutorial_step==Tutorial.DONE and game.gate_open,"Guardião libera a saída")
	check(game.learning_words.is_empty() and game.hp==game.MAX_HP,"Tutorial sem palavras e sem dano")
	game.dash_time=0.0
	game.player_pos=game.world.exit_position()
	game.update_game(0.0)
	check(game.stage==1,"Entrada na fase original")
	drain()
	game.show_inventory()
	game.open_map()
	game.close_inventory()
	check(game.has_book,"Entrega do livro")
	game.show_learning("DIARY")
	game.close_learning()
	for phase in range(1,6):
		check(game.stage==phase and game.state=="play","Entrada %d" % phase)
		print("Fase ",phase)
		if phase<=2:
			for n in ([0,1] if phase==1 else []):
				var pts=game.world.puzzle_positions()
				for j in game.Puzzles.sequence(phase,n).order: visit(pts[j])
				drain()
			if phase==1:
				visit(game.world.third_position())
				game.third_option(0)
				game.third_option(1)
				game.confirm_third()
			else:
				visit(game.learning_position())
				var water=board()
				for j in [1,0,2,1]: water.cross(water.step,j)
				visit(game.learning_position())
				water=board()
				check(water.lamps[0].text=="?","Senha oculta")
				for digit in game.water_code: water.digit(digit)
				water.submit()
				await create_timer(1.0).timeout
				check(game.learning_words.has("E01"),"Senha")
				visit(game.learning_position())
				var b=board()
				for i in range(4):
					if b.options[i]!=i:
						var j=b.options.find(i)
						b.cycle_mirror(i)
						b.cycle_mirror(j)
				b.check_mirror()
				visit(game.learning_position())
				b=board()
				b.reveal_light()
				b.hide_light()
				for symbol in ["△","✦","◇","○","□"]: b.add_symbol(symbol)
				b.check_light()
		elif phase==3:
			visit(game.learning_position())
			var cards=board().body.find_children("*","Button",true,false).filter(func(btn):return btn.text=="")
			check(cards.size()==3,"Testemunho")
			cards[1].pressed.emit()
			for i in range(3): visit(game.field_page_position(i))
			visit(game.learning_position())
			board().entry.text_submitted.emit("Jesus")
			visit(game.morse_reference_position())
			game.close_learning()
			visit(game.learning_position())
			board().entry.text_submitted.emit("verdade")
		elif phase==4:
			visit(game.learning_position())
			var b=board()
			for i in range(5):
				b.cycle_weight(i)
				if i not in [1,4]: b.cycle_weight(i)
			b.check_balance()
			visit(game.memory_start_position())
			for i in range(5): visit(game.memory_object_position(i))
			visit(game.learning_position())
			for i in range(4,-1,-1): visit(game.memory_object_position(i))
			visit(game.memory_start_position())
			b=board()
			b.selection=[0,2,3]
			b.check_memory()
			visit(game.learning_position())
			b=board()
			for i in [2,0,3,1]: b.toggle_event(i)
			b.check_clock()
		else:
			visit(game.learning_position()+Vector2(-108,45))
			visit(game.learning_position())
			board().help_traveler()
			board().entry.text_submitted.emit("vida")
			for d in [Vector2.DOWN,Vector2.DOWN,Vector2.RIGHT,Vector2.RIGHT,Vector2.RIGHT,Vector2.UP,Vector2.UP]:
				visit(game.field_block_position()-d*43)
			visit(game.learning_position())
			board().select_verse(3)
			board().entry.text_submitted.emit("amor")
		check(game.puzzle_round==3,"Desafios %d" % phase)
		game.player_pos=game.world.boss_position()
		game.update_game(0.01)
		drain()
		check(game.boss_announced,"Encontro %d" % phase)
		game.dragon_reveal=0
		var enemy=game.enemies.filter(func(e):return e.boss)[0]
		game.damage_enemy(enemy,999)
		drain()
		if phase==4:
			visit(game.world.guardian_position())
			drain()
			game.answer_guardian("Jesus")
			drain()
			game.player_pos=game.world.exit_position()
			game.update_game(0.01)
		if phase<5:
			check(game.transition,"Transição %d" % phase)
			game.player_pos=game.world.exit_position()
			game.update_game(0.01)
			drain()
		else:
			check(game.state=="scripted_loss","Queda")
			game.rescue_arrives()
			drain()
			game.damage_enemy(enemy,999)
			drain()
			game.player_pos=game.world.prayer_position()
			game.companion_pos=game.player_pos+Vector2(0,-82)
			for i in range(game.rescue.size()): game.rescue[i].pos=game.prayer_ally_target(i)
			for tick in range(105):
				if game.state=="play": game.update_game(0.05)
			drain()
			check(game.final_cell_pending and game.learning_words.size()==12,"Cela")
			var b=board()
			for id in game.LearningData.ORDER: b.choose_final(id)
			b.check_final()
			game.cinema.update_bruno(3)
			drain()
			game.cinema.update_bruno(3)
			drain()
			check(game.completed and game.state=="final_credits","Epílogo")
			game.finish_final_credits()
			check(game.state=="complete","Fim")
	print("Campanha: %d falhas" % failures)
	game.queue_free()
	await create_timer(0.35).timeout
	quit(1 if failures else 0)
func board():
	return game.modal.get_child(-1)
func visit(pos):
	game.player_pos=pos
	game.interact()

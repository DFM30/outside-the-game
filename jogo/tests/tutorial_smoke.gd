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
	game.save_path="user://outside_tutorial_smoke_checkpoint.cfg"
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
	check(not game.cinema.visible and game.state=="dialogue","Diálogo direto no mapa da Fase I")
	drain()
	check(not game.cinema.visible and game.state=="play","Controle devolvido sem cena extra")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	print("Tutorial smoke: %d falhas" % failures)
	game.queue_free()
	await create_timer(0.35).timeout
	quit(1 if failures else 0)

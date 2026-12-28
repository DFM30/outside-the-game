extends SceneTree
# Executar depois da importação no Godot 4.3; teste ainda não executado nesta entrega.
const Puzzles=preload("res://scripts/puzzles.gd")
var game
var failures:=0
func _initialize() -> void:
	call_deferred("run")
func check(ok: bool,message: String) -> void:
	if not ok:
		failures+=1
		push_error(message)
func drain() -> void:
	for i in range(30):
		if game.state!="dialogue": return
		game.next_dialogue()
func run() -> void:
	game=load("res://scenes/main.tscn").instantiate()
	game.save_path="user://outside_beta210_smoke.cfg"
	root.add_child(game)
	game.finish_startup_credits()
	game.organizer_stage(2)
	drain()
	check(game.puzzle_round==0 and game.world.puzzle_positions().size()==3,"Fase II começa pela primeira sequência de inscrições")
	for round_index in [0,1]:
		var points: Array=game.world.puzzle_positions()
		var original: Dictionary=Puzzles.sequence(1,round_index)
		# A primeira pedra da leitura normal deve ser rejeitada.
		game.player_pos=points[original.order[0]]
		game.interact()
		check(game.lit_runes.is_empty() and game.puzzle_round==round_index,"Ordem normal rejeitada")
		for index in Puzzles.sequence(2,round_index).order:
			game.player_pos=points[index]
			game.interact()
			drain()
	check(game.puzzle_round==2 and game.learning_words.has("E01") and not game.gate_open,"E01 após as duas sequências, sem farol repetido")
	game.player_pos=game.learning_position()
	game.interact()
	game.complete_learning("E02")
	check(game.mirror_done and game.learning_words.has("E02") and not game.gate_open,"Novo espelho obrigatório")
	game.player_pos=game.learning_position()
	game.interact()
	game.complete_learning("E08")
	check(game.gate_open and game.learning_words.has("E08"),"Portão somente após espelho e luz")
	game.organizer_stage(3)
	drain()
	check(game.minion_alive()<=3,"Limite inicial de minions")
	game.player_pos=game.learning_position()
	game.interact()
	game.complete_learning("E05")
	for i in range(3):
		game.player_pos=game.field_page_position(i)
		game.interact()
	check(game.field_pages.size()==3,"Coleta física de páginas")
	game.player_pos=game.learning_position()
	game.interact()
	game.complete_learning("E10")
	check(game.learning_words.has("E10"),"Recompensa do livro")
	game.organizer_stage(5)
	drain()
	game.player_pos=game.learning_position()+Vector2(-108,45)
	game.interact()
	check(game.field_remedy,"Remédio físico")
	game.player_pos=game.learning_position()
	game.interact()
	game.complete_learning("E14")
	for direction in [Vector2.DOWN,Vector2.DOWN,Vector2.RIGHT,Vector2.RIGHT,Vector2.RIGHT,Vector2.UP,Vector2.UP]:
		game.player_pos=game.field_block_position()-direction*43.0
		game.interact()
	check(game.learning_words.has("E19") and game.puzzle_round==2,"Bloco físico ativa a placa")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	print("Beta 2.1.3 smoke: %d falhas" % failures)
	game.queue_free()
	await create_timer(0.35).timeout
	quit(1 if failures else 0)

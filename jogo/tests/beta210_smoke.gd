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
	check(game.world.puzzle_positions().is_empty(),"Sem runas na água")
	game.player_pos=game.learning_position()
	game.interact()
	var panel=game.modal.get_child(-1)
	panel.cross(0,0)
	check(panel.step==0,"Reflexo partido")
	for j in [1,0,2,1]: panel.cross(panel.step,j)
	game.player_pos=game.learning_position()
	game.interact()
	panel=game.modal.get_child(-1)
	check(panel.grade("2417","2148")==["Posição correta","Posição errada","Posição errada","Ausente"],"Três retornos")
	check(panel.grade("2417","2144")==["Posição correta","Posição errada","Posição errada","Ausente"],"Dígitos duplicados")
	for digit in game.water_code: panel.digit(digit)
	panel.submit()
	await create_timer(1.0).timeout
	check(game.puzzle_round==2 and game.learning_words.has("E01"),"Duas travessias")
	check(game.Narrative.equivalent("Jseus",["Jesus"]) and game.Narrative.equivalent("Aslam",["aslan"]),"Nomes")
	check(not game.Narrative.equivalent("Não é Jesus",["Jesus"]),"Negação")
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
	check(game.minion_alive()<=4,"Limite inicial de minions")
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

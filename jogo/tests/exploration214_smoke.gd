extends SceneTree
# Teste do novo fluxo de campo. Execute após importar no Godot 4.3.
var game
var failures:=0
func _initialize() -> void:
	call_deferred("run")
func check(ok: bool, description: String) -> void:
	if not ok:
		failures+=1
		push_error(description)
func go(p: Vector2) -> void:
	game.player_pos=p
	game.interact()
func run() -> void:
	game=load("res://scenes/main.tscn").instantiate()
	game.save_path="user://outside_beta214_smoke.cfg"
	root.add_child(game)
	game.finish_startup_credits()
	game.organizer_stage(3)
	go(game.learning_position())
	game.complete_learning("E05")
	go(game.learning_position())
	check(game.state=="play" and game.field_pages.is_empty(),"Livro não pode ser resolvido antes da busca")
	for i in range(3):
		check(game.world.walkable(game.field_page_position(i)),"Página caminhável")
		go(game.field_page_position(i))
	check(game.field_pages.size()==3,"Três fragmentos distintos")
	go(game.learning_position())
	game.modal.get_child(game.modal.get_child_count()-1).check_text("JESUS","JESUS")
	check(game.learning_words.has("E10"),"Palavra do livro")
	go(game.morse_reference_position())
	check(game.state=="learning" and game.modal.get_child(game.modal.get_child_count()-1).id=="MORSE_GUIDE","Placa de referência abre alfabeto")
	game.close_learning()
	go(game.learning_position())
	var board=game.modal.get_child(game.modal.get_child_count()-1)
	check(board.id=="E18","Painel da mensagem")
	var image=board.body.find_children("*","TextureRect",true,false).back()
	check(image.size==Vector2(810,155) and image.position.y+image.size.y<320,"Morse dentro do painel e acima da resposta")
	board.show_morse_reference()
	check(board.id=="MORSE_GUIDE","Consulta dentro do painel")
	board.return_to_morse()
	board.check_text("VERDADE","VERDADE")
	check(game.learning_words.has("E18") and game.gate_open,"Morse libera a fase após os demais enigmas")
	game.organizer_stage(4)
	go(game.learning_position())
	game.complete_learning("E11")
	go(game.memory_start_position())
	check(game.field_memory_phase==1,"Instruções iniciam observação")
	go(game.learning_position())
	check(game.field_memory_phase==1,"Não mudar sem visitar os cinco objetos")
	for i in range(5):
		check(game.world.walkable(game.memory_object_position(i)),"Objeto caminhável")
		go(game.memory_object_position(i))
	go(game.learning_position())
	check(game.field_memory_phase==2 and game.field_memory_seen.size()==5,"Mudança após a primeira caminhada")
	go(game.memory_start_position())
	check(game.state=="play","Não responder sem a segunda observação")
	for i in range(4,-1,-1): go(game.memory_object_position(i))
	go(game.memory_start_position())
	board=game.modal.get_child(game.modal.get_child_count()-1)
	board.selection=[0,2,3]
	board.check_memory()
	check(game.learning_words.has("E15") and game.puzzle_round==2,"Memória validada e progressão")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	print("Beta 2.1.4 exploration smoke: %d falhas" % failures)
	game.queue_free()
	await create_timer(0.35).timeout
	quit(1 if failures else 0)

extends SceneTree
# Executar: godot --headless --path . --script res://tests/learning_smoke.gd
const Data = preload("res://scripts/learning_data.gd")
const Puzzles = preload("res://scripts/puzzles.gd")
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var words: Dictionary=Data.WORDS.duplicate(true)
	if not Data.complete(words) or not Data.correct(Data.ORDER,words):
		push_error("Falha no gabarito final")
		quit(1)
		return
	var swap: Array=Data.ORDER.duplicate()
	swap[7]="E21"
	swap[10]="E19"
	if not Data.correct(swap,words):
		push_error("Ocorrências de A deveriam ser intercambiáveis")
		quit(1)
		return
	swap[0]="E18"
	if Data.correct(swap,words):
		push_error("Frase inválida aceita")
		quit(1)
		return
	for i in range(2):
		var original: Dictionary=Puzzles.sequence(1,i)
		var reversed: Array=original.order.duplicate()
		reversed.reverse()
		var water: Dictionary=Puzzles.sequence(2,i)
		if water.order!=reversed or water.clue!=original.clue:
			push_error("Inversão da água incorreta")
			quit(1)
			return
	print("PASS: validação da frase e inversão de sequências (Godot).")
	quit(0)

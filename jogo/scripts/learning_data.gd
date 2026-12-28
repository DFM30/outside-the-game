extends RefCounted
const PHASES = {2:["E01","E02","E08"],3:["E05","E10","E18"],4:["E11","E15","E16"],5:["E14","E19","E21"]}
const WORDS = {"E01":"CAMINHO","E02":"É","E05":"CRISTO","E08":"O","E10":"JESUS","E11":"E","E14":"VIDA","E15":"APRENDEMOS","E16":"QUE","E18":"VERDADE","E19":"A","E21":"A"}
const ORDER = ["E15","E16","E10","E05","E02","E08","E01","E19","E18","E11","E21","E14"]
const DIRECT = ["E10","E14","E18"]
const TITLES = {"E01":"O Mundo Invertido","E02":"O Espelho da Verdade","E05":"O Falso Testemunho","E08":"Luz e Sombra","E10":"O Livro Fragmentado","E11":"O Peso das Escolhas","E14":"O Sacrifício","E15":"A Memória Perdida","E16":"O Relógio Quebrado","E18":"A Mensagem Oculta","E19":"A Porta sem Fechadura","E21":"As Palavras Proibidas"}
static func complete(words: Dictionary) -> bool:
	for id in ORDER:
		if words.get(id, "") != WORDS[id]: return false
	return true
static func correct(ids: Array, words: Dictionary) -> bool:
	if not complete(words) or ids.size()!=ORDER.size(): return false
	var used: Array=[]
	for i in range(ids.size()):
		var id=ids[i]
		if used.has(id) or words.get(id, "")!=WORDS[ORDER[i]]: return false
		used.append(id)
	return true

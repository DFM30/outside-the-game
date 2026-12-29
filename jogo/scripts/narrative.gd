extends RefCounted
## Dados narrativos separados do controlador e do cenário.
const BOSSES = ["", "Lobo Corrompido", "Urso Polar Corrompido", "Harpia Corrompida", "Dente-de-Sabre Corrompido", "A Dúvida"]
const BOSS_REPLIES = ["", "Tudo bem ter medo. Vamos continuar mesmo assim.", "Não precisamos provar nada um ao outro.", "Chega de atalhos. Vamos juntos.", "", ""]
const INTROS = [[],
	[["$npc","Acho que perdemos o sinal. E o juízo também."],["$player","Fica perto. Tem alguma coisa nesta floresta."],["Inscrição","A chama abre os olhos. Os olhos encontram a estrela. Acenda as pedras nessa ordem."]],
	[["$npc","Pelo menos agora temos água. Pena que esqueci a vara de pescar."],["$player","Olha os reflexos. Eles não parecem iguais às pedras."],["Inscrição","Na ponte, confie no reflexo inteiro. O código das águas só responde a quem ousa tentar."]],
	[["$player","Você está muito quieto."],["$npc","Acho que já não consigo mais brincar com tudo isso."],["Inscrição","Procure os novos desafios e observe com cuidado."]],
	[["$npc","Essas vozes... não quero que elas decidam quem somos."],["Inscrição","Cada objeto guarda uma lembrança. Observe os marcos."]],
	[["$player","A casa está abandonada. Não há motivo para entrar."],["$npc","Vamos pelo jardim. Fica perto de mim."]]]
const CLUES = ["", "Chama → olho → estrela.", "Reflexos: estrela → olho → chama.", "Encontre a âncora; rejeite os atalhos.", "Erro → perdão → recomeço.", "Alcance o jardim."]
const ORDERS = [[],[0,1,2],[2,1,0],[1],[0,1,2],[]]
const PUZZLE_NAMES = [[],["Chama","Olho","Estrela"],["Chama","Olho","Estrela"],["Coroa — atalho","Âncora — ponte","Moeda — atalho"],["Reconhecer o erro","Receber o perdão","Recomeçar"],[]]
const PUZZLE_FEEDBACK = [[],["A chama foi acesa.","O olho foi iluminado.","A estrela brilhou."],["A chama encontra seu reflexo.","O olho encontra seu reflexo.","A estrela encontra seu reflexo."],["","A âncora indica a ponte verdadeira.",""],["O erro pode ser reconhecido.","O perdão é possível.","O passado não precisa definir o amanhã."],[]]
const UNLOCK = ["","Três pedras. Um portão. E eu achando que seria só uma caminhada.","Acho que até o rio sabe resolver enigmas melhor que eu.","Vamos atravessar juntos. Não precisamos desses atalhos.","Não somos definidos pelas acusações. Vamos procurar a saída.",""]
const OUTROS = ["","Conseguimos. Ouço água adiante.","Tem que ter uma ponte por aqui. Vamos seguir a margem.","Do outro lado... as árvores ficaram vermelhas.","", ""]
const RESCUE = ["Levanta. A gente veio buscar vocês.","Você não precisa enfrentar isso sozinho.","Somos equipes diferentes, mas caminhamos pela mesma fé."]

static func load_bank() -> Dictionary:
	var result: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://dialogues/provocacoes.json"))
	return result if result is Dictionary else {}

static func normalize(value: String) -> String:
	var text := value.to_lower().strip_edges()
	for pair in [["á","a"],["à","a"],["â","a"],["ã","a"],["é","e"],["ê","e"],["í","i"],["ó","o"],["ô","o"],["õ","o"],["ú","u"],["ü","u"],["ç","c"]]:
		text=text.replace(pair[0],pair[1])
	var rx:=RegEx.new()
	rx.compile("[^a-z0-9 ]")
	text=rx.sub(text," ",true)
	rx.compile(" +")
	return rx.sub(text," ",true).strip_edges()

static func equivalent(value: String, alternatives: Array) -> bool:
	var s:=normalize(value)
	if s.is_empty(): return false
	for word in s.split(" "):
		if word in ["nao","nem","exceto","nunca"]: return false
	for prefix in ["eu acho que e ","acredito que seja ","acho que e ","a resposta e ","e "]:
		if s.begins_with(prefix): s=s.substr(prefix.length())
	for a in alternatives:
		var target:=normalize(str(a))
		if s==target: return true
		if target in ["aslan","aslam","aglan"] and s in ["aslan","aslam","azlan","aslan o leao","o leao aslan"]: return true
		if target=="jesus" and s in ["cristo","jesus cristo","cristo jesus","jesuz","o senhor jesus"]: return true
		if target.length()<5 or s.length()>100 or s.split(" ").size()!=target.split(" ").size(): continue
		if abs(s.length()-target.length())>1: continue
		for i in range(mini(s.length(),target.length())):
			if s[i]==target[i]: continue
			if s.length()==target.length():
				if s.substr(i+1)==target.substr(i+1): return true
				if i+1<s.length() and s[i]==target[i+1] and s[i+1]==target[i] and s.substr(i+2)==target.substr(i+2): return true
			elif s.erase(i,1)==target or target.erase(i,1)==s: return true
			break
		if abs(s.length()-target.length())==1 and (s.begins_with(target) or target.begins_with(s)): return true
	return false

static func correct_answer(value: String) -> bool:
	if equivalent(value,["Jesus","Cristo","Jesus Cristo","Senhor","O Senhor","Deus","O Salvador","Salvador","O caminho é Cristo","O caminho é Jesus","O caminho é o Senhor","Jesus é o caminho","Cristo é o caminho","A resposta é Jesus","Jesus é o verdadeiro caminho"]): return true
	var s:=normalize(value)
	# Pequenos erros comuns e variações expressamente permitidas, sem aceitar negações.
	s=s.replace("jseus","jesus").replace("jesuz","jesus").replace("caminha e","caminho e")
	if s in ["jesus","cristo","jesus cristo","cristo jesus","deus","senhor","o senhor","o senhor jesus","o senhor jesus cristo","joao 14 6","eu sou o caminho a verdade e a vida","o caminho a verdade e a vida","jesus e o caminho a verdade e a vida"]: return true
	for name in ["jesus","cristo","jesus cristo","cristo jesus","deus","o senhor","senhor","o senhor jesus","o senhor jesus cristo"]:
		if s in ["o caminho e "+name,"caminho e "+name,name+" e o caminho",name+" e o verdadeiro caminho","o verdadeiro caminho e "+name,"e "+name,"o caminho e seguir "+name]: return true
	return false

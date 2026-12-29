extends RefCounted
static func memory_goal(g) -> String:
	if g.field_memory_phase==0: return "Leia a placa no início da trilha das lembranças."
	if g.field_memory_phase==1:
		if g.field_memory_seen.size()<5: return "Observe os objetos ao longo da trilha (%d/5)." % g.field_memory_seen.size()
		return "Chegue ao marco no fim da trilha para iniciar a segunda observação."
	if g.field_memory_reviewed.size()<5: return "Volte pela trilha e examine novamente (%d/5)." % g.field_memory_reviewed.size()
	return "Volte à placa inicial para indicar os três objetos que mudaram."

static func memory_prompt(g,action: String) -> String:
	var prefix: String="["+action+"] "
	if g.player_pos.distance_to(g.memory_start_position())<95:
		return prefix+("Responder ao desafio" if g.field_memory_phase==2 and g.field_memory_reviewed.size()==5 else "Ler instruções")
	if g.player_pos.distance_to(g.learning_position())<90:
		return prefix+"Marco de retorno"
	for i in range(5):
		if g.player_pos.distance_to(g.memory_object_position(i))<70: return prefix+"Examinar objeto"
	return ""

static func interact_field_memory(g) -> void:
	if g.player_pos.distance_to(g.memory_start_position())<95:
		if g.field_memory_phase==0:
			g.field_memory_phase=1
			g.show_notice("Observe cinco objetos. No fim da trilha, volte e descubra o que mudou.",6)
		elif g.field_memory_phase==2 and g.field_memory_reviewed.size()==5: g.show_learning("E15")
		else: g.show_notice(g.memory_goal(),4)
		return
	if g.player_pos.distance_to(g.learning_position())<90:
		if g.field_memory_phase==1 and g.field_memory_seen.size()==5:
			g.field_memory_phase=2
			g.show_notice("Algo mudou. Retorne e examine os cinco objetos novamente.",5)
		else: g.show_notice(g.memory_goal(),4)
		return
	for i in range(5):
		if g.player_pos.distance_to(g.memory_object_position(i))<70:
			if g.field_memory_phase==0:
				g.show_notice("Leia primeiro a placa da trilha das lembranças.",3)
				return
			if g.field_memory_phase==1 and not g.field_memory_seen.has(i): g.field_memory_seen.append(i)
			if g.field_memory_phase==2 and not g.field_memory_reviewed.has(i): g.field_memory_reviewed.append(i)
			var names: Array=["Baú","Livro","Vaso","Vela","Estátua"]
			var count: int=g.field_memory_seen.size() if g.field_memory_phase==1 else g.field_memory_reviewed.size()
			var details:=["fechado","azul","alto","acesa","de pedra"]
			if g.field_memory_phase==2: details=["aberto","azul","baixo","apagada","de pedra"]
			g.show_notice("%s %s / Observação registrada (%d/5)." % [names[i],details[i],count],4)
			return


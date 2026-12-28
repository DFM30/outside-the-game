extends RefCounted
## Local, deterministic discovery layout. No combat or achievement dependencies.
const MESSAGES = [
	"Sua mãe acabou de orar por você.",
	"Seu pai acabou de orar por você.",
	"Um amigo de infância lembrou de você em oração.",
	"Um membro da sua equipe acabou de orar por você.",
	"Seu líder está orando por você.",
	"Alguém do acampamento acabou de mencionar seu nome em oração.",
	"Um amigo pediu a Deus que renovasse suas forças.",
	"Sua equipe se reuniu para orar por você.",
	"Alguém que você ama está intercedendo por você.",
	"Um velho amigo acabou de orar por você.",
	"Alguém pediu a Deus que protegesse seus passos.",
	"Seu PG está orando por você.",
	"Alguém que você nem imagina está orando por você.",
	"Um amigo pediu que você não perdesse a esperança.",
	"Enquanto você caminha, alguém está de joelhos.",
	"Um membro de outra equipe acabou de orar por você.",
	"Alguém pediu a Deus que iluminasse seu caminho.",
	"Sua família lembrou de você em oração.",
	"Um amigo distante acabou de orar por você.",
	"Alguém pediu que Deus renovasse sua coragem.",
	"Um irmão na fé está intercedendo por você.",
	"Alguém pediu que você encontrasse o caminho.",
	"Um amigo está orando pela sua perseverança.",
	"Os líderes do acampamento estão orando por vocês.",
	"Alguém pediu a Deus que acalmasse seu coração.",
	"Uma pessoa que você ajudou um dia está orando por você.",
	"Alguém interrompeu o que estava fazendo para orar por você.",
	"Seu companheiro de equipe lembrou de você em oração.",
	"Alguém pediu a Deus que sustentasse vocês nesta caminhada.",
	"Neste exato momento, alguém está orando por você."
]

static func shuffled(values: Array, rng: RandomNumberGenerator) -> Array:
	var result: Array=values.duplicate()
	for i in range(result.size()-1,0,-1):
		var j:=rng.randi_range(0,i)
		var temp: Variant=result[i]
		result[i]=result[j]
		result[j]=temp
	return result

static func layout(seed_value: int, stage: int, transition: bool, next: int, initial_minions: int, used: Array[String]) -> Array[Dictionary]:
	var lights: Array[Dictionary]=[]
	if stage==0: return lights
	var key: String=("transition:"+str(next)) if transition else ("phase:"+str(stage))
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://maps/intercession_locations.json"))
	if not raw is Dictionary: return lights
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_value+7919*(next+10 if transition else stage)
	var count:=1 if transition and rng.randf()<0.65 else 0
	if not transition: count=mini(rng.randi_range(3,5),maxi(0,initial_minions-1))
	var indices: Array=range(raw.get(key,[]).size())
	indices=shuffled(indices,rng)
	for n in range(mini(count,indices.size())):
		var idx:=int(indices[n])
		var point: Array=raw[key][idx]
		var id:=key+":"+str(idx)
		var amount:=rng.randi_range(5,15)
		if used.has(id): continue
		lights.append({"id":id,"pos":Vector2(float(point[0]),float(point[1])),"heal":amount})
	return lights

static func message(seed_value: int, index: int) -> String:
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_value+33017
	var order:=shuffled(MESSAGES,rng)
	return str(order[index%order.size()])

extends RefCounted
## Fase 0: estações lineares, sem palavras de recompensa.
const DONE := 9
const TARGETS = [Vector2(520,700),Vector2(690,580),Vector2(830,580),Vector2(830,580),Vector2(1040,649),Vector2(1210,700),Vector2(1390,700),Vector2(1510,700),Vector2(1715,700)]
const RUNES = [Vector2(1510,700),Vector2(1600,700)]

static func instruction(step: int, mobile: bool) -> String:
	match step:
		0: return "Use o direcional para seguir até o marco dourado." if mobile else "Use WASD ou as setas para chegar ao marco dourado."
		1: return "Leia a pedra: toque em AÇÃO." if mobile else "Aproxime-se da pedra e pressione E para ler."
		2: return "Recolha as pilhas no próximo marco."
		3: return "Abra a MOCHILA e confira seus itens." if mobile else "Pressione TAB para conferir os itens da mochila."
		4: return "Vá até a inscrição. Ligue a LUZ (desligue e ligue se necessário)." if mobile else "Vá até a inscrição. Ligue a lanterna com F (desligue e ligue se necessário)."
		5: return "No próximo marco, toque em ESQUIVA. Use CORRER para avançar mais rápido." if mobile else "No próximo marco, pressione ESPAÇO para esquivar. SHIFT permite correr."
		6: return "Aproxime-se do alvo, vire-se para ele e toque em GOLPE." if mobile else "Aproxime-se do alvo e ataque com J ou mouse esquerdo."
		7: return "Ative as pedras na ordem: chama, depois estrela."
		8: return "Converse com o Guardião para abrir o portão."
	return "Atravesse o portão."

static func action_label(step: int) -> String:
	match step:
		1: return "Ler inscrição"
		2: return "Recolher pilhas"
		7: return "Ativar pedra"
		8: return "Falar com o Guardião"
	return "Interagir"

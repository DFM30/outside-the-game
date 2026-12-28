extends RefCounted
## Dois percursos de inscrições por região, seguidos de um desafio de outra natureza.
const DATA = {
 1: [
  {"names":["Chama","Olho","Estrela"],"order":[0,1,2],"clue":"Da chama nasceu o olhar. Ao olhar, encontrou o céu."},
  {"names":["Lua","Sino","Chama","Olho","Estrela"],"order":[1,3,0,4,2],"clue":"O sino rompeu o silêncio; o olhar despertou. A lua velou a noite, a estrela brilhou, e o fogo aqueceu o viajante."},
 ],
 3: [
  {"names":["Coroa","Âncora","Moeda"],"order":[1],"clue":"Nem poder, nem riqueza seguram o viajante quando a água o arrasta."},
  {"names":["Corda","Madeira","Prego","Âncora","Moeda"],"order":[3,1,0,2],"clue":"Firme no fundo, nasceu o caminho de madeira. A fibra o uniu, o ferro o prendeu. O ouro não sustentou coisa alguma."},
 ],
 4: [
  {"names":["Reconhecer o erro","Receber o perdão","Recomeçar"],"order":[0,1,2],"clue":"A ferida revelada encontrou graça; depois, um novo amanhecer."},
  {"names":["Verdade","Arrependimento","Perdão","Reparação","Recomeço"],"order":[0,1,2,3,4],"clue":"A verdade rompeu o silêncio. O coração se voltou. A graça abriu as mãos, que restauraram o que se partiu. Enfim, outro dia nasceu."},
 ],
 5: [
  {"names":["Fé","Esperança","Amor"],"order":[0,1,2],"clue":"Permanece aquilo em que cremos, aquilo que esperamos e aquilo que entregamos de nós."},
  {"names":["Sheeps","Bears","Eagles","Tigers","União"],"order":[1,3,0,2,4],"clue":"O céu profundo viu o sol nascer; o crepúsculo encontrou a chama. Quatro marcas, um último selo."},
 ]
}
const THIRD = {
 1: {"title":"O farol de pedra","clue":"Gire os dois espelhos para conduzir a luz até a pedra.","options":["Girar espelho A","Girar espelho B"],"solution":3,"wrong":"A luz ainda não alcançou a pedra."},
 2: {"title":"O reflexo verdadeiro","clue":"Qual das seis imagens é o reflexo correto da margem?","options":["Opção A","Opção B","Opção C","Opção D","Opção E","Opção F"],"solution":3,"wrong":"Observe novamente as posições e a orientação dos objetos."},
 3: {"title":"Contrapesos da ponte","clue":"Equilibre o mecanismo da ilha: selecione pesos que somem 9,7 kg.","options":["1,3 kg","2,8 kg","3,6 kg","4,8 kg","5,2 kg","6,4 kg"],"weights":[13,28,36,48,52,64],"solution":97,"wrong":"Ainda não está equilibrado."},
 5: {"title":"As quatro lanternas","clue":"Cada interruptor alterna as lanternas indicadas. Deixe todas acesas e confirme.","options":["1 + 2","2 + 3 + 4","1 + 3","3 + 4"],"masks":[3,14,5,12],"solution":15,"wrong":"Ainda há lanternas apagadas."}
}
static func sequence(stage: int, round_index: int) -> Dictionary:
	if stage==2:
		var original: Dictionary=DATA[1][round_index].duplicate(true)
		original.order.reverse()
		return original
	return DATA[stage][round_index]

extends Control
const Catalog=preload("res://scripts/art_catalog.gd")
const Data = preload("res://scripts/learning_data.gd")
const Teams = preload("res://scripts/teams.gd")
const Narrative = preload("res://scripts/narrative.gd")
var game
var id: String
var body: Control
var feedback: Label
var selection: Array = []
var options: Array = []
var revealed: bool = false
var step: int = 0
var block: Vector2i = Vector2i(0,1)
var pieces: Array = []
var entry: LineEdit
var final_ids: Array = []
var completed_here: bool = false
const ANIMALS = [preload("res://assets/beta21/sheep.png"),preload("res://assets/beta21/bear.png"),preload("res://assets/beta21/eagle_emblem.png"),preload("res://assets/beta21/tiger.png")]
const SYMBOLS = ["○","□","△","◇","✦","+"]
const LIGHT_ORDER = ["△","✦","◇","○","□"]
var revealed_margin:=true
var chosen_mirror: int = -1
func open(puzzle_id: String) -> void:
	id=puzzle_id
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_STOP
	if id=="FINAL":
		final_ids=game.learning_words.keys()
		final_ids.shuffle()
	if id=="E02": options=[1,3,0,2]
	if id=="E11": options=[0,0,0,0,0]
	if id=="E15" and game.field_memory_phase==2: step=1
	build()
func txt(s: String,x: float,y: float,w: float,h: float,f: int=19) -> Label:
	var l: Label=game.label(body,s,Vector2(x,y),Vector2(w,h),f,Color("f1e1c5"))
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	return l
func btn(s: String,x: float,y: float,w: float,h: float,cb: Callable) -> Button:
	return game.button(body,s,Vector2(x,y),Vector2(w,h),cb)
func build(message: String="") -> void:
	if is_instance_valid(body):
		remove_child(body)
		body.queue_free()
	body=Control.new()
	add_child(body)
	body.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade=ColorRect.new()
	shade.color=Color(0.05,0.045,0.09,0.94)
	body.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	if id=="FINAL":
		var cell=TextureRect.new()
		cell.texture=preload("res://assets/beta2/cell.png")
		cell.position=Vector2.ZERO
		cell.size=Vector2(960,540)
		cell.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		cell.stretch_mode=TextureRect.STRETCH_SCALE
		cell.mouse_filter=Control.MOUSE_FILTER_IGNORE
		body.add_child(cell)
	if id=="DIARY":
		papers()
		return
	game.panel(body,Vector2(36,24),Vector2(888,492),Color(0.16,0.12,0.20,0.92))
	var heading: String="O que você aprendeu até aqui?" if id=="FINAL" else ("Pistas e descobertas" if id=="NOTES" else ("Alfabeto Morse" if id=="MORSE_GUIDE" else str(Data.TITLES[id])))
	txt(heading,65,39,715,42,27)
	if game.Trail.CLUES.has(id):
		btn("Dica",770,40,117,40,func(): feedback.text=game.Trail.hint(game,id))
	feedback=txt(message,65,435,825,32,16)
	if id=="NOTES": btn("Livro",700,472,190,35,game.open_diary_from_inventory)
	elif id!="FINAL": btn("Voltar",700,472,190,35,game.close_learning)
	match id:
		"E02": mirror()
		"E05": testimony()
		"E08": light()
		"E10": book()
		"E11": balance()
		"E14": sacrifice()
		"E15": memory()
		"E16": clock()
		"E18": morse()
		"MORSE_GUIDE": morse_guide()
		"E19": pressure()
		"E21": verse()
		"FINAL": final_puzzle()
		"NOTES": diary()
func fail(message: String="Ainda não. Observe as pistas e tente novamente.") -> void:
	feedback.text=message
func solve() -> void:
	if completed_here: return
	completed_here=true
	game.complete_learning(id)
func mirror() -> void:
	txt("A margem conserva as marcas. Selecione duas peças do reflexo para trocá-las.",65,91,830,44)
	txt("MARGEM ORIGINAL",65,136,395,25,17)
	txt("REFLEXO MISTURADO",495,136,395,25,17)
	for i in range(4):
		if revealed_margin: animal_card(i,i,65+(i%2)*190,165+int(i/2.0)*111,false)
		else: color_panel(65+(i%2)*190,165+int(i/2.0)*111,178,94,Teams.DATA[i].color.darkened(0.65))
		animal_card(i,options[i],495+(i%2)*190,165+int(i/2.0)*111,true)
	txt("Memorize a margem. A primeira troca começa ao selecionar uma peça.",65,394,830,30,16)
	btn("Rever margem",375,472,276,35,review_margin)
	btn("Confirmar reflexo",65,472,300,35,check_mirror)

func review_margin():
	revealed_margin=true
	chosen_mirror=-1
	build()

func cycle_mirror(i: int) -> void:
	revealed_margin=false
	if chosen_mirror<0: chosen_mirror=i
	elif chosen_mirror==i: chosen_mirror=-1
	else:
		var old: int=options[chosen_mirror]
		options[chosen_mirror]=options[i]
		options[i]=old
		chosen_mirror=-1
	build()

func check_mirror() -> void:
	if options==[0,1,2,3]: solve()
	else: fail()
func testimony() -> void:
	txt("Salmos 23:1 — O Senhor é o meu pastor; nada me faltará.",65,91,830,44,21)
	txt("Qual aplicação espiritual corresponde à passagem, mesmo diante da dificuldade?",65,133,830,36,18)
	var captions=["O Senhor é meu pastor e nada me faltará nesta terra.","O Senhor é meu pastor e Ele não me faltará.","O Senhor é meu pastor; por isso não enfrentarei perdas."]
	var icons=["crown","pastor","rock"]
	for i in range(3):
		var x:=65+i*276
		if i==1: btn("",x,178,263,215,solve)
		else: btn("",x,178,263,215,fail.bind("Reflita: a passagem não promete ausência de sofrimento."))
		art(icons[i],x+69,183,125,115)
		txt(captions[i],x+10,300,243,85,18)
	txt("Escolha a aplicação espiritual; não é uma transcrição literal.",65,400,830,28,15)

func light() -> void:
	txt("A porta antiga só responde à sequência escondida na pedra. Observe e reproduza.",65,91,830,44)
	color_panel(70,145,820,108,Color("4d4551"))
	for j in range(5):
		color_panel(156+j*130,159,110,78,Color("252330"))
		var symbol: String=LIGHT_ORDER[j] if revealed and step==0 else (str(selection[j]) if j<selection.size() else "/")
		var l:=txt(symbol,156+j*130,164,110,70,43)
		l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	if not revealed: btn("Acender lanterna",285,286,390,68,reveal_light)
	elif step==0: btn("Apagar luz / reproduzir",285,286,390,68,hide_light)
	else:
		for i in range(SYMBOLS.size()): btn(SYMBOLS[i],83+i*133,278,124,77,add_symbol.bind(SYMBOLS[i]))
		btn("Rever inscrição",65,472,205,35,review_light)
		btn("Confirmar",285,472,205,35,check_light)
		btn("Limpar",505,472,170,35,clear_selection)

func reveal_light() -> void:
	if game.battery<=0: game.battery=10.0
	game.lantern_on=true
	revealed=true
	build()
func hide_light() -> void:
	step=1
	build()
func review_light() -> void:
	step=0
	selection.clear()
	build()
func add_symbol(s: String) -> void:
	if selection.size()>=LIGHT_ORDER.size(): return
	selection.append(s)
	build()

func check_light() -> void:
	if selection==LIGHT_ORDER: solve()
	else: fail()

func book() -> void:
	txt("Reúna as três páginas e identifique o autor da mensagem.",65,94,830,45)
	var lines=["Eu sou o bom pastor.","O bom pastor dá a sua vida", "pelas ovelhas."]
	# Os pedaços já foram coletados fisicamente ao longo da trilha.
	for i in range(3):
		color_panel(73+i*275,145,262,151,Color("443b39"))
		art("page_worn_%d" % i,155+i*275,150,96,96)
		txt(lines[i],83+i*275,240,242,50,17)
	text_answer("Quem disse essas palavras? (João 10:11)","JESUS",320)

func collect_piece(i: int) -> void:
	if not pieces.has(i): pieces.append(i)
	build()
func text_answer(question: String, answer: String, y: float) -> void:
	txt(question,65,y,820,40,20)
	entry=LineEdit.new()
	entry.position=Vector2(65,y+45)
	entry.size=Vector2(595,42)
	entry.placeholder_text="Escreva a resposta"
	entry.max_length=100
	body.add_child(entry)
	entry.text_submitted.connect(check_text.bind(answer))
	btn("Confirmar",680,y+45,210,42,func(): check_text(entry.text,answer))
func check_text(value: String, answer: String) -> void:
	if Narrative.equivalent(value,[answer]) or (answer=="AMOR" and Narrative.normalize(value) in ["amro","amor","o amor"]) or (answer=="VIDA" and Narrative.normalize(value) in ["a vida","v ida","vida","vdia"]): solve()
	else: fail()
func balance() -> void:
	txt("Distribua todas as cinco pedras. Os dois pratos precisam ter o mesmo peso.",65,91,830,45)
	var diagram=preload("res://scripts/puzzle_canvas.gd").new()
	diagram.mode="balance"
	diagram.values=options.duplicate()
	diagram.position=Vector2(125,142)
	diagram.size=Vector2(710,155)
	body.add_child(diagram)
	for i in range(5):
		var x:=75+i*162
		var b:=btn("",x,302,153,110,cycle_weight.bind(i))
		b.add_theme_stylebox_override("normal",game.style(Color(["3c3542","554552","3c5155"][options[i]]),Color("a58e6d")))
		art("rock",x+39,305,75,68)
		txt("%d / %s" % [[1,2,3,4,6][i],["Fora","Esq.","Dir."][options[i]]],x+9,375,138,28,16)
	btn("Confirmar equilíbrio",65,472,320,35,check_balance)

func cycle_weight(i: int) -> void:
	options[i]=(int(options[i])+1)%3
	build()
func check_balance() -> void:
	if not options.has(0) and options.has(1) and options.has(2):
		var total:=0
		for i in range(5):
			if options[i]==1: total+=int([1,2,3,4,6][i])
		if total==8:
			solve()
			return
	fail("Os pesos ainda não se equilibraram.")

func sacrifice() -> void:
	txt("Um viajante ferido precisa do remédio que você encontrou.",65,95,830,49,21)
	color_panel(76,147,805,148,Color("3c3938"))
	art("traveler",165,153,135,135)
	art("medicine",655 if step==0 else 315,170,103,103)
	if step==0:
		btn("Entregar remédio",130,317,330,66,help_traveler)
		btn("Guardar por enquanto",490,317,340,66,fail.bind("Você ainda pode reconsiderar sua escolha."))
	else:
		text_answer("O que você acabou de preservar?","VIDA",310)

func help_traveler() -> void:
	step=1
	build()
func memory() -> void:
	txt("Você percorreu a trilha duas vezes. Marque somente os três objetos que mudaram.",65,95,830,52)
	var before=["chest_closed","book","vase_tall","candle_on","statue"]
	var after=["chest_open","book","vase_short","candle_off","statue"]
	for i in range(5):
		var x:=65+i*166
		if step>0:
			var b:=btn("",x,180,158,166,toggle_memory.bind(i))
			b.add_theme_stylebox_override("normal",game.style(Color("62532f") if selection.has(i) else Color("403643"),Color("e8c37c") if selection.has(i) else Color("776879")))
		else: color_panel(x,180,158,166,Color("453748"))
		art(str(before[i] if step==0 else after[i]),x+12,190,134,134)
		if selection.has(i): txt("✓",x+6,184,35,34,24)
	if step==0: btn("Sair e retornar",65,472,320,35,change_memory)
	else:
		btn("Confirmar",65,472,240,35,check_memory)
		btn("Reiniciar observações",320,472,300,35,reset_memory)

func change_memory() -> void:
	step=1
	build()
func reset_memory() -> void:
	game.reset_field_memory()
func toggle_memory(i: int) -> void:
	if selection.has(i): selection.erase(i)
	else: selection.append(i)
	build()
func check_memory() -> void:
	if selection.size()==3 and selection.has(0) and selection.has(2) and selection.has(3): solve()
	else: fail()
func clock() -> void:
	txt("Ordene os monumentos bíblicos do mais antigo ao mais recente.",65,94,830,50)
	var events=["Dilúvio","Nascimento de Jesus","Criação","Êxodo"]
	var images=["flood","birth","creation","exodus"]
	for i in range(4):
		var x:=65+i*208
		var b:=btn("",x,150,197,231,toggle_event.bind(i))
		b.add_theme_stylebox_override("normal",game.style(Color("5a493a") if selection.has(i) else Color("38323f"),Color("ad9468")))
		art(images[i],x+22,170,152,152)
		txt(events[i],x+10,322,180,50,16)
		if selection.has(i): txt(str(selection.find(i)+1)+"º",x+9,155,60,38,25)
	btn("Confirmar",65,472,240,35,check_clock)
	btn("Limpar ordem",320,472,240,35,clear_selection)

func toggle_event(i: int) -> void:
	if selection.has(i): selection.erase(i)
	else: selection.append(i)
	build()
func clear_selection() -> void:
	selection.clear()
	build()
func check_clock() -> void:
	if selection==[2,0,3,1]: solve()
	else: fail()
const MORSE_ALPHABET = [".-","-...","-.-.","-..",".","..-.","--.","....","..",".---","-.-",".-..","--","-.","---",".--.","--.-",".-.","...","-","..-","...-",".--","-..-","-.--","--.."]
func morse() -> void:
	txt("Decifre a mensagem. Cada grupo de pontos e traços representa uma letra.",65,94,830,45)
	var img=TextureRect.new()
	img.texture=preload("res://assets/beta2/morse.png")
	img.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	img.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	img.mouse_filter=Control.MOUSE_FILTER_IGNORE
	img.position=Vector2(75,145)
	img.size=Vector2(810,155)
	body.add_child(img)
	text_answer("Qual é a palavra?","VERDADE",320)
	btn("Consultar alfabeto",65,472,300,35,show_morse_reference)

func show_morse_reference() -> void:
	id="MORSE_GUIDE"
	build()
	btn("Voltar à mensagem",65,472,300,35,return_to_morse)

func return_to_morse() -> void:
	id="E18"
	build()

func morse_guide() -> void:
	txt("Ponto = sinal curto / Traço = sinal longo. Cada grupo equivale a uma letra.",65,92,830,44,19)
	for i in range(26):
		var col: int=int(i/7.0)
		var row: int=i%7
		var x: float=70+col*208
		var y: float=143+row*39
		color_panel(x,y,199,36,Color("403448"))
		txt(String.chr(65+i),x+8,y+3,35,30,20)
		txt(MORSE_ALPHABET[i],x+48,y+3,140,30,20)
func pressure() -> void:
	txt("Mova o bloco sobre a placa dourada. Use os controles de direção.",65,94,830,50)
	for y in range(3):
		for x in range(4):
			var pos=Vector2i(x,y)
			var color=Color("ac854b") if pos==Vector2i(3,1) else Color("4a4052")
			game.panel(body,Vector2(105+x*74,155+y*74),Vector2(68,68),color)
			if pos==block: txt("■",115+x*74,165+y*74,50,50,36)
			elif pos==Vector2i(3,1): txt("◎",115+x*74,165+y*74,50,50,36)
			elif pos==Vector2i(1,1): txt("▓",115+x*74,165+y*74,50,50,36)
	btn("↑",650,155,80,55,move_block.bind(Vector2i.UP))
	btn("←",560,220,80,55,move_block.bind(Vector2i.LEFT))
	btn("→",740,220,80,55,move_block.bind(Vector2i.RIGHT))
	btn("↓",650,285,80,55,move_block.bind(Vector2i.DOWN))
	btn("Reiniciar bloco",65,472,260,35,reset_block)
func move_block(d: Vector2i) -> void:
	var p:=block+d
	if p.x>=0 and p.x<4 and p.y>=0 and p.y<3 and p!=Vector2i(1,1): block=p
	if block==Vector2i(3,1): solve()
	else: build()
func reset_block() -> void:
	block=Vector2i(0,1)
	build()
func verse() -> void:
	txt("1 Coríntios 13:13 (ARA) / Uma das inscrições foi adulterada.",65,95,830,50,22)
	color_panel(70,151,820,144,Color("66523d"))
	var parts=["FÉ","ESPERANÇA","AMOR","PODER"]
	for i in range(4):
		var b:=btn(parts[i],85+i*202,204,190,68,select_verse.bind(i))
		b.add_theme_stylebox_override("normal",game.style(Color("967046") if selection.has(i) else Color("48382e"),Color("d4b47c")))
	txt("Permanecem a fé, a esperança e o amor; o maior destes é o poder.",83,156,795,44,19)
	if selection.has(3): text_answer("Qual palavra restaura o versículo?","AMOR",310)
	elif not selection.is_empty(): txt("Releia a inscrição e procure a palavra adulterada.",65,323,830,65,19)
func select_verse(i: int) -> void:
	selection=[i]
	build()

func diary() -> void:
	txt("Aprendizados   /   %d / 12" % game.learning_words.size(),65,90,830,38)
	var scroll=ScrollContainer.new()
	scroll.position=Vector2(65,135)
	scroll.size=Vector2(827,285)
	body.add_child(scroll)
	var rows=VBoxContainer.new()
	scroll.add_child(rows)
	var lines=["AGORA   /   "+game.objective_label.text.replace("\n","  /  ")]
	var key:String=game.Trail.active(game)
	if key=="E01": lines.append("O reflexo começa onde a leitura termina.")
	for k in game.learning_words:
		lines.append(str(Data.TITLES.get(k,k))+"   /   "+str(game.learning_words[k]))
	for k in game.clue_levels:
		if not game.Trail.CLUES.has(k): continue
		for i in range(mini(game.clue_levels[k],3)):
			lines.append(str(Data.TITLES.get(k,"Inscrições" if k=="I" else "Farol"))+"   /   "+game.Trail.CLUES[k][i])
	for item_name in game.discoveries:
		var data:Array=game.Trail.ITEMS.get(item_name,["note","Referência da trilha."])
		lines.append(item_name+"   /   "+data[1])
	for line in lines:
		var l:Label=game.label(rows,line,Vector2.ZERO,Vector2(780,40),18)
		l.custom_minimum_size=Vector2(780,39)
		l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	if key=="E19" and not game.block_history.is_empty():
		btn("Desfazer movimento",65,472,300,35,game.undo_block)

func final_puzzle() -> void:
	txt("O dragão caiu. Reúna as palavras que encontrou e reconstrua a mensagem para abrir a cela.",65,90,830,60)
	for i in range(final_ids.size()):
		var key: String=final_ids[i]
		var b=btn(str(game.learning_words[key]),65+(i%4)*208,156+int(i/4.0)*49,198,43,choose_final.bind(key))
		b.disabled=selection.has(key)
	var words: PackedStringArray=[]
	for key in selection: words.append(str(game.learning_words[key]))
	txt(" ".join(words) if not words.is_empty() else "Selecione as palavras na ordem correta.",65,315,830,100,25)
	btn("Desfazer",65,472,190,35,undo_final)
	btn("Limpar",265,472,190,35,clear_selection)
	btn("Confirmar e sair",465,472,245,35,check_final)
	btn("Menu",720,472,170,35,game.return_to_menu)
func choose_final(key: String) -> void:
	if not selection.has(key): selection.append(key)
	build()
func undo_final() -> void:
	if not selection.is_empty(): selection.pop_back()
	build()
func check_final() -> void:
	if Data.correct(selection,game.learning_words):
		if not completed_here:
			completed_here=true
			game.release_final_cell()
	else: fail("A mensagem ainda não está completa ou está fora de ordem.")

func art(name: String, x: float,y: float,w: float,h: float) -> TextureRect:
	var t:=TextureRect.new()
	if name=="medicine": t.texture=game.Trail.icon(name)
	elif name.begins_with("page_worn_"): t.texture=game.Trail.icon("page"+name.right(1))
	else: t.texture=Catalog.item(name,"beta21")
	t.position=Vector2(x,y)
	t.size=Vector2(w,h)
	t.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter=Control.MOUSE_FILTER_IGNORE
	body.add_child(t)
	return t

func color_panel(x: float,y: float,w: float,h: float,c: Color) -> void:
	game.panel(body,Vector2(x,y),Vector2(w,h),c)

func animal_card(i: int, animal: int, x: float,y: float, clickable: bool) -> void:
	var team: Dictionary=Teams.DATA[i]
	if clickable:
		var b:=btn("",x,y,178,94,cycle_mirror.bind(i))
		b.add_theme_stylebox_override("normal",game.style(team.color.darkened(0.55) if chosen_mirror!=i else team.color.darkened(0.13),team.color.lightened(0.35)))
	else: color_panel(x,y,178,94,team.color.darkened(0.45))
	var sprite:=TextureRect.new()
	sprite.texture=ANIMALS[animal]
	sprite.position=Vector2(x+45,y+3)
	sprite.size=Vector2(88,88)
	sprite.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	sprite.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sprite.mouse_filter=Control.MOUSE_FILTER_IGNORE
	body.add_child(sprite)
	txt(str(team.name),x+5,y+2,98,25,13)


func papers():
	var cover=TextureRect.new()
	cover.texture=preload("res://assets/moon/book.png")
	cover.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	cover.size=Vector2(960,540)
	cover.mouse_filter=Control.MOUSE_FILTER_IGNORE
	body.add_child(cover)
	txt("LIVRO / %d de 12 papéis" % game.learning_words.size(),84,30,700,52,26)
	var ids=game.learning_words.keys()
	for i in range(12):
		var x:=92+int(i/6.0)*410+(i%2)*177
		var y:=125+int((i%6)/2.0)*92
		if i>=ids.size():
			var empty=txt("—",x,y,170,89,22)
			empty.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			empty.add_theme_color_override("font_color",Color("94734e"))
			continue
		var pic=TextureRect.new()
		pic.texture=preload("res://assets/moon/paper.png")
		pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		pic.position=Vector2(x,y-12)
		pic.size=Vector2(175,111)
		body.add_child(pic)
		var ink=txt(game.learning_words[ids[i]],x,y,175,85,17)
		ink.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		ink.add_theme_color_override("font_color",Color("38263c"))
		ink.add_theme_constant_override("outline_size",0)
	btn("Pistas e descobertas",80,463,275,48,func(): game.show_learning("NOTES"))
	btn("Mapa",365,463,125,48,game.open_map)
	if game.Trail.active(game)=="E19" and not game.block_history.is_empty():
		btn("Desfazer bloco",500,463,148,48,game.undo_block)
	btn("Fechar",659,463,214,48,game.close_learning)

extends Control
const SAFE=[1,0,2,1]
var g
var step:=0
var code:=""
var guess:=""
var viewed:=-1
var history_label:Label
var lamps:Array=[]
var prompt:Label
var report:Array=[]
var input_label:Label
var person:Label
var keys:Array=[]
var done:=false
func picture(id:String,p:Vector2,size:Vector2):
	var pic=TextureRect.new()
	pic.texture=load("res://assets/moon/"+id+".png")
	pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	pic.position=p
	pic.size=size
	pic.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(pic)
func line(s:String,x:int,y:int,w:int,h:int,f:int=18)->Label:
	var l:Label=g.label(self,s,Vector2(x,y),Vector2(w,h),f,Color("fff0bf"))
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	return l
func open(game):
	g=game
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bridge:bool=g.puzzle_round==0
	picture("bridge" if bridge else "lock",Vector2.ZERO,Vector2(960,540))
	g.panel(self,Vector2(32,18),Vector2(896,88),Color("161a32"))
	line("A PONTE SUBMERSA" if bridge else "O CÓDIGO DAS ÁGUAS",55,24,850,38,25)
	prompt=line("",42,64,874,36,17)
	g.button(self,"Voltar",Vector2(786,474),Vector2(144,46),g.close_learning)
	g.button(self,"Dica",Vector2(30,474),Vector2(130,46),func(): prompt.text=g.Trail.hint(g,"A02" if bridge else "A06"))
	if bridge:
		prompt.text="Atravesse de baixo para cima. O reflexo inteiro indica onde pisar."
		for row in range(4):
			for col in range(3):
				var x:=223+col*176
				var y:=371-row*83
				var b:Button=g.button(self,"◇",Vector2(x,y),Vector2(154,42),cross.bind(row,col))
				b.add_theme_stylebox_override("normal",g.style(Color("525775"),Color("e1c493")))
				b.add_theme_stylebox_override("disabled",g.style(Color("263654"),Color("72839a")))
				b.add_theme_font_size_override("font_size",22)
				keys.append(b)
				var reflected=line("◇" if SAFE[row]==col else ("‹    ›" if (row+col)%2 else "⌄"),x,y+40,154,35,25)
				reflected.add_theme_color_override("font_color",Color("89e2ed"))
		person=line("▲",395,461,160,48,27)
		refresh()
	else:
		if g.water_code.length()!=4:
			var pool="0123456789"
			for i in range(4):
				var n=randi_range(0,pool.length()-1)
				g.water_code+=pool[n]
				pool=pool.erase(n,1)
			g.write_checkpoint()
		code=g.water_code
		for i in range(4):
			var x:=110+i*186
			g.panel(self,Vector2(x,121),Vector2(181,123),Color("17263d"))
			lamps.append(line("",x,125,181,62,38))
			report.append(line("",x,192,181,42,16))
		for i in range(10):
			g.button(self,str(i),Vector2(211+i%5*109,310+floori(i/5.0)*58),Vector2(102,52),digit.bind(str(i)))
		g.button(self,"‹",Vector2(180,453),Vector2(77,53),browse.bind(-1))
		g.button(self,"›",Vector2(266,453),Vector2(77,53),browse.bind(1))
		g.panel(self,Vector2(199,250),Vector2(562,52),Color("162336"))
		history_label=line("",204,254,264,42,16)
		input_label=line("",470,254,287,42,22)
		g.button(self,"Apagar",Vector2(365,453),Vector2(176,53),erase_one)
		g.button(self,"Confirmar",Vector2(553,453),Vector2(218,53),submit)
		prompt.text="Descubra quatro algarismos diferentes. Cada tentativa revela pistas."
		viewed=g.water_attempts.size()-1
		browse(0)
		update_input()
func refresh():
	for i in range(12): keys[i].disabled=floori(i/3.0)!=step
	person.position=Vector2(395,461) if step==0 else Vector2(220+SAFE[step-1]*176,371-(step-1)*83)
func cross(row:int,col:int):
	if row!=step or done: return
	if SAFE[row]!=col:
		step=0
		prompt.text="A plataforma afundou. Procure o losango completo refletido abaixo dela."
	else:
		step+=1
		prompt.text="Travessia / %d de 4" % step
		g.play_sound(preload("res://assets/audio/rune.wav"))
	refresh()
	if step==4: finish()
func browse(direction:int):
	if done: return
	if g.water_attempts.is_empty():
		history_label.text="Sem tentativas"
		for l in lamps: l.text="?"
		return
	viewed=clampi(viewed+direction,0,g.water_attempts.size()-1)
	var past:String=g.water_attempts[viewed]
	history_label.text="Tentativa %d de %d" % [viewed+1,g.water_attempts.size()]
	var marks=grade(code,past)
	for i in range(4):
		lamps[i].text=past[i]
		report[i].text=marks[i]
		report[i].add_theme_color_override("font_color",Color("86efc6" if marks[i]=="Posição correta" else "ffcf74" if marks[i]=="Posição errada" else "ff9c95"))

func update_input():
	input_label.text="Senha     "+guess.rpad(4,"_")
func digit(s:String):
	if done or guess.length()>=4: return
	if guess.contains(s):
		prompt.text="Os quatro algarismos devem ser diferentes."
		return
	guess+=s
	update_input()
func erase_one():
	if done: return
	guess=guess.left(maxi(0,guess.length()-1))
	update_input()
static func grade(secret:String,attempt:String)->Array:
	var result=["Ausente","Ausente","Ausente","Ausente"]
	var rest=secret
	for i in range(4):
		if attempt[i]==secret[i]:
			result[i]="Posição correta"
			rest=rest.replace(attempt[i],"")
	for i in range(4):
		if result[i]=="Ausente" and rest.contains(attempt[i]):
			result[i]="Posição errada"
			rest=rest.replace(attempt[i],"")
	return result
func submit():
	if done: return
	if guess.length()!=4:
		prompt.text="Digite os quatro números."
		return
	g.water_attempts.append(guess)
	viewed=g.water_attempts.size()-1
	browse(0)
	if not g.reduced:
		for i in range(4):
			var lamp:Label=lamps[i]
			lamp.pivot_offset=lamp.size/2
			var flash=lamp.create_tween()
			flash.tween_interval(0.07*i)
			flash.tween_property(lamp,"scale",Vector2.ONE*1.18,0.1)
			flash.tween_property(lamp,"scale",Vector2.ONE,0.18)
	if code==guess:
		g.play_sound(preload("res://assets/audio/rune.wav"))
		done=true
		prompt.text="Quatro posições corretas / passagem liberada"
		await get_tree().create_timer(0.85).timeout
		if is_inside_tree() and g.state=="learning" and get_parent()==g.modal: finish()
	else:
		prompt.text="Compare as tentativas com ‹ e ›. Mantenha os acertos e mova os demais."
		g.write_checkpoint()
		guess=""
		update_input()
func _input(event):
	if done or code.is_empty() or not event is InputEventKey or not event.pressed or event.echo: return
	if event.keycode==KEY_LEFT: browse(-1)
	elif event.keycode==KEY_RIGHT: browse(1)
	elif event.keycode in [KEY_ENTER,KEY_KP_ENTER]: submit()
	elif event.keycode==KEY_BACKSPACE: erase_one()
	elif event.unicode>=48 and event.unicode<=57: digit(String.chr(event.unicode))
	else: return
	get_viewport().set_input_as_handled()
func finish():
	done=true
	g.puzzle_round+=1
	g.lit_runes.clear()
	g.close_learning()
	if g.puzzle_round==2: g.award_learning("E01")
	else: g.show_notice("Ponte atravessada / siga até as ruínas do Código das Águas.",4)
	g.write_checkpoint()

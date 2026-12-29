extends RefCounted
const Catalog=preload("res://scripts/art_catalog.gd")
const ITEMS={
 "Lanterna":["lantern","Ilumina a trilha. Use F ou LUZ."],
 "Pilhas":["battery","Recuperam até 55% da carga."],
 "Bíblia":["bible","Permite se levantar uma vez após cair."],
 "Barba de bode":["beard","Lembrança do primeiro trecho da floresta."],
 "Tordo dourado":["bird","Colecionável que representa a resistência."],
 "Manjar Turco":["delight","Restaura até 15 HP. A escolha tem um custo."],
 "Remédio":["medicine","Entregue ao viajante ferido no jardim."],
 "Páginas":["page0","Junte três fragmentos e volte ao livro."]
}
const CLUES={
 "A02":["Siga até as ruínas da margem.","Compare a pedra e a imagem abaixo.","Pise onde o reflexo forma um losango inteiro."],
 "A06":["Teste quatro números diferentes e observe cada posição.","Elimine os ausentes e conserve as posições corretas.","Mova quem está na posição errada. Compare com os palpites anteriores."],
 "I":["Observe os verbos da frase.","Cada imagem representa um nome.","Ative as pedras na ordem de leitura."],
 "F":["A luz precisa mudar de direção duas vezes.","Observe o desenho do feixe.","Gire cada espelho uma vez a partir do início."],
 "E01":["A água reflete o que se aproxima.","Comece onde a frase termina.","Leia normalmente e toque do último símbolo ao primeiro."],
 "E02":["Observe os animais da margem.","Troque duas cartas de cada vez.","Mantenha cada animal na cor da equipe original."],
 "E08":["A lanterna revela a pedra.","Memorize os desenhos em dois grupos.","Comece por triângulo e estrela. É possível rever a inscrição."],
 "E05":["Leia o Salmo 23.","Qual promessa permanece na dificuldade?","Prefira a presença do Pastor à promessa de riquezas."],
 "E10":["Observe as margens.","Procure papel entre pedras e folhas.","Após três páginas, identifique quem fala em João 10."],
 "E18":["Veja a placa do alfabeto.","Cada barra separa letras.","Os dois primeiros grupos são V e E."],
 "E11":["Some os pesos.","Distribua oito unidades de cada lado.","Coloque o 6 e o 2 juntos."],
 "E15":["Leia a placa antes de seguir.","Toque nos cinco objetos na ida e na volta.","Compare aberturas, alturas e fontes de luz."],
 "E16":["Considere a ordem dos livros.","Gênesis contém os dois primeiros episódios.","A criação vem antes do dilúvio. O nascimento é o último."],
 "E14":["Observe o chão perto do viajante.","O frasco está à esquerda.","Entregue o remédio e pense no que foi preservado."],
 "E19":["Aproxime-se pelo lado oposto ao movimento.","Contorne as duas pedras fixas por baixo.","Desça duas casas, siga três à direita e suba duas."],
 "E21":["Compare a inscrição com a carta aos coríntios.","Procure a palavra ausente da lista inicial.","A maior virtude é a terceira da lista."],
 "FINAL":["Pense no que vocês aprenderam.","Comece com APRENDEMOS QUE.","Depois do nome de Jesus Cristo, siga João 14:6."]
}
static func active(g)->String:
 if g.stage==0 or g.transition or g.puzzle_round>=3: return ""
 if g.stage==1: return "I" if g.puzzle_round<2 else "F"
 if g.stage==2: return ("A02" if g.puzzle_round==0 else "A06") if g.puzzle_round<2 else ("E08" if g.mirror_done else "E02")
 return g.LearningData.PHASES[g.stage][g.puzzle_round]
static func hint(g,id:String)->String:
 if not CLUES.has(id): return "Siga o objetivo da jornada."
 var n:int=mini(3,g.clue_levels.get(id,0)+1)
 g.clue_levels[id]=n
 return "%d/3 / %s" % [n,CLUES[id][n-1]]
static func icon(id:String)->Texture2D:
 return Catalog.item(id,"trail")
static func item(c:Node2D,id:String,p:Vector2,size:float,quiet:=false):
 var t:float=c.game.elapsed
 var lift:=0.0 if quiet or c.game.reduced else sin(t*3)*1.5
 c.draw_ellipse_shadow(p+Vector2(0,size*0.3),size*0.34,size*0.085)
 c.draw_texture_rect(icon(id),Rect2(p-Vector2(size/2,size/2+lift),Vector2.ONE*size),false)
 if not quiet and not c.game.reduced:
  var glint:=maxf(0,sin(t*3))
  c.draw_circle(p+Vector2(-size*0.21,-size*0.24),2.0,Color(1,0.93,0.68,glint*0.85))
static func collect(c:Node2D):
 var g=c.game
 if g.pickup_time<=0 or g.reduced: return
 var t:float=clampf(1.0-g.pickup_time/0.42,0,1)
 var size:=46*(1.0-t*t)
 var p:Vector2=g.pickup_pos-Vector2(0,t*52)
 c.draw_texture_rect(icon(g.pickup_icon),Rect2(p-Vector2.ONE*size/2,Vector2.ONE*size),false)
 c.draw_texture_rect(icon("spark%d" % mini(5,int(t*6))),Rect2(p-Vector2(35,35),Vector2(70,70)),false,Color(1,1,1,1-t*t))
static func bag(g):
 var slots:Array=[]
 for item_name in g.inventory:
  if not slots.has(item_name): slots.append(item_name)
 g.label(g.modal,"MOCHILA   /   %d/5     |     Luz %d%%" % [slots.size(),int(g.battery)],Vector2(108,52),Vector2(710,40),24,Color("ffd572"))
 if g.stage==3 and g.puzzle_round==1 and not g.field_pages.is_empty(): slots.append("Páginas")
 if g.stage==5 and g.puzzle_round==0 and g.field_remedy: slots.append("Remédio")
 for i in range(slots.size()):
  var key:String=slots[i]
  var data:Array=ITEMS.get(key,["note","Descoberta da jornada."])
  var at:=Vector2(106+(i%2)*380,102+floori(i/2.0)*96)
  var card=g.panel(g.modal,at,Vector2(366,88),Color("30263d"))
  var pic=TextureRect.new()
  pic.texture=icon(data[0])
  pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
  pic.position=Vector2(6,10)
  pic.size=Vector2(68,68)
  card.add_child(pic)
  var name:=key
  if key=="Pilhas": name+=" ×%d" % g.inventory.count(key)
  if key=="Páginas": name+=" %d/3" % g.field_pages.size()
  if key=="Bíblia" and g.bible_used: name+=" / utilizada"
  g.label(card,name,Vector2(80,5),Vector2(278,26),18,Color("ffd572"))
  var desc=g.label(card,data[1],Vector2(80,33),Vector2(277,52),16)
  desc.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 for i in range(4):
  g.button(g.modal,["Usar pilhas","Livro","Mapa","Fechar"][i],Vector2(106+190*i,424),Vector2(177,46),[g.use_battery,g.open_diary_from_inventory,g.open_map,g.close_inventory][i])

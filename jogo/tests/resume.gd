extends SceneTree
var g
var errors:=0
func _initialize(): call_deferred("test")
func boot():
 g=load("res://scenes/main.tscn").instantiate()
 g.save_path="user://fixture_test.cfg"
 root.add_child(g)
 g.finish_startup_credits()
 g.apply_team()
func check(ok:bool,title:String):
 print(title," ",ok)
 if not ok: errors+=1
func reload_game():
 g.write_checkpoint()
 g.queue_free()
 await process_frame
 boot()
 g.load_checkpoint()
func test():
 boot()
 g.begin_stage(2)
 g.puzzle_round=1
 g.player_pos=g.learning_position()
 g.interact()
 var digits=g.water_code
 var panel=g.modal.get_child(-1)
 var first=digits.right(3)+digits.left(1)
 for ch in first: panel.digit(ch)
 panel.submit()
 check(panel.report[0].text=="Posição errada","Posição incorreta")
 for ch in digits.right(2)+digits.left(2): panel.digit(ch)
 panel.submit()
 panel.browse(-1)
 check(panel.viewed==0 and panel.lamps[0].text==first[0],"Histórico")
 g.close_learning()
 await reload_game()
 check(g.water_attempts.size()==2 and g.water_attempts[0]==first,"Histórico salvo")
 check(digits.length()==4 and g.water_code==digits and g.has_book and g.puzzle_round==1,"Senha e Livro")
 g.learning_words=g.LearningData.WORDS.duplicate()
 await reload_game()
 g.show_learning("DIARY")
 var icons=g.modal.find_children("*","TextureRect",true,false)
 check(icons.size()==13 and g.learning_words.size()==12,"Livro / capa e doze papéis")
 g.close_learning()
 g.learning_words.clear()
 g.begin_stage(3)
 g.player_pos=g.learning_position()
 g.interact()
 g.complete_learning("E05")
 for i in [0,1]:
  g.player_pos=g.field_page_position(i)
  g.interact()
 var pos=g.player_pos
 await reload_game()
 print("Progresso restaurado / palavras ",g.learning_words.size()," / páginas ",g.field_pages.size())
 check(g.stage==3 and g.learning_words.has("E05") and g.field_pages==[0,1] and g.puzzle_round==1 and g.player_pos.distance_to(pos)<0.1,"Livro")
 g.begin_stage(4)
 g.puzzle_round=1
 g.field_memory_phase=1
 g.field_memory_seen.assign([0,1,2])
 await reload_game()
 check(g.field_memory_seen==[0,1,2] and g.field_memory_phase==1,"Memória")
 g.begin_stage(5)
 g.puzzle_round=1
 g.field_block=Vector2i(0,1)
 await reload_game()
 check(g.field_block==Vector2i(0,1),"Bloco")
 g.begin_stage(1)
 g.start_transition(2)
 await reload_game()
 check(g.transition and g.transition_next==2,"Transição")
 g.begin_stage(0)
 g.tutorial_step=7
 g.tutorial_runes=1
 await reload_game()
 check(g.tutorial_step==7 and g.tutorial_runes==1,"Tutorial")
 var old=ConfigFile.new()
 old.set_value("journey","name","Legado")
 old.set_value("journey","stage",2)
 old.set_value("journey","inventory",["Lanterna","Pilhas"])
 old.save(g.save_path)
 g.load_checkpoint()
 check(g.stage==2 and g.player_name=="Legado" and g.inventory.has("Pilhas"),"Legado")
 g.write_checkpoint()
 var bad=FileAccess.open(g.save_path,FileAccess.WRITE)
 bad.store_string("")
 bad.close()
 g.load_checkpoint()
 check(g.stage==2 and g.player_name=="Legado","Backup")
 g.begin_stage(4)
 g.learning_words.clear()
 g.state="play"
 g.write_checkpoint()
 var before_jump=FileAccess.get_file_as_bytes(g.save_path)
 g.organizer_code="fixture-only"
 g.organizer_prompt()
 g.check_organizer(g.organizer_code)
 check(g.stage==5 and g.organizer_mode and g.learning_words.size()==9,"Z da Fase IV / nove palavras anteriores")
 g.write_checkpoint()
 check(before_jump.size()>0 and FileAccess.get_file_as_bytes(g.save_path)==before_jump,"Save normal preservado")
 g.organizer_mode=false
 g.learning_words.erase("E15")
 g.puzzle_round=3
 g.third_solved=true
 g.gate_open=true
 g.player_pos=g.world.boss_position()
 g.state="play"
 g.update_game(0.016)
 check(g.stage==5 and g.boss_announced and g.LearningData.complete(g.learning_words),"Dragão sem retorno à Fase IV")
 for end in ["",".bak"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path+end))
 g.queue_free()
 await process_frame
 await create_timer(0.35).timeout
 quit(errors)

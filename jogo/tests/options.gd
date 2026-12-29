extends SceneTree
var failures:=0
var g
func _initialize(): call_deferred("run")
func check(ok:bool,title:String):
 print(title," ",ok)
 if not ok: failures+=1
func press(index:int,p:Vector2,down:=true):
 var ev=InputEventScreenTouch.new()
 ev.index=index
 ev.position=p
 ev.pressed=down
 g.touch._input(ev)
func run():
 g=load("res://scenes/main.tscn").instantiate()
 g.prefs_path="user://outside_test_prefs.cfg"
 if FileAccess.file_exists(g.prefs_path): DirAccess.remove_absolute(ProjectSettings.globalize_path(g.prefs_path))
 root.add_child(g)
 g.finish_startup_credits()
 check(g.music_tracks.size()==7,"Sete temas")
 for i in range(7):
  g.play_music(i)
  check(g.music.stream==g.music_tracks[i] and g.music.stream.loop and g.music.stream.get_length()>23,"Tema "+str(i))
  g.update_score(0.8)
  check(g.music.playing and (i==0 or g.previous_music.playing),"Transição")
  g.update_score(1.0)
  check(not g.previous_music.playing,"Fim da transição")
 g.play_music(0)
 g.slot=1
 g.show_settings()
 var sliders=g.modal.find_children("*","HSlider",true,false)
 for i in range(3): sliders[i].value=-23.0-i
 var buttons=g.modal.find_children("*","CheckButton",true,false)
 buttons[1].button_pressed=true
 buttons[2].button_pressed=true
 check(g.reduced and g.strong_contrast and g.music_volume==-25 and g.effects_volume==-23 and g.nature_volume==-24,"Canais e acessibilidade")
 g.save_preferences()
 g.reduced=false
 g.load_preferences()
 check(g.reduced,"Preferências")
 g.show_menu()
 g.cycle_slot()
 check(g.slot==2 and g.save_path.ends_with("2.cfg"),"Jornada 2")
 g.organizer_stage(3)
 g.mobile=true
 g.touch.enable(true)
 press(0,g.touch.stick_center+Vector2(52,0))
 press(1,g.touch.BUTTONS.run)
 check(g.touch.axis.x>0 and g.touch.running,"Multitoque sintético")
 press(1,g.touch.BUTTONS.run,false)
 check(g.touch.axis.x>0 and not g.touch.running,"Soltar corrida")
 g.touch.reset_contacts()
 g.inventory.assign(g.Trail.ITEMS.keys().slice(0,5))
 g.puzzle_round=1
 g.field_pages.append(1)
 g.show_inventory()
 check(g.modal.find_children("*","TextureRect",true,false).size()==6,"Ícones da mochila")
 g.open_map()
 g.close_inventory()
 g.update_hud()
 for i in range(4): g.request_hint()
 check(g.clue_levels["E10"]==3,"Dicas")
 g.show_learning("DIARY")
 g.close_learning()
 DirAccess.remove_absolute(ProjectSettings.globalize_path(g.prefs_path))
 g.queue_free()
 await create_timer(.4).timeout
 quit(failures)

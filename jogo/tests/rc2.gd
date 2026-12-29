extends SceneTree
var failures:=0
func _initialize(): call_deferred("run")
func expect(value:bool,description:String):
	print(description," / ",value)
	if not value: failures+=1
func run():
	var g=load("res://scenes/main.tscn").instantiate()
	root.add_child(g)
	g.finish_startup_credits()
	g.save_path="user://rc2.cfg"
	g.set_process(false)
	g.show_creation()
	g.choose_style(2)
	g.menu_preview.turn()
	var sample:=Image.create(768,896,false,Image.FORMAT_RGBA8)
	for team in range(4):
		g.select_team(team)
		for sex in range(2):
			g.choose_sex(sex)
			var unique:Dictionary={}
			for style in range(7):
				g.choose_style(style)
				g.choose_skin(1)
				g.choose_hair(1)
				var tex:Texture2D=g.avatar.atlas(g)
				var img:=tex.get_image()
				if team==0 and sex==0: sample.blit_rect(img,Rect2i(0,0,768,128),Vector2i(0,128*style))
				unique[hash(img.get_data())]=true
				for i in range(6):
					if img.get_region(Rect2i(i*128,0,128,128)).get_used_rect().size.y<85: failures+=1
			expect(unique.size()==7,"Sete estilos / equipe %d / modelo %d"%[team,sex])
	sample.save_png("/tmp/rc2looks.png")
	g.choose_skin(5)
	g.choose_hair(4)
	g.organizer_mode=false
	g.begin_stage(0)
	g.write_checkpoint()
	g.hair_style=0
	DirAccess.remove_absolute(g.save_path)
	DirAccess.remove_absolute(g.save_path+".bak")
	g.load_checkpoint()
	expect(g.hair_style==6 and g.skin_index==5 and g.hair_color==4 and g.team==3 and g.female,"Recuperação da aparência via JSON")
	for stage in range(6):
		g.organizer_stage(stage)
		var p:Vector2=g.world.gate_position()
		g.gate_open=false
		expect(not g.world.walkable(p),"Portão fechado "+str(stage))
		g.gate_open=true
		expect(g.world.walkable(p),"Portão aberto "+str(stage))
		g.gate_open=false
		g.party.reset(g)
		var start:Vector2=g.companion_pos
		var did_move:=false
		for i in range(70):
			g.player_pos=g.move_actor(g.player_pos,Vector2(2,0))
			g.party.tick(g,0.016)
			did_move=did_move or g.party.eli.moving
		for i in range(80): g.party.tick(g,0.016)
		expect(did_move and not g.party.eli.moving and g.world.walkable(g.companion_pos) and start.distance_to(g.companion_pos)>10,"Seguimento e repouso "+str(stage))
		if stage==0:
			expect(g.party.friends.size()==5 and g.party.friends.all(func(a):return g.world.walkable(a.pos)),"Equipe do prólogo")
		g.companion_pos=Vector2(-1200,0)
		g.party.tick(g,0.016)
		expect(g.world.walkable(g.companion_pos) and g.companion_pos.distance_to(g.player_pos)<200,"Retorno "+str(stage))
	for n in range(2,6):
		g.organizer_stage(n-1)
		g.start_transition(n)
		var before:Vector2=g.companion_pos
		for j in range(50):
			g.player_pos=g.move_actor(g.player_pos,Vector2(2,0))
			g.party.tick(g,0.016)
		expect(g.companion_pos.distance_to(before)>12 and g.world.walkable(g.companion_pos),"Transição com Eli "+str(n))
	g.organizer_stage(1)
	for d in [Vector2.UP,Vector2.DOWN,Vector2.RIGHT,Vector2.LEFT]:
		g.player_pos=g.world.start_position()
		g.companion_pos=g.player_pos-d*42
		g.party.reset(g)
		for i in range(42):
			g.player_pos=g.move_actor(g.player_pos,d*2)
			g.party.tick(g,0.016)
		expect(g.party.eli.face.dot(d)>0.9,"Direção de Eli "+str(d))
	g.queue_free()
	await create_timer(0.3).timeout
	print("RC2 / falhas ",failures)
	quit(failures)

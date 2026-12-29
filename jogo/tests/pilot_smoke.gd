extends SceneTree
var g
var fails:=0
func _initialize(): call_deferred("run")
func check(ok:bool,desc:String):
	print(desc," / ",ok)
	if not ok: fails+=1
func run():
	g=load("res://scenes/main.tscn").instantiate()
	g.save_path="user://pilot_fixture.cfg"
	root.add_child(g)
	g.finish_startup_credits()
	g.organizer_stage(1)
	g.team=0
	g.female=false
	g.reduced=true
	g.apply_team()
	g.update_hud()
	check(g.rune_clue_label.visible and "[color=#FF6262]chama[/color]" in g.rune_clue_label.text,"Pista com palavras-chave")
	check(g.touch.radiance_available,"Controle do pulso")
	g.enemies.clear()
	g.player_pos=g.world.start_position()
	g.companion_pos=g.player_pos
	g.facing=Vector2.RIGHT
	g.spawn_enemy(g.player_pos+Vector2(35,0),false)
	var enemy:Dictionary=g.enemies[0]
	enemy.hp=200
	enemy.max_hp=200
	# The combo uses the real damage resolution and window.
	for i in range(3):
		g.attack()
		check(g.combat.step==i+1,"Etapa "+str(i+1))
		var hp:int=enemy.hp
		g.resolve_attack()
		check(hp-enemy.hp==[14,16,26][i],"Dano do combo "+str(i+1))
		enemy.pos=g.player_pos+Vector2(30,0)
		g.attack_pending=0
		g.combat.tick(g,0.01)
		g.attack_cd=0
		g.combat.tick(g,0.02)
	g.combat.tick(g,0.36)
	check(g.combat.step==0,"Janela expirada")
	g.attack()
	g.attack_cd=0.2
	g.attack()
	check(g.combat.buffered,"Entrada armazenada")
	g.attack_pending=0
	g.attack_cd=0
	g.combat.tick(g,0.01)
	check(g.combat.step==2 and g.attack_pending>0,"Golpe encadeado")
	g.attack_pending=0
	g.handle_action("dash")
	var hp_before:int=g.hp
	var charge_before:float=g.combat.charge
	g.enemy_hit(20)
	g.enemy_hit(20)
	check(g.hp==hp_before and g.combat.charge==minf(100,charge_before+24) and g.combat.perfect_bonus,"Esquiva perfeita sem duplicar carga")
	g.dash_time=0
	g.invulnerable=0
	g.attack_cd=0
	g.combat.charge=100
	enemy.pos=g.player_pos+Vector2(25,0)
	var old_hp:int=enemy.hp
	g.combat.light(g)
	check(g.combat.charge==0 and enemy.hp==old_hp-36,"Pulso de luz")
	check(g.combat.stagger==0,"Movimento reduzido")
	# Teste das texturas e do carregador do piloto.
	var frames=preload("res://assets/v3/sheeps.gd").build()
	var count:=0
	for a in frames.get_animation_names(): count+=frames.get_frame_count(a)
	check(count==108 and frames.get_animation_names().size()==24,"Atlas do herói")
	for name in ["wolf_idle","wolf_run","wolf_attack","wolf_defeat"]:
		var t:Texture2D=g.world.art.texture(name)
		check(t!=null and t.get_width()==640 and t.get_height()==128,"Atlas "+name)
	for name in ["pine","oak","rock","fern","forest"]:
		check(g.world.art.texture(name)!=null,"Textura "+name)
	g.enemies.clear()
	g.boss_announced=true
	g.gate_open=true
	g.puzzle_round=3
	g.spawn_enemy(g.world.boss_position(),true)
	var boss:Dictionary=g.enemies[0]
	g.player_pos=boss.pos-Vector2(60,0)
	g.companion_pos=g.player_pos-Vector2(300,0)
	boss.cooldown=0
	boss.recover=0
	boss.pattern=0
	g.update_predator(boss,0.01)
	var normal:float=boss.windup
	boss.hp=int(boss.max_hp*0.45)
	boss.cooldown=0
	boss.recover=0
	boss.pattern=0
	boss.windup=0
	g.update_predator(boss,0.01)
	check(boss.windup>0 and boss.windup<normal,"Lobo fica mais intenso")
	g.begin_stage(2)
	check(g.combat.active(g) and g.combat.charge==0,"Combo expandido / carga reiniciada")
	g.attack()
	check(is_equal_approx(g.attack_cd,0.43),"Mesmo combo na fase II")
	g.queue_free()
	await create_timer(0.4).timeout
	print("Piloto: ",fails," falhas")
	quit(fails)

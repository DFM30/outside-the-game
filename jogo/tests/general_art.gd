extends SceneTree
var fails:=0
var g
func _initialize(): call_deferred("run")
func test(ok:bool,detail:String):
	print(detail," / ",ok)
	if not ok: fails+=1
func run():
	var catalog=preload("res://scripts/art_catalog.gd")
	var ids=["sheeps","bears","eagles","tigers","eli","bruno","sheeps_f","bears_f","eagles_f","tigers_f","eli_f"]
	for id in ids:
		var tex:Texture2D=catalog.get_texture("v3","hero_"+id)
		test(tex!=null and tex.get_size()==Vector2(768,128),"Herói "+id)
	for id in ["bears","eagles","tigers","eli","bruno","sheeps_f","bears_f","eagles_f","tigers_f","eli_f"]:
		var tex:Texture2D=catalog.get_texture("v3","action_"+id)
		test(tex!=null and tex.get_size()==Vector2(768,128),"Golpe "+id)
	for id in ["polar","harpy","sabre","dragon"]:
		var tex:Texture2D=catalog.get_texture("v3","boss_"+id)
		test(tex!=null and tex.get_size()==Vector2(640,128),"Chefe "+id)
	for id in ["camp","forest_general","water_shore","ruins_general","ember_general","garden_general"]:
		var tex:Texture2D=catalog.get_texture("v3","ground_"+id)
		test(tex!=null and tex.get_size()==Vector2(1024,1024),"Piso "+id)
	for id in ["tent","torch","chest_prop","logs","pine_general","oak_general","rocks_general","fern_general","copper_tree","pillar","ruin_arch","wall","burnt_tree","garden_tree","garden_arch","flowers"]:
		var tex:Texture2D=catalog.get_texture("v3","prop_"+id)
		test(tex!=null and tex.get_size()==Vector2(128,128),"Decoração "+id)
	for id in ["lantern","bible","battery","medicine","beard","bird","delight","page0","page1","page2","chest_closed","chest_open","vase_tall","vase_short","candle_on","candle_off","book","statue","note","crown"]:
		var tex:Texture2D=catalog.item(id,"trail")
		test(tex!=null and tex==catalog.get_texture("v3","item_"+id) and tex.get_size()==Vector2(128,128),"Item "+id)
	for id in ["slash","impact","dust","shockwave","emerald","prayer"]:
		var tex:Texture2D=catalog.get_texture("v3","fx_"+id)
		test(tex!=null and tex.get_size()==Vector2(768,128),"Efeito "+id)
	for id in ["book","map","backpack","lantern","attack","dash","interact","radiance","health","compass","pause","settings"]:
		var tex:Texture2D=catalog.get_texture("v3","ui_"+id)
		test(tex!=null and tex.get_size()==Vector2(128,128),"Ícone "+id)
	var new_assets:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://assets/v3/integrated_manifest.json"))
	for key in new_assets:
		var tex:Texture2D=catalog.get_texture("v3",key)
		test(tex!=null and tex.get_size()==Vector2(new_assets[key].width,new_assets[key].height),"RC "+key)
	g=load("res://scenes/main.tscn").instantiate()
	g.save_path="user://general_fixture.cfg"
	g.prefs_path="user://general_prefs.cfg"
	root.add_child(g)
	g.finish_startup_credits()
	for i in range(6):
		g.organizer_stage(i)
		test(g.stage==i and g.world.walkable(g.world.start_position()),"Mapa "+str(i))
		await process_frame
	g.show_menu()
	g.illustrated_avatar=false
	g.save_preferences()
	g.illustrated_avatar=true
	g.load_preferences()
	test(not g.illustrated_avatar,"Avatar personalizado preservado")
	g.queue_free()
	await create_timer(0.35).timeout
	print("Lotes gerais: ",fails," falhas.")
	quit(fails)

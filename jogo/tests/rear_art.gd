extends SceneTree
const Catalog=preload("res://scripts/art_catalog.gd")
var failures:=0
func _initialize(): call_deferred("run")
func run():
	var g=load("res://scenes/main.tscn").instantiate()
	root.add_child(g)
	g.finish_startup_credits()
	g.set_process(false)
	for team in range(4):
		g.team=team
		for sex in [false,true]:
			g.female=sex
			var identity:String=g.avatar.id(g)
			for kind in ["action","state","rear"]:
				var tex:Texture2D=Catalog.get_texture("v3",kind+"_"+identity)
				if tex==null:
					print(identity," / ",kind," ausente")
					failures+=1
					continue
				var cells:int=3 if kind=="rear" else 6
				if tex.get_size()!=Vector2(128*cells,128):
					print(identity," / ",kind," / tamanho ",tex.get_size())
					failures+=1
				var img:=tex.get_image()
				var source:=img.get_data()
				for i in range(cells):
					if img.get_region(Rect2i(128*i,0,128,128)).get_used_rect().size.y<(40 if kind in ["state","rear"] and i%3==2 else 55):
						print(identity," / ",kind," / célula ",i," / altura ",img.get_region(Rect2i(128*i,0,128,128)).get_used_rect().size.y)
						failures+=1
				g.illustrated_avatar=false
				g.hair_style=2
				var custom:Texture2D=g.avatar.combat_atlas(g,kind,tex)
				if custom==null or custom.get_size()!=tex.get_size() or custom.get_image().get_data()==source or tex.get_image().get_data()!=source:
					print(identity," / ",kind," / personalização não alterou atlas")
					failures+=1
			print(identity," / 3 atlas verificados")
	g.queue_free()
	await create_timer(0.35).timeout
	print("Arte traseira / falhas ",failures)
	quit(failures)

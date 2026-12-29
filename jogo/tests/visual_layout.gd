extends SceneTree
const GateArt=preload("res://scripts/gate_art.gd")
var failures:=0
func _initialize(): call_deferred("run")
func expect(ok:bool,detail:String):
	if not ok:
		failures+=1
		print("FALHA / ",detail)
func audit(g,label:String):
	var z:Array=g.world.layout.zones
	var counts:Dictionary={}
	var samples:Dictionary={}
	for i in range(z.size()):
		for j in range(i+1,z.size()):
			var a:Dictionary=z[i]
			var b:Dictionary=z[j]
			if not a.bounds.intersects(b.bounds): continue
			var key:String=a.group+"/"+b.group
			counts[key]=counts.get(key,0)+1
			if not samples.has(key): samples[key]=[a.id,b.id,a.bounds.intersection(b.bounds)]
			# Trees intersect other trees by design. Gate parts overlap at hinges.
			# Audit all pairs; only the guarantees of the new placement are assertions.
			expect(a.group!="decoration" and b.group!="decoration",label+" decoração "+str([a.id,b.id]))
			expect(not (a.group=="gate" and b.group in ["torch","structure"]),label+" portão/estrutura")
			expect(not (a.group=="torch" and b.group=="structure"),label+" tocha/estrutura")
	print(label," / objetos ",z.size()," / interseções ",counts)
	# Expose a representative crossing per class, including unresolved old scenery.
	for key in samples: print("  ",key," / ",samples[key])
func run():
	var g=load("res://scenes/main.tscn").instantiate()
	root.add_child(g)
	g.finish_startup_credits()
	g.set_process(false)
	for stage in range(6):
		g.organizer_stage(stage)
		var p:Vector2=g.world.gate_position()
		var closed:=GateArt.parts(p,52.0 if stage==0 else 65.0,stage<=1,false)
		var opened:=GateArt.parts(p,52.0 if stage==0 else 65.0,stage<=1,true)
		expect(closed.size()==3 and opened.size()==2,"partes "+str(stage))
		for part in closed:
			expect(is_equal_approx(part.bounds.size.aspect(),part.tex.get_size().aspect()),"aspecto "+part.part)
		expect(closed[0].contact<p.y and closed[2].contact>p.y+13,"pilares e pés "+str(stage))
		audit(g,"região "+str(stage))
	for n in range(2,6):
		g.organizer_stage(n-1)
		g.start_transition(n)
		audit(g,"transição "+str(n))
	g.queue_free()
	await create_timer(0.35).timeout
	print("Auditoria de áreas / falhas ",failures)
	quit(failures)

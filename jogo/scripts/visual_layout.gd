extends RefCounted
# Layout visual não altera coordenadas de interação, colisões ou índices de save.
const GateArt=preload("res://scripts/gate_art.gd")
const Exploration=preload("res://scripts/exploration_v3.gd")
const Tutorial=preload("res://scripts/tutorial.gd")
var zones:Array[Dictionary]=[]
var decorations:Array[Dictionary]=[]
var markers:Array[Dictionary]=[]
var signs:Array[Dictionary]=[]
func add(id:String,area:Rect2,group:String)->void:
	zones.append({"id":id,"bounds":area,"group":group})
func centered(p:Vector2,dimensions:Vector2)->Rect2:
	return Rect2(p-dimensions/2,dimensions)
func available(area:Rect2)->bool:
	for z in zones:
		if area.grow(6).intersects(z.bounds): return false
	return true
func place(w,origin:Vector2,local:Rect2)->Vector2:
	# Even if a decorative sign needs moving, its interactive site remains fixed.
	for radius in [85,145,220,300,400]:
		for d in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN,Vector2(-1,-1),Vector2(1,-1),Vector2(-1,1),Vector2(1,1)]:
			var at:Vector2=origin+d*radius
			var area:=Rect2(at+local.position,local.size)
			if Rect2(Vector2.ZERO,w.size).encloses(area) and available(area): return at
	return Vector2.INF

func build(w)->void:
	zones.clear()
	decorations.clear()
	markers.clear()
	signs.clear()
	var g=w.game
	var stage:int=g.stage
	if not g.transition:
		for entry in GateArt.parts(w.gate_position(),52.0 if w.prologue else 65.0,stage<=1,false):
			add("gate_"+entry.part,entry.bounds,"gate")
		for side in [-1,1]:
			add("torch",Rect2(w.torch_position(side)-Vector2(32,57),Vector2(64,64)),"torch")
		if stage==0:
			for i in [1,2,4,6]: add("tutorial",centered(Tutorial.TARGETS[i],Vector2(66,85)),"clue")
			for pt in Tutorial.RUNES: add("tutorial_rune",centered(pt,Vector2(60,90)),"clue")
		elif stage==1:
			for group in w.region.rounds:
				for pt in group: add("rune",centered(w.v(pt)+Vector2(0,10),Vector2(100,100)),"clue")
			add("third",centered(w.third_position(),Vector2(130,130)),"clue")
		elif stage==2:
			for group in w.region.rounds:
				for pt in group: add("water_station",centered(w.v(pt),Vector2(400,300)),"clue")
		var sites:Array=w.region.get("learning_sites",[])
		var sizes:Array=[
			[],[],[Vector2(270,150),Vector2(190,120)],
			[Vector2(285,135),Vector2(100,130),Vector2(345,125)],
			[Vector2(205,165),Vector2(115,130),Vector2(250,135)],
			[Vector2(115,130),Vector2(220,180),Vector2(120,135)]
		][stage]
		for i in range(sites.size()):
			add("station",centered(w.v(sites[i]),sizes[i]),"clue")
		if stage==4:
			var guardian:Vector2=w.guardian_position()
			for x in [guardian.x-220,guardian.x-95]:
				for side in [-1,1]:
					var base:=Vector2(x,guardian.y+side*83+20)
					add("pillar",GateArt.bounds(w.art.texture("rc3_pillar"),base,77),"structure")
		if stage==3:
			var water:Rect2=w.rect(w.region.waters[1])
			if absf(water.position.x-w.gate_position().x)>60: add("bridge_lock",GateArt.bounds(w.art.texture("gate_wood_leaf"),Vector2(water.position.x,float(w.region.bridge_y)+45),90),"structure")
		for k in ["memory_sites","page_sites"]:
			for pt in w.region.get(k,[]): add(k,centered(w.v(pt),Vector2(100,115)),"clue")
		for key in ["memory_start","morse_reference"]:
			if w.region.has(key): add(key,centered(w.v(w.region[key]),Vector2(160,110)),"clue")
		if stage==5:
			var offset:Vector2=w.v(w.region.garden_offset)
			add("cottage",w.rect(w.region.house),"structure")
			for i in range(10):
				for y in [363,705]:
					var base:=offset+Vector2(1310+i*42+18,y+19)
					add("fence",GateArt.bounds(w.art.texture("rc3_fence"),base,22.8),"fence")
			add("remedy",centered(w.v(sites[0])+Vector2(-108,45),Vector2(55,55)),"clue")
			for entry in GateArt.parts(w.v(w.region.learning_sites[1])+Vector2(155,25),65.0,false,false):
				add("pressure_"+entry.part,entry.bounds,"pressure")
		if not w.exploration_pocket.is_empty(): add("hidden_bonus",centered(w.exploration_pocket.item,Vector2(38,38)),"hidden")
	else:
		for item in w.region.items:
			var p:Vector2=w.v(item.pos)
			var specs:Dictionary={"lamp":[96,6],"wardrobe":[86,2],"lion":[82,17],"table":[64,9]}
			var area:=centered(p,Vector2(48,48))
			if specs.has(item.id):
				area=GateArt.bounds(w.art.texture("rc3_"+item.id),p+Vector2(0,specs[item.id][1]),specs[item.id][0])
			add("reference_"+item.id,area,"clue")
	# Landscape is reserved before extra decoration, so it cannot cover original rocks.
	for r in w.rocks: add("rock",Rect2(r.get_center()-Vector2(40,48),Vector2(80,80)),"landscape")
	var kept:Array[Vector2]=[]
	for t in w.trees:
		var area:=Rect2(t-Vector2(66,106),Vector2(132,132))
		var obstructs:=false
		for z in zones:
			if z.group in ["clue","gate","torch","pressure","structure","fence"] and area.intersects(z.bounds):
				obstructs=true
				break
		if obstructs: continue
		kept.append(t)
		add("tree",area,"landscape")
	# Tree positions are decorative only; collision continues to use region terrain.
	w.trees.assign(kept)
	for item in w.region.landmarks:
		var origin:Vector2=w.v(item[0])
		var width:=ThemeDB.fallback_font.get_string_size(item[1],HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
		var local:=Rect2(Vector2(-maxf(31,width/2+6),-79),Vector2(maxf(62,width+12),85))
		var at:=origin
		if not available(Rect2(at+local.position,local.size)): at=place(w,origin,local)
		# Keep text accessible even if a dense forest prevents a safe offset.
		if at==Vector2.INF: at=origin
		var area:=Rect2(at+local.position,local.size)
		signs.append({"pos":at,"label":item[1]})
		add("sign",area,"sign")
	if not g.transition and stage>0:
		for pt in Exploration.beacons(g):
			var at:=place(w,pt,Rect2(-25,-49,50,50))
			if at==Vector2.INF: continue
			var area:=Rect2(at-Vector2(25,49),Vector2(50,50))
			markers.append({"kind":"texture","pos":at,"tex":w.art.texture("structure_milestone"),"bounds":area})
			add("milestone",area,"decoration")

	# Candidate placement is deterministic and cached per region.
	var palette:Array=[["prop_tent","prop_logs","prop_chest_prop"],["prop_fern_general","structure_logs"],["prop_rocks_general","prop_fern_general"],["prop_pillar","prop_wall","prop_ruin_arch"],["prop_wall","structure_logs"],["prop_flowers","prop_garden_arch"]][stage]
	for t in w.trees:
		if abs(int(t.x*0.31+t.y*0.17))%7!=0: continue
		var origin:Vector2=t+Vector2(56,14)
		var tex:Texture2D=w.art.texture(palette[abs(int(t.x+t.y))%palette.size()])
		if tex==null: continue
		var at:=origin
		var local:=Rect2(-40,-65,80,80)
		if not available(Rect2(at+local.position,local.size)): at=place(w,origin,local)
		if at==Vector2.INF or w.on_ground(at): continue
		var area:=Rect2(at+local.position,local.size)
		decorations.append({"kind":"texture","pos":at,"tex":tex,"bounds":area})
		add("themed_prop",area,"decoration")

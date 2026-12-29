extends Node2D
const Trail=preload("res://scripts/trail.gd")
## Mapas v0.4: uma geometria única para trilhas, objetos e colisões.
var game
const VisualV3=preload("res://scripts/visual_v3.gd")
var art=VisualV3.new()
var hinges=GateArt.new()
const Predators = preload("res://scripts/predators.gd")
const Dragon = preload("res://scripts/dragon.gd")
const Puzzles = preload("res://scripts/puzzles.gd")
var TRAIL_RADIUS:=68.0
var maps: Array = []
var region: Dictionary = {}
var paths: Array = []
var clearings: Array = []
var exploration_pocket:Dictionary={}
var exploration_extras:Array[Dictionary]=[]
const Exploration=preload("res://scripts/exploration_v3.gd")
var trees: Array[Vector2] = []
var rocks: Array[Rect2] = []
var flecks: Array[Vector2] = []
var prologue: bool = true
var rng := RandomNumberGenerator.new()
var size := Vector2(2400,1400)
var debug := false
var navigation := AStarGrid2D.new()
var nav_signature := ""
var nav_cache: Dictionary = {}
var terrain_texture: Texture2D
var terrain_key := ""
const GROUND_BIN := 256.0
var ground_segments: Dictionary = {}
var ground_clearings: Dictionary = {}
const ISLAND_TERRAIN = preload("res://assets/terrain/island.png")
const CELL := 32
const HD_GROUND = [preload("res://assets/beta2/forest.png"),preload("res://assets/beta2/forest.png"),preload("res://assets/beta2/forest.png"),preload("res://assets/beta2/ruins.png"),preload("res://assets/beta2/ember.png"),preload("res://assets/beta2/garden.png")]
const HD_WATER = preload("res://assets/beta2/water.png")
const HD_TREE = preload("res://assets/beta2/tree.png")
const HD_TREE_RED = preload("res://assets/beta2/tree_red.png")
const HD_ROCK = preload("res://assets/beta2/rock.png")
const LearningData = preload("res://scripts/learning_data.gd")
const Tutorial = preload("res://scripts/tutorial.gd")
const FIELD_ART = preload("res://scripts/field_art.gd")
const GateArt = preload("res://scripts/gate_art.gd")
const VisualLayout=preload("res://scripts/visual_layout.gd")
var layout:=VisualLayout.new()
var static_sprites:Array[Dictionary]=[]
var visible_sprites:Array[Dictionary]=[]
var visible_labels:Array=[]

const Teams = preload("res://scripts/teams.gd")
const Emblems = preload("res://scripts/emblems.gd")

func v(a: Array) -> Vector2:
	return Vector2(float(a[0]),float(a[1]))

func rect(a: Array) -> Rect2:
	return Rect2(float(a[0]),float(a[1]),float(a[2]),float(a[3]))

func start_position() -> Vector2: return v(region.start)
func gate_position() -> Vector2: return v(region.gate)
func exit_position() -> Vector2: return v(region.exit)
func torch_position(side:int)->Vector2: return gate_position()+Vector2(-150 if game.stage==4 else (-98 if game.stage==5 else 98),float(side)*(92 if prologue else 105))
func guardian_position() -> Vector2: return v(region.get("guardian",region.third))
func boss_position() -> Vector2: return v(region.get("boss",region.exit))
func prayer_position() -> Vector2: return v(region.get("prayer",region.exit))
func rescue_position() -> Vector2: return v(region.get("rescue",region.exit))
func third_position() -> Vector2: return v(region.third)

func puzzle_positions() -> Array:
	if game.transition or game.stage==0 or game.stage>=3: return []
	if game.stage==1 and game.puzzle_round>=2: return []
	if game.stage==2: return []
	var result: Array = []
	for p in region.rounds[game.puzzle_round]: result.append(v(p))
	return result

func enemy_positions() -> Array:
	var result: Array = []
	for p in region.enemies: result.append(v(p))
	return result

func branches() -> Array: return paths

func index_ground() -> void:
	ground_segments.clear()
	ground_clearings.clear()
	for path in paths:
		for i in range(path.size()-1):
			var a: Vector2=path[i]
			var b: Vector2=path[i+1]
			for x in range(floori((minf(a.x,b.x)-TRAIL_RADIUS)/GROUND_BIN),floori((maxf(a.x,b.x)+TRAIL_RADIUS)/GROUND_BIN)+1):
				for y in range(floori((minf(a.y,b.y)-TRAIL_RADIUS)/GROUND_BIN),floori((maxf(a.y,b.y)+TRAIL_RADIUS)/GROUND_BIN)+1):
					var key:=Vector2i(x,y)
					if not ground_segments.has(key): ground_segments[key]=[]
					ground_segments[key].append([a,b])
	for c in clearings:
		for x in range(floori((c.pos.x-c.radius)/GROUND_BIN),floori((c.pos.x+c.radius)/GROUND_BIN)+1):
			for y in range(floori((c.pos.y-c.radius)/GROUND_BIN),floori((c.pos.y+c.radius)/GROUND_BIN)+1):
				var key:=Vector2i(x,y)
				if not ground_clearings.has(key): ground_clearings[key]=[]
				ground_clearings[key].append(c)

func fork(side:float)->PackedVector2Array:
	var a:=guardian_position()
	return PackedVector2Array([a,a+Vector2(53,side*67),a+Vector2(119,side*104),a+Vector2(179,side*75),exit_position()])

func draw_fork()->void:
	for side in [-1.0,1.0]:
		var points:=fork(side)
		var secret:bool=side>0
		if secret and not game.guardian_solved: points.resize(2)
		draw_polyline(points,Color(0.17,0.09,0.12,0.65),65,true)
		draw_polyline(points,Color("70483e") if not secret else Color("544054"),54,true)
		for i in range(points.size()-1):
			for j in range(9):
				var at:=points[i].lerp(points[i+1],j/9.0)+Vector2(0,sin(j*4+i)*18)
				draw_circle(at,2+j%3,Color(0.92,0.62,0.36,0.31))
	if not game.guardian_solved:
		draw_string_outline(ThemeDB.fallback_font,guardian_position()+Vector2(-95,-102),"HÁ UMA PASSAGEM SECRETA",HORIZONTAL_ALIGNMENT_LEFT,-1,15,4,Color.BLACK)
		draw_string(ThemeDB.fallback_font,guardian_position()+Vector2(-95,-102),"HÁ UMA PASSAGEM SECRETA",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("ffe3ac"))

func near_branch(p: Vector2, radius: float) -> bool:
	for segment in ground_segments.get(Vector2i((p/GROUND_BIN).floor()),[]):
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p,segment[0],segment[1]))<=radius: return true
	if not game.transition and game.stage==4 and game.guardian_solved:
		var h: Array=region.hidden
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p,v(h[0]),v(h[1])))<=radius: return true
	return false

func on_ground(p: Vector2) -> bool:
	for c in ground_clearings.get(Vector2i((p/GROUND_BIN).floor()),[]):
		if p.distance_squared_to(c.pos)<=c.radius*c.radius: return true
	return near_branch(p,TRAIL_RADIUS)

func configure(is_prologue: bool) -> void:
	art.facing.directions.clear()
	hinges.starts.clear()
	prologue=is_prologue
	TRAIL_RADIUS=68.0 if game.transition or is_prologue else 128.0
	if maps.is_empty():
		var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://maps/regions.json"))
		if raw is Array: maps=raw
	region=make_transition() if game.transition else maps[game.stage]
	size=v(region.size)
	paths.clear()
	clearings.clear()
	trees.clear()
	rocks.clear()
	flecks.clear()
	for path in region.paths:
		var points:=PackedVector2Array()
		for p in path: points.append(v(p))
		paths.append(points)
	for c in region.clearings: clearings.append({"pos":v(c[0]),"radius":float(c[1])})
	index_ground()
	exploration_extras.clear()
	exploration_pocket=Exploration.pocket(self,game.stage,0.19 if game.stage==2 else 0.42)
	if not exploration_pocket.is_empty():
		clearings.append({"pos":exploration_pocket.pos,"radius":exploration_pocket.radius})
		index_ground()
	if not game.transition and game.stage>0:
		for fraction in ([0.2,0.62] if game.stage<=2 else [0.18,0.62,0.77]):
			var extra:Dictionary=Exploration.pocket(self,game.stage,fraction)
			if not extra.is_empty():
				exploration_extras.append(extra)
				clearings.append({"pos":extra.pos,"radius":extra.radius})
				index_ground()
	for p in region.trees: trees.append(v(p))
	if not exploration_pocket.is_empty():
		var item_pos:Vector2=exploration_pocket.item
		trees.append(item_pos+Vector2(13,29))
	for r in region.rocks: rocks.append(rect(r))
	rng.seed=740+int(game.stage)*311
	for i in range(mini(5500,int(size.x*size.y/1000.0))):
		flecks.append(Vector2(rng.randf_range(12,size.x-12),rng.randf_range(12,size.y-12)))
	layout.build(self)
	cache_static_sprites()
	refresh_terrain()
	nav_signature=""
	nav_cache.clear()
	queue_redraw()

func obstacles() -> Array: return rocks

func walkable(p: Vector2) -> bool:
	if p.x<35 or p.x>size.x-35 or p.y<45 or p.y>size.y-40: return false
	var g:=gate_position()
	var gap:=52.0 if prologue else 65.0
	if absf(p.x-g.x)<30 and (not game.gate_open or absf(p.y-g.y)>gap): return false
	if region.has("water") and rect(region.water).has_point(p): return false
	if region.has("island") and rect(region.island).has_point(p):
		var middle:=Vector2(rect(region.island).get_center().x,float(region.bridge_y))
		var ellipse: Vector2=(p-middle)/Vector2(160,225)
		if ellipse.length_squared()>1.0 and absf(p.y-float(region.bridge_y))>42: return false
	for water_index in range(region.get("waters",[]).size()):
		if rect(region.waters[water_index]).has_point(p):
			if absf(p.y-float(region.bridge_y))>42 or (water_index==1 and not game.gate_open): return false
	if not game.transition and game.stage==4 and not game.guardian_solved and p.x>guardian_position().x+80: return false
	if not game.transition and game.stage==4 and p.x>guardian_position().x+30:
		for side in [-1.0,1.0]:
			if side>0 and not game.guardian_solved: continue
			var route:=fork(side)
			for j in range(route.size()-1):
				if p.distance_to(Geometry2D.get_closest_point_to_segment(p,route[j],route[j+1]))<=35: return true
		# Preservar o corredor de saves antigos após a revelação.
		return game.guardian_solved and absf(p.y-guardian_position().y)<26 and p.x<=exit_position().x+35
	if region.has("house") and rect(region.house).grow(8).has_point(p): return false
	if not game.transition and game.stage==5 and game.puzzle_round==1 and not game.gate_open:
		if p.x>game.learning_position().x+155.0: return false
		var base: Vector2=game.learning_position()+Vector2(-90,-45)
		for cell in [Vector2i(1,0),Vector2i(2,1),game.field_block]:
			var at: Vector2=base+Vector2(cell)*48.0
			if Rect2(at-Vector2(19,19),Vector2(38,38)).has_point(p): return false
	return on_ground(p)

func clear_line(a: Vector2,b: Vector2) -> bool:
	var steps:=maxi(1,ceili(a.distance_to(b)/16.0))
	for i in range(1,steps+1):
		if not walkable(a.lerp(b,float(i)/steps)): return false
	return true

func refresh_navigation() -> void:
	var signature:=str(game.stage)+":"+str(game.gate_open)+":"+str(game.guardian_solved)+":"+str(game.puzzle_round)+":"+str(game.field_block)
	if signature==nav_signature: return
	nav_signature=signature
	nav_cache.clear()
	navigation.region=Rect2i(0,0,ceili(size.x/CELL),ceili(size.y/CELL))
	navigation.cell_size=Vector2(CELL,CELL)
	navigation.offset=Vector2(CELL/2.0,CELL/2.0)
	navigation.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	navigation.update()
	for y in range(navigation.region.size.y):
		for x in range(navigation.region.size.x):
			var id:=Vector2i(x,y)
			navigation.set_point_solid(id,not walkable(navigation.get_point_position(id)))

func nearest_nav_cell(p: Vector2) -> Vector2i:
	var base:=Vector2i((p/CELL).floor())
	if navigation.region.has_point(base) and not navigation.is_point_solid(base): return base
	var best:=Vector2i(-1,-1)
	var distance:=INF
	for y in range(-2,3):
		for x in range(-2,3):
			var id:=base+Vector2i(x,y)
			if not navigation.region.has_point(id) or navigation.is_point_solid(id): continue
			var center:=navigation.get_point_position(id)
			var d:=p.distance_squared_to(center)
			if d<distance and clear_line(p,center):
				best=id
				distance=d
	return best

func navigation_step(p: Vector2,target: Vector2,amount: float) -> Vector2:
	refresh_navigation()
	var a:=nearest_nav_cell(p)
	var b:=nearest_nav_cell(target)
	if not navigation.region.has_point(a) or not navigation.region.has_point(b): return Vector2.ZERO
	var center:=navigation.get_point_position(a)
	if Vector2i((p/CELL).floor())!=a: return (center-p).limit_length(amount)
	var key:=str(a)+":"+str(b)
	if not nav_cache.has(key):
		if nav_cache.size()>256: nav_cache.clear()
		nav_cache[key]=navigation.get_point_path(a,b)
	var route: PackedVector2Array=nav_cache[key]
	if route.size()<2: return (target-p).limit_length(amount) if clear_line(p,target) else Vector2.ZERO
	return (route[1]-p).limit_length(amount)

func _draw() -> void:
	if game==null or region.is_empty(): return
	var stage: int=game.stage
	var center: Vector2=game.camera.get_screen_center_position() if is_instance_valid(game.camera) else start_position()
	var visible_area:=Rect2(center-Vector2(640,420),Vector2(1280,840))
	draw_ground_layer(stage,visible_area)
	draw_depth_layer(stage,visible_area)
	draw_effect_layer(stage,visible_area,center)

func draw_ground_layer(stage:int,visible_area:Rect2)->void:
	var ground: Color=[Color("28352f"),Color("202f32"),Color("233743"),Color("303631"),Color("49252d"),Color("33313a")][stage]
	var trail: Color=[Color("686051"),Color("5a554b"),Color("52616a"),Color("6d5a46"),Color("75474a"),Color("625b64")][stage]
	if game.transition:
		var blend:=clampf(game.player_pos.x/size.x,0,1)
		ground=ground.lerp([Color("28352f"),Color("202f32"),Color("233743"),Color("303631"),Color("49252d"),Color("33313a")][game.transition_next],blend)
		trail=trail.lerp(Color("625b64") if game.transition_next==5 else Color("75474a") if game.transition_next==4 else Color("52616a"),blend)
	draw_rect(Rect2(Vector2.ZERO,size),ground.darkened(0.22))
	var ground_area:=visible_area.intersection(Rect2(Vector2.ZERO,size))
	var ground_tex:Texture2D=art.texture(["ground_camp","ground_forest_general","ground_water_shore","ground_ruins_general","ground_ember_general","ground_garden_general"][stage])
	if ground_tex==null: ground_tex=HD_GROUND[stage]
	for x in range(floori(ground_area.position.x/512)*512,ceili(ground_area.end.x/512)*512,512):
		for y in range(floori(ground_area.position.y/512)*512,ceili(ground_area.end.y/512)*512,512):
			draw_set_transform(Vector2(x+256,y+256),0,Vector2(1 if int(x/512)%2==0 else -1,1 if int(y/512)%2==0 else -1))
			draw_texture_rect(ground_tex,Rect2(-256,-256,512,512),false,Color("b2c4da"))
	draw_set_transform(Vector2.ZERO)
	# Uma superfície contínua: nenhuma linha ou borda interna entre trilhas e clareiras.
	refresh_terrain()
	if terrain_texture != null:
		draw_texture_rect(terrain_texture,Rect2(Vector2.ZERO,size),false,trail.lerp(Color("717d9d"),0.44) if stage>0 else trail)
	for patch in [exploration_pocket]+exploration_extras:
		if patch.is_empty() or not visible_area.grow(100).has_point(patch.pos): continue
		var pocket:Vector2=patch.pos
		var radius:float=patch.radius
		for i in range(8): draw_circle(pocket,radius-float(i)*8.0,Color(0.31,0.34,0.24,0.035))
	for p in flecks:
		if visible_area.has_point(p):
			var c:=ground.lightened(0.11) if int(p.x)%3==0 else ground.darkened(0.14)
			draw_rect(Rect2(p.floor(),Vector2(4+int(p.y)%6,2)),c)
	if region.has("water"): draw_river(rect(region.water),false)
	if stage==2 and not game.transition and region.has("reflection_pond"): draw_reflection_pond()
	if stage==3 and not game.transition:
		var river_start: float=rect(region.waters[0]).position.x
		var river_end: float=rect(region.waters[-1]).end.x
		draw_river(Rect2(river_start,0,river_end-river_start,size.y),true)
		var island: Rect2=rect(region.island)
		draw_texture_rect(ISLAND_TERRAIN,Rect2(island.position.x,float(region.bridge_y)-225,island.size.x,450),false,trail)
		for water_index in range(region.waters.size()):
			var water:=rect(region.waters[water_index])
			draw_bridge(water,water_index==1)
	if game.transition:
		# Distinct environmental clues in each passage.
		if game.transition_next==5:
			for x in range(100,1400,65):
				draw_rect(Rect2(x,120+int(x/5.0)%35,7,30),Color("76685b"))
				draw_line(Vector2(x,140+int(x/5.0)%35),Vector2(x+65,140+int((x+65)/5.0)%35),Color("76685b"),3)
		if game.transition_next==4:
			for x in range(700,1450,90):
				draw_circle(Vector2(x,320+int(x)%140),22,Color(0.55,0.10,0.14,0.12))
func cache_static_sprites()->void:
	static_sprites.clear()
	var rock_key:String="structure_icerock" if game.stage==2 else ("structure_emberrock" if game.stage==4 else "structure_mossrock")
	for r in rocks:
		var at:=r.get_center()
		static_sprites.append({"kind":"rock","pos":at,"tex":art.texture(rock_key),"bounds":Rect2(at-Vector2(40,48),Vector2(80,80))})
	for t in trees:
		static_sprites.append({"kind":"tree","pos":t,"bounds":Rect2(t-Vector2(66,106),Vector2(132,132)),"contact":t.y+18})
	for item in layout.signs:
		var at:Vector2=item.pos
		static_sprites.append({"kind":"sign","pos":at,"bounds":Rect2(at-Vector2(31,56),Vector2(62,62)),"label":item.label})

func draw_depth_layer(stage:int,visible_area:Rect2)->void:
	var ground: Color=[Color("28352f"),Color("202f32"),Color("233743"),Color("303631"),Color("49252d"),Color("33313a")][stage]
	var trail: Color=[Color("686051"),Color("5a554b"),Color("52616a"),Color("6d5a46"),Color("75474a"),Color("625b64")][stage]
	visible_sprites.clear()
	visible_labels.clear()
	var sprites=visible_sprites
	var labels=visible_labels
	if stage==5 and not game.transition:
		draw_set_transform(v(region.garden_offset))
		draw_garden()
		var offset:=v(region.garden_offset)
		var cottage:=art.texture("structure_cottage")
		if cottage!=null: sprites.append({"kind":"texture","pos":rect(region.house).get_center(),"tex":cottage,"bounds":rect(region.house)})
		for i in range(10):
			for y in [363,705]: sprites.append({"kind":"fence","pos":offset+Vector2(1310+i*42,y)})
		draw_set_transform(Vector2.ZERO)
	if not game.transition and stage in [1,2,3,4]:
		draw_circle(boss_position(),145,Color(ground.r,ground.g,ground.b,0.12))
		draw_arc(boss_position(),138,0,TAU,64,trail,3)
	if game.graphics_quality>1:
		for prop in layout.decorations:
			if visible_area.intersects(prop.bounds): sprites.append(prop)
		if not game.transition:
			var torch:Texture2D=art.texture("prop_torch")
			if torch!=null:
				for side in [-1,1]:
					var at:=torch_position(side)
					if visible_area.has_point(at):
						draw_circle(at-Vector2(0,28),35,Color(1,0.69,0.25,0.10))
						sprites.append({"kind":"texture","pos":at,"tex":torch,"bounds":Rect2(at-Vector2(32,57),Vector2(64,64))})
	for entry in static_sprites:
		if not visible_area.grow(110).intersects(entry.bounds): continue
		sprites.append(entry)
		if entry.kind=="sign": labels.append([entry.pos,entry.label])
	if stage==4 and not game.transition:
		var g:=guardian_position()
		draw_fork()
		for x in [g.x-220,g.x-95]:
			for side in [-1,1]:
				var at:=Vector2(x,g.y+side*83)
				sprites.append({"kind":"pillar","pos":at})
		draw_arc(g,85,0,TAU,48,Color("a28a72"),3)
	if not game.transition:
		sprites.append_array(GateArt.parts(gate_position(),52.0 if prologue else 65.0,stage<=1,game.gate_open,hinges.progress("main",game.gate_open,game.elapsed,game.reduced)))
		if stage>0 and game.graphics_quality>0:
			for marker in layout.markers:
				if visible_area.intersects(marker.bounds): sprites.append(marker)
	if game.transition:
		for item in game.transition_items:
			if item.taken and item.ref_id in ["battery","battery_extra","bible","beard","bird","inscription"]: continue
			sprites.append({"kind":"reference","pos":item.pos,"item":item})
	elif prologue:
		var tutorial_pos:Vector2=guardian_position() if game.tutorial_step>=8 else Tutorial.TARGETS[game.tutorial_step]
		if game.tutorial_step==7:
			for i in range(2): sprites.append({"kind":"tutorial_rune","pos":Tutorial.RUNES[i],"index":i})
		else: sprites.append({"kind":"tutorial","pos":tutorial_pos})
		for member in game.party.friends:
			sprites.append({"kind":"person","pos":member.pos,"face":member.face,"npc":true,"female":member.female,"team":member.team,"moving":member.moving})
		sprites.append({"kind":"guardian","pos":guardian_position()+Vector2(-14,36)})
	else:
		if not exploration_pocket.is_empty() and not game.pickups.has("riddle_"+str(stage+1)):
			var at:Vector2=exploration_pocket.item
			if visible_area.has_point(at):
				# No luminous marker; rendered behind the y-sorted foliage.
				Trail.item(self,"note" if stage<=4 else "chest_closed",at,38,true)
		var points:=puzzle_positions()
		for i in range(points.size()): sprites.append({"kind":"rune","pos":points[i],"index":i})
		if stage==2 and game.puzzle_round<2: sprites.append({"kind":"water_station","pos":game.learning_position()})
		if game.puzzle_round==2 and stage==1: sprites.append({"kind":"third","pos":third_position()})
		if stage==2 and game.puzzle_round==2: append_learning(sprites,game.learning_position(),"E08" if game.mirror_done else "E02")
		if stage>=3 and game.puzzle_round<3: append_learning(sprites,game.learning_position(),str(LearningData.PHASES[stage][game.puzzle_round]))
		# As lembranças são objetos do mundo: não desaparecem ao trocar de desafio.
		if stage==4 and game.puzzle_round!=1: append_learning(sprites,v(region.learning_sites[1]),"E15",false)
		if stage==5 and game.puzzle_round>=1: sprites.append_array(GateArt.parts(v(region.learning_sites[1])+Vector2(155,25),65.0,false,game.puzzle_round>=2,hinges.progress("pressure",game.puzzle_round>=2,game.elapsed,game.reduced)))
		if stage==1 and game.farol_glow:
			for r in [65,45,25]: draw_circle(third_position(),r,Color(0.95,0.76,0.3,0.12))
			draw_circle(third_position(),9,Color("fff0b3"))
		if stage==4 and not game.guardian_solved:
			sprites.append({"kind":"guardian","pos":guardian_position()+Vector2(-14,36)})
			for i in range(5): sprites.append({"kind":"tree","pos":guardian_position()+Vector2(105+i*34,0)})
		for e in game.enemies:
			if (e.hp>0 or (game.elapsed-float(e.get("defeat_at",-999.0))<0.85)) and (not e.boss or game.boss_announced) and visible_area.grow(180 if e.kind=="dragon" else 0).has_point(e.pos): sprites.append({"kind":"enemy","pos":e.pos,"data":e})
		for ally in game.rescue:
			sprites.append({"kind":"person","pos":ally.pos,"color":ally.color,"face":ally.face,"npc":true,"skin":ally.skin,"hair":ally.hair,"style":ally.style,"female":ally.female,"team":ally.team,"moving":ally.get("moving",false)})
			if game.final_mode==1 and ally.attack_fx>0.0:
				var ap: Vector2=ally.pos
				var face: Vector2=ally.face
				draw_arc(ap+face*12.0,26.0,face.angle()-0.9,face.angle()+0.9,16,Color(1.0,0.90,0.72,float(ally.attack_fx)/0.22),3.0,true)
	sprites.append({"kind":"person","pos":game.companion_pos,"color":game.team_color.darkened(0.35),"face":game.facing,"npc":true,"skin":3,"hair":1,"style":4 if not game.female else 2,"female":not game.female,"companion":true})
	sprites.append({"kind":"person","pos":game.player_pos,"color":game.team_color,"face":game.facing,"npc":false,"skin":game.skin_index,"hair":game.hair_color,"style":game.hair_style,"female":game.female})
	sprites.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return ground_contact(a)<ground_contact(b))
	for s in sprites:
		match s.kind:
			"tree": tree_sprite(s.pos)
			"person":
				if not s.npc:
					if game.team==0 and not game.female and game.illustrated_avatar:
						art.hero(self,game,s.pos,s.face)
					else:
						art.actor(self,game,s.pos,s.face,game.avatar.id(game),game.moving,false)
				elif s.get("companion",false):
					art.actor(self,game,s.pos,game.eli_direction if game.ally_cd>2.28 else game.party.eli.get("face",game.facing),["sheeps","bears","eagles","tigers"][game.team]+("_f" if s.female else ""),game.party.eli.get("moving",false) and game.state=="play" and not game.paused,true,game.ally_cd>2.28)
				else:
					var identity:String=["sheeps","bears","eagles","tigers"][int(s.team)]+("_f" if s.female else "")
					art.actor(self,game,s.pos,s.face,identity,s.moving and game.state=="play" and not game.paused,true)
			"gate_part": GateArt.paint(self,s)
			"texture": draw_texture_rect(s.tex,s.bounds,false)
			"pillar": draw_pillar(s.pos)
			"rune": rune(s.pos,s.index,game.lit_runes.has(s.index))
			"third": third_marker(s.pos)
			"water_station": draw_water_station(s.pos)
			"learning":
				if s.title: learning_marker(s.pos,s.id)
				else: FIELD_ART.paint(self,game,s.pos,s.id)
			"field_object": FIELD_ART.paint_object(self,game,s)
			"tutorial": draw_tutorial()
			"tutorial_rune": draw_tutorial_rune(s.index)
			"fence": draw_fence(s.pos)
			"reference": draw_reference(s.item)
			"sign": draw_texture_rect(art.texture("structure_sign"),Rect2(s.pos-Vector2(31,56),Vector2(62,62)),false)
			"rock": draw_texture_rect(s.tex,Rect2(s.pos-Vector2(40,48),Vector2(80,80)),false)
			"guardian": guardian(s.pos)
			"enemy": monster(s.data)
	for entry in labels:
		var width:=ThemeDB.fallback_font.get_string_size(entry[1],HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
		var origin:Vector2=entry[0]-Vector2(width/2,62)
		draw_rect(Rect2(origin-Vector2(6,17),Vector2(width+12,23)),Color("241d19"))
		draw_string(ThemeDB.fallback_font,origin,entry[1],HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("ffedc7"))
func draw_effect_layer(stage:int,visible_area:Rect2,center:Vector2)->void:
	Trail.collect(self)
	if game.paper_clock>0.0:
		var pos: Vector2=game.paper_pos+Vector2(0,0 if game.reduced else -sin(game.paper_clock*3.0)*4.0)
		Trail.item(self,"note",pos,36,true)
		draw_string(ThemeDB.fallback_font,pos+Vector2(-30,-16),game.paper_word,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("ffdda1"))
	if stage==5 and game.dragon_ashes>0.0:
		Dragon.draw_ashes(self,game.dragon_ashes_pos,3.0-game.dragon_ashes)
	for ball in game.balls:
		var bp: Vector2=ball.pos
		match str(ball.get("kind","rafinha")):
			"mafe":
				draw_set_transform(bp,game.elapsed*8)
				draw_rect(Rect2(-6,-10,12,20),Color("eee5d4"))
				draw_colored_polygon(PackedVector2Array([Vector2(0,-5),Vector2(4,0),Vector2(0,5),Vector2(-4,0)]),Color("ab4c62"))
				draw_set_transform(Vector2.ZERO)
			"arthur":
				for i in range(3): draw_arc(bp-ball.dir*i*9,12+i*3,ball.dir.angle()-1.0,ball.dir.angle()+1.0,18,Color("e8d9a7"),2)
			"tiaguinho":
				draw_circle(bp,9,Color("eee9d9"))
				for i in range(3): draw_arc(bp+Vector2.from_angle(i*TAU/3)*3,5,i*TAU/3,i*TAU/3+2,12,Color("4a7194"),2)
			_:
				draw_circle(bp,9,Color("f2e9d8"))
				draw_circle(bp,3,Color("33343b"))
				draw_arc(bp,7,0,TAU,6,Color("34343b"),1.5)
	if game.attack_pending>0:
		var a: float=game.attack_direction.angle()
		draw_arc(game.player_pos,39,a-0.9,a+0.9,12,Color(0.9,0.83,0.6,0.55),2)
	if game.attack_fx>0 and (game.graphics_quality==0 or game.reduced):
		var angle: float=game.attack_direction.angle()
		var alpha:=clampf(game.attack_fx/0.20,0,1)
		for i in range(3): draw_arc(game.player_pos,43+i*4,angle-1.2+i*0.09,angle+1.2,24,Color(0.95,0.78,0.42,alpha*(0.25+i*0.22)),3+i)
		for i in range(9):
			var p: Vector2=game.player_pos+Vector2.from_angle(angle-1.1+i*0.27)*(48+(1-alpha)*16)
			draw_circle(p,1.5,Color(1.0,0.92,0.65,alpha))
	if game.graphics_quality>0 and not game.reduced:
		if game.attack_fx>0:
			var aim:Vector2=game.attack_direction
			var age:=1-clampf(game.attack_fx/0.20,0,1)
			var fx:Texture2D=art.texture("fx_heavy_slash" if game.combat.step==3 else "fx_slash")
			if fx==null: fx=art.texture("fx_slash")
			if fx!=null:
				draw_set_transform(game.player_pos+aim*39,aim.angle())
				draw_texture_rect_region(fx,Rect2(-46,-46,92,92),Rect2(mini(5,int(age*6))*128,0,128,128),Color(1,1,1,0.82))
				draw_set_transform(Vector2.ZERO)
		if game.pickup_time>0 and game.pickup_icon in ["medicine","note"]:
			draw_animation("fx_heal",game.player_pos,75,1.0-game.pickup_time/0.42,0.52)
		if game.dash_time>0:
			draw_animation("fx_dust",game.player_pos-game.facing*22,65,1.0-game.dash_time/0.15,0.55)
		if stage>0 and not game.transition:
			for h in game.combat.hits:
				draw_animation("fx_impact",h.pos,54,1.0-h.time/0.7,0.9)
			if game.combat.burst>0:
				draw_animation("fx_shockwave",game.player_pos,240,1.0-game.combat.burst/0.65,0.55)
		if stage==5 and game.final_mode==2:
			draw_animation("fx_prayer",prayer_position(),180,fmod(game.elapsed,1.0),0.48)
	if stage>0 and not game.transition:
		for h in game.combat.hits:
			var t:float=h.time/0.7
			draw_string(ThemeDB.fallback_font,h.pos+Vector2(-9,-35-(1-t)*22),str(h.value),HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color(1,0.83,0.45,t))
		if game.combat.burst>0:
			var t:float=game.combat.burst/0.65
			draw_circle(game.player_pos,145,Color(1,0.85,0.43,0.12*t))
			draw_arc(game.player_pos,145*(1-t)+20,0,TAU,64,Color(1,0.9,0.5,t),4,true)
	if game.hint_timer>0: draw_arc(game.player_pos,30,0,TAU,32,Color(0.75,0.65,0.45,0.5),2)
	if not game.transition and game.boss_announced:
		pass
	else:
		for light in game.prayer_lights:
			var point: Vector2=light.pos
			if not visible_area.has_point(point): continue
			var float_pos: Vector2=point+Vector2(0,-8+sin(game.elapsed*2.0+point.x)*3.0)
			draw_circle(float_pos,23,Color(0.94,0.72,0.32,0.07))
			draw_circle(float_pos,13,Color(1.0,0.83,0.43,0.19))
			draw_circle(float_pos,7,Color(1.0,0.91,0.64,0.8))
			draw_circle(float_pos,3.5,Color("fff8e3"))
			for i in range(4):
				var t: float=fmod(game.elapsed*0.5+float(i)*0.25,1.0)
				var spark: Vector2=point+Vector2(sin(float(i)*2.2+game.elapsed)*9,-t*25)
				draw_circle(spark,1.6,Color(1.0,0.91,0.69,1.0-t))
	for burst in game.prayer_particles:
		var life: float=float(burst.time)/1.2
		var origin: Vector2=burst.pos
		for i in range(10):
			var offset:=Vector2.from_angle(float(i)*TAU/10.0)*(8.0+(1.0-life)*30.0)+Vector2(0,-(1.0-life)*18.0)
			draw_circle(origin+offset,2.0,Color(1.0,0.9,0.65,life))
	if game.graphics_quality>=2 and not game.reduced:
		for i in range(22):
			var pt:=center+Vector2(fposmod(i*149.0+game.elapsed*(4 if stage==4 else 2),1000.0)-500.0,fposmod(i*87.0-game.elapsed*(13 if stage==4 else 3),550.0)-275.0)
			draw_circle(pt,1.0+float(i%3)*0.3,Color(1,0.63,0.29,0.45) if stage==4 else Color(0.82,0.92,0.72,0.25))
	if debug: draw_debug(visible_area)

# Pos é a âncora lógica; a profundidade é a base desenhada, não o centro.
static func ground_contact(s:Dictionary)->float:
	if s.has("contact"): return float(s.contact)
	if s.has("bounds"): return s.bounds.end.y
	var offset:float=0.0
	match s.kind:
		"person": offset=13.0
		"tree": offset=18.0
		"rock": offset=32.0
		"guardian": offset=15.0
		"enemy": offset=12.0
		"sign": offset=6.0
		"rune","tutorial_rune","pillar","fence": offset=20.0
		"third": offset=25.0
		"water_station": offset=35.0
		"learning": offset=32.0 if s.id=="E14" else 55.0
		"field_object": offset=43.0 if s.id=="memory" else 30.0
		"reference": offset=17.0
	return s.pos.y+offset

func draw_animation(name:String,p:Vector2,s:float,age:float,alpha:float=1.0)->void:
	var tex:Texture2D=art.texture(name)
	if tex==null:return
	var frame:=clampi(int(age*6),0,5)
	draw_texture_rect_region(tex,Rect2(p-Vector2.ONE*s/2,Vector2.ONE*s),Rect2(frame*128,0,128,128),Color(1,1,1,alpha))

func draw_debug(area: Rect2) -> void:
	refresh_navigation()
	for y in range(maxi(0,floori(area.position.y/CELL)),mini(navigation.region.size.y,ceili(area.end.y/CELL))):
		for x in range(maxi(0,floori(area.position.x/CELL)),mini(navigation.region.size.x,ceili(area.end.x/CELL))):
			var id:=Vector2i(x,y)
			var c:=Color(0.9,0.22,0.22,0.18) if navigation.is_point_solid(id) else Color(0.25,0.85,0.55,0.15)
			draw_rect(Rect2(Vector2(id)*CELL,Vector2.ONE*CELL),c)
	for path in paths: draw_polyline(path,Color("7fefc0"),2)
	for e in game.enemies:
		if e.hp>0 and area.has_point(e.origin): draw_arc(e.origin,48,0,TAU,32,Color("f3b16d"),2)
	for p in puzzle_positions(): draw_arc(p,65,0,TAU,32,Color("f4e6a9"),2)

func draw_river(rect: Rect2, vertical: bool) -> void:
	draw_rect(rect,Color("142c3d"))
	if game.graphics_quality>0:
		var visible: Rect2=Rect2(game.camera.get_screen_center_position()-Vector2(640,420),Vector2(1280,840)).intersection(rect)
		if visible.has_area(): draw_texture_rect(HD_WATER,visible,true,Color(0.65,0.82,0.95,0.8))
	var t: float=0.0 if game.reduced else game.elapsed
	for i in range(40 if game.graphics_quality==0 else (100 if game.graphics_quality==1 else 160)):
		var x:=fposmod(float(i*113)+(0 if vertical else t*23),rect.size.x)
		var y:=fposmod(float(i*47)+(t*26 if vertical else 0),rect.size.y)
		var pos:=rect.position+Vector2(x,y)
		var end:=pos+Vector2(2, minf(22,rect.end.y-pos.y)) if vertical else pos+Vector2(minf(38,rect.end.x-pos.x),1)
		draw_line(pos,end,Color(0.36,0.63,0.69,0.15+0.12*sin(i+t)),2)
	if vertical:
		for x in [rect.position.x,rect.end.x-8]: draw_rect(Rect2(x,0,8,rect.size.y),Color("738184"))
	else:
		draw_rect(Rect2(0,rect.end.y-10,rect.size.x,10),Color("738184"))

func draw_reflection_pond() -> void:
	# Poça rasa cenográfica, independente do rio; não altera as colisões.
	var pond: Dictionary=region.reflection_pond
	var center:=v(pond.center)
	var radii:=v(pond.radii)
	var edge:=PackedVector2Array()
	var inner:=PackedVector2Array()
	for i in range(48):
		var angle:=float(i)*TAU/48.0
		var shape:=1.0+0.035*sin(angle*5.0)+0.025*cos(angle*3.0)
		var offset:=Vector2.from_angle(angle)*radii*shape
		edge.append(center+offset)
		inner.append(center+offset*0.92)
	draw_colored_polygon(edge,Color("536367"))
	draw_colored_polygon(inner,Color("142c3d"))
	var t: float=game.elapsed
	for i in range(7):
		var pos:=center+Vector2(-65+i*21,19+sin(t*1.8+i)*2)
		if absf(pos.x-center.x)>53: pos.y=center.y+12
		draw_line(pos,pos+Vector2(10,0),Color(0.36,0.63,0.69,0.30),1.5)
	if game.graphics_quality>=2 and not game.reduced:
		draw_animation("fx_ripple",center,82,fmod(game.elapsed*0.55,1.0),0.24)
	if game.puzzle_round not in [0,1,2]: return
	var points: Array=[]
	for at in pond.symbols: points.append(v(at))
	for i in range(points.size()):
		var reflection: Vector2=points[i]+Vector2(0,sin(t*2+i)*2)
		draw_circle(reflection,21,Color(0.56,0.72,0.8,0.12))
		var ink:=Color(0.65,0.84,0.88,0.64)
		match 2-i:
			0: draw_colored_polygon(PackedVector2Array([reflection+Vector2(-7,-8),reflection+Vector2(8,-8),reflection+Vector2(8,2),reflection+Vector2(0,13),reflection+Vector2(-8,2)]),ink)
			1:
				draw_arc(reflection,10,0,TAU,24,ink,2)
				draw_circle(reflection,3,ink)
			2:
				for a in range(4):
					var v:=Vector2.from_angle(a*PI/4.0)*11
					draw_line(reflection-v,reflection+v,ink,2)

func draw_bridge(water: Rect2, locked_bridge: bool) -> void:
	var y: float=region.bridge_y
	var x0:=water.position.x-28
	var length:=water.size.x+56
	var bridge_art:Texture2D=art.texture("bridge_deck")
	if bridge_art!=null:
		# Recortar a parte central sem deformar as tábuas. Pés em y+13.
		var src:=Rect2((bridge_art.get_width()-length)/2,0,length,108)
		draw_texture_rect_region(bridge_art,Rect2(x0,y-41,length,108),src)
	if locked_bridge and absf(water.position.x-gate_position().x)>60:
		GateArt.swing(self,Vector2(water.position.x,y-45),90,true,hinges.progress("main",game.gate_open,game.elapsed,game.reduced))

func draw_fence(p:Vector2)->void:
	illustrated("rc3_fence",p+Vector2(18,19),22.8)

func draw_garden() -> void:
	draw_circle(Vector2(1510,515),166,Color(0.29,0.26,0.31,0.12))
	draw_arc(Vector2(1510,515),160,0,TAU,64,Color("756b75"),2)
	for i in range(30):
		var pos:=Vector2(1320+(i*73)%380,365+(i*97)%325)
		if pos.distance_to(Vector2(1510,515))>105: draw_circle(pos,8+int(i)%6,Color("3c4a42"))
	if game.final_mode==2:
		draw_circle(Vector2(1510,540),90,Color(0.85,0.68,0.36,0.17))
		draw_arc(Vector2(1510,540),86,0,TAU,64,Color("d9bd80"),3)
		draw_arc(Vector2(1510,540),90,-PI/2,-PI/2+TAU*game.prayer_progress/5.0,64,Color("f9e5b5"),5)

func tree_sprite(p: Vector2) -> void:
	p = p.floor()
	draw_ellipse_shadow(p+Vector2(0,18), 29, 11)
	var alpha:=0.45 if p.distance_to(game.player_pos)<76 and p.y>game.player_pos.y else 1.0
	var tint:=Color(1,1,1,alpha)
	var names: Array=[["prop_oak_general","prop_pine_general"],["pine","oak"],["prop_pine_general","prop_oak_general"],["prop_copper_tree","prop_oak_general"],["prop_burnt_tree","prop_copper_tree"],["prop_garden_tree","prop_oak_general"]][game.stage]
	var chosen:String=names[abs(int(p.x*0.13+p.y*0.17))%2]
	var tex:Texture2D=art.texture(chosen)
	if tex==null: tex=HD_TREE_RED if game.stage==4 else HD_TREE
	draw_texture_rect(tex,Rect2(p+Vector2(-66,-106),Vector2(132,132)),false,tint)

func draw_ellipse_shadow(p: Vector2, w: float, h: float) -> void:
	draw_set_transform(p, 0, Vector2(w,h))
	draw_circle(Vector2.ZERO, 1, Color(0.03,0.04,0.07,0.53))
	draw_set_transform(Vector2.ZERO)

func guardian(p: Vector2) -> void:
	draw_ellipse_shadow(p+Vector2(0,15),21,7)
	art.facing.npc(self,"guardian",p+Vector2(0,15),game.player_pos+Vector2(0,13),84)

func illustrated(name:String,base:Vector2,height:float)->void:
	var tex:=art.texture(name)
	if tex!=null: draw_texture_rect(tex,GateArt.bounds(tex,base,height),false)

func draw_pillar(at:Vector2)->void:
	illustrated("rc3_pillar",at+Vector2(0,20),77)

func draw_water_station(at:Vector2)->void:
	for k in range(10,0,-1): draw_circle(at,16*k,Color(1,0.73,0.28,0.065))
	for side in [-1,1]:
		for j in range(5):
			var pt:Vector2=at+Vector2(side*(128+j*7),j*28-98)
			draw_texture_rect(HD_ROCK,Rect2(pt,Vector2(52,48)),false,Color("949bca"))
	draw_texture_rect(preload("res://assets/moon/stone.png"),Rect2(at-Vector2(90,145),Vector2(180,180)),false)
	draw_string(ThemeDB.fallback_font,at+Vector2(-82,54),"PONTE SUBMERSA" if game.puzzle_round==0 else "CÓDIGO DAS ÁGUAS",HORIZONTAL_ALIGNMENT_CENTER,180,14,Color("ffe4a6"))

func append_learning(sprites:Array[Dictionary],p:Vector2,id:String,title:bool=true)->void:
	sprites.append({"kind":"learning","pos":p,"id":id,"title":title})
	sprites.append_array(FIELD_ART.objects(game,p,id))

func third_marker(p: Vector2) -> void:
	draw_circle(p,42,Color(0.75,0.55,0.26,0.16))
	draw_arc(p,34,0,TAU,36,Color("c2a775"),2)
	illustrated("rc3_rune",p+Vector2(0,25),64)
	draw_string(ThemeDB.fallback_font,p+Vector2(-7,7),"?",HORIZONTAL_ALIGNMENT_LEFT,-1,25,Color("e6cd96"))
	draw_string(ThemeDB.fallback_font,p+Vector2(-38,44),"DESAFIO III",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("dfcdb3"))

func rune(p: Vector2, index: int, lit: bool) -> void:
	var c:=Color("e4c185") if lit else Color("b9afc9")
	var data: Dictionary=Puzzles.sequence(game.stage,game.puzzle_round)
	var word: String=data.names[index]
	if lit: draw_circle(p,30,Color(0.9,0.65,0.3,0.16))
	illustrated("rc3_rune",p+Vector2(0,20),54)
	draw_circle(p,14,Color(0.10,0.10,0.15,0.78))
	glyph(p,word,c)
	var width: float=ThemeDB.fallback_font.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x
	draw_rect(Rect2(p+Vector2(-width/2-4,25),Vector2(width+8,21)),Color(0.04,0.04,0.07,0.85))
	draw_string(ThemeDB.fallback_font,p+Vector2(-width/2,41),word,HORIZONTAL_ALIGNMENT_LEFT,-1,15,c)

func monster(e: Dictionary) -> void:
	if e.kind=="dragon":
		Dragon.draw_attack(self,e)
		if game.graphics_quality>0 and not game.reduced and e.attack_kind=="breath" and e.impact>0:
			var v:Vector2=e.get("attack_dir",e.face)
			draw_animation("fx_emerald",e.pos+v*108,118,1-clampf(float(e.impact)/0.26,0,1),0.8)
		if not art.beast(self,game,e,5):
			Dragon.draw_body(self,e,0.0 if game.reduced else game.elapsed,game.final_mode==2,game.prayer_progress,game.dragon_reveal)
		return
	if e.boss:
		Predators.draw_attack(self,e)
		if game.graphics_quality>0 and not game.reduced and e.impact>0:
			var name_fx:String="fx_gust" if e.attack_kind=="gust" else ("fx_shockwave" if e.attack_kind in ["slam","howl"] else "fx_impact")
			draw_animation(name_fx,e.target if e.attack_kind in ["gust","dive","pounce"] else e.pos,130,1-clampf(float(e.impact)/0.25,0,1),0.75)
		if not art.beast(self,game,e,int(e.get("species",game.stage))): Predators.draw_body(self,e,game.stage,0.0 if game.reduced else game.elapsed)
		return
	var p: Vector2 = e.pos.floor()
	if e.windup>0:
		var target: Vector2=e.target
		var warning:=Color(0.93,0.39,0.27,0.75)
		if e.attack_kind=="ranged":
			draw_circle(target,44,Color(0.85,0.24,0.18,0.18))
			draw_arc(target,44,0,TAU,32,warning,3)
		elif e.attack_kind=="charge":
			var endpoint:=p+p.direction_to(target)*122.4
			draw_line(p,endpoint,Color(0.9,0.3,0.2,0.25),42)
			draw_line(p,endpoint,warning,3)
		else: draw_arc(p,100 if e.attack_kind=="sweep" else 52,0,TAU,32,warning,3)
	if game.graphics_quality>0 and not game.reduced and e.attack_kind=="ranged" and e.recover>0.3:
		draw_animation("fx_projectile",p.lerp(e.target,clampf(1.0-e.recover/0.55,0,1)),54,clampf(1.0-e.recover/0.55,0,1),0.8)
	if art.beast(self,game,e,int(e.get("species",game.stage))):
		if e.hp<=0 and not game.reduced:
			draw_animation("fx_dissolve",e.pos,84,(game.elapsed-float(e.get("defeat_at",game.elapsed)))/0.85,0.80)
		return
	if e.hp>0: Predators.draw_body(self,e,int(e.get("species",game.stage)),0.0 if game.reduced else game.elapsed)

func make_transition() -> Dictionary:
	var data: Array=JSON.parse_string(FileAccess.get_file_as_string("res://maps/transitions.json"))
	return data[game.transition_next-2]

func draw_reference(item: Dictionary) -> void:
	var p: Vector2=item.pos
	var gold:=Color("d5ba79")
	var stone:=Color("929087")
	match str(item.ref_id):
		"lamp":
			for r in [62,45,29]: draw_circle(p+Vector2(0,-65),r,Color(0.95,0.74,0.33,0.09))
			illustrated("rc3_lamp",p+Vector2(0,6),96)
		"wardrobe": illustrated("rc3_wardrobe",p+Vector2(0,2),86)
		"lion": illustrated("rc3_lion",p+Vector2(0,17),82)
		"table": illustrated("rc3_table",p+Vector2(0,9),64)
		"beard","bird","delight","bible","battery","battery_extra","inscription":
			var id:String={"battery_extra":"battery","inscription":"note"}.get(item.ref_id,item.ref_id)
			Trail.item(self,id,p,48)
		_: 
			draw_rect(Rect2(p-Vector2(18,24),Vector2(36,48)),stone.darkened(0.3))
			draw_string(ThemeDB.fallback_font,p+Vector2(-6,6),"?",HORIZONTAL_ALIGNMENT_LEFT,-1,22,gold)
	if not item.taken:
		draw_arc(p,23,0,TAU,30,Color(0.85,0.75,0.42,0.55),1.5)
	if game.player_pos.distance_to(p)<110:
		draw_string(ThemeDB.fallback_font,p+Vector2(-32,28),game.reference_display(item),HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("eee3bb"))


func glyph(p: Vector2, word: String, c: Color) -> void:
	match word:
		"Chama": draw_colored_polygon(PackedVector2Array([p+Vector2(-7,8),p+Vector2(-9,-3),p+Vector2(1,-14),p+Vector2(8,-3),p+Vector2(6,8)]),c)
		"Olho":
			draw_arc(p,9,0,TAU,20,c,2)
			draw_circle(p,3,c)
		"Estrela":
			for a in range(4):
				var ray:=Vector2.from_angle(a*PI/4.0)*9
				draw_line(p-ray,p+ray,c,2)
		"Lua":
			draw_circle(p,10,c)
			draw_circle(p+Vector2(5,-4),9,Color("363443"))
		"Sino":
			draw_arc(p+Vector2(0,1),8,PI,TAU,20,c,3)
			draw_line(p+Vector2(-10,5),p+Vector2(10,5),c,3)
			draw_circle(p+Vector2(0,9),2,c)
		"Âncora":
			draw_circle(p+Vector2(0,-9),3,c,false,2)
			draw_line(p+Vector2(0,-5),p+Vector2(0,9),c,2)
			draw_arc(p,10,0,PI,20,c,2)
		"Coroa": draw_colored_polygon(PackedVector2Array([p+Vector2(-11,-8),p+Vector2(-4,0),p+Vector2(0,-10),p+Vector2(5,0),p+Vector2(11,-8),p+Vector2(8,8),p+Vector2(-8,8)]),c)
		"Moeda":
			draw_circle(p,10,c,false,2)
			draw_circle(p,6,c,false,1)
		"Madeira":
			draw_rect(Rect2(p-Vector2(10,7),Vector2(20,14)),c,false,2)
			draw_line(p+Vector2(-8,0),p+Vector2(8,0),c,2)
		"Corda":
			for i in range(3): draw_arc(p,3+i*3,0,TAU,24,c,1.5)
		"Prego":
			draw_line(p+Vector2(0,-8),p+Vector2(0,10),c,3)
			draw_line(p+Vector2(-5,-8),p+Vector2(5,-8),c,3)
		"Sheeps","Bears","Eagles","Tigers":
			var idx: int=["Sheeps","Bears","Eagles","Tigers"].find(word)
			var ink: Color=[Color("9d65d1"),Color("345b96"),Color("b7454b"),Color("e17a39")][idx]
			draw_circle(p,12,ink)
			if idx==0:
				for offset in [Vector2(-4,-3),Vector2(4,-3),Vector2(0,3)]: draw_circle(p+offset,5,c)
			elif idx==2:
				draw_colored_polygon(PackedVector2Array([p+Vector2(-10,-6),p,p+Vector2(10,-6),p+Vector2(0,9)]),c)
			else:
				draw_circle(p+Vector2(-6,-6),4,c)
				draw_circle(p+Vector2(6,-6),4,c)
				draw_circle(p,7,c)
				if idx==3:
					for x in [-4,0,4]: draw_line(p+Vector2(x,-5),p+Vector2(x,1),ink,2)
		"Fé":
			draw_line(p+Vector2(0,-10),p+Vector2(0,10),c,3)
			draw_line(p+Vector2(-7,-3),p+Vector2(7,-3),c,3)
		"Esperança":
			draw_arc(p,9,PI,TAU,20,c,2)
			draw_line(p+Vector2(-12,2),p+Vector2(12,2),c,2)
		"Amor":
			draw_circle(p+Vector2(-5,-3),6,c)
			draw_circle(p+Vector2(5,-3),6,c)
			draw_colored_polygon(PackedVector2Array([p+Vector2(-10,0),p+Vector2(10,0),p+Vector2(0,10)]),c)
		"União":
			for i in range(4): draw_circle(p+Vector2.from_angle(i*PI/2)*5,6,c,false,2)
		_: draw_string(ThemeDB.fallback_font,p+Vector2(-7,6),word.substr(0,1),HORIZONTAL_ALIGNMENT_LEFT,-1,20,c)


func learning_marker(p: Vector2, id: String) -> void:
	FIELD_ART.paint(self,game,p,id)
	var title: String=LearningData.TITLES[id]
	var width:=ThemeDB.fallback_font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x
	draw_rect(Rect2(p+Vector2(-width/2-5,65),Vector2(width+10,23)),Color("241b31"))
	draw_string(ThemeDB.fallback_font,p+Vector2(-width/2,82),title,HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("f6d9a7"))

func draw_tutorial() -> void:
	var step: int=game.tutorial_step
	if step>=Tutorial.DONE: return
	if step==7: return
	var p: Vector2=guardian_position() if step==8 else Tutorial.TARGETS[step]
	if step==3: return # mochila pode ser aberta em qualquer ponto
	tutorial_beacon(p)
	match step:
		1:
			draw_texture_rect(HD_ROCK,Rect2(p-Vector2(28,38),Vector2(56,56)),false)
			draw_line(p+Vector2(-12,-9),p+Vector2(12,-9),Color("f7dca1"),3)
		2: Trail.item(self,"battery",p,48)
		4:
			draw_rect(Rect2(p-Vector2(23,22),Vector2(46,38)),Color("514d55"))
			if game.lantern_on: draw_string(ThemeDB.fallback_font,p+Vector2(-14,5),"LUZ",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("ffdfa1"))
		6:
			draw_line(p+Vector2(0,16),p+Vector2(0,-31),Color("8f6a47"),7)
			draw_circle(p-Vector2(0,13),22,Color("ad784d"))
			draw_arc(p-Vector2(0,13),13,0,TAU,24,Color("f1d29a"),3)
			draw_circle(p-Vector2(0,13),5,Color("73434d"))

func draw_tutorial_rune(i:int)->void:
	var at: Vector2=Tutorial.RUNES[i]
	draw_circle(at,25,Color(0.8,0.65,0.3,0.18))
	illustrated("rc3_rune",at+Vector2(0,20),54)
	draw_string(ThemeDB.fallback_font,at+Vector2(-20,7),"Chama" if i==0 else "Estrela",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("ffe1a0") if i<game.tutorial_runes else Color("e1ded6"))
	if i==game.tutorial_runes: tutorial_beacon(at)

func tutorial_beacon(p: Vector2) -> void:
	var pulse: float=0.0 if game.reduced else sin(game.elapsed*4.0)*3.0
	draw_circle(p,31,Color(0.94,0.72,0.33,0.16))
	draw_arc(p,32+pulse,0,TAU,40,Color("edc67a"),2,true)
	draw_colored_polygon(PackedVector2Array([p+Vector2(0,-47-pulse),p+Vector2(-7,-59-pulse),p+Vector2(7,-59-pulse)]),Color("f4d49c"))

func refresh_terrain() -> void:
	var key: String = "transition_%d" % game.transition_next if game.transition else "region_%d" % game.stage
	if not game.transition and game.stage == 4 and game.guardian_solved:
		key += "_revealed"
	if terrain_key == key and terrain_texture != null: return
	terrain_key = key
	terrain_texture = load("res://assets/terrain/%s.png" % key) as Texture2D

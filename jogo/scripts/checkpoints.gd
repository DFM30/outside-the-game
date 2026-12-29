extends RefCounted

# ConfigFile mantém tipos nativos, incluindo Vector2 e arrays de combate.
const FIELDS = [
	"player_pos","companion_pos","facing","hp","lantern_on","tutorial_step","tutorial_runes",
	"puzzle_round","lit_runes","third_solved","gate_open","mirror_done","field_pages",
	"field_memory_phase","field_memory_seen","field_memory_reviewed","field_block","field_remedy",
	"guardian_solved","predator_defeated","boss_announced","final_mode","final_clock","rescue",
	"prayer_progress","enemies","final_minion_index","manjar_paid","spawn_clock","dragon_reveal",
	"final_cell_released","puzzle_mask","farol_glow","trail_seen","block_history","clue_levels","water_code","water_attempts","has_book","visited_beacons"
]
static func store_fields(g,c:ConfigFile) -> void:
	c.set_value("state","format",1)
	c.set_value("state","terrain",26)
	for key in FIELDS: c.set_value("state",key,g.get(key))
	if g.combat.active(g): c.set_value("state","pilot_charge",g.combat.charge)

static func restore(g,c:ConfigFile) -> void:
	for key in FIELDS:
		if not c.has_section_key("state",key): continue
		var value=c.get_value("state",key)
		if typeof(value)!=typeof(g.get(key)): continue
		if value is Array: g.get(key).assign(value)
		else: g.set(key,value)
	if g.combat.active(g): g.combat.charge=clampf(float(c.get_value("state","pilot_charge",0.0)),0,100)
	if g.stage>0: g.has_book=true
	if g.stage==2: g.lit_runes.clear()
	if not c.has_section_key("state","terrain") and g.stage>0 and not g.transition:
		var limit:float=[0,11000,10000,11500,13300,9100][g.stage]
		g.trail_seen.clear()
		g.player_pos.x-=minf(limit,g.player_pos.x)*0.15
		g.companion_pos.x-=minf(limit,g.companion_pos.x)*0.15
		for actor in g.enemies+g.rescue:
			for key in ["pos","origin","target","attack_origin"]:
				if actor.has(key): actor[key].x-=minf(limit,actor[key].x)*0.15
	g.world.refresh_terrain()
	g.world.nav_signature=""
	if not g.world.walkable(g.player_pos): g.player_pos=g.world.start_position()
	g.camera.position=g.player_pos
	g.camera.reset_smoothing()
	g.invulnerable=1.5
	g.update_hud()

static func commit(c:ConfigFile,path:String) -> int:
	var tmp=path+".tmp"
	var err=c.save(tmp)
	if err!=OK: return err
	var check=ConfigFile.new()
	if check.load(tmp)!=OK or not check.has_section("journey"): return ERR_FILE_CORRUPT
	var dir=DirAccess.open(path.get_base_dir())
	if dir==null: return ERR_CANT_OPEN
	var old=ConfigFile.new()
	if FileAccess.file_exists(path) and old.load(path)==OK and old.has_section("journey"):
		err=dir.copy(path,path+".bak")
		if err!=OK: return err
	return dir.rename(tmp,path)

# ConfigFile mantém Vector2 e chaves tipadas. A cópia JSON registra os campos
# da jornada e a representação nativa necessária para recuperar o estado.
static func mirror_json(c:ConfigFile,path:String)->int:
	var f:=FileAccess.open(path+".json.tmp",FileAccess.WRITE)
	if f==null: return FileAccess.get_open_error()
	var appearance:Dictionary={}
	for key in ["name","team","female","skin","hair_color","hair_style","stage"]:
		appearance[key]=c.get_value("journey",key,null)
	f.store_string(JSON.stringify({"schema":1,"journey":appearance,"config":c.encode_to_text()}))
	f.flush()
	var status:=f.get_error()
	f.close()
	if status!=OK: return status
	return DirAccess.rename_absolute(path+".json.tmp",path+".json")

static func recover_json(c:ConfigFile,path:String)->bool:
	if not FileAccess.file_exists(path+".json"): return false
	var doc=JSON.parse_string(FileAccess.get_file_as_string(path+".json"))
	if not doc is Dictionary or doc.get("schema")!=1 or not doc.get("config") is String: return false
	return c.parse(doc.config)==OK and c.has_section_key("journey","stage")

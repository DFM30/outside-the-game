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
	if not g.world.walkable(g.player_pos):
		if g.stage==4 and not g.transition and g.gate_open and g.player_pos.x>=g.world.guardian_position().x:
			g.player_pos=g.world.guardian_position()
			g.companion_pos=g.player_pos-Vector2(42,0)
			g.party.reset(g)
		else: g.player_pos=g.world.start_position()
	g.camera.position=g.player_pos
	g.camera.reset_smoothing()
	g.invulnerable=1.5
	g.update_hud()

static func commit(c:ConfigFile,path:String) -> int:
	var tmp=path+".tmp"
	var err=c.save(tmp)
	if err!=OK: return err
	var check=ConfigFile.new()
	if check.load(tmp)!=OK or not valid(check): return ERR_FILE_CORRUPT
	var dir=DirAccess.open(path.get_base_dir())
	if dir==null: return ERR_CANT_OPEN
	var old=ConfigFile.new()
	if FileAccess.file_exists(path) and old.load(path)==OK and valid(old):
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
		appearance[key]=c.get_value("journey",key) if c.has_section_key("journey",key) else null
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
	return c.parse(doc.config)==OK and valid(c)

# A syntactically valid but incomplete file must not replace a recoverable journey.
static func valid(c:ConfigFile)->bool:
	if not c.has_section_key("journey","stage"): return false
	var stage:Variant=c.get_value("journey","stage")
	return stage is int and stage>=0 and stage<=5

static func read(source:String)->ConfigFile:
	var cfg:=ConfigFile.new()
	if cfg.load(source)==OK and valid(cfg): return cfg
	cfg=ConfigFile.new()
	if recover_json(cfg,source): return cfg
	cfg=ConfigFile.new()
	if cfg.load(source+".bak")==OK and valid(cfg): return cfg
	return null

static func write(g)->void:
	if g.organizer_mode or g.restoring_checkpoint: return
	var cfg := ConfigFile.new()
	cfg.set_value("journey","name",g.player_name)
	cfg.set_value("journey","journey_id",g.journey_id)
	cfg.set_value("journey","team",g.team)
	cfg.set_value("journey","stage",g.stage)
	cfg.set_value("journey","female",g.female)
	cfg.set_value("journey","original_art",g.illustrated_avatar)
	cfg.set_value("journey","skin",g.skin_index)
	cfg.set_value("journey","hair_style",g.hair_style)
	cfg.set_value("journey","hair_color",g.hair_color)
	cfg.set_value("journey","intercession_used",g.intercession_used)
	cfg.set_value("journey","battery",g.battery)
	cfg.set_value("journey","inventory",g.inventory)
	cfg.set_value("journey","bible_used",g.bible_used)
	cfg.set_value("journey","discoveries",g.discoveries)
	cfg.set_value("journey","pickups",g.pickups)
	cfg.set_value("journey","completed",g.completed)
	cfg.set_value("journey","learning_words",g.learning_words)
	cfg.set_value("journey","final_cell_pending",g.final_cell_pending or g.final_cell_released)
	cfg.set_value("journey","manjar_eaten",g.manjar_eaten)
	cfg.set_value("journey","manjar_debt",g.manjar_debt)
	cfg.set_value("journey","manjar_paid",g.manjar_paid)
	cfg.set_value("journey","defeated",g.defeated_count)
	cfg.set_value("journey","seconds",g.journey_seconds)
	cfg.set_value("journey","transition_next",g.transition_next if g.transition else 0)
	cfg.set_value("journey","transition_hp",g.hp if g.transition else g.MAX_HP)
	cfg.set_value("journey","transition_pos",g.player_pos if g.transition else Vector2.ZERO)
	cfg.set_value("journey","prayer_seed",g.prayer_seed)
	cfg.set_value("journey","prayer_collected",g.prayer_collected)
	if g.state in ["defeat","scripted_loss","intercession","bible_life"] or g.hp<=0: return
	if g.predator_defeated and g.stage in [1,2,3] and not g.transition:
		cfg.set_value("journey","transition_next",g.stage+1)
		cfg.set_value("journey","transition_hp",g.hp)
	else: store_fields(g,cfg)
	var err := commit(cfg,g.save_path)
	if err==OK and mirror_json(cfg,g.save_path)!=OK: push_warning("Falha ao gravar a cópia JSON da jornada.")
	if g.boss_checkpoint_pending and err==OK:
		var boss_err:int=commit(cfg,g.save_path+".boss")
		if boss_err!=OK: push_warning("Checkpoint da arena não foi gravado.")
	if err != OK:
		g.show_notice("Falha ao salvar. Verifique o espaço disponível.",5)
		push_warning("Não foi possível gravar o checkpoint: %s" % err)

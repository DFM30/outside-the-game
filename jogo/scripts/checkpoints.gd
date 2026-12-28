extends RefCounted

# ConfigFile mantém tipos nativos, incluindo Vector2 e arrays de combate.
const FIELDS = [
	"player_pos","companion_pos","facing","hp","lantern_on","tutorial_step","tutorial_runes",
	"puzzle_round","lit_runes","third_solved","gate_open","mirror_done","field_pages",
	"field_memory_phase","field_memory_seen","field_memory_reviewed","field_block","field_remedy",
	"guardian_solved","predator_defeated","boss_announced","final_mode","final_clock","rescue",
	"prayer_progress","enemies","final_minion_index","manjar_paid","spawn_clock","dragon_reveal",
	"final_cell_released","puzzle_mask","farol_glow","trail_seen","block_history","clue_levels"
]
static func store_fields(g,c:ConfigFile) -> void:
	c.set_value("state","format",1)
	for key in FIELDS: c.set_value("state",key,g.get(key))

static func restore(g,c:ConfigFile) -> void:
	for key in FIELDS:
		if not c.has_section_key("state",key): continue
		var value=c.get_value("state",key)
		if typeof(value)!=typeof(g.get(key)): continue
		if value is Array: g.get(key).assign(value)
		else: g.set(key,value)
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

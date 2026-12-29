extends Node2D
## Outside: O Enigma — controlador da jornada v0.5.0.
## A lógica, dados de equipe, renderização, iluminação e toque são separados.
const CombatV3=preload("res://scripts/combat_v3.gd")
var combat=CombatV3.new()
const Predators = preload("res://scripts/predators.gd")
const Dragon = preload("res://scripts/dragon.gd")
const Teams = preload("res://scripts/teams.gd")
const IntercessionLights = preload("res://scripts/intercession_lights.gd")
const References = preload("res://scripts/references.gd")
const GestureBoard = preload("res://scripts/gesture_board.gd")
const WorldScript = preload("res://scripts/world.gd")
const TouchScript = preload("res://scripts/touch.gd")
const NightShader = preload("res://scripts/night.gdshader")
const LEGACY := "user://outside_beta214_checkpoint.cfg"
const SAVE_PATH := "user://outside_trail_1.cfg"
const Checkpoints=preload("res://scripts/checkpoints.gd")
const Trail=preload("res://scripts/trail.gd")
var dawn_light:=0.0
var reduced:=false
var strong_contrast:=false
var avatar=preload("res://scripts/hero_look.gd").new()
var illustrated_avatar:=true
var minimap_enabled:=true
var minimap:Button
var visited_beacons:Dictionary={}
var journey_id:String=""
var boss_checkpoint_pending:=false
var optional_riddle_index:=-1
var world_lights:Array[PointLight2D]=[]
const Exploration=preload("res://scripts/exploration_v3.gd")
const Catalog=preload("res://scripts/art_catalog.gd")
var party=preload("res://scripts/party_follow.gd").new()
var effects_volume:=-11.0
var nature_volume:=-15.0
const PREFS=["effects_volume","nature_volume","music_volume","graphics_quality","sound_enabled","reduced","strong_contrast","slot","illustrated_avatar","minimap_enabled"]
var pickup_time:=0.0
var pickup_pos:=Vector2.ZERO
var pickup_icon:="note"
var prefs_path:="user://outside_preferences.cfg"
var water_code:=""
var water_attempts:Array[String]=[]
var has_book:=false
var slot:=1
var trail_seen:Dictionary={}
var clue_levels:Dictionary={}
var block_history:Array[Vector2i]=[]
const MINION_DAMAGE := 0.50
const MINION_SPEED := 0.85
const MINION_CAP := 7
const MINION_INITIAL := 4
const LearningData = preload("res://scripts/learning_data.gd")
const LearningPanel = preload("res://scripts/learning_panel.gd")
const Tutorial = preload("res://scripts/tutorial.gd")
var tutorial_step := 0
var tutorial_runes := 0
var learning_words: Dictionary = {}
var mirror_done := false
var field_pages: Array[int] = []
var field_block: Vector2i = Vector2i(0,0)
var field_remedy := false
var field_memory_phase := 0
var field_memory_seen: Array[int] = []
var field_memory_reviewed: Array[int] = []
var final_cell_pending := false
var final_cell_released := false
var paper_pos := Vector2.ZERO
var paper_word := ""
var paper_clock := 0.0
var graphics_quality := 2
var save_path := SAVE_PATH
const SPEED := 190.0
const Puzzles = preload("res://scripts/puzzles.gd")
const Cinema = preload("res://scripts/cinema.gd")
const StartupCredits = preload("res://scripts/startup_credits.gd")
const Narrative = preload("res://scripts/narrative.gd")
const MAX_HP := 100
const VIEW := Vector2(960,540)

var world
var camera: Camera2D
var ui: Control
var touch
var light_mat: ShaderMaterial
var ambient: AudioStreamPlayer
var sfx: AudioStreamPlayer
var player_pos := Vector2(295,480)
var companion_pos := Vector2(235,480)
var facing := Vector2.RIGHT
var moving := false
var player_name := "Viajante"
var team := 0
var team_color := Color("9d65d1")
var companion_name := "Eli"
var state := "startup"
var credits
var stage := 0
var gate_open := false
var puzzle_round := 0
var third_solved := false
var puzzle_mask := 0
var puzzle_status: Label
var cinema
var squad_cd := 0.0
var hp := MAX_HP
var lit_runes: Array[int] = []
var enemies: Array[Dictionary] = []
var final_minion_index := 0
var elapsed := 0.0
var attack_fx := 0.0
var attack_cd := 0.0
var dash_cd := 0.0
var dash_time := 0.0
var invulnerable := 0.0
var hint_timer := 0.0
var ally_cd := 0.0
var whisper_cd := 15.0
var guardian_spoken := false
var boss_announced := false
var predator_defeated := false
var dialogue: Array = []
var dialogue_index := 0
var dialogue_after := Callable()
var mobile := true
var keyboard_hint: Label
var paused := false
var name_input: LineEdit
var team_buttons: Array[Button] = []
var hud: Control
var hp_bar: ProgressBar
var info_label: Label
var objective_label: Label
var rune_clue_label:RichTextLabel
var rune_words:=RegEx.create_from_string("(?i)\\b(chama|olhar|olho|céu|sino|lua|estrela|fogo)\\b")
var prompt_label: Label
var notice_label: Label
var notice_time := 0.0
var reward_panel: Panel
var reward_title: Label
var reward_body: Label
var reward_time := 0.0
var reward_queue: Array[Dictionary] = []
var organizer_origin := "menu"
var organizer_pin: LineEdit
var organizer_status: Label
var dialogue_box: Panel
var speaker_label: Label
var speech_label: Label
var modal: Control
var menu_root: Control
var pause_button: Button
var sound_enabled := true
var bank: Dictionary = {}
var speech_pool: Array = []
var guardian_pool: Array = []
var guardian_label: Label
var guardian_input: LineEdit
var bubble_panel: Panel
var bubble_text: Label
var bubble_time := 0.0
var bubble_enemy: Dictionary = {}
var bubble_ally := false
var pending_humor := false
var joke_count := 0
var lantern_on := true
var guardian_solved := false
var final_mode := 0 # 0: first battle; 1: rescue; 2: prayer
var final_clock := 0.0
var dragon_reveal := 0.0
var dragon_ashes := 0.0
var dragon_ashes_pos := Vector2.ZERO
var dragon_prayer_clock := 0.0
var prayer_progress := 0.0
var rescue: Array[Dictionary] = []
var last_conditional := ""
var used_conditionals: Array[String] = []
var visited_puzzles: Array[int] = []
var phase_audio: Array[AudioStreamWAV] = []
var fullscreen := false
var last_speech: String = ""
var last_guardian: String = ""
var idle_clock := 0.0
var conditional_cd := 0.0
var had_enemy_near := false
const SKINS = ["f2d0b1","d9aa80","ba825a","985f42","75452f","4b2b23"]
const HAIRS = ["28232b","62432e","d6b16b","a94f32","b0acac"]
const THIRD_HINTS = ["","Observe a diagonal que leva o feixe para o alto.","A água inverte a altura, não a ordem lateral.","Três pesos pequenos podem resolver a balança.","A pergunta não é sobre uma direção geográfica. Lembre-se de João 14.","Observe quais interruptores alternam três luzes."]
var female := false
var skin_index := 1
var hair_style := 0
var hair_color := 0
var intercession_used := false
var battery := 100.0
var inventory: Array[String] = []
var transition := false
var transition_next := 0
var transition_items: Array = []
var spawn_clock := 90.0
var kick_cd := 0.0
var balls: Array[Dictionary] = []
var attack_pending := 0.0
var attack_direction := Vector2.RIGHT
var battery_label: Label
var menu_preview
var bible_used := false
var discoveries: Array[String] = []
var manjar_eaten := false
var manjar_debt := 0
var manjar_paid := false
var organizer_code := OS.get_environment("OUTSIDE_ORGANIZER_PIN")
var music: AudioStreamPlayer
var previous_music: AudioStreamPlayer
var fade_time := 1.0
var cue := -1
var music_volume := -10.0
var music_tracks: Array[AudioStreamOggVorbis] = []
var puzzle_art: Control
var defeated_count := 0
var journey_seconds := 0.0
var organizer_mode := false
var pickups: Array[String] = []
var save_clock := 15.0
var riddle_input: LineEdit
var riddle_status: Label
var riddle_data: Dictionary = {}
var completed := false
const REFERENCES = ["Poste de luz","Barba de bode","Guarda-roupa","Tordo dourado","Leão","Manjar Turco","Mesa de Pedra","Saudação de três dedos","Esperança"]
var prayer_lights: Array[Dictionary]=[]
var prayer_particles: Array[Dictionary]=[]
var prayer_collected: Array[String]=[]
var prayer_seed: int=1
var prayer_audio: AudioStreamPlayer
var ref_item: Dictionary={}
var ref_input: LineEdit
var ref_status: Label
var gesture_board
var restoring_checkpoint:=false
var credits_roll: Control
var final_credits_root: Control
var final_credits_time:=0.0
var final_credits_started:=false
var final_credits_done:=false
var farol_glow:=false
const Visuals = preload("res://scripts/beta_visuals.gd")

func _ready() -> void:
	mobile = OS.has_feature("mobile")
	Input.emulate_touch_from_mouse = false
	bank = Narrative.load_bank()
	world = WorldScript.new()
	world.game = self
	add_child(world)
	world.configure(true)
	camera = Camera2D.new()
	camera.position = Vector2(480,480)
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(world.size.x)
	camera.limit_bottom = int(world.size.y)
	add_child(camera)
	camera.make_current()
	setup_world_lights()
	var lighting := CanvasLayer.new()
	lighting.layer = 1
	add_child(lighting)
	var veil := ColorRect.new()
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lighting.add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	light_mat = ShaderMaterial.new()
	light_mat.shader = NightShader
	veil.material = light_mat
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	ui = Control.new()
	layer.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ambient = AudioStreamPlayer.new()
	add_child(ambient)
	var wind: AudioStreamWAV = preload("res://assets/audio/wind.wav").duplicate() as AudioStreamWAV
	wind.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wind.loop_begin = 0
	wind.loop_end = 22050*8
	ambient.stream = wind
	ambient.volume_db = -15
	for file in ["wind","wind","river","bridge","pulse","garden"]:
		var stream := load("res://assets/audio/"+file+".wav") as AudioStreamWAV
		if stream != null:
			stream = stream.duplicate() as AudioStreamWAV
			stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
			stream.loop_begin = 0
			stream.loop_end = int(stream.get_length()*stream.mix_rate)
		phase_audio.append(stream)
	sfx = AudioStreamPlayer.new()
	add_child(sfx)
	prayer_audio=AudioStreamPlayer.new()
	prayer_audio.stream=preload("res://assets/audio/intercession.wav")
	prayer_audio.volume_db=-11.0
	add_child(prayer_audio)
	music=AudioStreamPlayer.new()
	add_child(music)
	previous_music=AudioStreamPlayer.new()
	add_child(previous_music)
	for i in range(7):
		var track := load("res://assets/audio/score_%d.ogg" % i) as AudioStreamOggVorbis
		track.loop=true
		music_tracks.append(track)
	load_preferences()
	build_hud()
	show_startup_credits()

func show_startup_credits() -> void:
	state = "startup"
	hud.hide()
	ambient.stop()
	credits = StartupCredits.new()
	ui.add_child(credits)
	credits.finished.connect(finish_startup_credits)

func finish_startup_credits() -> void:
	if state != "startup": return
	credits.queue_free()
	if sound_enabled: ambient.play()
	show_menu()

func style(bg: Color, border: Color, radius: int = 6) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(1)
	s.set_corner_radius_all(radius)
	s.shadow_color=Color(0.02,0.01,0.05,0.35)
	s.shadow_size=3
	s.shadow_offset=Vector2(0,2)
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	return s

func label(parent: Node, text: String, pos: Vector2, size: Vector2, font_size: int = 18, color: Color = Color("e0d9d9")) -> Label:
	var l := Label.new()
	l.position = pos
	l.size = size
	l.text = text
	l.add_theme_font_size_override("font_size",font_size)
	l.add_theme_color_override("font_color",Color.WHITE if strong_contrast else color)
	if strong_contrast:
		l.add_theme_constant_override("outline_size",4)
		l.add_theme_color_override("font_outline_color",Color.BLACK)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

func button(parent: Node, text: String, pos: Vector2, size: Vector2, callback: Callable) -> Button:
	var b := Button.new()
	b.position = pos
	b.size = size
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size",17)
	b.add_theme_stylebox_override("normal",style(Color("2d263a"),Color("8b7255"),8))
	b.add_theme_stylebox_override("hover",style(Color("40384b"),Color("b7a3bf")))
	b.add_theme_stylebox_override("pressed",style(Color("56465c"),Color("d4bfa4")))
	b.add_theme_color_override("font_color",Color("e9e1e3"))
	var icon_id:String=""
	var low:=text.to_lower()
	if low=="mapa" or low.begins_with("mapa "): icon_id="map"
	elif low=="livro": icon_id="book"
	elif low=="configurações": icon_id="settings"
	elif low=="ii": icon_id="pause"
	if not icon_id.is_empty():
		b.icon=Catalog.get_texture("v3","ui_"+icon_id)
		b.add_theme_constant_override("icon_max_width",22)
	b.pressed.connect(callback)
	parent.add_child(b)
	return b

func panel(parent: Node, pos: Vector2, size: Vector2, bg: Color = Color(0.045,0.05,0.08,0.93)) -> Panel:
	var p := Panel.new()
	p.position = pos
	p.size = size
	p.add_theme_stylebox_override("panel",style(bg,Color("78634c"),8))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(p)
	return p

func overlay() -> Control:
	var root := Control.new()
	ui.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	var shade := ColorRect.new()
	shade.color = Color(0.018,0.022,0.039,0.82)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return root

func show_creation() -> void:
	if is_instance_valid(bubble_panel): bubble_panel.hide()
	state = "menu"
	hide_cinema()
	paused = false
	hud.hide()
	dialogue_box.hide()
	touch.enable(false)
	if is_instance_valid(modal):
		modal.queue_free()
	if is_instance_valid(menu_root):
		menu_root.queue_free()
	menu_root = overlay()
	add_camp_background(menu_root)
	var title := label(menu_root,"OUTSIDE THE GAME / O ENIGMA",Vector2(0,14),Vector2(960,58),42,Color("e5d8c2"))
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	panel(menu_root,Vector2(115,82),Vector2(730,414))
	label(menu_root,"Nome do personagem",Vector2(140,95),Vector2(360,25),15)
	name_input=LineEdit.new()
	name_input.position=Vector2(140,122)
	name_input.size=Vector2(450,38)
	name_input.max_length=24
	name_input.placeholder_text="Como devemos chamar você?"
	name_input.text="" if player_name=="Viajante" else player_name
	menu_root.add_child(name_input)
	label(menu_root,"Sexo biológico",Vector2(140,168),Vector2(240,24),15)
	add_choice("",["Homem","Mulher"],int(female),Vector2(140,194),choose_sex)
	label(menu_root,"Tom de pele",Vector2(370,168),Vector2(220,24),15)
	add_choice("",["01 / Claro","02","03","04","05","06 / Escuro"],skin_index,Vector2(370,194),choose_skin)
	label(menu_root,"Estilo de cabelo",Vector2(140,238),Vector2(220,24),15)
	add_choice("",["Curto","Lateral","Ondulado","Cacheado","Longo","Preso","Liso"],hair_style,Vector2(140,264),choose_style)
	label(menu_root,"Cor do cabelo",Vector2(370,238),Vector2(220,24),15)
	add_choice("",["Preto","Castanho","Loiro","Ruivo","Grisalho"],hair_color,Vector2(370,264),choose_hair)
	menu_preview=preload("res://scripts/avatar_preview.gd").new()
	menu_preview.game=self
	menu_preview.position=Vector2(612,114)
	menu_preview.size=Vector2(205,190)
	menu_root.add_child(menu_preview)
	button(menu_root,"Girar",Vector2(612,305),Vector2(90,36),menu_preview.turn)
	button(menu_root,"Original",Vector2(706,305),Vector2(111,36),func(): illustrated_avatar=true; refresh_preview())
	label(menu_root,"Escolha sua equipe",Vector2(140,318),Vector2(400,25),15)
	team_buttons.clear()
	for i in range(4):
		team_buttons.append(button(menu_root,Teams.DATA[i].name,Vector2(140+i*169,346),Vector2(158,43),select_team.bind(i)))
	select_team(team)
	button(menu_root,"INICIAR JORNADA",Vector2(140,407),Vector2(332,48),start_new)
	var resume := button(menu_root,"VOLTAR",Vector2(484,407),Vector2(326,48),show_menu)
	resume.disabled=false
	var foot:=label(menu_root,"BETA 2.7.0 RC2 / © DAVIZEIRA",Vector2(0,505),Vector2(960,24),13,Color("8b8091"))
	foot.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER

func add_choice(_title: String, options: Array, selected: int, pos: Vector2, cb: Callable) -> void:
	var choice:=OptionButton.new()
	choice.position=pos
	choice.size=Vector2(215,36)
	for value in options: choice.add_item(str(value))
	choice.select(selected)
	choice.item_selected.connect(cb)
	menu_root.add_child(choice)

func choose_sex(i: int) -> void:
	female=i==1
	refresh_preview()

func choose_skin(i: int) -> void:
	skin_index=i
	illustrated_avatar=false
	refresh_preview()

func choose_style(i: int) -> void:
	hair_style=i
	illustrated_avatar=false
	refresh_preview()

func choose_hair(i: int) -> void:
	hair_color=i
	illustrated_avatar=false
	refresh_preview()

func refresh_preview() -> void:

	if is_instance_valid(menu_preview): menu_preview.queue_redraw()

func special_name() -> String:
	return Narrative.normalize(player_name)

func is_junyor() -> bool:
	return special_name() in ["sidney","junyor","junyior","yunior"]

func bruno_screen() -> void:
	modal=overlay()
	panel(modal,Vector2(175,78),Vector2(610,385))
	var title:=label(modal,"BRUNO?!",Vector2(175,100),Vector2(610,55),38)
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var art:=TextureRect.new()
	art.texture=preload("res://assets/bruno.svg")
	art.position=Vector2(390,155)
	art.size=Vector2(180,130)
	art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	modal.add_child(art)
	var msg:=label(modal,"Você não está aqui.\nVocê está organizando tudo isso.",Vector2(205,300),Vector2(550,74),23)
	msg.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	button(modal,"VOLTAR À CRIAÇÃO",Vector2(315,392),Vector2(330,45),func(): modal.queue_free())

func select_team(i: int) -> void:
	team = i
	refresh_preview()
	for j in range(team_buttons.size()):
		var c: Color = Teams.DATA[j].color
		team_buttons[j].add_theme_stylebox_override("normal",style(c.darkened(0.40 if j==i else 0.75),c if j==i else c.darkened(0.4)))
		team_buttons[j].text = ("✓ " if j==i else "") + Teams.DATA[j].name

func apply_team() -> void:
	team_color = Teams.DATA[team].color
	companion_name = "Eli"

func build_hud() -> void:
	hud = Control.new()
	ui.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel(hud,Vector2(14,12),Vector2(270,91))
	info_label = label(hud,"",Vector2(26,17),Vector2(247,24),17)
	hp_bar = ProgressBar.new()
	hp_bar.position = Vector2(55,45)
	hp_bar.size = Vector2(217,15)
	hp_bar.max_value = MAX_HP
	hp_bar.show_percentage = false
	hp_bar.add_theme_stylebox_override("background",style(Color("3e3039"),Color("524353"),2))
	hp_bar.add_theme_stylebox_override("fill",style(Color("b24e68"),Color("c46b7c"),2))
	hp_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(hp_bar)
	var health_icon:=TextureRect.new()
	health_icon.texture=Catalog.get_texture("v3","ui_health")
	health_icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	health_icon.position=Vector2(26,40)
	health_icon.size=Vector2(24,24)
	health_icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hud.add_child(health_icon)
	battery_label=label(hud,"",Vector2(26,67),Vector2(248,28),13,Color("d9c68a"))
	panel(hud,Vector2(304,12),Vector2(572,106))
	objective_label = label(hud,"",Vector2(317,17),Vector2(546,96),16)
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rune_clue_label=RichTextLabel.new()
	rune_clue_label.position=objective_label.position
	rune_clue_label.size=objective_label.size
	rune_clue_label.bbcode_enabled=true
	rune_clue_label.scroll_active=false
	rune_clue_label.add_theme_font_size_override("normal_font_size",16)
	rune_clue_label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hud.add_child(rune_clue_label)
	rune_clue_label.hide()
	minimap=preload("res://scripts/minimap_v3.gd").new()
	minimap.game=self
	minimap.position=Vector2(14,110)
	minimap.size=Vector2(166,82)
	minimap.pressed.connect(open_map)
	hud.add_child(minimap)
	button(hud,"?",Vector2(889,74),Vector2(57,44),request_hint)
	pause_button = button(hud,"II",Vector2(889,12),Vector2(57,55),toggle_pause)
	prompt_label = label(hud,"",Vector2(180,388),Vector2(600,35),17,Color("f1d6ac"))
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice_label = label(hud,"",Vector2(180,123),Vector2(600,50),18,Color("d9b0c4"))
	notice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	keyboard_hint = label(hud,"WASD: mover  /  MOUSE: golpe  /  E: ação  /  ESPAÇO: esquiva  /  SHIFT: correr  /  F: luz  /  TAB: mochila  /  L: livro  /  M: mapa  /  R: pulso  /  H: dica",Vector2(0,505),Vector2(960,25),12,Color("a49ba8"))
	keyboard_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	keyboard_hint.visible = not mobile
	reward_panel=panel(hud,Vector2(610,158),Vector2(336,96),Color(0.07,0.10,0.09,0.96))
	reward_panel.add_theme_stylebox_override("panel",style(Color(0.07,0.10,0.09,0.96),Color("c5af76")))
	reward_title=label(reward_panel,"",Vector2(12,8),Vector2(312,25),17,Color("ead19a"))
	reward_body=label(reward_panel,"",Vector2(12,34),Vector2(312,56),15,Color("e7eee4"))
	reward_body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	reward_panel.hide()
	touch = TouchScript.new()
	hud.add_child(touch)
	touch.action_pressed.connect(handle_action)
	if mobile: prompt_label.position = Vector2(232,364)
	if mobile: prompt_label.size=Vector2(472,44)
	if mobile: prompt_label.size = Vector2(435,65)
	prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	touch.enable(false)
	bubble_panel = panel(hud,Vector2.ZERO,Vector2(290,66),Color(0.07,0.05,0.08,0.95))
	bubble_text = label(bubble_panel,"",Vector2(10,5),Vector2(270,54),15,Color("efc4c7"))
	bubble_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bubble_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var pointer:=Polygon2D.new()
	pointer.polygon=PackedVector2Array([Vector2(137,65),Vector2(153,65),Vector2(145,75)])
	pointer.color=Color("654b60")
	bubble_panel.add_child(pointer)
	bubble_panel.hide()
	dialogue_box = panel(hud,Vector2(105,352),Vector2(750,168),Color(0.045,0.04,0.07,0.98))
	dialogue_box.mouse_filter = Control.MOUSE_FILTER_STOP
	speaker_label = label(dialogue_box,"",Vector2(18,9),Vector2(705,30),20,Color("d6b7dc"))
	speech_label = label(dialogue_box,"",Vector2(18,42),Vector2(714,73),20,Color("e6dfe5"))
	speech_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button(dialogue_box,"CONTINUAR  ›",Vector2(530,117),Vector2(200,38),next_dialogue)
	dialogue_box.hide()
	cinema = Cinema.new()
	cinema.game = self
	hud.add_child(cinema)
	hud.move_child(cinema, dialogue_box.get_index())
	cinema.hide()

func start_new() -> void:
	var proposed := name_input.text.strip_edges()
	player_name = proposed if not proposed.is_empty() else "Viajante"
	if special_name()=="bruno":
		bruno_screen()
		return
	launch_journey()

func launch_journey() -> void:
	save_preferences()
	journey_id=str(Time.get_unix_time_from_system())+"-"+str(randi())
	visited_beacons.clear()
	has_book=false
	water_code=""
	water_attempts.clear()
	organizer_mode=false
	learning_words.clear()
	trail_seen.clear()
	clue_levels.clear()
	final_cell_pending=false
	final_cell_released=false
	prayer_seed=randi_range(1,2147000000)
	prayer_collected.clear()
	intercession_used=false
	bible_used=false
	discoveries.clear()
	pickups.clear()
	completed=false
	manjar_eaten=false
	manjar_debt=0
	manjar_paid=false
	defeated_count=0
	journey_seconds=0.0
	battery=100.0
	inventory.clear()
	inventory.assign(["Lanterna"])
	apply_team()
	begin_stage(0)
	show_cinema("intro")
	start_dialogue([
		["Narrador","A noite caiu sobre o acampamento. As quatro equipes seguiram as pistas do Enigma até o último portão."],
		["Guardião","A partir daqui, apenas dois podem prosseguir."],
		["Equipe "+Teams.DATA[team].name,"Vai com fé, "+player_name+". A gente espera vocês do outro lado."],
		[companion_name,"Dois? Que honra. Eu só queria saber se alguém trouxe repelente."],
		[companion_name,Predators.TESTIMONIES[team]],
		["Guardião","Sigam pela trilha entre as árvores e as pedras. Aprendam a caminhar, observar e agir juntos antes de atravessar o portão."]
	],hide_cinema)

func begin_stage(number: int) -> void:
	combat.reset()
	boss_checkpoint_pending=false
	pickup_time=0
	dawn_light=0
	if is_instance_valid(menu_root): menu_root.queue_free()
	if is_instance_valid(modal): modal.queue_free()
	state = "play"
	paused = false
	transition=false
	transition_items.clear()
	balls.clear()
	kick_cd=0.0
	attack_pending=0.0
	spawn_clock=randf_range(45,110)
	stage = clampi(number,0,5)
	if stage>0: has_book=true
	tutorial_step=0
	tutorial_runes=0
	farol_glow=false
	prayer_lights.clear()
	prayer_particles.clear()
	gate_open = false
	puzzle_round = 0
	mirror_done=false
	field_pages.clear()
	block_history.clear()
	field_block=Vector2i.ZERO
	field_remedy=false
	field_memory_phase=0
	field_memory_seen.clear()
	field_memory_reviewed.clear()
	paper_clock=0.0
	third_solved = false
	puzzle_mask = 0
	squad_cd = 0.0
	hide_cinema()
	guardian_spoken = false
	guardian_solved = false
	boss_announced = false
	predator_defeated = false
	final_mode = 0
	final_clock = 0.0
	dragon_reveal = 0.0
	dragon_ashes = 0.0
	dragon_prayer_clock = 0.0
	prayer_progress = 0.0
	rescue.clear()
	visited_puzzles.clear()
	hp = MAX_HP
	attack_cd = 0
	dash_cd = 0
	dash_time = 0
	invulnerable = 0
	attack_fx = 0
	ally_cd = 0
	notice_time = 0
	notice_label.text = ""
	reward_queue.clear()
	reward_time=0.0
	reward_panel.hide()
	whisper_cd = 0.4
	bubble_time = 0
	bubble_panel.hide()
	bubble_enemy = {}
	pending_humor = false
	joke_count = 0
	last_conditional = ""
	used_conditionals.clear()
	last_speech = ""
	last_guardian = ""
	idle_clock = 0.0
	conditional_cd = 0.0
	had_enemy_near = false
	lantern_on = battery>0
	lit_runes.clear()
	enemies.clear()
	final_minion_index=0
	speech_pool = bank.get(str(stage),[]).duplicate()
	speech_pool.shuffle()
	guardian_pool = bank.get("guardian",[]).duplicate()
	guardian_pool.shuffle()
	world.configure(stage==0)
	player_pos = world.start_position()
	companion_pos = player_pos-Vector2(54,12)
	facing = Vector2.UP if stage==2 else Vector2.RIGHT
	party.reset(self)
	camera.position = player_pos
	camera.limit_right = int(world.size.x)
	camera.limit_bottom = int(world.size.y)
	camera.reset_smoothing()
	if stage in [1,2,3,4]:
		for p in world.enemy_positions():
			if minion_alive()<MINION_INITIAL and not puzzle_safe(p): spawn_enemy(p,false)
		add_initial_minions()
		spawn_enemy(world.boss_position(),true)
		prepare_prayer_lights()
	elif stage == 5:
		for p in world.enemy_positions():
			if minion_alive()<MINION_INITIAL and not puzzle_safe(p): spawn_enemy(p,false)
		add_initial_minions()
		spawn_enemy(world.boss_position(),true)
	if stage < phase_audio.size() and phase_audio[stage] != null:
		ambient.stream = phase_audio[stage]
		play_music(stage)
		if sound_enabled:
			ambient.stream_paused = false
			ambient.play()
	hud.show()
	prompt_label.show()
	dialogue_box.hide()
	touch.enable(mobile)
	update_hud()
	write_checkpoint()

func spawn_enemy(p: Vector2, boss: bool) -> void:
	var profiles: Array = [[],["stalker","ambush","stalker","ambush"],["flank","flank","guard","flank"],["lure","ranged","lure","ranged"],["flank","charger","flank","ranged"],["charger","ranged","stalker","flank"]]
	var species: int = stage
	var profile_index: int = enemies.size()%4
	if stage==5 and not boss:
		# Cycle independently of dead enemies and boss slots; first four cover every previous family.
		species=1+final_minion_index%5
		profile_index=floori(float(final_minion_index)/5.0)%4
		final_minion_index+=1
	var kind: String = ("dragon" if stage==5 else Predators.KINDS[stage]) if boss else profiles[species][profile_index]
	var life: int = int(Predators.LIFE[stage]) if boss else int(round(float([0,36,54,32,44,48][stage]+(8 if kind in ["guard","charger"] else 0))*1.5))
	enemies.append({"pos":p,"hp":life,"max_hp":life,"boss":boss,"species":species,"cooldown":randf_range(0.2,0.9),"flash":0.0,"origin":p,"kind":kind,"slot":enemies.size(),"windup":0.0,"target":p,"recover":0.0,"alert":false,"attack_kind":"melee","face":Vector2.LEFT,"attack_dir":Vector2.LEFT,"attack_origin":p,"impact":0.0,"pattern":0,"attack_radius":80.0,"summoned":false})

func start_dialogue(lines: Array, after: Callable = Callable()) -> void:
	combat.buffered=false
	if lines.is_empty():
		return
	state = "dialogue"
	bubble_panel.hide()
	dialogue = lines
	dialogue_index = 0
	dialogue_after = after
	moving = false
	touch.enable(false)
	prompt_label.hide()
	dialogue_box.show()
	show_line()

func show_line() -> void:
	speaker_label.text = str(dialogue[dialogue_index][0])
	speech_label.text = adapt_dialogue(str(dialogue[dialogue_index][1]),str(dialogue[dialogue_index][0]))

func next_dialogue() -> void:
	if state != "dialogue":
		return
	# Não permite saltar a corrida antes de Bruno chegar.
	if cinema.visible and cinema.mode=="ending" and dialogue_index==3 and not cinema.bruno_arrived(): return
	dialogue_index += 1
	if dialogue_index < dialogue.size():
		show_line()
		return
	dialogue_box.hide()
	state = "play"
	touch.enable(mobile)
	prompt_label.show()
	var callback := dialogue_after
	dialogue_after = Callable()
	if callback.is_valid():
		callback.call()

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	if state=="organizer_pin" and event.keycode==KEY_ESCAPE:
		cancel_organizer()
		get_viewport().set_input_as_handled()
		return
	if not event.ctrl_pressed or not event.keycode in [KEY_Z,KEY_O]: return
	if state=="menu":
		if is_instance_valid(modal) and not modal.is_queued_for_deletion(): return
		var focused:=get_viewport().gui_get_focus_owner()
		if focused is LineEdit: return
	elif state!="play" or paused: return
	elif event.keycode!=KEY_Z: return
	organizer_prompt()
	get_viewport().set_input_as_handled()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	if state == "startup": return
	if state == "final_credits": return
	if event.keycode == KEY_F3:
		world.debug = not world.debug
		if state=="play": show_notice("F3: verde = área livre; vermelho = bloqueada" if world.debug else "Modo de depuração desativado",3)
		return
	if event.keycode == KEY_F11:
		fullscreen = not fullscreen
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
		return
	if state == "dialogue" and event.keycode in [KEY_ENTER,KEY_SPACE,KEY_E]:
		next_dialogue()
		get_viewport().set_input_as_handled()
		return
	if event.keycode == KEY_ESCAPE:
		if state=="inventory": close_inventory()
		elif state=="learning" and not final_cell_pending: close_learning()
		else: toggle_pause()
		return
	if state != "play" or paused: return
	match event.keycode:
		KEY_SPACE: handle_action("dash")
		KEY_E: handle_action("interact")
		KEY_F: handle_action("lantern")
		KEY_J: handle_action("attack")
		KEY_Q: kick_ball()
		KEY_R: combat.light(self)
		KEY_TAB: handle_action("inventory")
		KEY_U: undo_block()
		KEY_M: open_map()
		KEY_H: request_hint()
		KEY_L: show_learning("DIARY")

func _unhandled_input(event: InputEvent) -> void:
	if state != "play" or paused: return
	if mobile: return # Toque no cenário não dispara golpes por mouse emulado.
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			var aim := get_global_mouse_position()-player_pos
			if aim.length()>2: facing = aim.normalized()
			attack()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			handle_action("dash")

func _process(delta: float) -> void:
	update_score(delta)
	if state == "startup": return
	if state == "final_credits":
		update_final_credits(delta)
		return
	elapsed += delta
	if not paused: pickup_time=maxf(0.0,pickup_time-delta)
	paper_clock=maxf(0.0,paper_clock-delta)
	if dragon_reveal>0.0 and not paused: dragon_reveal=maxf(0.0,dragon_reveal-delta)
	if dragon_ashes>0.0 and not paused: dragon_ashes=maxf(0.0,dragon_ashes-delta)
	if notice_time > 0 and not paused:
		notice_time -= delta
		if notice_time <= 0:
			notice_label.text = ""
	if state == "play" and not paused:
		update_rewards(delta)
		journey_seconds+=delta
		save_clock-=delta
		if save_clock<=0:
			save_clock=15.0
			write_checkpoint()
		var zone:=map_key()
		if not trail_seen.has(zone): trail_seen[zone]={}
		trail_seen[zone][Vector2i(player_pos/100)]=true
		discover_beacons()
		update_game(minf(delta,0.05))
		if not transition and stage>0 and not world.exploration_pocket.is_empty() and not pickups.has("riddle_"+str(stage+1)) and player_pos.distance_to(world.exploration_pocket.item)<70:
			prompt_label.text=("[AÇÃO]" if mobile else "[E]")+(" Examinar inscrição esquecida" if stage<=4 else " Abrir provisões")
		update_prayer_effects(delta)
	update_prayer_shader()
	camera.offset=Vector2(sin(elapsed*101)*2.5,cos(elapsed*92)*1.5) if combat.active(self) and combat.stagger>0 and state=="play" and not paused and not reduced else Vector2.ZERO
	var screen_pos: Vector2 = world.get_global_transform_with_canvas() * player_pos
	light_mat.set_shader_parameter("focus",screen_pos/VIEW)
	var light_radius:=0.16 if stage in [0,2] or transition else 0.115
	if lantern_on and battery>0:
		light_radius=0.43 if stage==0 else 0.38
		if battery<15 and sin(elapsed*13.0)>0.7: light_radius*=0.55
	light_mat.set_shader_parameter("radius",light_radius+0.08 if strong_contrast else light_radius)
	light_mat.set_shader_parameter("direction",facing)
	light_mat.set_shader_parameter("phase",(float(stage)+clampf(player_pos.x/world.size.x,0.0,1.0)) if transition else float(stage))
	light_mat.set_shader_parameter("hope",1.0 if stage==5 and final_mode>=1 else 0.0)
	dawn_light=move_toward(dawn_light,1.0 if stage==5 and final_mode==3 else 0.0,1.0 if reduced else delta*0.54)
	light_mat.set_shader_parameter("dawn",dawn_light)
	light_mat.set_shader_parameter("still",reduced)
	update_bubble(delta)
	light_mat.set_shader_parameter("tension",1.0-float(hp)/MAX_HP)
	update_world_lights()
	if is_instance_valid(minimap):
		minimap.visible=minimap_enabled and state=="play" and not paused and stage>0
		if minimap.visible: minimap.queue_redraw()
	world.queue_redraw()

func update_game(delta: float) -> void:
	if combat.active(self) and combat.stagger>0:
		combat.stagger=maxf(0,combat.stagger-delta)
		return
	attack_cd = maxf(0,attack_cd-delta)
	kick_cd=maxf(0,kick_cd-delta)
	if lantern_on and stage>0 and not (stage==5 and final_mode>=1):
		battery=maxf(0,battery-delta*100.0/480.0)
		if battery<=0:
			lantern_on=false
			show_notice("A bateria acabou. Use pilhas na mochila ou avance com cuidado.",4)
	if attack_pending>0:
		attack_pending=maxf(0,attack_pending-delta)
		if attack_pending<=0: resolve_attack()
		if state!="play": return
	update_balls(delta)
	if state!="play": return
	if combat.active(self): combat.tick(self,delta)
	attack_fx = maxf(0,attack_fx-delta)
	dash_cd = maxf(0,dash_cd-delta)
	dash_time = maxf(0,dash_time-delta)
	invulnerable = maxf(0,invulnerable-delta)
	hint_timer = maxf(0,hint_timer-delta)
	ally_cd = maxf(0,ally_cd-delta)
	var axis := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT): axis.x -= 1
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT): axis.x += 1
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP): axis.y -= 1
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN): axis.y += 1
	if touch.axis.length() > 0.1:
		axis = touch.axis
	axis = axis.limit_length(1.0)
	if axis.length() > 0.05:
		facing = axis.normalized()
	moving = axis.length() > 0.05 or dash_time > 0
	conditional_cd=maxf(0,conditional_cd-delta)
	if stage>0 and not transition:
		idle_clock=0.0 if moving else idle_clock+delta
		if idle_clock>16.0:
			conditional_taunt("idle")
			idle_clock=0.0
		if companion_pos.distance_to(player_pos)>145: conditional_taunt("distance")
	var speed := SPEED*1.48 if Input.is_physical_key_pressed(KEY_SHIFT) or touch.running else SPEED
	var motion := (facing*390.0 if dash_time>0 else axis*speed)*delta
	player_pos = move_actor(player_pos,motion)
	party.tick(self,delta)
	camera.position = camera.position.lerp(player_pos,1.0-exp(-8.0*delta))
	collect_prayer_light()
	if transition:
		if player_pos.distance_to(world.exit_position())<70:
			var carry_hp:=hp
			enter_phase(transition_next)
			hp=carry_hp
			write_checkpoint()
		else: update_hud()
		return
	if stage==0:
		update_tutorial()
	if stage == 0 and tutorial_step==Tutorial.DONE and gate_open and player_pos.distance_to(world.exit_position())<100:
		enter_phase(1)
		return
	if stage > 0:
		if stage in [1,2,3,4] and not boss_announced and ((stage<4 and gate_open and player_pos.x > world.gate_position().x+40 and (stage!=3 or player_pos.distance_to(world.boss_position())<260)) or (stage==4 and puzzle_round>=3 and player_pos.distance_to(world.boss_position())<175)):
			save_boss_checkpoint()
			boss_announced = true
			play_sound(load("res://assets/audio/"+str(Predators.KINDS[stage])+".wav"))
			var reply: String=Predators.REACTIONS[stage-1] if team==stage-1 or stage==4 else Narrative.BOSS_REPLIES[stage]
			start_dialogue([[Narrative.BOSSES[stage],bank.get(str(stage),["Volte."])[0]],[companion_name,reply]])
			return
		if stage == 4 and guardian_solved and player_pos.distance_to(world.exit_position())<65:
			start_transition(5)
			return
		if stage == 5:
			if final_cell_pending:
				show_learning("FINAL")
				return
			if player_pos.x > world.gate_position().x+40 and third_solved and not boss_announced:
				save_boss_checkpoint()
				# Todos os desafios obrigatórios já foram concluídos.
				restore_book_through(5)
				boss_announced = true
				if manjar_eaten and not manjar_paid:
					var charge := mini(manjar_debt,maxi(0,hp-1))
					hp-=charge
					manjar_paid=true
					write_checkpoint()
					show_notice("−%d HP" % charge,5)
				dragon_reveal=2.4
				play_sound(preload("res://assets/audio/dragon_roar.wav"))
				conditional_taunt("final")
				var lines: Array=[["Narrador","Uma sombra imensa se ergue atrás da casa. O dragão abre as asas e ocupa o jardim."]]
				if manjar_eaten: lines.append(["A Dúvida","Passaram-se dois anos e aqui você cai no mesmo erro de novo. Já comeste o manjar turco. Você envergonha o teu Deus."])
				lines.append_array([["A Dúvida","Você deixou todos para trás para chegar até aqui. Onde está o seu Deus agora?"],[companion_name,"Não quero enfrentar isso sozinho."],[player_name,"Fica comigo."]])
				start_dialogue(lines)
				return
			if dragon_reveal>0.0: return
			if final_mode == 0 and boss_announced:
				final_clock += delta
				if final_clock > 30.0:
					start_scripted_loss()
					return
			if final_mode >= 1:
				update_rescue(delta)
				if state != "play": return
			if final_mode == 2:
				update_dragon_prayer(delta)
				var prayer_center: Vector2=world.prayer_position()
				var old_eli:=companion_pos
				companion_pos=move_toward_safe(companion_pos,prayer_center+Vector2(0,-82),160*delta)
				party.eli.pos=companion_pos
				party.animate(party.eli,old_eli)
				if player_pos.distance_to(prayer_center)<90 and party_at_prayer():
					prayer_progress += delta
					if prayer_progress >= 5.0:
						finish_journey()
						return
				else: prayer_progress = maxf(0,prayer_progress-delta*0.5)
		if not boss_announced or (stage==4 and not predator_defeated): update_spawns(delta)
		if final_mode != 2 and state == "play": update_enemies(delta)
		if state != "play": return
		whisper_cd -= delta
		if whisper_cd <= 0:
			whisper_cd = randf_range(1.0,2.0)
			trigger_taunt()
	update_hud()

func enter_phase(n: int) -> void:
	begin_stage(n)
	var lines: Array = []
	for line in Narrative.INTROS[n]:
		if str(line[0])=="Inscrição" and n!=2: continue
		var who := str(line[0]).replace("$npc",companion_name).replace("$player",player_name)
		lines.append([who,line[1]])
	if n==1:
		lines.append([companion_name,"Encadeie três golpes com J ou GOLPE. Esquive-se no instante do ataque para fortalecer o contra-ataque. Ao carregar o pulso, use R ou PULSO. Os marcos explorados ficam disponíveis no mapa."])
	start_dialogue(lines)


func move_actor(p: Vector2, motion: Vector2) -> Vector2:
	var x := p + Vector2(motion.x,0)
	if world.walkable(x): p.x = x.x
	var y := p + Vector2(0,motion.y)
	if world.walkable(y): p.y = y.y
	return p

func handle_action(action: String) -> void:
	if state != "play" or paused:
		return
	match action:
		"attack": attack()
		"interact": interact()
		"lantern":
			lantern_on = not lantern_on and battery>0
			if stage==0 and tutorial_step==4 and tutorial_near(4) and lantern_on:
				advance_tutorial()
			if not lantern_on: conditional_taunt("dark")
		"inventory": show_inventory()
		"special": kick_ball(true)
		"radiance": combat.light(self)
		"dash":
			if dash_cd<=0:
				attack_pending=0.0
				if combat.active(self): combat.dodge(self)
				dash_time = 0.15
				dash_cd = 1.0
				invulnerable = maxf(invulnerable,0.23)
				if stage==0 and tutorial_step==5 and tutorial_near(5): advance_tutorial()

func attack() -> void:
	if transition or (stage==5 and (final_mode>=2 or dragon_reveal>0.0)) or state!="play" or paused: return
	if combat.active(self):
		combat.request(self)
		return
	if attack_cd > 0:
		return
	attack_cd = 0.8
	attack_pending=0.15
	attack_direction=facing

func resolve_attack() -> void:
	facing=attack_direction
	attack_fx = 0.20
	var pilot:bool=combat.active(self) and combat.step>0
	play_sound(preload("res://assets/audio/strike.wav"),[1.14,0.94,0.78][combat.step-1] if pilot else 1.0)
	var power:int=18
	if pilot:
		power=CombatV3.DAMAGE[combat.step-1]
		if combat.perfect_bonus: power=roundi(power*1.4)
		combat.perfect_bonus=false
		if combat.step==3: player_pos=move_actor(player_pos,attack_direction*22)
	if stage==0 and tutorial_step==6:
		var target: Vector2=Tutorial.TARGETS[6]
		var offset: Vector2=target-player_pos
		if offset.length()<=68 and (offset.length()<25 or attack_direction.dot(offset.normalized())> -0.15) and world.clear_line(player_pos,target):
			advance_tutorial()
		else: show_notice("Aproxime-se do alvo e golpeie na sua direção.",2)
		return
	for e in enemies:
		if e.hp<=0 or (e.boss and not boss_announced): continue
		var d: Vector2 = e.pos-player_pos
		var reach := 132.0 if e.kind=="dragon" else (92.0 if e.boss else 68.0)
		if pilot and combat.step==3: reach+=20.0
		if d.length() <= reach and (d.length()<25 or attack_direction.dot(d.normalized()) > -0.15) and world.clear_line(player_pos,e.pos):
			var value:=Predators.outgoing(power,team,stage,e.boss)
			if pilot: combat.hit(self,e,value)
			damage_enemy(e,value)
			if state != "play": return

func damage_enemy(e: Dictionary, amount: int) -> void:
	var was_alive: bool=e.hp>0
	if was_alive and int(e.hp)<=amount and not e.boss: e["defeat_at"]=elapsed
	e.hp = maxi(0,int(e.hp)-amount)
	if was_alive and e.hp==0 and not e.boss: defeated_count+=1
	e.flash = 0.17
	if e.boss and stage==5:
		if final_mode==0:
			e.hp = maxi(1,int(e.hp))
			if e.hp < 55: start_scripted_loss()
		elif final_mode==1 and e.hp <= 55:
			e.hp = 55
			begin_prayer()
	elif e.hp == 0 and e.boss:
		predator_defeated=true
		if stage==4:
			gate_open=true
			hp=mini(MAX_HP,hp+25)
			show_notice("A passagem para o guardião está aberta.",4)
		else: finish_phase()

func update_enemies(delta: float) -> void:
	var near_enemy:=false
	squad_cd=maxf(0.0,squad_cd-delta)
	var coordinated:=stage in [2,4]
	for e in enemies:
		if e.hp<=0 or (e.boss and not boss_announced): continue
		e.cooldown=maxf(0,float(e.cooldown)-delta)
		e.flash=maxf(0,float(e.flash)-delta)
		e.recover=maxf(0,float(e.recover)-delta)
		if e.kind=="dragon":
			if not update_dragon(e,delta): return
			near_enemy=near_enemy or player_pos.distance_to(e.pos)<200
			continue
		if e.boss:
			if not update_predator(e,delta): return
			near_enemy=near_enemy or player_pos.distance_to(e.pos)<200
			continue
		var p: Vector2=e.pos
		var d:=p.distance_to(player_pos)
		# A investigação tem prioridade: cancelar ataques e afastar os minions das estações.
		if puzzle_safe(player_pos) or puzzle_safe(p):
			e.alert=false
			e.windup=0.0
			var retreat: Vector2=e.origin
			if puzzle_safe(retreat): retreat=world.start_position()
			if p.distance_to(retreat)>12: e.pos=steer_enemy(p,p.direction_to(retreat)*65.0*MINION_SPEED*delta,retreat)
			continue
		if d>1.0: e.face=p.direction_to(player_pos)
		var kind: String=e.kind
		var reach:=65.0 if e.boss else 39.0
		var detection:=370.0 if e.boss else (215.0 if kind=="ambush" else 270.0)
		if d<detection: e.alert=true
		if coordinated and not e.boss and d<detection:
			for mate in enemies:
				if not mate.boss and mate.pos.distance_to(p)<300: mate.alert=true
		if d<140: near_enemy=true
		if e.windup>0:
			e.windup=maxf(0.0,float(e.windup)-delta)
			if e.windup<=0:
				var hit:=false
				var target: Vector2=e.target
				match str(e.attack_kind):
					"ranged": hit=player_pos.distance_to(target)<44 and world.clear_line(p,player_pos)
					"charge":
						var direction:=p.direction_to(target)
						for j in range(12):
							e.pos=move_actor(e.pos,direction*12.0*MINION_SPEED)
							if player_pos.distance_to(e.pos)<45 and world.clear_line(e.pos,player_pos): hit=true
					"sweep": hit=player_pos.distance_to(p)<100 and world.clear_line(p,player_pos)
					_: hit=player_pos.distance_to(p)<reach+12 and world.clear_line(p,player_pos)
				if hit:
					var damage: int=[0,12,15,13,16,17][stage]+(2 if kind in ["charger","guard"] else 0)
					if not puzzle_safe(player_pos) and not enemy_hit(maxi(1,roundi(damage*MINION_DAMAGE))): return
				e.recover=0.55
				e.cooldown=randf_range(0.85,1.45) if not e.boss else 1.1
			continue
		if e.recover>0: continue
		if not e.alert or (d>520 and not e.boss):
			e.alert=false
			if kind!="ambush":
				var patrol: Vector2=e.origin+Vector2.from_angle(elapsed*0.42+float(e.slot))*48
				e.pos=steer_enemy(p,p.direction_to(patrol)*minf(38*MINION_SPEED*delta,p.distance_to(patrol)))
			continue
		var target_pos:=player_pos
		var velocity:=94.0
		var attack_type:="melee"
		var attack_range:=reach
		match kind:
			"stalker": velocity=110.0 if lantern_on else 135.0
			"ambush":
				velocity=155.0
				attack_type="charge"
				attack_range=135.0
			"flank":
				var side:=1.0 if int(e.slot)%2==0 else -1.0
				target_pos=player_pos+facing.orthogonal()*side*64
				if d<105: target_pos=player_pos
				velocity=120.0
			"guard": velocity=72.0
			"lure":
				velocity=105.0
				if d<60 and e.cooldown>0: target_pos=p+(p-player_pos).normalized()*60
			"ranged":
				attack_type="ranged"
				attack_range=220.0
				if d<105: target_pos=p+(p-player_pos).normalized()*95
				elif d<190: target_pos=p+player_pos.direction_to(p).orthogonal()*65
			"charger":
				attack_type="charge"
				attack_range=150.0
				velocity=85.0
			"boss":
				velocity=85.0
		if d<attack_range and e.cooldown<=0 and (not coordinated or e.boss or squad_cd<=0) and world.clear_line(p,player_pos):
			e.attack_kind=attack_type
			e.target=player_pos
			e.windup=0.75 if attack_type in ["charge","ranged"] else 0.48
			if coordinated and not e.boss: squad_cd=0.42
			if not sfx.playing and randf()<0.20:
				var species: int = int(e.get("species",stage))
				play_sound(load("res://assets/audio/"+str(Predators.KINDS[species])+".wav") if species<5 else preload("res://assets/audio/dragon_roar.wav"))
			continue
		if d>reach-4 or kind in ["ranged","lure"]:
			var step:=p.direction_to(target_pos)*velocity*MINION_SPEED*delta
			for mate in enemies:
				if mate==e or mate.hp<=0: continue
				var other: Vector2=mate.pos
				if p.distance_to(other)<37: step+=other.direction_to(p)*55*MINION_SPEED*delta
			e.pos=steer_enemy(p,step,target_pos)
		if ally_cd<=0 and companion_pos.distance_to(e.pos)<60 and d<95 and world.clear_line(companion_pos,e.pos):
			ally_cd=2.0
			damage_enemy(e,6)
			if state!="play": return
	if had_enemy_near and not near_enemy and moving: conditional_taunt("flee")
	had_enemy_near=near_enemy

func steer_enemy(p: Vector2, step: Vector2, target: Vector2 = Vector2.INF) -> Vector2:
	var direct:=move_actor(p,step)
	if target!=Vector2.INF and not world.clear_line(p,target):
		var routed: Vector2=world.navigation_step(p,target,step.length())
		var detour:=move_actor(p,routed)
		if detour.distance_to(p)>step.length()*0.4: return detour
	if direct.distance_to(p)>=step.length()*0.55: return direct
	# Try a local detour if the navigation grid has no route.
	for turn in [0.8,-0.8,1.4,-1.4]:
		var candidate:=move_actor(p,step.rotated(turn))
		if candidate.distance_to(p)>=step.length()*0.65: return candidate
	return direct

func enemy_hit(amount: int) -> bool:
	if invulnerable>0:
		if combat.active(self): combat.avoid(self)
		return true
	if combat.active(self): combat.hurt=0.24
	hp=maxi(0,hp-amount)
	invulnerable=0.65
	play_sound(preload("res://assets/audio/hit.wav"))
	if hp<30: conditional_taunt("low_hp")
	if hp==0:
		if stage==5 and final_mode==0 and boss_announced: start_scripted_loss()
		elif not intercession_used: show_intercession()
		elif inventory.has("Bíblia") and not bible_used: show_bible_life()
		else: show_defeat()
		return false
	return true

func tutorial_near(step: int) -> bool:
	if step==7:
		return player_pos.distance_to(Tutorial.RUNES[mini(tutorial_runes,1)])<45
	if step==8: return player_pos.distance_to(world.guardian_position())<95
	return player_pos.distance_to(Tutorial.TARGETS[step])<85

func advance_tutorial() -> void:
	if stage!=0 or tutorial_step>=Tutorial.DONE: return
	tutorial_step+=1
	play_sound(preload("res://assets/audio/rune.wav"))
	if tutorial_step==4:
		battery=maxf(battery,25.0)
		lantern_on=false
	if tutorial_step<=8: show_notice("Muito bem! Siga a próxima instrução.",2)
	else: show_notice("Tutorial concluído. A jornada começa agora!",4)
	update_hud()

func update_tutorial() -> void:
	if tutorial_step==0 and tutorial_near(0): advance_tutorial()

func interact_tutorial() -> void:
	if tutorial_step==Tutorial.DONE: return
	if tutorial_step==7:
		for i in range(Tutorial.RUNES.size()):
			if player_pos.distance_to(Tutorial.RUNES[i])>=45: continue
			if i!=tutorial_runes:
				tutorial_runes=0
				show_notice("A ordem se desfez. Primeiro a chama, depois a estrela.",3)
				return
			tutorial_runes+=1
			if tutorial_runes==Tutorial.RUNES.size(): advance_tutorial()
			else: show_notice("Chama ativada. Agora procure a estrela.",3)
			return
		return
	if not tutorial_near(tutorial_step):
		show_notice("Siga até o próximo marco dourado.",2)
		return
	match tutorial_step:
		1:
			advance_tutorial()
			start_dialogue([["Inscrição","Observe o ambiente, leia as pistas e interaja com os objetos. Nem todo desafio exige combate."]])
		2:
			if not inventory.has("Pilhas"): inventory.append("Pilhas")
			animate_item("battery",player_pos)
			advance_tutorial()
			show_notice("Pilhas recolhidas. Abra a mochila para consultá-las.",4)
		8:
			if guardian_spoken: return
			guardian_spoken=true
			start_dialogue([["Guardião","A partir daqui, apenas dois podem prosseguir."],["Guardião","Recebam este Livro. Tudo quanto aprenderem aqui virá Dele e servirá para vencer o dragão."],["Guardião","Guardem cada papel. Quando a cela se fechar, vocês precisarão de todos."]],finish_tutorial)

func finish_tutorial() -> void:
	has_book=true
	show_reward("LIVRO RECEBIDO","Abra a mochila e escolha Livro ou pressione L.")
	advance_tutorial()
	gate_open=true
	guardian_spoken=true
	write_checkpoint()
	update_hud()

func interact() -> void:
	if paper_clock>0.0 and player_pos.distance_to(paper_pos)<65:
		paper_clock=0.0
		show_notice("Papel recolhido: "+paper_word+" / Livro atualizado.",3)
		return
	if transition:
		for item in transition_items:
			if not item.taken and player_pos.distance_to(item.pos)<68:
				if References.RIDDLES.has(str(item.get("ref_id",""))):
					show_object_riddle(item)
					return
				if str(item.name).begins_with("Inscrição"):
					show_reference_riddle()
					return
				complete_object(item)
				return
		return
	if stage>0 and not world.exploration_pocket.is_empty() and not pickups.has("riddle_"+str(stage+1)) and player_pos.distance_to(world.exploration_pocket.item)<70:
		if stage<=4: show_reference_riddle(stage-1)
		else:
			pickups.append("riddle_6")
			reward_cache()
			write_checkpoint()
		return
	if stage==0:
		interact_tutorial()
		return
	if stage == 4 and player_pos.distance_to(world.guardian_position())<112 and gate_open and predator_defeated and not guardian_solved:
		if not guardian_spoken:
			guardian_spoken = true
			start_dialogue([["Guardião da Passagem","Desde o portão, procuras uma saída. Atravessaste a floresta, seguiste as águas, encontraste a ilha."],["Guardião da Passagem","Conhecer o caminho não significa caminhar por ele. Agora, uma pergunta: qual é o caminho?"]],show_guardian)
		else: show_guardian()
		return
	if stage==5 and final_mode==2:
		show_notice("Permaneça junto dos amigos no círculo de luz.",3)
		return
	if gate_open: return
	if stage>=3:
		if puzzle_round>=3: return
		var current: String=LearningData.PHASES[stage][puzzle_round]
		if current=="E10":
			for i in range(3):
				if not field_pages.has(i) and player_pos.distance_to(field_page_position(i))<65:
					field_pages.append(i)
					animate_item("page%d" % i,field_page_position(i))
					write_checkpoint()
					show_notice("Página recolhida: %d/3" % field_pages.size(),3)
					return
			if player_pos.distance_to(learning_position())<90 and field_pages.size()<3:
				show_notice("Examine as margens da trilha entre as ruínas e a próxima clareira.",4)
				return
		if current=="E18" and player_pos.distance_to(morse_reference_position())<95:
			show_learning("MORSE_GUIDE")
			return
		if current=="E15":
			interact_field_memory()
			return
		if current=="E19":
			interact_field_block()
			return
		if current=="E14" and not field_remedy:
			if player_pos.distance_to(learning_position()+Vector2(-108,45))<70:
				field_remedy=true
				animate_item("medicine",learning_position()+Vector2(-108,45))
				write_checkpoint()
				show_notice("Remédio recolhido. Procure o viajante.",3)
			elif player_pos.distance_to(learning_position())<90: show_notice("O remédio está perto da trilha.",3)
			return
		if player_pos.distance_to(learning_position())<90:
			show_learning(current)
		return
	if stage==2 and puzzle_round<2:
		if player_pos.distance_to(learning_position())<125:
			state="learning"
			moving=false
			touch.enable(false)
			modal=overlay()
			var water=preload("res://scripts/water.gd").new()
			modal.add_child(water)
			water.open(self)
		return
	if stage==2 and puzzle_round==2:
		if player_pos.distance_to(learning_position())<110: show_learning("E08" if mirror_done else "E02")
		return
	if puzzle_round==2 and stage==1:
		if stage!=4 and player_pos.distance_to(world.third_position())<84: show_third_puzzle()
		return
	var points: Array=world.puzzle_positions()
	var data: Dictionary=Puzzles.sequence(stage,puzzle_round)
	for i in range(points.size()):
		if player_pos.distance_to(points[i])>=65: continue
		if lit_runes.has(i):
			show_notice("Já examinado.",2)
			return
		if i==data.order[lit_runes.size()]:
			lit_runes.append(i)
			hint_timer=1.0
			play_sound(preload("res://assets/audio/rune.wav"))
			show_notice(str(data.names[i])+" / inscrição ativada",2.5)
			if lit_runes.size()==data.order.size():
				puzzle_round+=1
				lit_runes.clear()
				var healed:=mini(40,MAX_HP-hp)
				hp+=healed
				var progress_title: String="ENIGMA %d/3 RESOLVIDO" % puzzle_round
				show_notice(progress_title+". Explore a próxima área.",4)
				show_reward(progress_title,healing_reward(healed)+" Próximo objetivo liberado.")
				if stage==1 and puzzle_round==2:

					start_dialogue([[companion_name,Narrative.UNLOCK[stage] if stage<5 else "Há mais uma inscrição no jardim. Vamos juntos."]])
		else:
			lit_runes.clear()
			conditional_taunt("false_path" if stage==3 else "wrong_puzzle")
			show_notice("A sequência se desfez. "+str(data.clue),4)
		return
	if player_pos.distance_to(companion_pos)<90: show_notice(str(data.clue),4)

func show_third_puzzle() -> void:
	state="puzzle"
	moving=false
	touch.enable(false)
	puzzle_mask=5 if stage==5 else 0
	modal=overlay()
	var data: Dictionary=Puzzles.THIRD[stage]
	panel(modal,Vector2(100,36),Vector2(760,466))
	label(modal,str(data.title).to_upper(),Vector2(125,48),Vector2(710,34),24)
	var clue:=label(modal,str(data.clue),Vector2(125,86),Vector2(710,42),17)
	clue.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	puzzle_art=Visuals.new()
	puzzle_art.game=self
	puzzle_art.mode="puzzle"
	puzzle_art.position=Vector2(125,130)
	puzzle_art.size=Vector2(710,195)
	modal.add_child(puzzle_art)
	if stage==1:
		puzzle_art.mouse_filter=Control.MOUSE_FILTER_STOP
		puzzle_art.gui_input.connect(mirror_click)
	for i in range(data.options.size()):
		var cols:=3 if stage in [2,3] else 2
		var bw:=710.0/cols
		button(modal,str(data.options[i]),Vector2(125+(i%cols)*bw,330+int(i/float(cols))*38),Vector2(bw-7,34),third_option.bind(i))
	puzzle_status=label(modal,"",Vector2(125,408),Vector2(710,25),15,Color("e3c28d"))
	if stage in [1,3,5]: button(modal,"Confirmar",Vector2(125,441),Vector2(220,36),confirm_third)
	button(modal,"Reiniciar",Vector2(355,441),Vector2(220,36),reset_third)
	button(modal,"Voltar",Vector2(585,441),Vector2(245,36),close_third)
	refresh_third()
	if is_junyor(): label(modal,"Dica: "+THIRD_HINTS[stage],Vector2(125,478),Vector2(710,22),13,Color("e4d3a4"))

func third_option(index: int) -> void:
	if state!="puzzle": return
	var data: Dictionary=Puzzles.THIRD[stage]
	if stage in [1,3]:
		puzzle_mask=puzzle_mask ^ (1<<index)
		refresh_third()
	elif stage==5:
		puzzle_mask=puzzle_mask ^ int(data.masks[index])
		refresh_third()
	elif index==int(data.solution): finish_third()
	else: puzzle_status.text=str(data.wrong)

func refresh_third() -> void:
	if is_instance_valid(puzzle_art): puzzle_art.queue_redraw()
	if stage==3:
		puzzle_status.text="Esquerda: 9,7 kg | Direita: %s kg" % ("%.1f" % (weight_total()/10.0)).replace(".",",")
	elif stage==5:
		var lights: Array[String]=[]
		for i in range(4): lights.append("%d: %s" % [i+1,"ACESA" if (puzzle_mask & (1<<i))!=0 else "apagada"])
		puzzle_status.text="  |  ".join(lights)
	else: puzzle_status.text="Observe a trajetória do feixe."

func weight_total() -> int:
	var total:=0
	for i in range(Puzzles.THIRD[3].weights.size()):
		if (puzzle_mask & (1<<i))!=0: total+=int(Puzzles.THIRD[3].weights[i])
	return total

func reset_third() -> void:
	puzzle_mask=5 if stage==5 else 0
	refresh_third()

func confirm_third() -> void:
	var valid:=false
	if stage==1: valid=puzzle_mask==3
	elif stage==3: valid=weight_total()==97
	elif stage==5: valid=puzzle_mask==15
	if valid: finish_third()
	else:
		refresh_third()
		puzzle_status.text+=" — Ainda não."

func close_third() -> void:
	modal.queue_free()
	state="play"
	touch.enable(mobile)

func finish_third() -> void:
	third_solved=true
	if stage==1: farol_glow=true
	puzzle_round=3
	gate_open=true
	var healed:=MAX_HP-hp
	hp=MAX_HP
	close_third()
	show_reward("ENIGMA 3/3 RESOLVIDO",healing_reward(healed)+" Passagem liberada.")
	play_sound(preload("res://assets/audio/rune.wav"))
	show_notice("3/3 enigmas resolvidos. A passagem está aberta.",4)


func update_hud() -> void:
	objective_label.show()
	rune_clue_label.hide()
	info_label.text = player_name+"  /  "+Teams.DATA[team].name
	info_label.add_theme_color_override("font_color",team_color.lightened(0.37))
	info_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	hp_bar.value = hp
	battery_label.text="Luz: %d%%  /  Golpe: %s" % [int(battery),"pronto" if attack_cd<=0 else "aguarde"]
	var has_special := special_name() in ["rafinha","mafe","arthur","tiaguinho"]
	touch.set_context(has_special and stage>0 and not transition,kick_cd<=0,lantern_on)
	if combat.active(self):
		battery_label.text="Luz %d%% / Golpe %d / R %d%%" % [int(battery),combat.step,int(combat.charge)]
		touch.set_radiance(true,combat.charge>=100)
	else:
		touch.set_radiance(false,false)
		if has_special and not mobile: battery_label.text += "  / Q"
	if transition:
		objective_label.text="ENTRE FASES / "+str(world.region.title)+"\nExplore se desejar ou siga até a próxima região."
		prompt_label.text=""
		for item in transition_items:
			if not item.taken and player_pos.distance_to(item.pos)<68: prompt_label.text=("[AÇÃO]" if mobile else "[E]")+" Examinar "+reference_display(item)
		return
	var action := "AÇÃO" if mobile else "E"
	prompt_label.text = ""
	if stage==0:
		objective_label.text = "FASE 0 / TUTORIAL %d/9\n%s" % [mini(tutorial_step+1,9),Tutorial.instruction(tutorial_step,mobile)]
		if tutorial_step==Tutorial.DONE: objective_label.text="FASE 0 / TUTORIAL CONCLUÍDO\nAtravesse o portão e siga pela trilha."
		elif tutorial_step in [1,2,7,8] and tutorial_near(tutorial_step): prompt_label.text="["+action+"] "+Tutorial.action_label(tutorial_step)
		return
	var goal: String=""
	if stage>=3 and puzzle_round<3 and not gate_open:
		var active_id: String=LearningData.PHASES[stage][puzzle_round]
		goal="Explore a próxima clareira: "+str(LearningData.TITLES[active_id])
		if active_id=="E10":
			goal="Procure fragmentos antigos nas margens da trilha (%d/3)." % field_pages.size() if field_pages.size()<3 else "Retorne ao livro central para reunir os fragmentos."
			for i in range(3):
				if not field_pages.has(i) and player_pos.distance_to(field_page_position(i))<65: prompt_label.text="["+action+"] Recolher página"
		if active_id=="E15":
			goal=memory_goal()
			prompt_label.text=memory_prompt(action)
		elif active_id=="E18":
			goal="Consulte o alfabeto na placa da trilha; decifre a mensagem na próxima clareira."
			if player_pos.distance_to(morse_reference_position())<95: prompt_label.text="["+action+"] Consultar alfabeto Morse"
			elif player_pos.distance_to(learning_position())<90: prompt_label.text="["+action+"] Examinar mensagem Morse"
		elif active_id=="E19":
			goal="Empurre o bloco por trás até a placa dourada. Use a alavanca para reiniciar."
			if player_pos.distance_to(field_block_position())<65: prompt_label.text="["+action+"] Empurrar bloco"
			elif player_pos.distance_to(learning_position()+Vector2(-155,125))<62: prompt_label.text="["+action+"] Reiniciar bloco"
		elif active_id=="E14" and not field_remedy:
			goal="Encontre o remédio e leve-o ao viajante."
			if player_pos.distance_to(learning_position()+Vector2(-108,45))<70: prompt_label.text="["+action+"] Recolher remédio"
		elif player_pos.distance_to(learning_position())<90 and prompt_label.text.is_empty(): prompt_label.text="["+action+"] Resolver desafio"
		objective_label.text="FASE "+Teams.PHASES[stage-1]+" / Desafio "+str(puzzle_round+1)+"/3\n"+str(LearningData.TITLES[active_id])+" / Livro "+str(learning_words.size())+"/12\n"+goal
		return
	if stage==2 and puzzle_round<2:
		var target:=learning_position()
		var d:=target-player_pos
		var bearing:="leste" if d.x>0 else "oeste"
		if absf(d.x)<100 and absf(d.y)>100: bearing=""
		if absf(d.y)>100: bearing=(("norte" if d.y<0 else "sul") if bearing=="" else (["nordeste","noroeste","sudeste","sudoeste"][(2 if d.y>0 else 0)+(1 if d.x<0 else 0)]))
		var mission:="Ponte Submersa" if puzzle_round==0 else "O Código das Águas"
		objective_label.text="FASE II / A Insegurança / %d de 4\n%s / %s" % [puzzle_round+1,mission,bearing if d.length()>=125 else "ruínas próximas"]
		if d.length()<125: prompt_label.text="["+action+"] "+mission
		return
	if stage==2 and puzzle_round==2 and not gate_open:
		var delta_site:=learning_position()-player_pos
		var hint_direction:="leste" if delta_site.x>0 else "oeste"
		if absf(delta_site.y)>absf(delta_site.x): hint_direction="sul" if delta_site.y>0 else "norte"
		goal=("Luz e Sombra" if mirror_done else "O Espelho da Verdade")+" / "+(hint_direction if delta_site.length()>=110 else "chegamos")
		if player_pos.distance_to(learning_position())<110: prompt_label.text="["+action+"] Resolver desafio"
		objective_label.text="FASE II / A Insegurança / "+("4" if mirror_done else "3")+" de 4 / Livro "+str(learning_words.size())+"/12\n"+goal
		return
	if stage==5 and boss_announced:
		goal="Enfrente a Dúvida — o dragão."
		if final_mode==1: goal="Lute ao lado das outras equipes."
		if final_mode==2: goal="Reúna-se no círculo e ore. %d%%" % int(prayer_progress/5.0*100)
	elif stage==4 and guardian_solved: goal="3/3 / Siga pela trilha revelada."
	elif stage==4 and puzzle_round>=3 and not predator_defeated:
		goal="3/3 / "+("Enfrente "+Narrative.BOSSES[stage]+"." if boss_announced else "Siga até a clareira a leste.")
	elif stage==4 and gate_open:
		goal="3/3 / Encontre o Guardião da Passagem."
		if player_pos.distance_to(world.guardian_position())<112: prompt_label.text="["+action+"] Responder ao Guardião"
	elif boss_announced: goal="Enfrente "+Narrative.BOSSES[stage]+"."
	elif gate_open: goal="3/3 / Siga a leste"+(" e atravesse a ponte." if stage==3 else ".")
	elif puzzle_round<2:
		var data: Dictionary=Puzzles.sequence(stage,puzzle_round)
		goal="Etapa %d — Inscrições (%d de %d)\n%s" % [puzzle_round+1,lit_runes.size(),data.order.size(),data.clue]

		var points: Array=world.puzzle_positions()
		for i in range(points.size()):
			if player_pos.distance_to(points[i])<65:
				prompt_label.text="["+action+"] Examinar: "+str(data.names[i])
				break
	else:
		goal="2/3 / Procure o último desafio: "+str(Puzzles.THIRD[stage].title)
		if player_pos.distance_to(world.third_position())<84: prompt_label.text="["+action+"] Resolver desafio"
	objective_label.text="FASE "+Teams.PHASES[stage-1]+"  /  Enigmas: "+("4 de 4" if stage==2 else str(mini(puzzle_round,3))+" de 3")+"\n"+goal.replace("3/3 / ","").replace("2/3 / ","")
	if stage==1 and puzzle_round<2 and not gate_open:
		objective_label.hide()
		rune_clue_label.text=rune_words.sub(objective_label.text,"[color=#FF6262]$0[/color]",true)
		rune_clue_label.show()



func show_notice(text: String, duration: float) -> void:
	notice_label.text = text
	notice_time = duration

func healing_reward(healed: int) -> String:
	return "+%d HP recuperados." % healed if healed>0 else "Vida já estava completa."

func show_reward(title: String, description: String) -> void:
	reward_queue.append({"title":title,"body":description})
	if reward_time<=0: next_reward()

func next_reward() -> void:
	if reward_queue.is_empty():
		reward_panel.hide()
		reward_time=0.0
		return
	var entry: Dictionary=reward_queue.pop_front()
	reward_title.text=str(entry.title)
	reward_body.text=str(entry.body)
	reward_time=5.0
	reward_panel.show()

func update_rewards(delta: float) -> void:
	if reward_time<=0: return
	reward_time-=delta
	if reward_time<=0: next_reward()

func play_sound(stream: AudioStream, pitch:float=1.0) -> void:
	if sound_enabled:
		sfx.pitch_scale=pitch
		sfx.stream = stream
		sfx.volume_db = effects_volume
		sfx.play()

func toggle_pause() -> void:
	if state != "play": return
	if paused:
		paused = false
		if is_instance_valid(modal): modal.queue_free()
		touch.enable(mobile)
		return
	paused = true
	moving = false
	touch.enable(false)
	modal = overlay()
	panel(modal,Vector2(300,78),Vector2(360,383))
	var heading := label(modal,"JORNADA PAUSADA",Vector2(300,120),Vector2(360,36),25)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button(modal,"Continuar",Vector2(326,177),Vector2(308,46),toggle_pause)
	button(modal,"Som: "+("ligado" if sound_enabled else "desligado"),Vector2(326,235),Vector2(308,46),toggle_sound)
	button(modal,"Salvar e voltar ao menu",Vector2(326,293),Vector2(308,46),return_to_menu)
	button(modal,"Salvar e continuar",Vector2(326,353),Vector2(308,46),func(): write_checkpoint(); toggle_pause())
	button(modal,"Configurações",Vector2(326,407),Vector2(308,42),func(): modal.queue_free(); show_settings(true))

func toggle_sound() -> void:
	sound_enabled = not sound_enabled
	ambient.stream_paused = not sound_enabled

	if sound_enabled and not ambient.playing: ambient.play()
	if not sound_enabled: sfx.stop()
	elif not music.playing: music.play()
	save_preferences()
	toggle_pause()
	toggle_pause()

func show_defeat() -> void:
	state = "defeat"
	moving = false
	touch.enable(false)
	hp_bar.value = 0
	modal = overlay()
	var l := label(modal,"A ESCURIDÃO TE ALCANÇOU",Vector2(0,135),Vector2(960,70),37,Color("c28c9e"))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var sub := label(modal,"Ainda não acabou. Retome o último marco seguro desta fase.",Vector2(0,220),Vector2(960,32),18)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button(modal,"Tentar novamente",Vector2(315,295),Vector2(330,50),retry_phase)
	button(modal,"Menu",Vector2(315,360),Vector2(330,50),show_menu)

func finish_phase() -> void:
	var next := stage+1
	start_dialogue([[Narrative.BOSSES[stage],"…"],[companion_name,Narrative.OUTROS[stage]]],start_transition.bind(next))

func finish_journey() -> void:
	if final_cell_pending or final_cell_released: return
	final_mode=3
	final_cell_pending=true
	for e in enemies:
		if e.kind=="dragon":
			dragon_ashes_pos=e.pos
			dragon_ashes=3.0
		e.hp = 0
	start_dialogue([["Todos","Senhor, não confiamos apenas em nossas forças. Guia-nos em teu caminho. Dá-nos coragem, perdão e esperança. Amém."],["Narrador","O dragão perde a forma. Suas escamas se desfazem em cinzas, e a luz começa a voltar."],[companion_name,"Eu achei que precisava esconder o que estava sentindo. Obrigado por não me deixar para trás."],["Equipe "+Teams.DATA[team].name,"Nenhum de nós precisava terminar essa jornada sozinho."],["Narrador","Melhor é serem dois do que um… se um cair, o outro levanta seu companheiro. — Eclesiastes 4:9–10"],["Narrador","A saída da cela permanece fechada. O que vocês aprenderam durante a jornada será a chave."]],open_final_cell)
	write_checkpoint()

func show_cinema(mode: String) -> void:
	cinema.reset_scene(mode)
	cinema.show()

func hide_cinema() -> void:
	if is_instance_valid(cinema): cinema.hide()

func start_epilogue() -> void:
	play_music(6)
	show_cinema("ending")
	start_dialogue([["Narrador","Ao amanhecer, os oito amigos chegam à colina. Lá embaixo, o acampamento continua."],[companion_name,"Finalmente... chegamos. Olha, o acampamento!"],[Teams.DATA[(team+1)%4].name,"Pera... que fumaça é aquela?"],[Teams.DATA[(team+2)%4].name,"Oxi! Por que o Bruno tá correndo pra cá???"],["Bruno","SOCORRO!!!"]],finish_epilogue)

func finish_epilogue() -> void:
	hide_cinema()
	completed=true
	write_checkpoint()
	save_achievements()
	state="final_credits"
	touch.enable(false)
	hud.hide()
	final_credits_time=0.0
	final_credits_started=false
	final_credits_done=false
	final_credits_root=overlay()
	var black:=final_credits_root.get_child(0) as ColorRect
	black.color=Color.BLACK
	var title:=label(final_credits_root,"CONTINUA...",Vector2(0,220),Vector2(960,80),54,Color("e9d7b4"))
	title.name="Continua"
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	credits_roll=Control.new()
	credits_roll.position=Vector2(0,550)
	final_credits_root.add_child(credits_roll)
	var lines: Array=[["OFERECIMENTO","Pega aí"],["DISTRIBUIÇÃO","Tira uma foto e posta no status"],["APOIO","Minha mãe"],["AGRADECIMENTOS","A Deus"],["EQUIPE DE DESENVOLVIMENTO","ChatGPT e Davi"],["EQUIPE DE ÁUDIO","ChatGPT e Davi"],["EQUIPE DE MÍDIA","ChatGPT e Davi"],["Direção de Arte:","Claude Code, equipe de arte, Davi Machado e ChatGPT."]]
	for i in range(lines.size()):
		var heading:=label(credits_roll,lines[i][0],Vector2(0,i*125),Vector2(960,32),19,Color("d4b479"))
		heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		var person:=label(credits_roll,lines[i][1],Vector2(0,i*125+36),Vector2(960,45),25 if i==7 else 29,Color("f1e5d4"))
		person.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	credits_roll.hide()

func update_final_credits(delta: float) -> void:
	if final_credits_done: return
	final_credits_time+=delta
	if final_credits_time<3.0: return
	if not final_credits_started:
		final_credits_started=true
		final_credits_root.get_node("Continua").hide()
		credits_roll.show()
	credits_roll.position.y=550.0-(final_credits_time-3.0)*45.0
	if credits_roll.position.y< -1050.0: finish_final_credits()

func finish_final_credits() -> void:
	if final_credits_done: return
	final_credits_done=true
	if is_instance_valid(final_credits_root): final_credits_root.queue_free()
	show_ending()

func show_ending() -> void:
	play_music(6)
	state="complete"
	if is_instance_valid(menu_root): menu_root.queue_free()
	hud.hide()
	completed=true
	write_checkpoint()
	save_achievements()
	touch.enable(false)
	bubble_panel.hide()
	modal=overlay()
	panel(modal,Vector2(125,45),Vector2(710,450))
	label(modal,"O AMANHECER / SUA JORNADA",Vector2(150,65),Vector2(660,45),30,Color("e3ca9f"))
	label(modal,player_name+" / "+Teams.DATA[team].name+" | 15/15 enigmas | 5/5 bosses",Vector2(150,115),Vector2(660,35),18)
	label(modal,"Tempo ativo: %d min | Minions: %d | Referências: %d/9" % [int(journey_seconds/60),defeated_count,discoveries.size()],Vector2(150,150),Vector2(660,30),17)
	for i in range(REFERENCES.size()):
		label(modal,("✓ " if discoveries.has(REFERENCES[i]) else "— ")+ (REFERENCES[i] if discoveries.has(REFERENCES[i]) else "Referência não encontrada"),Vector2(165+(i%2)*335,185+int(i/2.0)*31),Vector2(330,30),16)
	label(modal,"Quatro equipes. Uma jornada. Uma fé.",Vector2(150,350),Vector2(660,40),22,Color("e3ca9f"))
	button(modal,"Voltar ao menu",Vector2(315,420),Vector2(330,44),show_menu)

func write_checkpoint() -> void:
	if organizer_mode or restoring_checkpoint: return
	var cfg := ConfigFile.new()
	cfg.set_value("journey","name",player_name)
	cfg.set_value("journey","journey_id",journey_id)
	cfg.set_value("journey","team",team)
	cfg.set_value("journey","stage",stage)
	cfg.set_value("journey","female",female)
	cfg.set_value("journey","original_art",illustrated_avatar)
	cfg.set_value("journey","skin",skin_index)
	cfg.set_value("journey","hair_style",hair_style)
	cfg.set_value("journey","hair_color",hair_color)
	cfg.set_value("journey","intercession_used",intercession_used)
	cfg.set_value("journey","battery",battery)
	cfg.set_value("journey","inventory",inventory)
	cfg.set_value("journey","bible_used",bible_used)
	cfg.set_value("journey","discoveries",discoveries)
	cfg.set_value("journey","pickups",pickups)
	cfg.set_value("journey","completed",completed)
	cfg.set_value("journey","learning_words",learning_words)
	cfg.set_value("journey","final_cell_pending",final_cell_pending or final_cell_released)
	cfg.set_value("journey","manjar_eaten",manjar_eaten)
	cfg.set_value("journey","manjar_debt",manjar_debt)
	cfg.set_value("journey","manjar_paid",manjar_paid)
	cfg.set_value("journey","defeated",defeated_count)
	cfg.set_value("journey","seconds",journey_seconds)
	cfg.set_value("journey","transition_next",transition_next if transition else 0)
	cfg.set_value("journey","transition_hp",hp if transition else MAX_HP)
	cfg.set_value("journey","transition_pos",player_pos if transition else Vector2.ZERO)
	cfg.set_value("journey","prayer_seed",prayer_seed)
	cfg.set_value("journey","prayer_collected",prayer_collected)
	if state in ["defeat","scripted_loss","intercession","bible_life"] or hp<=0: return
	if predator_defeated and stage in [1,2,3] and not transition:
		cfg.set_value("journey","transition_next",stage+1)
		cfg.set_value("journey","transition_hp",hp)
	else: Checkpoints.store_fields(self,cfg)
	var err := Checkpoints.commit(cfg,save_path)
	if err==OK and Checkpoints.mirror_json(cfg,save_path)!=OK: push_warning("Falha ao gravar a cópia JSON da jornada.")
	if boss_checkpoint_pending and err==OK:
		var boss_err:int=Checkpoints.commit(cfg,save_path+".boss")
		if boss_err!=OK: push_warning("Checkpoint da arena não foi gravado.")
	if err != OK:
		show_notice("Falha ao salvar. Verifique o espaço disponível.",5)
		push_warning("Não foi possível gravar o checkpoint: %s" % err)

func load_checkpoint(override_source:String="") -> void:
	var cfg := ConfigFile.new()
	var source:=save_path if override_source.is_empty() else override_source
	if source==SAVE_PATH and not FileAccess.file_exists(source) and not FileAccess.file_exists(source+".bak") and not FileAccess.file_exists(source+".json"): source=LEGACY
	if cfg.load(source)!=OK or not cfg.has_section("journey"):
		cfg=ConfigFile.new()
		if not Checkpoints.recover_json(cfg,source) and (cfg.load(source+".bak")!=OK or not cfg.has_section("journey")):
			OS.alert("Não foi possível ler o salvamento e a cópia de segurança.","Jornada")
			return
	trail_seen.clear()
	visited_beacons.clear()
	clue_levels.clear()
	journey_id=str(cfg.get_value("journey","journey_id","legacy-"+str(cfg.get_value("journey","name","Viajante"))))
	var exact:bool=cfg.get_value("state","format",0)==1
	player_name = str(cfg.get_value("journey","name","Viajante"))
	team = clampi(int(cfg.get_value("journey","team",0)),0,3)
	female=bool(cfg.get_value("journey","female",false))
	skin_index=clampi(int(cfg.get_value("journey","skin",1)),0,5)
	hair_style=clampi(int(cfg.get_value("journey","hair_style",0)),0,6)
	hair_color=clampi(int(cfg.get_value("journey","hair_color",0)),0,4)
	illustrated_avatar=bool(cfg.get_value("journey","original_art",illustrated_avatar and hair_style==0 and hair_color==0 and skin_index==1))
	intercession_used=bool(cfg.get_value("journey","intercession_used",false))
	battery=clampf(float(cfg.get_value("journey","battery",100.0)),0,100)
	inventory.assign(cfg.get_value("journey","inventory",["Lanterna"]))
	bible_used=bool(cfg.get_value("journey","bible_used",false))
	discoveries.assign(cfg.get_value("journey","discoveries",[]))
	pickups.assign(cfg.get_value("journey","pickups",[]))
	completed=bool(cfg.get_value("journey","completed",false))
	learning_words=cfg.get_value("journey","learning_words",{})
	final_cell_pending=bool(cfg.get_value("journey","final_cell_pending",false))
	final_cell_released=false
	manjar_eaten=bool(cfg.get_value("journey","manjar_eaten",false))
	manjar_debt=int(cfg.get_value("journey","manjar_debt",0))
	manjar_paid=bool(cfg.get_value("journey","manjar_paid",false))
	defeated_count=int(cfg.get_value("journey","defeated",0))
	journey_seconds=float(cfg.get_value("journey","seconds",0.0))
	organizer_mode=false
	prayer_seed=int(cfg.get_value("journey","prayer_seed",randi_range(1,2147000000)))
	prayer_collected.assign(cfg.get_value("journey","prayer_collected",[]))
	# A fase recomeça, inclusive a cobrança do manjar se já houve encontro com o chefe.
	if manjar_paid and not completed: manjar_paid=false
	if special_name()=="bruno":
		bruno_screen()
		return
	apply_team()
	water_code=""
	water_attempts.clear()
	has_book=false
	var saved_stage:=clampi(int(cfg.get_value("journey","stage",0)),0,5)
	restoring_checkpoint=true
	restore_book_through(saved_stage if final_cell_pending else saved_stage-1)
	var next:=clampi(int(cfg.get_value("journey","transition_next",0)),0,5)
	if completed:
		stage=saved_stage
		transition=false
		show_ending()
	elif final_cell_pending and saved_stage==5:
		begin_stage(5)
		final_mode=3
		boss_announced=true
		gate_open=true
		third_solved=true
		puzzle_round=3
		player_pos=world.prayer_position()
		companion_pos=player_pos-Vector2(45,0)
		camera.position=player_pos
		enemies.clear()
		rescue.assign(cfg.get_value("state","rescue",[]))
		if rescue.size()!=6: rescue=make_rescue_party(player_pos,team)
		if cfg.get_value("state","final_cell_released",false):
			final_cell_pending=false
			final_cell_released=true
			start_epilogue()
		else: open_final_cell()
	elif next>=2:
		begin_stage(next-1)
		start_transition(next)
		hp=clampi(int(cfg.get_value("journey","transition_hp",MAX_HP)),1,MAX_HP)
		var saved_pos: Vector2=cfg.get_value("journey","transition_pos",world.start_position())
		if world.walkable(saved_pos): player_pos=saved_pos
		companion_pos=player_pos
		camera.position=player_pos
		camera.reset_smoothing()
		update_hud()
	elif saved_stage>0 and not exact: enter_phase(saved_stage)
	elif exact: begin_stage(saved_stage)
	else: begin_stage(0)
	if exact and not completed and not final_cell_pending and not final_cell_released:
		Checkpoints.restore(self,cfg)
		if stage==5 and (third_solved or boss_announced): restore_book_through(5)
		if stage==5 and final_mode>=2: play_music(6)
	restoring_checkpoint=false
	write_checkpoint()
	party.reset(self)
	show_notice("Checkpoint restaurado.",4)

# Provocações: sorteio sem reposição, vinculadas à posição do inimigo.
func take_line(pool: Array, key: String) -> String:
	if pool.is_empty():
		pool.append_array(bank.get(key,["Ainda não compreendeste."]))
		pool.shuffle()
	var previous:=last_guardian if key=="guardian" else last_speech
	if pool.size()>1 and str(pool.back())==previous:
		var swap: Variant=pool[0]
		pool[0]=pool.back()
		pool[pool.size()-1]=swap
	var result:=str(pool.pop_back())
	if key=="guardian": last_guardian=result
	else: last_speech=result
	return result

func trigger_taunt() -> void:
	if bubble_time>0: return
	var closest: Dictionary = {}
	var best := 310.0
	for e in enemies:
		if e.hp<=0 or (e.boss and not boss_announced): continue
		var d: float = player_pos.distance_to(e.pos)
		if d<best:
			closest=e
			best=d
	if pending_humor and stage<=2:
		pending_humor=false
		bubble_ally=true
		bubble_enemy={}
		var jokes: Array = bank.get("humor",[])
		if not jokes.is_empty():
			show_bubble(str(jokes[joke_count % jokes.size()]))
			joke_count+=1
		return
	if closest.is_empty():
		if stage==4: show_notice(take_line(speech_pool,str(stage)),3.5)
		return
	bubble_enemy=closest
	bubble_ally=false
	show_bubble(take_line(speech_pool,str(stage)))
	if stage<=2 and (joke_count==0 or randf()<0.5): pending_humor=true

func show_bubble(text: String) -> void:
	bubble_text.text=adapt_dialogue(text,companion_name if bubble_ally else "Inimigo")
	bubble_text.add_theme_color_override("font_color",Color("dcd0ef") if bubble_ally else Color("efc4c7"))
	bubble_time=clampf(3.0+text.length()*0.045,3.5,7.0)
	bubble_panel.show()

func update_bubble(delta: float) -> void:
	if state!="play" or paused or bubble_time<=0:
		bubble_panel.hide()
		return
	bubble_time-=delta
	if not bubble_ally and bubble_enemy.is_empty():
		bubble_panel.hide()
		return
	var p: Vector2=companion_pos if bubble_ally else bubble_enemy.pos
	var pos: Vector2=world.get_global_transform_with_canvas()*p
	if pos.x<0 or pos.x>VIEW.x or pos.y<0 or pos.y>VIEW.y:
		bubble_panel.hide()
		return
	bubble_panel.position=Vector2(clampf(pos.x-145,4,VIEW.x-294),clampf(pos.y-(190 if not bubble_ally and bubble_enemy.get("kind","")=="dragon" else (165 if not bubble_ally and bubble_enemy.get("boss",false) else 112)),103,VIEW.y-90))
	bubble_panel.show()

func conditional_taunt(key: String) -> void:
	if used_conditionals.has(key) or key==last_conditional or conditional_cd>0 or stage==0 or bubble_time>0 or transition: return
	last_conditional=key
	conditional_cd=5.0
	var phrases: Dictionary=bank.get("conditional",{})
	if not phrases.has(key): return
	var closest: Dictionary={}
	var best:=300.0
	for e in enemies:
		if e.hp<=0 or (e.boss and not boss_announced): continue
		var d: float=player_pos.distance_to(e.pos)
		if d<best:
			best=d
			closest=e
	if not closest.is_empty():
		used_conditionals.append(key)
		bubble_ally=false
		bubble_enemy=closest
		show_bubble(str(phrases[key]))
	else: show_notice(str(phrases[key]),3.5)

func show_guardian() -> void:
	state="guardian"
	moving=false
	touch.enable(false)
	modal=overlay()
	panel(modal,Vector2(180,100),Vector2(600,365),Color(0.12,0.07,0.10,0.98))
	label(modal,"GUARDIÃO DA BIFURCAÇÃO",Vector2(206,119),Vector2(550,28),17,Color("c8a38a"))
	guardian_label=label(modal,"Qual é o caminho?",Vector2(206,160),Vector2(548,82),25)
	guardian_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	button(modal,"← Esquerda",Vector2(206,256),Vector2(264,52),answer_guardian.bind("esquerda"))
	button(modal,"Direita →",Vector2(490,256),Vector2(264,52),answer_guardian.bind("direita"))
	label(modal,"Outra resposta...",Vector2(206,363),Vector2(400,24),14,Color("a895a3"))
	guardian_input=LineEdit.new()
	guardian_input.position=Vector2(206,393)
	guardian_input.size=Vector2(425,42)
	guardian_input.placeholder_text="Escreva aqui..."
	guardian_input.max_length=120
	modal.add_child(guardian_input)
	guardian_input.text_submitted.connect(answer_guardian)
	button(modal,"Enviar",Vector2(642,393),Vector2(112,42),func(): answer_guardian(guardian_input.text))
	label(modal,THIRD_HINTS[4],Vector2(206,438),Vector2(550,25),13,Color("e4d3a4"))

func answer_guardian(answer: String) -> void:
	if answer.strip_edges().is_empty(): return
	if not Narrative.correct_answer(answer):
		guardian_label.text=take_line(guardian_pool,"guardian")
		guardian_input.clear()
		return
	guardian_solved=true
	third_solved=true
	puzzle_round=3
	modal.queue_free()
	show_reward("ENIGMA 3/3 RESOLVIDO","Passagem oculta revelada.")
	start_dialogue([["Guardião","Enfim, compreendeste. O caminho nunca esteve à esquerda ou à direita."],["Guardião","Eu sou o caminho, e a verdade, e a vida. — João 14:6"],["Guardião","Podes prosseguir. Lembra-te da tua resposta quando tudo aquilo em que acreditas for colocado à prova."]])

func start_scripted_loss() -> void:
	if final_mode!=0 or state!="play": return
	final_mode=1
	hp=0
	state="scripted_loss"
	moving=false
	bubble_panel.hide()
	touch.enable(false)
	modal=overlay()
	var title_loss:=label(modal,"VOCÊ CAIU",Vector2(0,150),Vector2(960,70),52,Color("c58a9c"))
	title_loss.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var sub:=label(modal,"A jornada termina aqui?",Vector2(0,235),Vector2(960,40),21)
	sub.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	button(modal,"Continuar",Vector2(320,320),Vector2(320,52),rescue_arrives)

func make_rescue_party(origin: Vector2, selected_team: int) -> Array[Dictionary]:
	var party: Array[Dictionary]=[]
	for i in range(4):
		if i==selected_team: continue
		for member in range(2):
			var slot: int=party.size()
			var position: Vector2=origin+Vector2(-55+(slot%3)*60,88+int(slot/3.0)*52)
			var identity: int=2+i*2+member
			party.append({"pos":position,"color":Teams.DATA[i].color,"team":i,"identity":identity,"skin":identity%6,"hair":identity%5,"style":4 if member==1 else identity%4,"female":member==1,"attack_cd":0.25+slot*0.18,"attack_fx":0.0,"face":Vector2.RIGHT})
	return party

func rescue_arrives() -> void:
	if state!="scripted_loss": return
	modal.queue_free()
	hp=MAX_HP
	player_pos=world.rescue_position()
	companion_pos=player_pos+Vector2(-40,45)
	invulnerable=4.0
	rescue=make_rescue_party(player_pos,team)
	var lines: Array=[]
	var group_index: int=0
	for i in range(4):
		if i==team: continue
		lines.append([Teams.DATA[i].name,Narrative.RESCUE[group_index]])
		group_index+=1
	for e in enemies:
		if not e.boss: e.hp=0
		if e.boss:
			e.hp=e.max_hp
			e.pos=world.boss_position()
			e.windup=0.0
			e.impact=0.0
			e.recover=0.0
			e.cooldown=1.2
			e.pattern=0
	lines.append([companion_name,"Agora estamos juntos. Não precisamos esconder nossas fraquezas."])
	start_dialogue(lines)

func move_toward_safe(pos: Vector2, target: Vector2, amount: float) -> Vector2:
	var step := (target-pos).limit_length(amount)
	if not world.clear_line(pos,target):
		var routed: Vector2=world.navigation_step(pos,target,amount)
		if routed.length_squared()>0: step=routed
	return move_actor(pos,step)

func prayer_ally_target(index: int) -> Vector2:
	# Sete posições ao redor do protagonista: Eli e os seis aliados.
	return world.prayer_position()+Vector2.from_angle(-PI/2.0+float(index+1)*TAU/7.0)*82.0

func party_at_prayer() -> bool:
	var center: Vector2=world.prayer_position()
	if rescue.size()!=6 or companion_pos.distance_to(center+Vector2(0,-82))>22: return false
	for i in range(rescue.size()):
		if rescue[i].pos.distance_to(prayer_ally_target(i))>22: return false
	return true

func update_rescue(delta: float) -> void:
	var dragon: Dictionary={}
	if final_mode==1:
		for e in enemies:
			if e.boss and e.hp>0:
				dragon=e
				break
	for i in range(rescue.size()):
		var ally: Dictionary=rescue[i]
		ally.attack_cd=maxf(0.0,float(ally.attack_cd)-delta)
		ally.attack_fx=maxf(0.0,float(ally.attack_fx)-delta)
		var target: Vector2=prayer_ally_target(i)
		if final_mode==1 and not dragon.is_empty():
			# Seis posições distintas no semicírculo diante do dragão.
			var boss_pos: Vector2=dragon.pos
			var offset: Vector2=Vector2.from_angle(lerpf(0.12,PI-0.12,float(i)/5.0))*108.0
			target=boss_pos+offset
			if not world.walkable(target):
				target=world.boss_position()+offset
		var pos: Vector2=ally.pos
		ally.pos=move_toward_safe(pos,target,150*delta)
		party.animate(ally,pos)
		if final_mode==1 and not dragon.is_empty():
			var boss_pos: Vector2=dragon.pos
			var current: Vector2=ally.pos
			if not ally.moving: ally.face=current.direction_to(boss_pos)
			if ally.attack_cd<=0.0 and current.distance_to(boss_pos)<125.0 and world.clear_line(current,boss_pos) and player_pos.distance_to(boss_pos)<155.0 and world.clear_line(player_pos,boss_pos):
				ally.attack_cd=1.5
				ally.attack_fx=0.22
				# Preserva o total de 12 HP por ciclo dos seis reforços.
				damage_enemy(dragon,2)
				if state!="play": return

func begin_prayer() -> void:
	if final_mode!=1: return
	final_mode=2
	attack_pending=0.0
	attack_cd=0.0
	combat.reset()
	play_music(6)
	dragon_prayer_clock=0.0
	for e in enemies:
		if e.kind=="dragon":
			e.windup=0.0
			e.impact=0.0
	prayer_progress=0.0
	hp=MAX_HP
	start_dialogue([["A Dúvida","Vocês ainda esperam vencer pelas próprias forças?"],[companion_name,"As armas não são a resposta. Vamos orar juntos."],["Narrador","Aproxime-se do círculo de luz e permaneça com os amigos."]])


func update_dragon(e: Dictionary, delta: float) -> bool:
	e.impact=maxf(0.0,float(e.impact)-delta)
	var p: Vector2=e.pos
	var distance:=p.distance_to(player_pos)
	if e.windup>0.0:
		e.windup=maxf(0.0,float(e.windup)-delta)
		if e.windup>0.0: return true
		var origin: Vector2=e.attack_origin
		var target: Vector2=e.target
		var direction: Vector2=e.attack_dir
		var hit:=false
		var damage:=0
		match str(e.attack_kind):
			"breath":
				hit=Dragon.breath_hit(origin,direction,player_pos) and world.clear_line(origin,player_pos)
				damage=26
			"tail":
				hit=origin.distance_to(player_pos)<Dragon.TAIL_RADIUS and world.clear_line(origin,player_pos)
				damage=22
			"dive":
				if world.walkable(target) and target.distance_to(world.boss_position())<220.0: e.pos=target
				hit=target.distance_to(player_pos)<Dragon.DIVE_RADIUS and world.clear_line(target,player_pos)
				damage=32
		e.impact=0.35
		e.recover=1.15 if final_mode==0 else 1.35
		e.cooldown=1.4 if e.hp<=e.max_hp*0.5 else 1.65
		if hit and not enemy_hit(damage): return false
		return true
	if e.recover>0.0: return true
	if distance>1.0: e.face=p.direction_to(player_pos)
	if e.cooldown<=0.0 and distance<Dragon.BREATH_RANGE and player_pos.distance_to(world.boss_position())<220.0 and world.clear_line(p,player_pos):
		var pattern:=int(e.pattern)%3
		var kind: String=["breath","tail","dive"][pattern]
		if kind=="tail" and distance>Dragon.TAIL_RADIUS: kind="dive"
		e.pattern=int(e.pattern)+1
		e.attack_kind=kind
		e.attack_origin=p
		e.attack_dir=e.face
		e.target=player_pos
		e.windup=1.15 if kind=="dive" else (0.95 if kind=="breath" else 0.65)
		if e.hp<=e.max_hp*0.5: e.windup*=0.88
		if kind=="breath": play_sound(preload("res://assets/audio/dragon_roar.wav"))
		return true
	if distance>105.0:
		# O dragão permanece no jardim; não atravessa a fachada ou o portão.
		var target_pos:=player_pos
		var center: Vector2=world.boss_position()
		if target_pos.distance_to(center)>185.0:
			target_pos=center+(target_pos-center).limit_length(185.0)
		var step:=p.direction_to(target_pos)*minf(76.0*delta,p.distance_to(target_pos))
		e.pos=steer_enemy(p,step,target_pos)
	if ally_cd<=0.0 and companion_pos.distance_to(e.pos)<125.0 and world.clear_line(companion_pos,e.pos):
		ally_cd=2.0
		damage_enemy(e,6)
	return state=="play"

func update_dragon_prayer(delta: float) -> void:
	dragon_prayer_clock+=delta
	var center: Vector2=world.prayer_position()
	for e in enemies:
		if e.kind!="dragon" or e.hp<=0: continue
		var angle:=dragon_prayer_clock*0.8-PI/2.0
		var target:=center+Vector2.from_angle(angle)*145.0
		var p: Vector2=e.pos
		e.pos=p.move_toward(target,260.0*delta)
		var direction: Vector2=e.pos.direction_to(center)
		if direction.length_squared()>0.0: e.face=direction
		e.flash=0.0

func update_predator(e: Dictionary, delta: float) -> bool:
	e.impact=maxf(0.0,float(e.impact)-delta)
	var p: Vector2=e.pos
	var d:=p.distance_to(player_pos)
	var center: Vector2=world.boss_position()
	if e.windup>0.0:
		e.windup=maxf(0.0,float(e.windup)-delta)
		if e.windup>0.0: return true
		var origin: Vector2=e.attack_origin
		var target: Vector2=e.target
		var radius: float=e.attack_radius
		var hit:=false
		match str(e.attack_kind):
			"lunge","rush","stalk","gust":
				var nearest:=Geometry2D.get_closest_point_to_segment(player_pos,origin,target)
				hit=nearest.distance_to(player_pos)<radius and world.clear_line(origin,player_pos)
				if e.attack_kind!="gust":
					for i in range(16):
						var step: Vector2=(target-e.pos).limit_length(12.0)
						e.pos=move_actor(e.pos,step)
			"dive","pounce":
				hit=target.distance_to(player_pos)<radius and world.clear_line(origin,player_pos)
				if world.walkable(target) and world.clear_line(origin,target): e.pos=target
			"howl":
				if not e.summoned:
					e.summoned=true
					# Defer array insertion until update_enemies finishes iterating.
					call_deferred("summon_wolves",e,stage)
			_:
				hit=origin.distance_to(player_pos)<radius and world.clear_line(origin,player_pos)
		e.impact=0.25
		e.recover=float(e.attack_recovery)
		e.cooldown=(0.9 if stage in [1,4] else 1.2)*(0.82 if e.hp<=e.max_hp*0.5 else 1.0)
		if hit and not enemy_hit(Predators.incoming(int(e.attack_damage),team,stage,true)): return false
		return true
	if e.recover>0.0: return true
	if d>1.0: e.face=p.direction_to(player_pos)
	var patterns: Array=Predators.PATTERNS[e.kind]
	if e.cooldown<=0.0 and d<230.0 and world.clear_line(p,player_pos):
		# Cycle through the animal's own patterns; never repeat a spent summon.
		for i in range(patterns.size()):
			var idx: int=(int(e.pattern)+i)%patterns.size()
			var a: Array=patterns[idx]
			if d>float(a[1]) or (a[0]=="howl" and e.summoned): continue
			e.pattern=(idx+1)%patterns.size()
			e.attack_kind=a[0]
			e.attack_origin=p
			e.attack_radius=a[2]
			e.attack_damage=a[3]
			e.windup=a[4]
			e.attack_recovery=a[5]
			if e.hp<=e.max_hp*0.5:
				e.windup*=0.85
				e.attack_recovery*=0.8
			e.target=player_pos
			if a[0] in ["howl","slam","dive","stalk"]: play_sound(load("res://assets/audio/"+str(e.kind)+".wav"))
			return true
	# Keep the fight near its arena; players can retreat and reapproach.
	var target_pos:=player_pos
	if target_pos.distance_to(center)>145.0: target_pos=center+(target_pos-center).limit_length(145.0)
	if d>65.0 or p.distance_to(center)>150.0:
		var speed: float=[0,130,72,108,145][stage]
		if e.hp<=e.max_hp*0.5: speed*=1.15
		if stage==4 and e.cooldown>0.0 and d<160.0:
			var flank:=target_pos+p.direction_to(player_pos).orthogonal()*55.0
			if flank.distance_to(center)<145.0 and world.walkable(flank): target_pos=flank
		e.pos=steer_enemy(p,(target_pos-p).limit_length(speed*delta),target_pos)
	if ally_cd<=0.0 and companion_pos.distance_to(e.pos)<90.0 and d<110.0 and world.clear_line(companion_pos,e.pos):
		ally_cd=2.0
		damage_enemy(e,6)
	return state=="play"

func summon_wolves(boss: Dictionary, source_stage: int) -> void:
	if stage!=source_stage or stage!=1 or state!="play" or not enemies.has(boss) or boss.hp<=0: return
	var center: Vector2=boss.origin
	for offset in [Vector2(-65,-45),Vector2(65,45)]:
		var pos: Vector2=center+offset
		if minion_alive()<MINION_CAP and world.walkable(pos) and not puzzle_safe(pos) and randf()<0.40: spawn_enemy(pos,false)

func show_intercession() -> void:
	intercession_used=true
	attack_pending=0.0
	balls.clear()
	state="intercession"
	moving=false
	touch.enable(false)
	bubble_panel.hide()
	write_checkpoint()
	modal=overlay()
	var heading:=label(modal,"Seus amigos estavam orando por você.\nSe levante e lute.",Vector2(0,166),Vector2(960,120),30,Color("f3e2b5"))
	heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	button(modal,"LEVANTAR",Vector2(315,320),Vector2(330,52),resume_intercession)

func resume_intercession() -> void:
	modal.queue_free()
	hp=MAX_HP
	invulnerable=5.0
	state="play"
	touch.enable(mobile)
	show_notice("Você recebeu uma segunda chance.",4)

# Somente em marcos concluídos, checkpoints antigos ou salto de teste.
func restore_book_through(last_phase:int) -> void:
	for phase in range(2,last_phase+1):
		for id in LearningData.PHASES[phase]:
			learning_words[id]=LearningData.WORDS[id]

func start_transition(next: int) -> void:
	var relocated:bool=not world.exploration_pocket.is_empty()
	if next==5 and guardian_solved:
		restore_book_through(4)
	transition=true
	combat.reset()
	transition_next=next
	state="play"
	gate_open=true
	enemies.clear()
	balls.clear()
	attack_pending=0.0
	bubble_time=0.0
	world.configure(false)
	player_pos=world.start_position()
	companion_pos=player_pos-Vector2(48,0)
	party.reset(self)
	camera.limit_right=int(world.size.x)
	camera.limit_bottom=int(world.size.y)
	camera.position=player_pos
	camera.reset_smoothing()
	transition_items.clear()
	var legacy: Array=[[],[],["lamp","beard","battery"],["wardrobe","battery"],["bird","bible","battery_extra"],["lion","delight","battery_extra"]][next]
	for entry in world.region.items:
		if entry.id=="inscription" and relocated and next in [2,3,4,5]: continue
		var ref_id: String=entry.id
		var item_name: String=entry.name
		if item_name=="O Leão": item_name="Leão"
		var slot: int=legacy.find(ref_id)
		var key: String="riddle_"+str(next) if ref_id=="inscription" else (str(next)+":"+str(slot) if slot>=0 else str(next)+":"+ref_id)
		transition_items.append({"name":item_name,"pos":world.v(entry.pos),"id":key,"ref_id":ref_id,"taken":pickups.has(key) or discoveries.has(item_name) or (inventory.has(item_name) and item_name not in ["Pilhas","Inscrição opcional"])})
	prepare_prayer_lights()
	update_hud()
	write_checkpoint()

func show_inventory() -> void:
	if stage==0 and tutorial_step==3: advance_tutorial()
	state="inventory"
	moving=false
	touch.enable(false)
	modal=overlay()
	panel(modal,Vector2(80,32),Vector2(800,460))
	Trail.bag(self)

func close_inventory() -> void:
	modal.queue_free()
	state="play"
	prompt_label.show()
	touch.enable(mobile)

func minion_alive() -> int:
	var n:=0
	for e in enemies:
		if not e.boss and e.hp>0: n+=1
	return n

func spawn_candidate(offscreen: bool) -> bool:
	var candidates: Array=world.branches().duplicate()
	for attempt in range(70):
		var path: PackedVector2Array=candidates.pick_random()
		var i:=randi_range(0,path.size()-2)
		var p: Vector2=path[i].lerp(path[i+1],randf_range(0.12,0.88))
		if not world.walkable(p) or puzzle_safe(p) or p.x>world.gate_position().x-115 or p.distance_to(world.boss_position())<230 or p.distance_to(world.start_position())<170: continue
		if p.distance_to(player_pos)<(650.0 if offscreen else 220.0): continue
		var crowded:=false
		for e in enemies:
			if e.hp>0 and p.distance_to(e.pos)<85: crowded=true
		if crowded: continue
		spawn_enemy(p,false)
		return true
	return false

func add_initial_minions() -> void:
	var additional:=maxi(0,MINION_INITIAL-minion_alive())
	for i in range(additional): spawn_candidate(false)

func update_spawns(delta: float) -> void:
	spawn_clock-=delta
	if spawn_clock>0: return
	spawn_clock=randf_range(45,110)
	if minion_alive()>=MINION_CAP: return
	for i in range(enemies.size()-1,-1,-1):
		if not enemies[i].boss and enemies[i].hp<=0 and elapsed-float(enemies[i].get("defeat_at",-999.0))>=0.85: enemies.remove_at(i)
	spawn_candidate(true) # 1 por onda, antes eram 2–3 (média 2,5).

func kick_ball(use_facing: bool = false) -> void:
	if stage==0 or not special_name() in ["rafinha","mafe","arthur","tiaguinho"] or kick_cd>0 or transition or (stage==5 and (final_mode==2 or dragon_reveal>0)): return
	kick_cd=5.0
	var aim:=get_global_mouse_position()-player_pos
	var direction:=aim.normalized() if not use_facing and aim.length()>2 else facing
	balls.append({"pos":player_pos+direction*24,"dir":direction,"life":0.8,"kind":special_name()})
	play_sound(preload("res://assets/audio/strike.wav"))

func update_balls(delta: float) -> void:
	for i in range(balls.size()-1,-1,-1):
		var b: Dictionary=balls[i]
		var next_pos: Vector2=b.pos+b.dir*440.0*delta
		b.life-=delta
		if b.life<=0 or not world.clear_line(b.pos,next_pos):
			balls.remove_at(i)
			continue
		b.pos=next_pos
		for e in enemies:
			if e.hp<=0 or (e.boss and not boss_announced): continue
			if next_pos.distance_to(e.pos)<(60 if e.boss else 25):
				balls.remove_at(i)
				damage_enemy(e,Predators.outgoing(25,team,stage,e.boss))
				break
		if state!="play": return

func adapt_dialogue(text: String, speaker: String) -> String:
	var result:=text
	if not female:
		result=result.replace("seu companheiro","sua companheira").replace("Seu companheiro","Sua companheira").replace("protegê-lo","protegê-la").replace("Ele está atrasando","Ela está atrasando").replace("Você está muito quieto","Você está muito quieta")
		if speaker==companion_name: result=result.replace("sozinho","sozinha").replace("Obrigado","Obrigada")
	else:
		if speaker!=companion_name: result=result.replace("está sozinho","está sozinha").replace("enfrentar isso sozinho","enfrentar isso sozinha")
	return result

func add_camp_background(parent: Control) -> void:
	var art:=Visuals.new()
	art.game=self
	art.mode="camp"
	art.size=VIEW
	parent.add_child(art)
	parent.move_child(art,1)

func play_music(index: int) -> void:
	if music_tracks.is_empty(): return
	index=clampi(index,0,music_tracks.size()-1)
	if cue==index and music.playing: return
	cue=index
	var recycled:=previous_music
	previous_music=music
	music=recycled
	music.stop()
	music.stream=music_tracks[cue]
	music.pitch_scale=1.0
	fade_time=0.0 if previous_music.playing else 1.0
	update_score(0.0)
	music.play()

func update_score(delta:float):
	if cue<0: return
	var combat:=boss_announced and cue>0 and cue<6 and not transition and state=="play"
	var target:=1.0+0.012*cue if combat else 1.0
	music.pitch_scale=move_toward(music.pitch_scale,target,delta*0.025)
	var level:=music_volume+(2.6 if cue==5 else 0.0)
	if state in ["dialogue","learning"] or (cue==6 and final_mode==2): level-=3.0
	fade_time=minf(1.0,fade_time+delta/1.6)
	music.volume_db=level+linear_to_db(maxf(0.0001,fade_time))
	if previous_music.playing:
		previous_music.volume_db=level+linear_to_db(maxf(0.0001,1.0-fade_time))
		if fade_time>=1: previous_music.stop()

func _exit_tree():
	for stream in [sfx,music,previous_music,ambient,prayer_audio]:
		if is_instance_valid(stream): stream.stop()

func show_menu() -> void:
	state="menu"
	paused=false
	hud.hide()
	hide_cinema()
	touch.enable(false)
	if is_instance_valid(modal): modal.queue_free()
	if is_instance_valid(menu_root): menu_root.queue_free()
	menu_root=overlay()
	add_camp_background(menu_root)
	play_music(0)
	panel(menu_root,Vector2(24,35),Vector2(365,465),Color(0.03,0.04,0.06,0.90))
	label(menu_root,"OUTSIDE THE GAME",Vector2(42,52),Vector2(330,45),29,Color("e5d8c2"))
	label(menu_root,"O ENIGMA",Vector2(42,96),Vector2(330,48),38,Color("d3b0ec"))
	button(menu_root,"NOVA JORNADA",Vector2(48,162),Vector2(316,43),confirm_new)
	var resume:=button(menu_root,"CONTINUAR",Vector2(48,214),Vector2(316,43),load_checkpoint)
	resume.disabled=not has_journey()
	button(menu_root,"Jornada %d de 3   ›" % slot,Vector2(420,401),Vector2(245,46),cycle_slot)
	button(menu_root,"CONQUISTAS",Vector2(48,266),Vector2(316,43),show_achievements)
	button(menu_root,"CONFIGURAÇÕES",Vector2(48,318),Vector2(316,43),show_settings)
	button(menu_root,"SAIR",Vector2(48,370),Vector2(316,43),func(): get_tree().quit())
	label(menu_root,"BETA 2.7.0 RC2 / © DAVIZEIRA",Vector2(48,454),Vector2(330,30),15,Color("cbbdcd"))

func collect_reference(item_name: String) -> void:
	if REFERENCES.has(item_name) and not discoveries.has(item_name): discoveries.append(item_name)
	if item_name=="Pilhas": inventory.append(item_name)
	elif item_name in ["Barba de bode","Tordo dourado","Bíblia"] and not inventory.has(item_name): inventory.append(item_name)
	write_checkpoint()
	save_achievements()
	match item_name:
		"Pilhas": show_reward("ITEM ENCONTRADO","Pilhas / recarga de até 55% da bateria.")
		"Bíblia": show_reward("BÔNUS DESBLOQUEADO","Bíblia / mais uma oportunidade de se levantar.")
		"Barba de bode", "Tordo dourado": show_reward("COLECIONÁVEL ENCONTRADO",item_name+" / referência registrada na mochila.")
		"Manjar Turco": show_reward("REFERÊNCIA ENCONTRADA","Manjar Turco / recupera até 15 HP se consumido.")
		_: show_reward("REFERÊNCIA ENCONTRADA",item_name+" / descoberta registrada nas conquistas.")
	match item_name:
		"Guarda-roupa": start_dialogue([[companion_name,"Um guarda-roupa aqui fora? De onde será que veio?"]])
		"Poste de luz": start_dialogue([[companion_name,"Um poste de luz no meio da floresta? Que estranho... parece familiar."]])
		"Manjar Turco":
			if not manjar_eaten: start_dialogue([[player_name,"Olha! Manjar Turco... Recupera um pouco de vida."],[companion_name,"Espera... Manjar Turco? Aqui?"],[companion_name,"Eu não comeria isso. Acho que já deveríamos ter aprendido alguma coisa sobre aceitar presentes no meio de uma floresta."]],manjar_choice)
		_: show_notice("Encontrado: "+item_name,3)

func manjar_choice() -> void:
	state="manjar"
	touch.enable(false)
	modal=overlay()
	panel(modal,Vector2(220,130),Vector2(520,280))
	label(modal,"MANJAR TURCO",Vector2(245,155),Vector2(470,45),28)
	label(modal,"Recupera até 15 pontos de vida.",Vector2(245,215),Vector2(470,40),19)
	button(modal,"Comer",Vector2(245,300),Vector2(220,48),eat_manjar)
	button(modal,"Deixar para trás",Vector2(480,300),Vector2(235,48),close_inventory)

func eat_manjar() -> void:
	if not manjar_eaten:
		var healed:=mini(15,MAX_HP-hp)
		hp+=healed
		manjar_eaten=true
		manjar_debt=healed*2
		write_checkpoint()
		show_notice("+%d HP" % healed,4)
		show_reward("MANJAR TURCO",healing_reward(healed))
	close_inventory()

func use_battery() -> void:
	if not inventory.has("Pilhas") or battery>=100: return
	inventory.erase("Pilhas")
	battery=minf(100,battery+55)
	write_checkpoint()
	modal.queue_free()
	show_inventory()

func show_bible_life() -> void:
	bible_used=true
	write_checkpoint()
	state="intercession"
	moving=false
	attack_pending=0.0
	balls.clear()
	touch.enable(false)
	bubble_panel.hide()
	modal=overlay()
	var msg:=label(modal,"Porque sete vezes cairá o justo e se levantará…\nProvérbios 24:16",Vector2(0,165),Vector2(960,120),26,Color("e8d7ab"))
	msg.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	button(modal,"LEVANTAR MAIS UMA VEZ",Vector2(315,320),Vector2(330,52),resume_intercession)

func retry_phase() -> void:
	var checkpoint:=ConfigFile.new()
	if not organizer_mode and not journey_id.is_empty() and checkpoint.load(save_path+".boss")==OK and str(checkpoint.get_value("journey","journey_id",""))==journey_id and int(checkpoint.get_value("journey","stage",-1))==stage:
		var used_intercession:=intercession_used
		var used_bible:=bible_used
		load_checkpoint(save_path+".boss")
		intercession_used=intercession_used or used_intercession
		bible_used=bible_used or used_bible
		write_checkpoint()
		show_notice("Marco antes do chefe restaurado. Seus enigmas continuam resolvidos.",4)
		return
	if not organizer_mode and checkpoint.load(save_path)==OK and int(checkpoint.get_value("journey","stage",-1))==stage and int(checkpoint.get_value("state","hp",0))>0:
		var used_intercession:=intercession_used
		var used_bible:=bible_used
		load_checkpoint()
		intercession_used=intercession_used or used_intercession
		bible_used=bible_used or used_bible
		hp=maxi(50,hp)
		invulnerable=2.5
		write_checkpoint()
		show_notice("Último salvamento restaurado.",4)
		return
	if stage==5 and manjar_paid: manjar_paid=false
	begin_stage(stage)

func save_achievements() -> void:
	if organizer_mode: return
	var cfg:=ConfigFile.new()
	cfg.load("user://outside_achievements.cfg")
	var all_found: Array=cfg.get_value("references","found",[])
	for item in discoveries:
		if not all_found.has(item): all_found.append(item)
	cfg.set_value("references","found",all_found)
	cfg.save("user://outside_achievements.cfg")

func show_achievements() -> void:
	modal=overlay()
	panel(modal,Vector2(200,32),Vector2(560,476))
	var cfg:=ConfigFile.new()
	cfg.load("user://outside_achievements.cfg")
	var found: Array=cfg.get_value("references","found",[])
	label(modal,"MEMÓRIAS / %d/9" % found.size(),Vector2(225,63),Vector2(510,45),28)
	for i in range(REFERENCES.size()):
		label(modal,"✓ "+REFERENCES[i] if found.has(REFERENCES[i]) else "— Referência desconhecida",Vector2(225,119+i*36),Vector2(510,33),17)
	button(modal,"Voltar",Vector2(325,453),Vector2(310,44),func(): modal.queue_free())

func load_preferences():
	var cfg=ConfigFile.new()
	if cfg.load(prefs_path)==OK:
		for key in PREFS:
			var value=cfg.get_value("options",key,get(key))
			if typeof(value)==typeof(get(key)): set(key,value)
	if save_path==SAVE_PATH:
		slot=clampi(slot,1,3)
		save_path="user://outside_trail_%d.cfg" % slot
	graphics_quality=clampi(graphics_quality,0,3)
	apply_volume()

func apply_volume():
	update_score(0.0)
	ambient.volume_db=nature_volume
	sfx.volume_db=effects_volume
	prayer_audio.volume_db=effects_volume
	AudioServer.set_bus_mute(0,not sound_enabled)

func save_preferences():
	apply_volume()
	var cfg=ConfigFile.new()
	for key in PREFS: cfg.set_value("options",key,get(key))
	if cfg.save(prefs_path)!=OK: push_warning("Falha ao gravar preferências.")

func show_settings(from_pause:bool=false) -> void:
	modal=overlay()
	panel(modal,Vector2(142,26),Vector2(676,487))
	label(modal,"CONFIGURAÇÕES",Vector2(180,47),Vector2(600,44),26,Color("ffd572"))
	for i in range(3):
		var key:String=PREFS[i]
		label(modal,["Efeitos","Ambiente","Música"][i],Vector2(180,102+54*i),Vector2(175,39),18)
		var slider=HSlider.new()
		slider.position=Vector2(350,102+54*i)
		slider.size=Vector2(417,38)
		slider.min_value=-80
		slider.max_value=0
		slider.value=get(key)
		slider.value_changed.connect(func(v): set(key,float(v)); apply_volume())
		modal.add_child(slider)
	var quality=OptionButton.new()
	quality.position=Vector2(350,266)
	quality.size=Vector2(417,42)
	for title in ["Baixa","Média","Alta","Ultra"]: quality.add_item(title)
	quality.select(graphics_quality)
	quality.item_selected.connect(func(idx): graphics_quality=idx)
	modal.add_child(quality)
	label(modal,"Detalhes",Vector2(180,266),Vector2(150,42))
	for i in range(3):
		var box=CheckButton.new()
		var key:String=PREFS[i+4]
		box.text=["Som","Reduzir movimento","Alto contraste"][i]
		box.position=Vector2([175,308,570][i],330)
		box.size=Vector2(125,51)
		box.button_pressed=get(key)
		box.toggled.connect(func(on): set(key,on); apply_volume())
		modal.add_child(box)
	var map_option:=CheckButton.new()
	map_option.text="Minimapa"
	map_option.position=Vector2(468,382)
	map_option.size=Vector2(230,32)
	map_option.button_pressed=minimap_enabled
	map_option.toggled.connect(func(on): minimap_enabled=on)
	modal.add_child(map_option)
	button(modal,"Salvar e voltar",Vector2(187,417),Vector2(584,54),func():
		save_preferences()
		if from_pause:
			modal.queue_free()
			paused=false
			toggle_pause()
		else: show_menu())

func undo_block():
	if Trail.active(self)!="E19" or block_history.is_empty(): return
	var old:Vector2i=block_history.back()
	var pos:=learning_position()+Vector2(-90,-45)+Vector2(old)*48
	if player_pos.distance_to(pos)<28:
		if state=="learning": close_learning()
		show_notice("Afaste-se da casa anterior para desfazer.",3)
		return
	field_block=block_history.pop_back()
	if state=="learning": close_learning()
	write_checkpoint()
	show_notice("Movimento desfeito.",2)

func organizer_prompt() -> void:
	if state not in ["menu","play"] or paused: return
	organizer_origin=state
	state="organizer_pin"
	moving=false
	touch.enable(false)
	modal=overlay()
	panel(modal,Vector2(245,140),Vector2(470,270))
	label(modal,"ORGANIZAÇÃO",Vector2(270,158),Vector2(420,40),25)
	organizer_pin=LineEdit.new()
	organizer_pin.secret=true
	organizer_pin.position=Vector2(270,215)
	organizer_pin.size=Vector2(420,40)
	organizer_pin.placeholder_text="Digite o PIN"
	modal.add_child(organizer_pin)
	organizer_status=label(modal,"",Vector2(270,260),Vector2(420,25),15,Color("e3ba99"))
	organizer_pin.text_submitted.connect(check_organizer)
	button(modal,"Acessar",Vector2(270,300),Vector2(200,42),func(): check_organizer(organizer_pin.text))
	button(modal,"Voltar",Vector2(490,300),Vector2(200,42),cancel_organizer)
	organizer_pin.grab_focus()

func cancel_organizer() -> void:
	if state!="organizer_pin": return
	modal.queue_free()
	state=organizer_origin
	touch.enable(mobile and state=="play")

func check_organizer(pin: String) -> void:
	if state!="organizer_pin": return
	if organizer_code.is_empty() or pin.strip_edges()!=organizer_code:
		organizer_status.text="PIN incorreto. Tente novamente."
		organizer_pin.clear()
		return
	var origin:=organizer_origin
	cancel_organizer()
	if origin=="menu": show_organizer()
	elif stage<5:
		var next_stage:=transition_next if transition else stage+1
		restore_book_through(next_stage-1)
		organizer_mode=true
		begin_stage(next_stage)
		show_notice("Modo de teste / salvamento normal preservado.",5)
	else: show_notice("Última fase. Use o menu para selecionar outra região.",5)

func show_organizer() -> void:
	modal=overlay()
	panel(modal,Vector2(115,35),Vector2(730,475))
	label(modal,"TESTES / NÃO ALTERAM O SAVE",Vector2(140,52),Vector2(680,40),24)
	for i in range(6):
		button(modal,"Fase 0 / Tutorial" if i==0 else Teams.PHASES[i-1],Vector2(140,106+i*51),Vector2(465,44),organizer_stage.bind(i))
		if i>0: button(modal,"Arena do chefe",Vector2(619,106+i*51),Vector2(190,44),organizer_arena.bind(i))
	button(modal,"Cela final e epílogo",Vector2(140,428),Vector2(425,46),organizer_final_cell)
	button(modal,"Voltar",Vector2(580,428),Vector2(229,46),func(): modal.queue_free())

func organizer_arena(n:int):
	organizer_stage(n)
	puzzle_round=3
	third_solved=true
	gate_open=n!=4
	mirror_done=n==2
	restore_book_through(n)
	player_pos=world.boss_position()
	companion_pos=player_pos-Vector2(45,0)
	camera.position=player_pos
	camera.reset_smoothing()
	update_hud()
	show_notice("Teste isolado / arena do chefe.",3)

func organizer_final_cell():
	organizer_stage(5)
	puzzle_round=3
	third_solved=true
	gate_open=true
	boss_announced=true
	final_mode=3
	restore_book_through(5)
	player_pos=world.prayer_position()
	companion_pos=player_pos-Vector2(45,0)
	camera.position=player_pos
	camera.reset_smoothing()
	enemies.clear()
	rescue=make_rescue_party(player_pos,team)
	final_cell_pending=true
	open_final_cell()

func organizer_stage(n: int) -> void:
	organizer_mode=true
	visited_beacons.clear()
	trail_seen.clear()
	learning_words.clear()
	final_cell_pending=false
	final_cell_released=false
	restore_book_through(n-1)
	prayer_collected.clear()
	prayer_seed=randi_range(1,2147000000)
	intercession_used=false
	bible_used=false
	manjar_eaten=false
	manjar_debt=0
	manjar_paid=false
	battery=100.0
	inventory.assign(["Lanterna","Bíblia","Pilhas"])
	pickups.clear()
	discoveries.clear()
	apply_team()
	begin_stage(n)

func return_to_menu() -> void:
	write_checkpoint()
	show_menu()

func toggle_fullscreen() -> void:
	fullscreen=not fullscreen
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)

func show_reference_riddle(index:int=-1) -> void:
	state="riddle"
	touch.enable(false)
	var data: Array=JSON.parse_string(FileAccess.get_file_as_string("res://dialogues/riddles.json"))
	optional_riddle_index=transition_next-2 if index<0 else index
	riddle_data=data[optional_riddle_index]
	modal=overlay()
	panel(modal,Vector2(140,75),Vector2(680,390))
	label(modal,"INSCRIÇÃO / DESAFIO OPCIONAL",Vector2(165,95),Vector2(630,40),23)
	var question:=label(modal,str(riddle_data.question),Vector2(165,150),Vector2(630,85),21)
	question.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	riddle_input=LineEdit.new()
	riddle_input.position=Vector2(165,245)
	riddle_input.size=Vector2(630,42)
	riddle_input.placeholder_text="Digite a resposta..."
	modal.add_child(riddle_input)
	riddle_input.text_submitted.connect(answer_riddle)
	riddle_status=label(modal,"",Vector2(165,300),Vector2(630,35),18,Color("d9c68a"))
	button(modal,"Responder",Vector2(165,365),Vector2(310,44),func(): answer_riddle(riddle_input.text))
	button(modal,"Continuar viagem",Vector2(490,365),Vector2(305,44),close_inventory)
	riddle_input.grab_focus()

func answer_riddle(value: String) -> void:
	if Narrative.equivalent(value,riddle_data.answers):
		riddle_status.text="Resposta correta / Bônus garantido!"
		var key: String="riddle_"+str(optional_riddle_index+2)
		if not pickups.has(key):
			pickups.append(key)
			for item in transition_items:
				if str(item.id)==key: item.taken=true
			write_checkpoint()
			reward_cache("INSCRIÇÃO DECIFRADA")
			write_checkpoint()
	else: riddle_status.text="Ainda não. Observe o significado das palavras."

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		if is_instance_valid(touch): touch.reset_contacts()
		if mobile and state in ["inventory","learning","puzzle","dialogue","guardian"]: write_checkpoint()
		if mobile and state=="play" and not paused:
			write_checkpoint()
			toggle_pause()
	if what==NOTIFICATION_WM_CLOSE_REQUEST and state not in ["startup","menu"] and not (state=="organizer_pin" and organizer_origin=="menu"):
		write_checkpoint()

func show_object_riddle(item: Dictionary) -> void:
	ref_item=item
	state="reference"
	moving=false
	touch.enable(false)
	modal=overlay()
	var data: Dictionary=References.RIDDLES[item.ref_id]
	panel(modal,Vector2(120,45),Vector2(720,450))
	label(modal,str(data.title).to_upper(),Vector2(145,65),Vector2(670,38),24)
	var body:=label(modal,str(data.text),Vector2(145,112),Vector2(670,210),18)
	body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	if item.ref_id=="gesture":
		body.size=Vector2(335,250)
		gesture_board=GestureBoard.new()
		gesture_board.position=Vector2(480,115)
		gesture_board.size=Vector2(320,180)
		gesture_board.mouse_filter=Control.MOUSE_FILTER_IGNORE
		modal.add_child(gesture_board)
		for i in range(5): button(modal,str(i+1),Vector2(490+i*61,305),Vector2(54,39),toggle_finger.bind(i))
		button(modal,"Confirmar",Vector2(490,357),Vector2(300,42),confirm_gesture)
	else:
		ref_input=LineEdit.new()
		ref_input.position=Vector2(145,337)
		ref_input.size=Vector2(510,43)
		ref_input.placeholder_text="Sua resposta..."
		modal.add_child(ref_input)
		ref_input.text_submitted.connect(answer_reference)
		button(modal,"Enviar",Vector2(665,337),Vector2(150,43),func(): answer_reference(ref_input.text))
	ref_status=label(modal,"",Vector2(145,403),Vector2(670,30),16,Color("dfbd87"))
	button(modal,"Voltar",Vector2(145,444),Vector2(200,36),close_reference)

func toggle_finger(index: int) -> void:
	gesture_board.mask=gesture_board.mask ^ (1<<index)
	gesture_board.queue_redraw()

func confirm_gesture() -> void:
	if gesture_board.mask==14: answer_reference("saudação de três dedos")
	else: ref_status.text="O gesto ainda não foi reconhecido."

func answer_reference(answer: String) -> void:
	if state!="reference": return
	var data: Dictionary=References.RIDDLES[ref_item.ref_id]
	var alternatives: Array=data.answers.duplicate()
	if ref_item.ref_id=="lion": alternatives.append_array(["Aglan","Aslam","Agile","Leão de Nárnia"])
	if ref_item.ref_id=="table": alternatives.append_array(["Tábua de pedra","Mesa de Aslan","Tábua de Aslan"])
	if not Narrative.equivalent(answer,alternatives):
		ref_status.text="A inscrição permanece em silêncio."
		return
	close_reference()
	complete_object(ref_item)

func complete_object(item: Dictionary) -> void:
	if item.taken: return
	item.taken=true
	if Trail.ITEMS.has(item.name): animate_item(Trail.ITEMS[item.name][0],item.pos)
	if not pickups.has(str(item.id)): pickups.append(str(item.id))
	collect_reference(str(item.name))

func reference_display(item: Dictionary) -> String:
	if not item.taken:
		return str({"lion":"Escultura antiga","table":"Pedra partida","bird":"Caixa dourada","gesture":"Marca na árvore","hope":"Inscrição antiga"}.get(item.get("ref_id",""),item.name))
	return str(item.name)

func close_reference() -> void:
	modal.queue_free()
	state="play"
	touch.enable(mobile)


func prepare_prayer_lights() -> void:
	prayer_lights=IntercessionLights.layout(prayer_seed,stage,transition,transition_next,minion_alive(),prayer_collected)
	prayer_particles.clear()
	# A validação geométrica é complementada por uma checagem da região em execução.
	for i in range(prayer_lights.size()-1,-1,-1):
		if not world.walkable(prayer_lights[i].pos): prayer_lights.remove_at(i)

func collect_prayer_light() -> void:
	if hp>=MAX_HP or state!="play" or paused or (not transition and boss_announced): return
	for i in range(prayer_lights.size()-1,-1,-1):
		var light: Dictionary=prayer_lights[i]
		if player_pos.distance_to(light.pos)>27.0: continue
		if not world.clear_line(player_pos,light.pos): continue
		var healed:=mini(MAX_HP-hp,int(light.heal))
		if healed<=0: return
		hp+=healed
		var message:=IntercessionLights.message(prayer_seed,prayer_collected.size())
		prayer_collected.append(str(light.id))
		prayer_particles.append({"pos":light.pos,"time":1.2})
		prayer_lights.remove_at(i)
		show_reward("LUZ DE INTERCESSÃO",message+"  +%d HP" % healed)
		if sound_enabled: prayer_audio.play()
		write_checkpoint()
		return

func update_prayer_effects(delta: float) -> void:
	for i in range(prayer_particles.size()-1,-1,-1):
		prayer_particles[i].time-=delta
		if prayer_particles[i].time<=0.0: prayer_particles.remove_at(i)

func update_prayer_shader() -> void:
	var coords: Array[Vector2]=[]
	if stage>0 and state not in ["menu","complete","startup","final_credits"] and (transition or not boss_announced):
		for light in prayer_lights:
			var screen: Vector2=world.get_global_transform_with_canvas()*Vector2(light.pos)
			coords.append(screen/VIEW)
	for i in range(5):
		light_mat.set_shader_parameter("prayer_light_"+str(i),coords[i] if i<coords.size() else Vector2(-10,-10))
	var farol:=Vector2(-10,-10)
	if stage==1 and not transition and farol_glow and state not in ["menu","complete","final_credits"]:
		farol=(world.get_global_transform_with_canvas()*world.third_position())/VIEW
	if transition:
		for item in transition_items:
			if item.get("ref_id","")=="lamp":
				farol=(world.get_global_transform_with_canvas()*(Vector2(item.pos)-Vector2(0,65)))/VIEW
	light_mat.set_shader_parameter("farol_light",farol)

func mirror_click(event: InputEvent) -> void:
	if state!="puzzle" or stage!=1: return
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		if event.position.distance_to(Vector2(210,133))<28: third_option(0)
		elif event.position.distance_to(Vector2(210,48))<28: third_option(1)


# BETA 2: estados e recompensas separados da mochila.
func learning_position() -> Vector2:
	if stage==2:
		if puzzle_round==2: return world.v(world.region.learning_sites[1 if mirror_done else 0])
		if puzzle_round<2: return world.v(world.region.rounds[puzzle_round][0])
		return world.third_position()
	if stage>=3 and puzzle_round<3: return world.v(world.region.learning_sites[puzzle_round])
	return world.third_position()

func puzzle_safe(p: Vector2) -> bool:
	if transition or stage==0: return false
	for site in world.region.get("learning_sites",[]):
		if p.distance_to(world.v(site))<190.0: return true
	for key in ["page_sites","memory_sites"]:
		for point in world.region.get(key,[]):
			if p.distance_to(world.v(point))<100: return true
	for key in ["morse_reference","memory_start"]:
		if world.region.has(key) and p.distance_to(world.v(world.region[key]))<120: return true
	if stage<=2:
		for group in world.region.rounds:
			for point in group:
				if p.distance_to(world.v(point))<95.0: return true
		if p.distance_to(world.third_position())<165.0: return true
	return false

func award_learning(id: String) -> void:
	if learning_words.has(id): return
	learning_words[id]=LearningData.WORDS[id]
	if has_book:
		paper_pos=player_pos+Vector2(25,-12)
		paper_word=str(learning_words[id])
		paper_clock=3.5
		animate_item("note",paper_pos)
	show_reward("PALAVRA DO APRENDIZADO" if LearningData.DIRECT.has(id) else "FRAGMENTO DO APRENDIZADO",str(learning_words[id])+" / Livro atualizado automaticamente.")
	write_checkpoint()

func show_learning(id: String) -> void:
	if id=="DIARY" and not has_book:
		if state=="inventory": close_inventory()
		show_notice("O Guardião entregará o Livro no fim do tutorial.",4)
		return
	attack_pending=0.0
	if is_instance_valid(modal): modal.queue_free()
	state="learning"
	moving=false
	touch.enable(false)
	modal=overlay()
	var board=LearningPanel.new()
	board.game=self
	modal.add_child(board)
	board.open(id)

func close_learning() -> void:
	if is_instance_valid(modal): modal.queue_free()
	state="play"
	prompt_label.show()
	touch.enable(mobile)
	update_hud()

func open_diary_from_inventory() -> void:
	show_learning("DIARY")

func complete_learning(id: String) -> void:
	if state!="learning" or stage<2: return
	if id=="E10" and field_pages.size()!=3: return
	if id=="E15" and (field_memory_phase!=2 or field_memory_seen.size()!=5 or field_memory_reviewed.size()!=5): return
	if stage==2:
		if puzzle_round!=2 or id!=("E08" if mirror_done else "E02"): return
		if id=="E02": mirror_done=true
		else:
			puzzle_round=3
			third_solved=true
			gate_open=true
	else:
		if puzzle_round>=3 or id!=LearningData.PHASES[stage][puzzle_round]: return
		puzzle_round+=1
		if puzzle_round==3 and stage!=4:
			third_solved=true
			gate_open=true
	var healed:=mini(40,MAX_HP-hp)
	hp+=healed
	close_learning()
	award_learning(id)
	play_sound(preload("res://assets/audio/rune.wav"))
	show_notice("Desafio concluído / "+str(learning_words[id]),4)
	write_checkpoint()

func open_final_cell() -> void:
	play_music(6)
	if not final_cell_pending or final_mode!=3: return
	show_learning("FINAL")

func release_final_cell() -> void:
	if not final_cell_pending or final_mode!=3 or not LearningData.complete(learning_words): return
	final_cell_pending=false
	final_cell_released=true
	close_learning()
	write_checkpoint()
	start_epilogue()

func reset_field_memory() -> void:
	field_memory_phase=0
	field_memory_seen.clear()
	field_memory_reviewed.clear()
	close_learning()
	show_notice("Volte à placa inicial para reiniciar as observações.",4)

func field_page_position(i: int) -> Vector2:
	return world.v(world.region.page_sites[i])

func morse_reference_position() -> Vector2:
	return world.v(world.region.morse_reference)

func memory_start_position() -> Vector2:
	return world.v(world.region.memory_start)

func memory_object_position(i: int) -> Vector2:
	return world.v(world.region.memory_sites[i])

func memory_goal() -> String:
	if field_memory_phase==0: return "Leia a placa no início da trilha das lembranças."
	if field_memory_phase==1:
		if field_memory_seen.size()<5: return "Observe os objetos ao longo da trilha (%d/5)." % field_memory_seen.size()
		return "Chegue ao marco no fim da trilha para iniciar a segunda observação."
	if field_memory_reviewed.size()<5: return "Volte pela trilha e examine novamente (%d/5)." % field_memory_reviewed.size()
	return "Volte à placa inicial para indicar os três objetos que mudaram."

func memory_prompt(action: String) -> String:
	var prefix: String="["+action+"] "
	if player_pos.distance_to(memory_start_position())<95:
		return prefix+("Responder ao desafio" if field_memory_phase==2 and field_memory_reviewed.size()==5 else "Ler instruções")
	if player_pos.distance_to(learning_position())<90:
		return prefix+"Marco de retorno"
	for i in range(5):
		if player_pos.distance_to(memory_object_position(i))<70: return prefix+"Examinar objeto"
	return ""

func interact_field_memory() -> void:
	if player_pos.distance_to(memory_start_position())<95:
		if field_memory_phase==0:
			field_memory_phase=1
			show_notice("Observe cinco objetos. No fim da trilha, volte e descubra o que mudou.",6)
		elif field_memory_phase==2 and field_memory_reviewed.size()==5: show_learning("E15")
		else: show_notice(memory_goal(),4)
		return
	if player_pos.distance_to(learning_position())<90:
		if field_memory_phase==1 and field_memory_seen.size()==5:
			field_memory_phase=2
			show_notice("Algo mudou. Retorne e examine os cinco objetos novamente.",5)
		else: show_notice(memory_goal(),4)
		return
	for i in range(5):
		if player_pos.distance_to(memory_object_position(i))<70:
			if field_memory_phase==0:
				show_notice("Leia primeiro a placa da trilha das lembranças.",3)
				return
			if field_memory_phase==1 and not field_memory_seen.has(i): field_memory_seen.append(i)
			if field_memory_phase==2 and not field_memory_reviewed.has(i): field_memory_reviewed.append(i)
			var names: Array=["Baú","Livro","Vaso","Vela","Estátua"]
			var count: int=field_memory_seen.size() if field_memory_phase==1 else field_memory_reviewed.size()
			var details:=["fechado","azul","alto","acesa","de pedra"]
			if field_memory_phase==2: details=["aberto","azul","baixo","apagada","de pedra"]
			show_notice("%s %s / Observação registrada (%d/5)." % [names[i],details[i],count],4)
			return

func field_block_position() -> Vector2:
	return learning_position()+Vector2(-90,-45)+Vector2(field_block)*48.0

func interact_field_block() -> void:
	var center:=learning_position()
	if player_pos.distance_to(center+Vector2(-155,125))<62:
		field_block=Vector2i.ZERO
		block_history.clear()
		show_notice("Mecanismo reiniciado.",2)
		return
	var block_pos:=field_block_position()
	if player_pos.distance_to(block_pos)>65: return
	var offset: Vector2=block_pos-player_pos
	if offset.length()<12: return
	var direction:=Vector2i(1 if offset.x>0 else -1,0) if absf(offset.x)>absf(offset.y) else Vector2i(0,1 if offset.y>0 else -1)
	var target:=field_block+direction
	if target.x<0 or target.x>3 or target.y<0 or target.y>2 or target==Vector2i(1,0) or target==Vector2i(2,1):
		show_notice("Uma pedra fixa bloqueia este movimento.",2)
		return
	block_history.append(field_block)
	field_block=target
	if target==Vector2i(3,0):
		# Validação pelo mesmo caminho dos outros enigmas, sem abrir um painel.
		state="learning"
		complete_learning("E19")
	else: play_sound(preload("res://assets/audio/strike.wav"))

func has_journey() -> bool:
	return FileAccess.file_exists(save_path+".json") or FileAccess.file_exists(save_path) or FileAccess.file_exists(save_path+".bak") or (save_path==SAVE_PATH and FileAccess.file_exists(LEGACY))

func cycle_slot() -> void:
	slot=slot%3+1
	save_preferences()
	save_path="user://outside_trail_%d.cfg" % slot
	show_menu()

func confirm_new() -> void:
	if not has_journey():
		show_creation()
		return
	modal=overlay()
	panel(modal,Vector2(180,150),Vector2(600,220))
	label(modal,"Substituir o progresso da jornada %d?" % slot,Vector2(206,185),Vector2(550,48),22)
	button(modal,"Cancelar",Vector2(212,275),Vector2(245,54),show_menu)
	button(modal,"Nova jornada",Vector2(490,275),Vector2(245,54),func(): modal.queue_free(); show_creation())

func animate_item(id:String,pos:Vector2):
	pickup_time=0.42
	pickup_icon=id
	pickup_pos=pos

func request_hint():
	if state!="play" or paused: return
	var id:=Trail.active(self)
	show_notice(Trail.hint(self,id) if not id.is_empty() else objective_label.text,6)

func map_key() -> String:
	return "t%d" % transition_next if transition else "f%d" % stage

func open_map():
	if state not in ["inventory","play","learning"] or paused or final_cell_pending: return
	if is_instance_valid(modal): modal.queue_free()
	state="inventory"
	touch.enable(false)
	modal=overlay()
	panel(modal,Vector2(50,34),Vector2(860,472))
	label(modal,"MAPA   /   "+str(world.region.get("title","Trilha")),Vector2(82,56),Vector2(790,42),24,Color("ffd572"))
	var chart=preload("res://scripts/trail_map.gd").new()
	chart.game=self
	chart.position=Vector2(80,102)
	chart.size=Vector2(800,295)
	modal.add_child(chart)
	label(modal,"Verde / você     Ocre / explorado     Dourado / região do objetivo",Vector2(80,393),Vector2(800,29),16)
	var can_travel:bool=not transition and not boss_announced and not (stage==4 and puzzle_round==1) and not (stage==5 and puzzle_round==1)
	var spots:=Exploration.beacons(self)
	for i in range(mini(spots.size(),5)):
		if can_travel and visited_beacons.get(map_key(),[]).has(i):
			button(modal,"Marco "+str(i+1),Vector2(80+i*139,426),Vector2(130,42),travel_beacon.bind(i))
	button(modal,"Voltar",Vector2(783,426),Vector2(95,42),close_inventory)

func setup_world_lights():
	var radial:=Gradient.new()
	radial.offsets=PackedFloat32Array([0.0,0.35,1.0])
	radial.colors=PackedColorArray([Color(1,1,1,0.75),Color(1,1,1,0.32),Color(1,1,1,0)])
	var tex:=GradientTexture2D.new()
	tex.gradient=radial
	tex.width=256
	tex.height=256
	tex.fill=GradientTexture2D.FILL_RADIAL
	tex.fill_from=Vector2(0.5,0.5)
	tex.fill_to=Vector2(1.0,0.5)
	for i in range(3):
		var lamp:=PointLight2D.new()
		lamp.texture=tex
		lamp.color=Color("ffe2ab")
		lamp.energy=0.38 if i==0 else 0.55
		lamp.texture_scale=1.15 if i==0 else 0.8
		lamp.shadow_enabled=false
		lamp.enabled=false
		world.add_child(lamp)
		world_lights.append(lamp)

func update_world_lights():
	if world_lights.size()!=3: return
	var active:bool=graphics_quality>=2 and state not in ["startup","menu","creation"] and not transition
	world_lights[0].enabled=active and lantern_on and battery>0
	world_lights[0].position=player_pos+facing*35
	for side in range(2):
		world_lights[side+1].enabled=active
		world_lights[side+1].position=world.gate_position()+Vector2(0,(-1 if side==0 else 1)*110-20)

func current_waypoint()->Vector2:
	return Exploration.waypoint(self)

func discover_beacons():
	if transition or stage==0 or boss_announced: return
	var key:=map_key()
	if not visited_beacons.has(key): visited_beacons[key]=[]
	var spots:=Exploration.beacons(self)
	for i in range(spots.size()):
		if not visited_beacons[key].has(i) and player_pos.distance_to(spots[i])<90:
			visited_beacons[key].append(i)
			show_notice("Marco de passagem registrado no mapa.",2)
			write_checkpoint()

func travel_beacon(index:int):
	if boss_announced or transition or not visited_beacons.get(map_key(),[]).has(index): return
	if (stage==4 and puzzle_round==1) or (stage==5 and puzzle_round==1): return
	var spots:=Exploration.beacons(self)
	if index>=spots.size() or not world.walkable(spots[index]): return
	world.refresh_navigation()
	var origin:Vector2i=world.nearest_nav_cell(player_pos)
	var dest:Vector2i=world.nearest_nav_cell(spots[index])
	if not world.navigation.region.has_point(origin) or not world.navigation.region.has_point(dest): return
	if world.navigation.get_id_path(origin,dest).is_empty(): return
	player_pos=spots[index]
	companion_pos=player_pos
	camera.position=player_pos
	party.reset(self)
	camera.reset_smoothing()
	close_inventory()
	write_checkpoint()
	show_notice("Você retornou a um marco já explorado.",3)

func save_boss_checkpoint():
	if organizer_mode or restoring_checkpoint or hp<=0: return
	boss_checkpoint_pending=true
	write_checkpoint()
	boss_checkpoint_pending=false
	show_notice("Marco seguro / progresso dos enigmas salvo.",3)

func reward_cache(title:String="BÔNUS DE EXPLORAÇÃO"):
	var healed:=mini(20,MAX_HP-hp)
	hp+=healed
	battery=minf(100,battery+20)
	animate_item("note",player_pos)
	show_reward(title,"Recuperou %d HP e até 20%% da luz. Nenhuma palavra obrigatória." % healed)

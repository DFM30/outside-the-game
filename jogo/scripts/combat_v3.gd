extends RefCounted
## Combate compartilhado pelas cinco fases; guarda os estados narrativos finais.
const DAMAGE=[14,16,26]
const RECOVERY=[0.43,0.45,0.65]
const WINDUP=[0.13,0.15,0.22]
const WINDOW=0.35
var step:=0
var window:=0.0
var buffered:=false
var charge:=0.0
var stagger:=0.0
var pose_time:=0.0
var hurt:=0.0
var dash_pose:=0.0
var dodge_awarded:=false
var perfect_bonus:=false
var burst:=0.0
var hits:Array[Dictionary]=[]

func reset():
	step=0
	window=0
	buffered=false
	charge=0
	stagger=0
	pose_time=0
	hurt=0
	dash_pose=0
	dodge_awarded=false
	perfect_bonus=false
	burst=0
	hits.clear()

func active(g)->bool: return g.stage>0 and not g.transition and not (g.stage==5 and (g.final_mode>=2 or g.dragon_reveal>0.0))

func request(g):
	if g.dash_time>0 or g.state!="play" or g.paused: return
	if g.attack_cd>0:
		if g.attack_cd<=WINDOW:
			buffered=true
			window=WINDOW
		return
	step=(step%3)+1 if window>0 else 1
	window=0
	buffered=false
	pose_time=0
	g.attack_cd=RECOVERY[step-1]
	g.attack_pending=WINDUP[step-1]
	g.attack_direction=g.facing

func tick(g,dt:float):
	hurt=maxf(0,hurt-dt)
	dash_pose=maxf(0,dash_pose-dt)
	burst=maxf(0,burst-dt)
	pose_time+=dt
	for i in range(hits.size()-1,-1,-1):
		hits[i].time-=dt
		if hits[i].time<=0: hits.remove_at(i)
	if g.attack_cd>0: window=WINDOW
	else:
		window=maxf(0,window-dt)
		if buffered and window>0: request(g)
		elif window<=0:
			step=0
			buffered=false

func hit(g,e:Dictionary,amount:int):
	charge=minf(100,charge+12)
	hits.append({"pos":e.pos,"value":amount,"time":0.7})
	if not g.reduced: stagger=0.06
	if e.hp>0 and not e.boss: e.pos=g.move_actor(e.pos,(e.pos-g.player_pos).normalized()*17)

func dodge(g):
	buffered=false
	step=0
	window=0
	dash_pose=0.22
	dodge_awarded=false

func avoid(g):
	if g.dash_time>0 and not dodge_awarded:
		dodge_awarded=true
		perfect_bonus=true
		charge=minf(100,charge+24)
		g.show_notice("Esquiva perfeita / próximo golpe fortalecido",2.0)

func light(g):
	if not active(g) or g.state!="play" or g.paused or charge<100 or g.attack_pending>0 or g.dash_time>0: return
	charge=0
	burst=0.65
	g.play_sound(preload("res://assets/audio/rune.wav"))
	for e in g.enemies:
		if e.hp<=0 or (e.boss and not g.boss_announced) or g.player_pos.distance_to(e.pos)>145 or not g.world.clear_line(g.player_pos,e.pos): continue
		g.damage_enemy(e,g.Predators.outgoing(36,g.team,g.stage,e.boss))
		if g.state!="play": break

extends RefCounted
## Sprites em atlas, desenhados em ordem Y pelo World.
const Sheep=preload("res://assets/v3/sheeps.gd")
var facing=preload("res://scripts/facing_art.gd").new()
var frames:SpriteFrames
const Catalog=preload("res://scripts/art_catalog.gd")
var sheets:Dictionary={}
func texture(name:String)->Texture2D:
	if not sheets.has(name): sheets[name]=Catalog.get_texture("v3",name)
	return sheets[name]
func hero(c:Node2D,g,p:Vector2,direction:Vector2):
	if frames==null: frames=Sheep.build()
	var dir:Vector2=g.attack_direction if g.attack_cd>0 else direction
	var suffix:="direita" if absf(dir.x)>absf(dir.y) else ("baixo" if dir.y>=0 else "cima")
	var action:="corrida" if g.moving else "parado"
	var time:float=g.elapsed
	if g.hp<=0: action="queda"; time=0.6
	elif g.combat.hurt>0: action="dano"; time=0.24-g.combat.hurt
	elif g.combat.dash_pose>0 or g.dash_time>0: action="esquiva"; time=0.22-maxf(g.combat.dash_pose,g.dash_time)
	elif g.attack_cd>0:
		action="golpe"+str(maxi(1,g.combat.step))
		time=g.combat.pose_time if g.combat.active(g) else 0.8-g.attack_cd
	var key:=action+"_"+suffix
	var count:=frames.get_frame_count(key)
	var idx:=maxi(0,int(time*frames.get_animation_speed(key)))
	idx=idx%count if frames.get_animation_loop(key) else mini(idx,count-1)
	var sprite:=frames.get_frame_texture(key,idx)
	if g.combat.dash_pose>0 and not g.reduced:
		for i in range(1,4):
			c.draw_texture_rect(sprite,Rect2(p-dir*float(i*14)-Vector2(33,50),Vector2(66,66)),false,Color(0.55,0.65,1.0,0.15/float(i)))
	c.draw_ellipse_shadow(p+Vector2(0,13),15,5)
	c.draw_set_transform(p,0,Vector2(-1 if suffix=="direita" and dir.x<0 else 1,1))
	c.draw_texture_rect(sprite,Rect2(-33,-50,66,66),false,Color.WHITE)
	c.draw_set_transform(Vector2.ZERO)
func wolf(c:Node2D,g,e:Dictionary,face:Vector2):
	var p:Vector2=e.pos
	var action:="run" if e.recover<=0 and (e.alert or e.boss) else "idle"
	var frame:=int(g.elapsed*(9.0 if action=="run" else 5.0))%5
	if e.windup>0:
		action="attack"
		frame=0 if e.windup>0.25 else 1
	elif e.recover>0.4:
		action="attack"
		frame=2 if e.recover>0.65 else 3
	elif e.flash>0:
		action="defeat"
		frame=0
	if e.hp<=0:
		action="defeat"
		frame=mini(4,1+int((g.elapsed-float(e.get("defeat_at",g.elapsed)))*7))
	var scale:=154.0 if e.boss else 81.0
	c.draw_ellipse_shadow(p+Vector2(0,12),scale*0.32,scale*0.10)
	var flip:float=-1 if face.x<0 else 1
	var tint:=Color("fff7d5") if e.flash>0 and not g.reduced else Color.WHITE
	if e.boss and e.hp<=e.max_hp*0.5: tint=Color("ffcba1")
	if e.hp<=0: tint.a=clampf(1.0-(g.elapsed-float(e.get("defeat_at",g.elapsed)))/0.85,0,1)
	c.draw_set_transform(p,0,Vector2(flip,1))
	c.draw_texture_rect_region(texture("wolf_"+action),Rect2(-scale/2,-scale*0.76,scale,scale),Rect2(frame*128,0,128,128),tint)
	c.draw_set_transform(Vector2.ZERO)

## Generalist sheets: base movement and two combat poses in each direction.
func actor(c:Node2D,g,p:Vector2,direction:Vector2,identity:String,moving_now:bool,npc:bool,assist:bool=false):
	var dir:Vector2=g.attack_direction if not npc and g.attack_cd>0 else direction
	var column:=4 if absf(dir.x)>absf(dir.y) else (0 if dir.y>=0 else 2)
	var tex:Texture2D=texture("hero_"+identity) if npc else g.avatar.atlas(g)
	if tex==null: return false
	var frame:=column
	var tilt:=0.0
	var lift:=0.0
	var hurt_state:int=-1
	var attack_atlas:=texture("action_"+identity)
	if not npc: attack_atlas=g.avatar.combat_atlas(g,"action",attack_atlas)
	if not npc:
		if g.hp<=0: hurt_state=2
		elif g.combat.hurt>0: hurt_state=1
		elif g.combat.dash_pose>0 or g.dash_time>0: hurt_state=0
	if hurt_state>=0:
		var state_atlas:=texture("rear_"+identity if column==2 else "state_"+identity)
		if state_atlas!=null:
			tex=g.avatar.combat_atlas(g,"rear" if column==2 else "state",state_atlas)
			frame=hurt_state+(3 if column==4 else 0)
		elif column==2:
			# Keep a rear silhouette rather than showing a face while moving north.
			frame=column+1
			# Fallback for non-playable identities without a rear state atlas.
			tilt=0.9 if hurt_state==2 else (-0.15 if hurt_state==1 else 0.17)
	elif not npc and g.attack_cd>0 and attack_atlas!=null:
		tex=attack_atlas
		frame+=0 if g.attack_pending>0 else 1
		if not g.reduced:
			var step:int=maxi(1,g.combat.step)
			tilt=sin(clampf(g.combat.pose_time/0.4,0,1)*PI)*(0.09 if step==1 else (-0.16 if step==2 else 0.24))
			if dir.x<0: tilt=-tilt
			lift=3.0 if step==3 and g.attack_pending<=0 else 0.0
	elif assist and attack_atlas!=null:
		tex=attack_atlas
		frame+=int(g.ally_cd<2.46)
		if not g.reduced: lift=2
	elif moving_now:
		if int(g.elapsed*9)%2!=0: frame+=1
		if not g.reduced: lift=absf(sin(g.elapsed*14))*1.7
	var scale:=66.0
	var tint:=Color.WHITE
	if not npc and g.combat.hurt>0 and not g.reduced: tint=Color("ffc3bf")
	var mirror:= -1.0 if column==4 and dir.x<0 else 1.0
	# Same chosen frame used throughout the after-images, keeping animation and facing coherent.
	if hurt_state==0 and not g.reduced:
		for i in range(1,4):
			c.draw_set_transform(p-dir*float(i*13),0,Vector2(mirror,1))
			c.draw_texture_rect_region(tex,Rect2(-33,-50,66,66),Rect2(frame*128,0,128,128),Color(0.58,0.73,1.0,0.15/float(i)))
	c.draw_ellipse_shadow(p+Vector2(0,13),15,5)
	c.draw_set_transform(p-Vector2(0,lift),tilt,Vector2(mirror,1))
	c.draw_texture_rect_region(tex,Rect2(-scale/2,-50,scale,scale),Rect2(frame*128,0,128,128),tint)
	c.draw_set_transform(Vector2.ZERO)
	return true

# Vistas longitudinais do mesmo tipo de criatura. As poses laterais de
# ataque e queda continuam sendo usadas no eixo horizontal.
func longitudinal(c:Node2D,g,e:Dictionary,face:Vector2,name:String,scale:float,lift:float,tint:Color)->bool:
	if e.hp<=0 or absf(face.x)>absf(face.y): return false
	var tex:=texture("view_"+name+("_front" if face.y>=0 else "_rear"))
	if tex==null: return false
	var ratio:Vector2=tex.get_size()/maxf(tex.get_width(),tex.get_height())
	var dimensions:=ratio*scale
	var p:Vector2=e.pos
	var bob:=0.0 if g.reduced or not e.alert else absf(sin(g.elapsed*9))*2.0
	var lunge:Vector2=face*(5.0 if e.recover>0.4 else 0.0)
	c.draw_ellipse_shadow(p+Vector2(0,12),scale*0.32,scale*0.10)
	c.draw_texture_rect(tex,Rect2(p+lunge+Vector2(-dimensions.x/2,12-dimensions.y-lift-bob),dimensions),false,tint)
	return true

func beast(c:Node2D,g,e:Dictionary,species:int)->bool:
	var face:Vector2=facing.enemy(e)
	var name:String=["","wolf","polar","harpy","sabre","dragon"][clampi(species,0,5)]
	if not e.boss and name!="wolf":
		var minion:=texture("minion_"+name)
		if minion!=null:
			var pos:Vector2=e.pos
			var frame_id:=3 if e.hp<=0 else (2 if e.windup>0 or e.recover>0.4 else (1 if e.alert and int(g.elapsed*8)%2 else 0))
			var fade:=clampf(1.0-(g.elapsed-float(e.get("defeat_at",g.elapsed)))/0.85,0,1) if e.hp<=0 else 1.0
			var bob:=0.0 if g.reduced else absf(sin(g.elapsed*9))*2.0
			if e.hp<=0: bob=0.0
			var tint_minion:=Color(1,0.86,0.77,fade) if e.flash>0 and not g.reduced else Color(1,1,1,fade)
			var sz:=76.0
			if longitudinal(c,g,e,face,name,sz,10.0 if species==3 else 0.0,tint_minion): return true
			c.draw_ellipse_shadow(pos+Vector2(0,12),23,6)
			c.draw_set_transform(pos-Vector2(0,bob+(10 if species==3 else 0)),0,Vector2(-1 if face.x<0 else 1,1))
			c.draw_texture_rect_region(minion,Rect2(-sz/2,-sz*0.75,sz,sz),Rect2(frame_id*128,0,128,128),tint_minion)
			c.draw_set_transform(Vector2.ZERO)
			return true
	if name=="wolf":
		if longitudinal(c,g,e,face,name,154.0 if e.boss else 81.0,0.0,Color("fff7d5") if e.flash>0 and not g.reduced else Color.WHITE): return true
		wolf(c,g,e,face)
		return true
	var tex:=texture("boss_"+name)
	if tex==null: return false
	var p:Vector2=e.pos
	var prayer:bool=e.kind=="dragon" and g.final_mode==2
	var scale:float=(264.0 if e.kind=="dragon" else (166.0 if species==2 else 158.0)) if e.boss else 82.0
	var frame:=0
	if e.hp<=0: frame=4
	elif e.windup>0: frame=2
	elif float(e.recover)>0.35 or float(e.get("impact",0.0))>0: frame=3
	elif not prayer and (e.alert or e.boss) and int(g.elapsed*6)%2==1: frame=1
	var special_atlas:=texture("special_"+name)
	if special_atlas!=null and e.hp>0 and not prayer:
		if e.flash>0:
			tex=special_atlas
			frame=3
		elif e.windup>0:
			tex=special_atlas
			frame=0
		elif float(e.get("impact",0.0))>0:
			tex=special_atlas
			frame=2
			if name=="dragon" and e.attack_kind=="tail": frame=3
			elif name=="polar" and e.attack_kind=="claw": frame=3
			elif name=="sabre" and e.attack_kind=="slash": frame=3
		elif e.recover>0.35:
			tex=special_atlas
			frame=4
	var alpha:=clampf(1.0-(g.elapsed-float(e.get("defeat_at",g.elapsed)))/0.85,0,1) if e.hp<=0 else 1.0
	var lift:=0.0
	if species==3: lift=18.0
	if species==5:
		lift=8.0+(0.0 if g.reduced else sin(g.elapsed*3.0)*5)
		if e.boss and g.dragon_reveal>0: lift+=215*pow(g.dragon_reveal/2.4,1.5)
		if prayer:
			lift=48.0
			alpha=1.0-clampf(g.prayer_progress/5.0,0.0,1.0)*0.72
		elif e.kind=="dragon":
			c.draw_rect(Rect2(p+Vector2(-64,-111),Vector2(128,6)),Color("282c2a"))
			c.draw_rect(Rect2(p+Vector2(-64,-111),Vector2(128.0*float(e.hp)/float(e.max_hp),6)),Color("68d6a0"))
	var tint:=Color(1,1,1,alpha)
	if e.boss and e.hp<=e.max_hp*0.5 and species!=5: tint=Color(1,0.94,0.80,alpha)
	if e.flash>0 and not g.reduced: tint=Color(1,1,1,alpha) if species==5 else Color(1,0.88,0.75,alpha)
	if longitudinal(c,g,e,face,name,scale,lift,tint): return true
	c.draw_ellipse_shadow(p+Vector2(0,12),scale*0.32,scale*0.1)
	c.draw_set_transform(p-Vector2(0,lift),0,Vector2(-1 if face.x<0 else 1,1))
	c.draw_texture_rect_region(tex,Rect2(-scale/2,-scale*0.8,scale,scale),Rect2(frame*128,0,128,128),tint)
	c.draw_set_transform(Vector2.ZERO)
	return true

extends RefCounted
# A trilha amostrada só contém pontos percorridos pelo líder neste mapa.
var trail:Array[Vector2]=[]
var friends:Array[Dictionary]=[]
var eli:Dictionary={}
var last:=Vector2.ZERO
var stuck:Dictionary={}

func nearby(g,center:Vector2,occupied:Array,offset:int)->Vector2:
	for radius in [43,65,90,120,150,190]:
		for k in range(24):
			var p:=center+Vector2.from_angle(PI+(k+offset)*TAU/24)*float(radius)
			if not g.world.walkable(p) or not g.world.clear_line(center,p): continue
			if occupied.all(func(q): return p.distance_to(q)>32): return p
	return center

func reset(g):
	trail.assign([g.player_pos])
	last=g.player_pos
	friends.clear()
	stuck.clear()
	var used:Array=[last]
	if not g.world.walkable(g.companion_pos) or last.distance_to(g.companion_pos)<31 or last.distance_to(g.companion_pos)>160 or not g.world.clear_line(last,g.companion_pos):
		g.companion_pos=nearby(g,last,used,0)
	eli={"pos":g.companion_pos,"face":g.facing,"moving":false}
	used.append(g.companion_pos)
	if g.stage==0 and not g.transition:
		for i in range(5):
			var p:=nearby(g,last,used,4+i*4)
			friends.append({"pos":p,"face":g.facing,"moving":false,"female":i%2==1,"team":(g.team+1+i/2)%4})
			used.append(p)

static func animate(member:Dictionary,previous:Vector2):
	var diff:Vector2=member.pos-previous
	member.moving=diff.length_squared()>0.001
	if member.moving: member.face=diff.normalized()

func tick(g,dt:float):
	if eli.is_empty() or last.distance_to(g.player_pos)>300: reset(g)
	last=g.player_pos
	if last.distance_to(trail[0])>=4:
		trail.push_front(last)
		if trail.size()>110: trail.pop_back()
	eli.pos=g.companion_pos
	var used:Array=[last]
	var members:Array=[eli]+friends
	var index:=0
	var length:=0.0
	for i in range(members.size()):
		var a:Dictionary=members[i]
		var old:Vector2=a.pos
		if (i>0 and g.gate_open) or (i==0 and g.stage==5 and g.final_mode==2):
			a.moving=false
			continue
		var spacing:=44.0+float(i)*38.0
		while index+1<trail.size() and length<spacing:
			length+=trail[index].distance_to(trail[index+1])
			index+=1
		var target:Vector2=trail[index] if length>=spacing else old
		if old.distance_to(last)>620 or not g.world.walkable(old) or float(stuck.get(i,0))>1.0:
			stuck[i]=0.0
			a.pos=nearby(g,last,used,4*i)
			old=a.pos
		if old.distance_to(target)>420: target=old
		var desired:Vector2=g.move_toward_safe(old,target,minf(old.distance_to(target),dt*clampf(210+old.distance_to(target)*3,210,440)))
		for q in used:
			if desired.distance_to(q)<31:
				var away:Vector2=(old-q).normalized()
				if away==Vector2.ZERO: away=Vector2.LEFT
				for angle in [0.0,0.8,-0.8,1.6,-1.6,PI]:
					var candidate:Vector2=q+away.rotated(angle)*33
					if g.world.walkable(candidate) and g.world.clear_line(old,candidate) and used.all(func(pt):return candidate.distance_to(pt)>=30):
						desired=candidate
						break
		if old.distance_to(target)>30 and desired.distance_to(old)<0.02:
			stuck[i]=float(stuck.get(i,0))+dt
		else: stuck[i]=0.0
		a.pos=desired
		animate(a,old)
		used.append(desired)
	g.companion_pos=eli.pos

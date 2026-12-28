extends RefCounted
## A Dúvida: arte procedural e geometria dos ataques, sem cores das equipes.
const OBSIDIAN := Color("161918")
const CHARCOAL := Color("333936")
const SILVER := Color("969e99")
const EMERALD := Color("43a978")
const WHITE := Color("e6efe8")
const BREATH_RANGE := 240.0
const BREATH_ANGLE := 0.47
const TAIL_RADIUS := 116.0
const DIVE_RADIUS := 82.0

static func breath_hit(origin: Vector2, direction: Vector2, point: Vector2) -> bool:
	var offset := point-origin
	return offset.length() <= BREATH_RANGE and (offset.length()<1.0 or direction.dot(offset.normalized())>=cos(BREATH_ANGLE))

static func cone(origin: Vector2, direction: Vector2) -> PackedVector2Array:
	var pts := PackedVector2Array([origin])
	for i in range(19):
		pts.append(origin+direction.rotated(lerpf(-BREATH_ANGLE,BREATH_ANGLE,float(i)/18.0))*BREATH_RANGE)
	return pts

static func poly(canvas: Node2D, points: Array, color: Color) -> void:
	canvas.draw_colored_polygon(PackedVector2Array(points),color)

static func draw_attack(canvas: Node2D, e: Dictionary) -> void:
	var active: bool = e.windup>0 or e.get("impact",0.0)>0
	if not active: return
	var p: Vector2=e.get("attack_origin",e.pos)
	var target: Vector2=e.target
	var direction: Vector2=e.get("attack_dir",Vector2.RIGHT)
	var alpha:=0.22 if e.windup>0 else 0.56
	var fill:=Color(0.15,0.62,0.38,alpha)
	var edge:=Color(0.52,0.88,0.67,0.9)
	match str(e.attack_kind):
		"breath":
			var pts:=cone(p,direction)
			canvas.draw_colored_polygon(pts,fill)
			var border:=pts.duplicate()
			border.append(p)
			canvas.draw_polyline(border,edge,3.0,true)
			if e.windup<=0:
				for i in range(7):
					canvas.draw_line(p+direction*32,p+direction.rotated(lerpf(-0.37,0.37,float(i)/6.0))*BREATH_RANGE,Color(0.68,0.94,0.75,0.65),5.0)
		"tail":
			canvas.draw_circle(p,TAIL_RADIUS,fill)
			canvas.draw_arc(p,TAIL_RADIUS,0,TAU,64,edge,3.0)
			if e.windup<=0: canvas.draw_arc(p,TAIL_RADIUS*0.82,0,TAU,64,WHITE,5.0)
		"dive":
			canvas.draw_circle(target,DIVE_RADIUS,fill)
			canvas.draw_arc(target,DIVE_RADIUS,0,TAU,48,edge,3.0)
			canvas.draw_line(target-Vector2(14,0),target+Vector2(14,0),edge,2.0)
			canvas.draw_line(target-Vector2(0,14),target+Vector2(0,14),edge,2.0)
			if e.windup<=0: canvas.draw_arc(target,DIVE_RADIUS*0.75,0,TAU,48,WHITE,5.0)

static func draw_body(canvas: Node2D, e: Dictionary, time: float, prayer: bool, progress: float, reveal: float = 0.0) -> void:
	var p: Vector2=e.pos
	if reveal>0.0: p-=Vector2(0,215.0*pow(reveal/2.4,1.5))
	var direction: Vector2=e.get("face",Vector2.LEFT)
	var lift:=8.0+sin(time*3.0)*5.0
	if prayer: lift=48.0+sin(time*3.0)*9.0
	elif e.attack_kind=="dive" and e.windup>0: lift+=56.0*sin(clampf(1.0-float(e.windup)/1.15,0.0,1.0)*PI/2.0)
	var fade:=1.0-clampf(progress/5.0,0.0,1.0)*0.72 if prayer else 1.0
	var base:=Color(OBSIDIAN,fade)
	var plates:=Color(CHARCOAL,fade)
	var rim:=Color(SILVER,fade)
	var bright:=Color(WHITE,fade)
	var membrane:=Color(0.12,0.16,0.14,fade)
	if e.flash>0: plates=Color(0.58,0.63,0.59,fade)
	canvas.draw_set_transform(p,0,Vector2(1.0,0.42))
	canvas.draw_circle(Vector2.ZERO,102,Color(0.0,0.0,0.0,0.34*fade))
	canvas.draw_set_transform(p-Vector2(0,lift),direction.angle())
	# Duas asas articuladas, membranas e nervuras.
	var flap:=0.83+0.17*sin(time*(5.5 if prayer else 3.8))
	for side in [-1.0,1.0]:
		var root:=Vector2(-22,side*14)
		var elbow:=Vector2(-47,side*68*flap)
		var tip:=Vector2(-122,side*137*flap)
		var finger:=Vector2(-4,side*108*flap)
		var lower:=Vector2(-75,side*53*flap)
		poly(canvas,[root,elbow,tip,Vector2(-83,side*92*flap),finger,Vector2(-27,side*53*flap),lower,Vector2(-48,side*18)],membrane)
		for v in [tip,finger,lower]: canvas.draw_polyline(PackedVector2Array([root,elbow,v]),plates,5.0,true)
		canvas.draw_line(elbow,tip,rim,1.6,true)
		# Pernas e garras.
		for x in [-42.0,18.0]:
			var foot:=Vector2(x+8,side*42)
			canvas.draw_line(Vector2(x,side*13),foot,plates,14.0,true)
			for i in range(3):
				canvas.draw_line(foot+Vector2(-7+i*6,0),foot+Vector2(-4+i*6,side*10),rim,3.0,true)
	# Cauda segmentada, ondulante, e ponta.
	var tail:=PackedVector2Array([Vector2(-32,0)])
	for i in range(1,12):
		tail.append(Vector2(-32-i*9,sin(time*3.3-i*0.46)*i*2.1))
	for i in range(tail.size()-1):
		canvas.draw_line(tail[i],tail[i+1],base,23.0-float(i)*1.7,true)
		canvas.draw_line(tail[i],tail[i+1],plates,9.0-float(i)*0.6,true)
	var end:=tail[tail.size()-1]
	poly(canvas,[end+Vector2(6,-7),end+Vector2(-15,0),end+Vector2(6,7)],rim)
	# Tronco, placas e pescoço.
	poly(canvas,[Vector2(-56,-23),Vector2(-21,-35),Vector2(21,-29),Vector2(52,-14),Vector2(54,14),Vector2(21,29),Vector2(-21,35),Vector2(-56,23)],base)
	for i in range(7):
		var x: float=-44+i*12
		poly(canvas,[Vector2(x-7,0),Vector2(x+3,-16),Vector2(x+9,0),Vector2(x+3,16)],plates)
		canvas.draw_line(Vector2(x+3,-10),Vector2(x+3,10),Color(SILVER,fade*0.35),1.5)
		poly(canvas,[Vector2(x-6,0),Vector2(x,-7),Vector2(x+5,0)],rim)
	# Pequenas escamas alternadas sobre as placas; a geometria de ataque não muda.
	for row in range(4):
		for col in range(9):
			var scale_pos:=Vector2(-48+col*10+(row%2)*4,-19+row*12)
			if absf(scale_pos.y)<25.0-absf(scale_pos.x)*0.11:
				canvas.draw_arc(scale_pos,4,0.3,PI-0.3,8,Color(SILVER,fade*0.37),1.0)
	canvas.draw_line(Vector2(30,0),Vector2(73,0),base,34.0,true)
	poly(canvas,[Vector2(55,-22),Vector2(83,-25),Vector2(107,-13),Vector2(115,-5),Vector2(115,5),Vector2(107,13),Vector2(83,25),Vector2(55,22)],plates)
	for side in [-1.0,1.0]:
		poly(canvas,[Vector2(72,side*14),Vector2(42,side*37),Vector2(52,side*11)],rim)
		canvas.draw_line(Vector2(88,side*12),Vector2(96,side*8),bright,4.0,true)
		canvas.draw_circle(Vector2(108,side*5),2.3,base)
	if e.attack_kind=="breath" and e.windup>0: canvas.draw_circle(Vector2(116,0),7.0+sin(time*22.0)*2.0,Color(EMERALD,fade))
	canvas.draw_set_transform(Vector2.ZERO)
	if not prayer:
		canvas.draw_rect(Rect2(p+Vector2(-64,-111),Vector2(128,6)),CHARCOAL)
		canvas.draw_rect(Rect2(p+Vector2(-64,-111),Vector2(128*float(e.hp)/float(e.max_hp),6)),EMERALD)
	else:
		for i in range(18):
			var a:=float(i)*TAU/18.0+time*0.5
			var v:=p+Vector2.from_angle(a)*(85.0+progress*11.0)-Vector2(0,lift)
			canvas.draw_circle(v,2.0,Color(WHITE,clampf(progress/5.0,0.1,0.8)))

static func draw_ashes(canvas: Node2D, p: Vector2, time: float) -> void:
	var fade:=clampf(1.0-time/3.0,0.0,1.0)
	for i in range(60):
		var a:=float(i)*2.39996
		var offset:=Vector2.from_angle(a)*(25.0+float(i%11)*5.0+time*34.0)-Vector2(0,time*32.0)
		canvas.draw_circle(p+offset,2.0+float(i%3),Color(WHITE if i%4==0 else SILVER,fade))

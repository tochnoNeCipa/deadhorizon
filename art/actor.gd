extends Node3D
const Kit=preload("res://art/mesh.gd")
const COAL="1a1c36"
const Cast=preload("res://art/cast.gd")
const GOLD="edb83d"
const SIGNAL="ff6323"
const STEEL="4a525dd1"
var rig
var wrists=[Quaternion.IDENTITY,Quaternion.IDENTITY]
var walk=0.0
var flinch=0.0
var reach=0.0
var side=1
var mode=0
var outfit=0
var friendly=false
var spine
var skull
var legs=[]
var knees=[]
var boots=[]
var arms=[]
var elbows=[]
var rest=0.
var clock=0.0
var gait=0.
var marker
var alert=-1
var listening=0.
var pursuit=0.
var plates=[]
var voice
var draw_back=0.
var strike=0.
var scream=0.
var dash=0.
var brace=0.
var limp=0.
var dazed=0.
var slam=0.
var tell
var vents
var shutters=[]
var quake=0.
var heat_state=-1
var dying=false
var age=0.

func make(parent,body_type,clothes=-1,role="",close_up=false):
	parent.add_child(self)
	mode=body_type
	friendly=mode in [3,4]
	if mode==0: outfit=randi_range(0,3) if clothes<0 else clampi(clothes,0,3)
	rest=randf()*TAU
	walk=rest
	# The attachment nodes are also the control rig used by the cutscene IK.
	spine=Kit.node(self,Vector3.UP*.84)
	skull=Kit.node(spine,Vector3(0,.71,-.024))
	for s in [-1,1]:
		var hip=Kit.node(self,Vector3(s*.112,.836,0))
		var knee=Kit.node(hip,Vector3.DOWN*.406)
		var shoulder=Kit.node(spine,Vector3(.217*s,.55,0))
		legs.append(hip)
		knees.append(knee)
		boots.append(Kit.node(knee,Vector3.DOWN*.405))
		arms.append(shoulder)
		elbows.append(Kit.node(shoulder,Vector3.DOWN*.328))
	rig=Cast.spawn(mode,outfit,role,close_up)
	add_child(rig)
	if not friendly:
		var m=Kit.new()
		for s in [-1,1]:
			m.oval(Vector3(.032*s*rig.scale.x,.079,-.117),Vector3(.0036,.0026,.002),SIGNAL,9)
		marker=m.attach(skull,Vector3.ZERO,"",Kit.glow("bc6547"))
		marker.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if mode==2:
		tell=preload("res://art/telegraph.gd").new()
		add_child(tell)
		var panel=Kit.new()
		for j in 3:
			panel.box(Vector3(0,.357+j*.052,-.189),Vector3(.239,.022,.018),SIGNAL)
		vents=panel.attach(spine,Vector3.ZERO,"",Kit.glow(SIGNAL))
		vents.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in 2:
			var plate=Kit.new()
			plate.box(Vector3.ZERO,Vector3(.131,.219,.035),STEEL,.016)
			for j in 3:
				plate.box(Vector3(0,.055*j-.055,-.025),Vector3(.106,.012,.016),COAL)
			plate.box(Vector3(0,.103,-.025),Vector3(.139,.013,.01),GOLD)
			shutters.append(plate.attach(spine,Vector3((2*i-1)*.132,.41,-.217)))
		voice=AudioStreamPlayer3D.new()
		add_child(voice)
		voice.stream=preload("res://art/foley.gd").cue(1)
		voice.unit_size=11.
		voice.max_distance=44.
		voice.volume_db=-6.
		voice.pitch_scale=.48
	if mode==5:
		voice=AudioStreamPlayer3D.new()
		spine.add_child(voice)
		voice.stream=preload("res://art/foley.gd").howl()
		voice.unit_size=9.
		voice.max_distance=44.
		voice.volume_db=-7.
	if mode==6:
		for j in 3:
			var plate=Kit.new()
			plate.box(Vector3.ZERO,Vector3(.377,.104,.053),"485e74",.014)
			plate.box(Vector3(0,.011,-.028),Vector3(.273,.016,.008),"d9bd73")
			for x in [-.162,.162]:
				plate.box(Vector3(x,0,-.028),Vector3(.028,.069,.009),COAL,.003)
				for y in [-.022,.022]:
					plate.oval(Vector3(x,y,-.035),Vector3(.006,.006,.004),STEEL,8)
			for n in 3:
				plate.box(Vector3(-.109+.029*n,-.019,-.028),Vector3(.015,.006,.003),COAL)
			plates.append(plate.attach(spine,Vector3(0,.293+j*.111,-.202)))
	animate(0,0,5)
	return self

func sync_plates(count):
	for i in plates.size(): plates[i].visible=i<count

func thump():
	if voice: voice.play()

func heat(phase,open,guard):
	var state=4 if open else (5 if guard else phase)
	if heat_state==state: return
	heat_state=state
	vents.material_override=Kit.glow(["","ffb936","ff7933","ff382d","77ffdc","ffe697"][state])

func cry():
	if voice: voice.play()

func pose(action,t,rushing,wounded,stunned):
	var wind=smoothstep(0.,.68,t)*(1.-smoothstep(.68,1.,t))
	draw_back=wind if action==1 else 0.
	if action in [1,4]: strike=smoothstep(.65,1.,t)
	brace=smoothstep(0.,1.,t) if action in [3,5] else 0.
	if action==6:
		quake=wind
		strike=smoothstep(.76,1.,t)
	if action==4: slam=wind
	if action==2: scream=smoothstep(0.,.7,t)
	dash=1. if rushing else 0.
	limp=1. if wounded else 0.
	dazed=1. if stunned else 0.

func attack():
	reach=.54
	side=1-side

func attention(dt,level):
	if level!=alert:
		alert=level
		marker.material_override=Kit.glow(["bc6547","ffb93c","ff4328"][level])
	listening=move_toward(listening,1. if level==1 else 0.,dt*3.6)
	pursuit=move_toward(pursuit,1. if level==2 else 0.,dt*5.)

func animate(dt,speed,dist):
	clock+=dt
	var scale_factor=2.0 if mode==2 else 1.0
	var stride=clampf(speed/(3.0*scale_factor),0.,1.)
	gait=lerpf(gait,stride,minf(1.,dt*12))
	walk+=dt*speed*(3.02 if mode==1 else 3.68)/scale_factor
	flinch=maxf(0.,flinch-dt*4.7)
	reach=maxf(0.,reach-dt)
	var swing=sin(walk)
	var inhale=sin(rest+clock*2.7)
	var lunge=maxf(strike,sin(reach*PI/.54))
	strike=move_toward(strike,0.,dt*3.8)
	scream=move_toward(scream,0.,dt*2.)
	slam=move_toward(slam,0.,dt*3.)
	quake=move_toward(quake,0.,dt*3.2)
	if mode==2:
		var shift=.067 if heat_state==5 else (.193 if heat_state==4 else .119)
		for i in 2:
			var x=shutters[i].position.x
			shutters[i].position.x=move_toward(x,shift*(i*2-1),dt*.98)
		# Keep the charge readable under sustained automatic fire.
		flinch=minf(flinch,.14 if heat_state==5 else .4)
	var ready=1.-smoothstep(1.6,4.,dist/scale_factor)
	var bob=absf(swing)*.046*gait
	spine.position=Vector3(0,.84-bob+.012*inhale,-.11*lunge)
	spine.rotation=Vector3((-.039 if friendly else -.146)-gait*(.095 if friendly else .156)-lunge*.31+flinch*.55,swing*.23*gait+.28*lunge*(1 if side else -1),.066*swing*gait+flinch*.19)
	skull.rotation=Vector3(-spine.rotation.x*.69+inhale*.053,sin(rest+clock*1.04)*.15,.08*flinch if friendly else -.113)
	var glance=sin(rest+clock*3.2)*listening
	spine.rotation.x+=.11*listening-.08*pursuit
	skull.rotation+=Vector3(-.06*listening+.07*pursuit,.42*glance,.16*glance)
	if mode==0:
		spine.rotation.z+=sin(rest+walk*.5)*.12*gait
		spine.rotation.x-=.036*outfit
		skull.rotation.z+=sin(clock*1.4+rest)*.12
	spine.position.y-=.108*brace+.08*dazed+.074*limp*maxf(swing,0.)
	spine.rotation.x+=.35*draw_back+.32*slam+.31*scream-.32*brace-.26*dash-.39*dazed
	if mode==2:
		spine.rotation.x+=.32*quake
		spine.rotation.z+=.21*brace
		spine.position.y+=.087*quake-.079*dazed
	spine.rotation.z+=.18*limp+.09*sin(clock*4.+rest)*dazed
	skull.rotation.x+=.53*scream+.23*dash
	skull.rotation.z+=.09*scream*sin(clock*26.)
	for i in 2:
		var s=1 if i else -1
		var amp=swing*s*gait
		var raise_foot=maxf(0.,s*cos(walk))*gait
		legs[i].position.y=.836-bob
		var bend=.15+.17*gait+raise_foot*1.07
		legs[i].rotation.x=(.594 if mode==1 else .527)*amp+bend*.51+.29*brace
		knees[i].rotation.x=-bend-.62*brace
		if i==0: knees[i].rotation.x-=.35*limp
		boots[i].rotation.x=-legs[i].rotation.x+bend+.62*brace-.48*raise_foot
		var windup=1.18*lunge if i==side else -.29*lunge
		var lift=.085+.049*inhale-.32*amp if friendly else .52-.56*amp+windup+.61*ready
		lift+=.23*pursuit+(.13+.14*s)*listening
		lift+=2.12*slam-.62*scream-.43*brace+.31*dash-.48*dazed
		if mode==0 and i==outfit%2: lift-=.35*(1.-lunge)
		if i==side: lift-=1.12*draw_back
		if mode==2:
			if i!=side: lift+=1.35*lunge
			lift+=1.2*quake+.21*brace*s
		elif mode==1:
			lift-=.64*gait+.29*dash
		elif mode==6:
			lift+=.22*ready*(1.-lunge)
		arms[i].rotation=Vector3(lift+flinch*.31,0,s*(.156+.051*inhale+.183*flinch+.82*scream+.32*draw_back+.69*quake))
		elbows[i].rotation=Vector3(.251+.23*gait if friendly else .63+.23*amp-.49*lunge,0,-s*.18)

		wrists[i]=Quaternion.from_euler(Vector3(.035 if friendly else -.17-.13*windup,.08*s,.06*s*amp))
	plant_feet()
	if friendly:
		var blink=1.-smoothstep(.018,.104,absf(fmod(clock+rest,3.91)-.94))
		rig.express(0.,blink,.0,Vector2(.074*sin(clock*1.3+rest),.022*inhale))
	else:
		rig.express(.15+.25*lunge+.72*scream+.07*inhale,0.,.47*draw_back,Vector2(.16*glance,.0))
	rig.follow(self)

# Compute how far the supporting sole reaches below the hip. The bound
# trousers and jacket move together while the other leg swings through.
func plant_feet():
	var support=0.
	for i in 2:
		var thigh=legs[i].rotation.x
		var shin=thigh+knees[i].rotation.x
		var foot=shin+boots[i].rotation.x
		var sole=.113*cos(foot)+maxf(.076*sin(foot),-.152*sin(foot))
		support=maxf(support,.406*cos(thigh)+.405*cos(shin)+sole)
	var offset=clampf(support-.088-legs[0].position.y,-.106,.052)
	spine.position.y+=offset*(1.-.75*brace)
	for hip in legs: hip.position.y+=offset

var flight=Vector3.ZERO
func collapse(launch=Vector3.ZERO):
	flight=launch
	dying=true
	marker.visible=false
	if tell: tell.clear()
	age=0
func _physics_process(dt):
	if not dying or flight.is_zero_approx() or get_parent().get_parent().state!="play": return
	var body=get_parent()
	var hit=body.move_and_collide(Vector3(flight.x,0,flight.z)*dt)
	if hit:
		flight.x=0.
		flight.z=0.
	flight.y-=17.*dt
	body.position.y+=flight.y*dt
	var floor_y=body.get_parent().land.height(body.position)
	if body.position.y<=floor_y:
		body.position.y=floor_y
		flight=Vector3.ZERO

func _process(dt):
	if not dying or get_parent().get_parent().state!="play": return
	age+=dt
	var pitch=smoothstep(0.,.47,age)
	rotation.x=1.54*pitch
	position.y=.24*pitch-smoothstep(1.,1.6,age)*.85
	if age>1.65: get_parent().queue_free()

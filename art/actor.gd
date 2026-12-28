extends Node3D
const Kit=preload("res://art/mesh.gd")
const COAL="1a1c36"
const GLOVE="343438"
const STRAP="312c2a"
const METAL="777f78d1"
const RUST="a53b24"
const GOLD="edb83d"
const SIGNAL="ff6323"
const BONE="e9d8b1"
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
var coat
var skin
var trouser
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

func make(parent,body_type,clothes=-1):
	parent.add_child(self)
	mode=body_type
	friendly=mode in [3,4]
	coat=["b83632","ff992e","384762","f2572f","357379","903f84","255778"][mode]
	skin="b67953" if friendly else ("ada1b0" if mode==5 else "86a784")
	trouser=["36414b","3a3c3c","282c33","36414b","3d4c43","322638","222e3f"][mode]
	if mode==0:
		outfit=randi_range(0,3) if clothes<0 else clothes
		coat=["b83632","207470","b07645","4965a2"][outfit]
		trouser=["36414b","373931","483628","263442"][outfit]
		skin=["86a784","82b1a4","bbb078","789b9e"][outfit]
	# Fabric, living skin and infected skin share one batched shader.
	coat+="2e"
	trouser+="2e"
	skin+=("50" if friendly else "3e")
	rest=randf()*TAU
	walk=rest
	spine=Kit.node(self,Vector3.UP*.86)
	skull=Kit.node(spine,Vector3.UP*.66)
	detail(spine,"coat",torso)
	detail(skull,"mask",head)
	for s in [-1,1]:
		var hip=Kit.node(self,Vector3(s*.132,.848,0))
		var knee=Kit.node(hip,Vector3.DOWN*.366)
		var boot=Kit.node(knee,Vector3.DOWN*.366)
		var shoulder=Kit.node(spine,Vector3(.31*s if mode==2 else .272*s,.514,0))
		var elbow=Kit.node(shoulder,Vector3.DOWN*.33)
		legs.append(hip)
		knees.append(knee)
		boots.append(boot)
		arms.append(shoulder)
		elbows.append(elbow)
		detail(hip,"leg",thigh)
		detail(knee,"knee",shin)
		detail(boot,"sole",shoe)
		detail(shoulder,"sleeve",sleeve)
		detail(elbow,"fist",forearm)
	if not friendly:
		var m=Kit.new()
		for s in [-1,1]:
			m.oval(Vector3(.062*s,.123,-.164),Vector3(.023,.012,.009),SIGNAL,8)
		marker=m.attach(skull,Vector3.ZERO,"",Kit.glow("ff702e"))
		marker.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if mode==2:
		tell=preload("res://art/telegraph.gd").new()
		add_child(tell)
		var panel=Kit.new()
		for j in 3:
			panel.box(Vector3(0,.36+j*.059,-.273),Vector3(.302,.023,.025),SIGNAL)
		vents=panel.attach(spine,Vector3.ZERO,"",Kit.glow(SIGNAL))
		vents.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in 2:
			var plate=Kit.new()
			plate.box(Vector3.ZERO,Vector3(.158,.249,.044),STEEL,.016)
			for j in 3:
				plate.box(Vector3(0,.055*j-.055,-.025),Vector3(.106,.012,.016),COAL)
			plate.box(Vector3(0,.103,-.025),Vector3(.139,.013,.01),GOLD)
			shutters.append(plate.attach(spine,Vector3((2*i-1)*.151,.418,-.312)))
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
			plate.box(Vector3.ZERO,Vector3(.51,.128,.12),"637f92",.022)
			plate.box(Vector3(0,.016,-.062),Vector3(.37,.031,.012),"d9bd73")
			for x in [-.21,.21]: plate.box(Vector3(x,0,-.064),Vector3(.031,.042,.018),COAL)
			plates.append(plate.attach(spine,Vector3(0,.24+j*.137,-.242)))
	animate(0,0,5)
	return self

func detail(parent,key,fn):
	var id="actor"+str(mode)+"_"+str(outfit)+key
	if Kit.library.has(id): return Kit.instance(parent,id)
	var m=Kit.new()
	fn.call(m)
	return m.attach(parent,Vector3.ZERO,id)

func torso(m):
	m.box(Vector3(0,.073,0),Vector3(.427,.23,.319),trouser,.046)
	m.loft(Vector3.ZERO,[[.09,.211,.16,0],[.166,.228,.192,0],[.19,.218,.178,0],[.23,.215,.193,-.008],[.33,.224,.189,-.01],[.45,.26,.204,-.008],[.508,.279,.19,0],[.55,.258,.177,.011],[.59,.172,.14,0],[.612,.115,.11,0]],coat,20)
	m.tube(Vector3.UP*.565,Vector3.UP*.638,.153,.129,Color(coat).darkened(.26),16)
	m.bar(Vector3(0,.16,-.193),Vector3(0,.545,-.205),.009,STRAP)
	for s in [-1,1]:
		m.bar(Vector3(.095*s,.56,-.146),Vector3(0,.414,-.213),.015,Color(coat).lightened(.12))
		m.box(Vector3(.122*s,.31,-.18),Vector3(.121,.096,.042),Color(coat).darkened(.14),.018,Vector3(0,-.33*s,0))
	m.box(Vector3(0,.108,-.01),Vector3(.485,.105,.391),STRAP,.023)
	m.box(Vector3(0,.115,-.215),Vector3(.098,.068,.026),METAL,.01)
	m.bar(Vector3.UP*.58,Vector3.UP*.69,.108,skin)
	for s in [-1,1]:
		m.box(Vector3(.176*s,.107,-.198),Vector3(.115,.128,.076),"655640",.014)
		m.box(Vector3(.176*s,.148,-.243),Vector3(.121,.044,.022),STRAP)
		m.box(Vector3(.16*s,.386,-.195),Vector3(.061,.44,.038),STRAP,.008,Vector3(0,0,-s*.13))
	m.box(Vector3(0,.369,-.217),Vector3(.084,.53,.032),STRAP,.008,Vector3(0,0,-.682))
	m.box(Vector3(.071,.445,-.243),Vector3(.10,.036,.019),BONE,0,Vector3(0,0,-.682))
	if mode==5:
		for s in [-1,1]:
			for j in 3:
				m.blob(Vector3(s*(.19+j*.037),.66-j*.064,.012),Vector3(.111,.126,.138),"bf5784" if j==1 else "723448",j)
		m.bar(Vector3.UP*.56,Vector3.UP*.68,.211,"ed827c")
	elif mode==6:
		m.box(Vector3(0,.38,.24),Vector3(.42,.42,.18),COAL,.04)
	elif mode==2:
		m.box(Vector3(0,.42,-.215),Vector3(.481,.354,.104),COAL,.046)
		for s in [-1,1]:
			m.bar(Vector3(s*.156,.12,.28),Vector3(s*.156,.84,.28),.105,RUST,9)
			m.bar(Vector3(s*.156,.81,.28),Vector3(s*.156,.86,.28),.076,STEEL,8)
			m.bar(Vector3(s*.156,.24,.28),Vector3(s*.156,.3,.28),.113,COAL,8)
	elif mode==1:
		m.box(Vector3(0,.309,-.017),Vector3(.482,.083,.403),GOLD,.017)
		for s in [-1,1]:
			m.bar(Vector3(.15*s,.31,-.19),Vector3(.188*s,.52,-.158),.025,GOLD)
			m.bar(Vector3(.15*s,.31,.192),Vector3(.188*s,.52,.134),.025,GOLD)
		m.box(Vector3(0,.368,.198),Vector3(.161,.24,.054),RUST,.012)
	elif friendly:
		m.box(Vector3(0,.349,.252),Vector3(.39,.499,.214),"5b5a42",.048)
		m.bar(Vector3(.177,.43,.259),Vector3(.177,.815,.259),.013,COAL)
		m.bar(Vector3.UP*.533,Vector3.UP*.624,.241,"214855",9)
		m.box(Vector3(-.061,.493,-.204),Vector3(.14,.23,.043),"29716c",.021,Vector3(.31,0,-.29))
	else:
		# Distinct rural workers and patrol silhouettes, cached by outfit.
		match outfit:
			0:
				m.box(Vector3(.113,.449,-.224),Vector3(.14,.064,.023),"c29467")
				m.box(Vector3(-.135,.326,-.221),Vector3(.135,.134,.066),"552b23",.013)
				for j in 3:
					m.box(Vector3(-.066+j*.044,.098,-.207),Vector3(.026,.056,.02),METAL)
			1:
				m.box(Vector3(.021,.39,.195),Vector3(.361,.369,.177),"384138",.051)
				m.box(Vector3(.02,.327,.291),Vector3(.25,.137,.067),"726752",.024)
				m.bar(Vector3(-.105,.45,.209),Vector3(-.119,.758,.211),.009,STRAP)
				m.box(Vector3(-.095,.42,-.211),Vector3(.106,.151,.069),COAL,.014)
				for j in 3:
					m.box(Vector3(-.095,.384+j*.019,-.248),Vector3(.075,.008,.009),METAL)
			2:
				m.tube(Vector3.UP*.512,Vector3.UP*.629,.214,.164,"9c8967",12)
				m.bar(Vector3(-.23,.498,.189),Vector3(.23,.498,.189),.092,"6e4830",10)
				for s in [-1,1]:
					m.bar(Vector3(s*.128,.498,.18),Vector3(s*.162,.498,.18),.101,STRAP,9)
			3:
				m.box(Vector3(0,.456,-.201),Vector3(.251,.146,.061),"5b6361",.012)
				m.box(Vector3(0,.166,.186),Vector3(.35,.186,.116),STRAP,.023)
				for j in 3:
					m.box(Vector3(-.084+.086*j,.455,-.239),Vector3(.052,.083,.021),"8e9898",.009)

const STEEL="4a525dd1"
func head(m):
	m.loft(Vector3.ZERO,[[-.061,.045,.061,-.108],[-.043,.082,.107,-.075],[.007,.117,.146,-.043],[.067,.136,.151,-.024],[.103,.147,.156,-.012],[.135,.146,.148,-.009],[.16,.145,.162,-.009],[.218,.141,.153,0],[.256,.118,.126,.004],[.284,.079,.086,.006],[.295,.022,.021,.007]],skin,24)
	m.loft(Vector3.ZERO,[[.057,.022,.02,-.167],[.072,.034,.034,-.174],[.088,.029,.034,-.182],[.14,.017,.023,-.159],[.161,.014,.017,-.152]],skin,12)
	for s in [-1,1]:
		m.oval(Vector3(.145*s,.091,-.012),Vector3(.026,.052,.032),skin)
		m.oval(Vector3(.065*s,.122,-.145),Vector3(.055,.032,.022),Color(skin).darkened(.58))
		m.bar(Vector3(.026*s,.146,-.168),Vector3(.113*s,.161,-.115),.015,Color(skin).darkened(.27))
		m.oval(Vector3(.078*s,.079,-.122),Vector3(.048,.028,.03),skin)
	if friendly:
		for s in [-1,1]:
			m.box(Vector3(s*.07,.13,-.162),Vector3(.044,.031,.017),COAL,.007)
			m.box(Vector3(s*.072,.164,-.165),Vector3(.081,.016,.015),STRAP,0,Vector3(0,0,s*.079))
		m.box(Vector3(0,.015,-.191),Vector3(.086,.015,.009),"653930")
		m.blob(Vector3(0,.187,.062),Vector3(.248,.234,.204),STRAP)
		m.bar(Vector3.UP*.192,Vector3.UP*.257,.196,RUST if mode==3 else "3b5045",11)
		m.tube(Vector3.UP*.249,Vector3.UP*.379,.187,.071,"bb5125" if mode==3 else "465747",11)
		m.box(Vector3(.074,.221,-.174),Vector3(.063,.059,.028),BONE,.007)
		if mode==3: m.bar(Vector3(.125,.153,.076),Vector3(.129,-.132,.132),.072,STRAP)
	else:
		m.bar(Vector3(-.105,.083,-.144),Vector3(-.065,.044,-.174),.006,"773c35")
		if mode==5:
			m.box(Vector3(0,-.029,-.196),Vector3(.19,.185,.078),"391d2c",.04)
			for s in [-1,1]:
				m.box(Vector3(.09*s,-.027,-.229),Vector3(.035,.178,.045),"df7390",.012)
			m.box(Vector3(0,-.125,-.216),Vector3(.203,.047,.081),"a45563",.012)
		elif mode==6:
			m.box(Vector3(0,.24,0),Vector3(.436,.163,.42),"284258",.06)
			m.box(Vector3(0,.199,-.183),Vector3(.43,.039,.169),"738ba3",.014)
			m.box(Vector3(0,.018,-.186),Vector3(.239,.123,.096),COAL,.025)
		elif mode==2:
			m.box(Vector3(0,.013,-.179),Vector3(.296,.181,.171),STEEL,.04)
			for s in [-1,1]:
				m.bar(Vector3(s*.126,.004,-.218),Vector3(s*.156,.004,-.297),.081,COAL)
				m.bar(Vector3(s*.156,.004,-.297),Vector3(s*.172,.004,-.31),.068,GOLD)
			m.tube(Vector3.UP*.186,Vector3.UP*.335,.225,.162,COAL,9)
			m.box(Vector3(0,.243,-.14),Vector3(.43,.091,.291),STEEL,.025)
		else:
			m.oval(Vector3(0,.008,-.182),Vector3(.073,.032,.015),"39282a")
			for i in 4: m.box(Vector3(i*.033-.05,.03,-.199),Vector3(.019,.031,.012),BONE)
			if mode==1:
				m.bar(Vector3.UP*.187,Vector3.UP*.238,.212,GOLD,9)
				m.tube(Vector3.UP*.232,Vector3.UP*.317,.195,.129,"cb7624",9)
			else:
				if outfit==1:
					m.tube(Vector3.UP*.194,Vector3.UP*.354,.215,.18,"394c35",9)
					m.box(Vector3(0,.212,-.215),Vector3(.31,.032,.165),"394c35")
					return
				if outfit==2:
					m.bar(Vector3.UP*.191,Vector3.UP*.334,.199,"644232",9)
					m.bar(Vector3.UP*.185,Vector3.UP*.242,.211,"b88952",9)
					return
				m.oval(Vector3(0,.227,.025),Vector3(.155,.088,.155),"443b32")
				m.box(Vector3(-.139,.204,-.074),Vector3(.066,.11,.156),STRAP,.02)

func thigh(m):
	m.loft(Vector3.ZERO,[[-.39,.089,.093,0],[-.348,.101,.097,0],[-.31,.095,.104,0],[-.277,.107,.12,0],[-.19,.109,.132,0],[-.077,.128,.152,0],[.04,.119,.125,0]],trouser)
	m.box(Vector3(0,-.205,-.089),Vector3(.177,.077,.054),STRAP,.015)
func shin(m):
	m.loft(Vector3.ZERO,[[-.36,.072,.069,0],[-.21,.082,.092,.014],[-.164,.097,.106,.018],[-.098,.099,.113,.022],[-.045,.091,.099,0],[.02,.09,.092,0]],trouser)
	m.box(Vector3(0,-.053,-.079),Vector3(.161,.177,.092),STEEL if mode==2 else COAL,.025)
	m.bar(Vector3.DOWN*.193,Vector3.DOWN*.34,.091,STRAP)
func shoe(m):
	m.loft(Vector3.ZERO,[[-.09,.096,.154,-.057],[-.05,.098,.157,-.057],[-.015,.091,.144,-.052],[.027,.086,.113,-.023],[.082,.083,.082,0]],GLOVE)
	for j in 4: m.bar(Vector3(-.047,.039-j*.013,-.111-j*.017),Vector3(.047,.039-j*.013,-.111-j*.017),.005,STRAP)
	m.box(Vector3(0,-.102,-.057),Vector3(.202,.038,.329),COAL,.015)
func sleeve(m):
	m.loft(Vector3.ZERO,[[-.35,.082,.086,0],[-.32,.105,.099,0],[-.27,.091,.095,0],[-.226,.107,.108,0],[-.092,.116,.128,0],[0,.113,.127,0],[.057,.086,.105,0],[.084,.042,.061,0]],coat)
	m.bar(Vector3.DOWN*.128,Vector3.DOWN*.199,.12,GOLD if mode==1 else STRAP)
	if mode==2:
		m.box(Vector3(0,0,0),Vector3(.303,.227,.447),STEEL,.044)
		m.box(Vector3(0,-.033,-.215),Vector3(.252,.077,.048),RUST)
		for z in [-.105,.051]: m.tube(Vector3(0,.085,z),Vector3(0,.244,z),.068,0,METAL,6)
func forearm(m):
	m.loft(Vector3.ZERO,[[-.282,.056,.058,0],[-.17,.069,.068,0],[-.083,.088,.09,.008],[-.038,.095,.087,.01],[.025,.078,.08,0]],skin if mode<2 else coat)
	m.bar(Vector3.DOWN*.186,Vector3.DOWN*.27,.081,STRAP)
	m.oval(Vector3(0,-.318,-.011),Vector3(.078,.09,.066),skin if mode<2 else GLOVE)
	for j in 4:
		m.oval(Vector3(-.051+j*.034,-.381,-.046),Vector3(.017,.052-.004*j,.028),skin if mode<2 else GLOVE,8)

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
	walk+=dt*speed*(2.48 if mode==1 else 3.35)/scale_factor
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
		var shift=.083 if heat_state==5 else (.23 if heat_state==4 else .135)
		for i in 2:
			var x=shutters[i].position.x
			shutters[i].position.x=move_toward(x,shift*(i*2-1),dt*.98)
		# Keep the charge readable under sustained automatic fire.
		flinch=minf(flinch,.14 if heat_state==5 else .4)
	var ready=1.-smoothstep(1.6,4.,dist/scale_factor)
	var bob=absf(swing)*.052*gait
	spine.position=Vector3(0,.84-bob+.012*inhale,-.11*lunge)
	spine.rotation=Vector3((-.046 if friendly else -.19)-gait*.19-lunge*.31+flinch*.55,swing*.23*gait+.28*lunge*(1 if side else -1),.066*swing*gait+flinch*.19)
	skull.rotation=Vector3(-spine.rotation.x*.69+inhale*.053,sin(rest+clock*1.04)*.15,.08*flinch if friendly else -.113)
	var glance=sin(rest+clock*3.2)*listening
	spine.rotation.x+=.11*listening-.08*pursuit
	skull.rotation+=Vector3(-.06*listening+.07*pursuit,.42*glance,.16*glance)
	if mode==0:
		spine.rotation.z+=sin(rest+walk*.5)*.12*gait
		spine.rotation.x-=.05*outfit
		skull.rotation.z+=sin(clock*1.4+rest)*.12
	spine.position.y-=.19*brace+.08*dazed+.074*limp*maxf(swing,0.)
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
		legs[i].rotation.x=.615*amp+bend*.51
		knees[i].rotation.x=-bend-.62*brace
		if i==0: knees[i].rotation.x-=.35*limp
		boots[i].rotation.x=-legs[i].rotation.x+bend-.48*raise_foot
		var windup=1.18*lunge if i==side else -.29*lunge
		var lift=.06+.066*inhale if friendly else .52-.56*amp+windup+.61*ready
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
		elbows[i].rotation=Vector3(.47 if friendly else .63+.23*amp-.49*lunge,0,-s*.18)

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

# The radio operator and the shift trapped on level 12.
extends Node3D
const Kit=preload("res://art/mesh.gd")
const Actor=preload("res://art/actor.gd")
const RUBBER="20282d"
const CHROME="8b9291d1"
const IVORY="ece2c6"
const UNIFORM="2e464c"
const CROSS="b43926"
const STATIONS=[
	# x, z, heading away from +Z (radians), seat height or zero
	[-.96,0.,.15,0.],[-1.97,-1.04,.59,0.],[.43,-1.31,-1.85,0.],
	[1.84,-1.30,-2.81,0.],[2.86,-2.62,-1.94,.43],
	[2.52,-4.29,-.81,.39],[1.41,-3.87,1.78,.42],
	[-.68,-3.34,.34,.41],[-2.08,-3.77,1.29,0.],
	[-2.55,-5.34,2.2,0.],[-1.32,-5.99,-.87,0.],[-.40,-5.62,.46,0.]
]
var people=[]
var faces=[]
var hand_mic
var cord=[]
var lids={}
var sleeves={}
var dusty_air

func build():
	var supports=Kit.new()
	var wire=Kit.new()
	wire.bar(Vector3.ZERO,Vector3.UP,.006,"171b20",6)
	var cord_segment=wire.bake()
	for j in 19: cord.append(Kit.show_mesh(self,cord_segment))
	# A soft scattering envelope at the edge of each real spotlight.
	dusty_air=ShaderMaterial.new()
	dusty_air.shader=Shader.new()
	dusty_air.shader.code="""
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
varying float distance_along;
void vertex(){
	distance_along = clamp(-VERTEX.z / 2.4, 0.0, 1.0);
}
void fragment(){
	float opacity = 1.0 - smoothstep(0.0, 1.0, distance_along);
	ALBEDO = vec3(0.55, 0.76, 1.0);
	ALPHA = opacity * opacity * 0.047;
}
"""
	for j in STATIONS.size():
		var p=STATIONS[j]
		var worker=Actor.new().make(self,4)
		worker.set_process(false)
		worker.set_physics_process(false)
		worker.position=Vector3(p[0],0,p[1])
		worker.rotation.y=PI+p[2]
		worker.scale=Vector3.ONE*(1. if j<2 else .945+.065*absf(sin(j*7.7)))
		people.append(worker)
		if p[3]>0.:
			worker.position.y=p[3]-.78*worker.scale.y
			supports.box(Vector3(p[0],p[3]*.5,p[1]),Vector3(.70,p[3],.55),"4b4e42",.025,Vector3(0,p[2],0))
			supports.box(Vector3(p[0],p[3]-.04,p[1]),Vector3(.72,.06,.57),"96744c",.01,Vector3(0,p[2],0))
		if j<2:
			for part in worker.skull.get_children(): part.hide()
			portrait(worker.skull,j)
		helmet(worker.skull,j)
		equipment(worker,j)
	supports.attach(self)
	mic(people[0].spine)

func portrait(parent,j):
	var m=Kit.new()
	var skin=Color("bd8264" if j==0 else "a66d4c")
	var shadow=skin.darkened(.35)
	var lip=Color("804635")
	m.loft(Vector3.ZERO,[[-.059,.048,.068,-.117],[-.047,.081,.090,-.094],
		[.004,.117,.143,-.039],[.052,.135,.155,-.019],[.086,.141,.163,-.009],
		[.126,.146,.152,-.004],[.15,.145,.164,-.006],[.22,.147,.158,.007],
		[.275,.123,.147,.005],[.302,.08,.11,0]],skin,28)
	m.loft(Vector3.ZERO,[[.055,.012,.022,-.172],[.062,.032,.031,-.177],
		[.079,.028,.032,-.19],[.102,.019,.032,-.177],[.156,.016,.019,-.151]],skin,15)
	var eyes=[]
	var irises=[]
	var brows=[]
	for side in [-1,1]:
		m.oval(Vector3(side*.147,.084,.009),Vector3(.022,.049,.029),skin)
		m.oval(Vector3(side*.153,.086,-.007),Vector3(.013,.032,.018),shadow)
		m.oval(Vector3(side*.018,.062,-.202),Vector3(.008,.004,.005),"523834",8)
		m.oval(Vector3(side*.069,.115,-.136),Vector3(.048,.027,.018),shadow)
		m.bar(Vector3(side*.029,.148,-.169),Vector3(side*.098,.16,-.122),.015,skin)
		m.bar(Vector3(side*.051,.09,-.162),Vector3(side*.094,.09,-.133),.003,shadow)
		var eye=Kit.node(parent,Vector3(side*.063,.117,-.153))
		eye.rotation.y=-side*.36
		eyes.append(eye)
		var white=Kit.new()
		white.oval(Vector3.ZERO,Vector3(.032,.014,.009),"e0cfb8",14)
		white.bar(Vector3(-.03,.003,-.004),Vector3(0,.014,-.004),.0026,"49322c")
		white.bar(Vector3(0,.014,-.004),Vector3(.03,.003,-.004),.0026,"49322c")
		white.attach(eye)
		var look=Kit.new()
		look.oval(Vector3.ZERO,Vector3(.012,.013,.004),"426060" if j==0 else "61412f")
		look.oval(Vector3(0,0,-.003),Vector3(.007,.008,.003),"181c22")
		look.oval(Vector3(-.003,.004,-.006),Vector3.ONE*.0028,"f9eace",7)
		irises.append(look.attach(eye,Vector3(0,0,-.01)))
		var brow=Kit.new()
		brow.tube(Vector3(-side*.038,0,-.018),Vector3(side*.019,.006,.008),.009,.012,"432f29")
		brow.tube(Vector3(side*.019,.006,.008),Vector3(side*.048,.001,.032),.012,.003,"432f29")
		brows.append(brow.attach(parent,Vector3(side*.063,.151,-.16)))
		# Oil and rock dust caught in the cheeks, dark streaks at the hairline.
		for n in 8:
			var px=side*(.067+n*.006)
			var py=.053+sin(n*4.6+side)*.017
			var pz=-.018-.155*sqrt(1.-px*px/.0182)
			m.oval(Vector3(px,py,pz),Vector3(.005,.004+n*.00085,.003),shadow,7)
		m.bar(Vector3(side*.14,.162,-.029),Vector3(side*.152,.016,-.083),.014,RUBBER)
		m.bar(Vector3(side*.152,.016,-.083),Vector3(side*.047,-.058,-.114),.013,RUBBER)
		m.box(Vector3(side*.154,.04,-.08),Vector3(.018,.025,.034),CHROME,.004)
		if j==1:
			m.bar(Vector3(side*.128,.091,-.057),Vector3(side*.111,.001,-.094),.027,"473a33")
			m.bar(Vector3(side*.113,.006,-.079),Vector3(side*.049,-.035,-.165),.029,"473a33")
			m.bar(Vector3(side*.011,.035,-.187),Vector3(side*.056,.021,-.17),.012,"413832")
	m.oval(Vector3(0,.019,-.184),Vector3(.042,.009,.006),lip)
	m.box(Vector3(0,-.037,-.186),Vector3(.092,.031,.011),"483a33" if j==1 else skin,.005)
	m.bar(Vector3(-.116,.127,-.097),Vector3(-.095,.083,-.142),.003,"8b3e31")
	m.attach(parent)
	var opening=Kit.new()
	opening.oval(Vector3.ZERO,Vector3(.039,.012,.006),"392322")
	var lower=Kit.new()
	lower.oval(Vector3.ZERO,Vector3(.04,.008,.005),lip)
	faces.append({"eyes":eyes,"irises":irises,"brows":brows,
		"opening":opening.attach(parent,Vector3(0,.013,-.187)),
		"lip":lower.attach(parent,Vector3(0,.006,-.187))})

func helmet(parent,j):
	var tint=[IVORY,"c78330","c79938","8b5638","d59032","b74d2c"][0 if j==0 else 1+(j-1)%5]
	if not lids.has(tint):
		var m=Kit.new()
		m.loft(Vector3.ZERO,[[.182,.177,.21,-.013],[.196,.186,.212,-.015],
			[.244,.188,.208,.003],[.293,.17,.181,.014],[.332,.123,.158,.016],
			[.365,.071,.112,.01],[.38,.024,.041,.01]],tint,20)
		m.loft(Vector3.ZERO,[[.177,.206,.25,-.023],[.188,.205,.254,-.024],[.2,.19,.227,-.016]],tint,20)
		m.bar(Vector3.UP*.206,Vector3.UP*.24,.199,RUBBER,22)
		for side in [-1,1]:
			m.bar(Vector3(side*.059,.30,-.164),Vector3(side*.059,.361,-.036),.013,tint)
			m.bar(Vector3(side*.059,.361,-.036),Vector3(side*.059,.36,.089),.013,tint)
			m.box(Vector3(side*.195,.216,-.005),Vector3(.023,.028,.086),IVORY,.004)
			m.bar(Vector3(side*.181,.135,.013),Vector3(side*.207,.135,.013),.053,RUBBER,12)
			m.bar(Vector3(side*.207,.135,.013),Vector3(side*.211,.135,.013),.039,tint,12)
			if j==0:
				m.box(Vector3(side*.174,.284,-.007),Vector3(.01,.022,.066),CROSS)
				m.box(Vector3(side*.174,.284,-.007),Vector3(.01,.064,.022),CROSS)
		m.box(Vector3(0,.247,-.201),Vector3(.153,.129,.07),RUBBER,.018)
		m.bar(Vector3(0,.25,-.222),Vector3(0,.25,-.282),.059,CHROME,18)
		m.bar(Vector3(0,.25,-.27),Vector3(0,.25,-.292),.052,RUBBER,18)
		m.bar(Vector3(0,.25,-.291),Vector3(0,.25,-.294),.044,"71878a",18)
		for n in 6:
			var a=n*TAU/6.
			m.bar(Vector3(.055*cos(a),.25+.055*sin(a),-.24),Vector3(.055*cos(a),.25+.055*sin(a),-.273),.005,"363e40")
		lids[tint]=m.bake()
	Kit.show_mesh(parent,lids[tint])
	if j in [1,2,7,8,10,11]:
		var bulb=Kit.new()
		bulb.oval(Vector3.ZERO,Vector3(.039,.039,.007),IVORY)
		bulb.attach(parent,Vector3(0,.25,-.296),"",Kit.glow("d3eeff"))
	if j in [1,8]:
		var lamp=SpotLight3D.new()
		parent.add_child(lamp)
		lamp.position=Vector3(0,.25,-.319)
		lamp.rotation.x=-.27
		lamp.spot_range=6.8
		lamp.spot_angle=21.
		lamp.spot_attenuation=.9
		lamp.light_color=Color("a6dfff")
		lamp.light_energy=4.6
		var beam=Kit.new()
		beam.tube(Vector3.ZERO,Vector3(0,0,-2.4),.029,.68,"e8f6ff",18)
		var cone=beam.attach(lamp,Vector3.ZERO,"",dusty_air)
		cone.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func equipment(worker,j):
	var tint="366980" if j==0 else ["a37738","ce632d","65747a"][j%3]
	if not sleeves.has(tint):
		var m=Kit.new()
		for side in [-1,1]:
			m.box(Vector3(side*.151,.377,-.208),Vector3(.089,.377,.041),tint,.01,Vector3(0,0,-side*.18))
			m.box(Vector3(side*.158,.405,-.232),Vector3(.083,.049,.009),IVORY,.003,Vector3(0,0,-side*.18))
			m.box(Vector3(side*.17,.42,.36),Vector3(.048,.31,.02),tint,.005)
		m.box(Vector3(0,.268,-.211),Vector3(.395,.047,.039),IVORY,.007)
		m.box(Vector3(0,.327,.364),Vector3(.38,.055,.018),IVORY,.005)
		m.box(Vector3(-.117,.341,-.237),Vector3(.126,.047,.013),UNIFORM,.003)
		for i in 5: m.box(Vector3(-.156+i*.018,.34,-.245),Vector3(.01,.02,.003),IVORY)
		if j==0:
			m.box(Vector3(.074,.48,-.234),Vector3(.1,.1,.026),IVORY,.007)
			m.box(Vector3(.074,.48,-.249),Vector3(.024,.081,.009),CROSS)
			m.box(Vector3(.074,.48,-.249),Vector3(.081,.024,.009),CROSS)
		sleeves[tint]=m.bake()
	Kit.show_mesh(worker.spine,sleeves[tint])
	for arm in worker.arms:
		var band=Kit.new()
		band.bar(Vector3.DOWN*.12,Vector3.DOWN*.189,.122,IVORY if j!=0 else CROSS,12)
		band.attach(arm)
	if j==5:
		var wrap=Kit.new()
		for i in 6: wrap.bar(Vector3.DOWN*(.074+i*.024),Vector3.DOWN*(.103+i*.024),.094-i*.002,"cfc7af" if i!=2 else "8e4b3f",13)
		wrap.attach(worker.elbows[1])

func mic(parent):
	hand_mic=Kit.node(parent)
	var handset=Kit.new()
	handset.box(Vector3(0,.029,-.018),Vector3(.097,.195,.083),RUBBER,.014)
	handset.box(Vector3(0,.128,-.01),Vector3(.108,.104,.092),"313a3e",.016)
	handset.box(Vector3(.054,.092,-.009),Vector3(.013,.067,.037),"bd5725",.003)
	for j in 6:
		handset.box(Vector3(0,.101+j*.011,-.057),Vector3(.081,.005,.005),"0e1519")
	handset.bar(Vector3(0,-.078,-.021),Vector3(0,-.105,-.021),.012,CHROME,12)
	handset.attach(hand_mic)

# Solve the arm in shoulder space so the gloved hand stays on the receiver.
func hold(worker,side,grip):
	var arm=worker.arms[side]
	var elbow=worker.elbows[side]
	var axis=(grip-arm.position).normalized()
	var reach=clampf(arm.position.distance_to(grip),.06,.647)
	var length=(reach*reach+.33*.33-.318*.318)/(2.*reach)
	var pole=Vector3(-.56 if side==0 else .56,-1.,.12)
	var off=(pole-axis*pole.dot(axis)).normalized()
	var middle=axis*length+off*sqrt(maxf(0.,.33*.33-length*length))
	arm.basis=Basis(Quaternion(Vector3.DOWN,middle.normalized()))
	elbow.basis=arm.basis.inverse()*Basis(Quaternion(Vector3.DOWN,(axis*reach-middle).normalized()))

func wire_to_desk(t,lift):
	var a=Vector3(-1.18,1.006,.993)
	var b=to_local(hand_mic.to_global(Vector3(0,-.106,-.02)))
	var past=a
	for n in cord.size():
		var f=(n+1.)/cord.size()
		var p=a.lerp(b,f)
		p.y-=sin(PI*f)*(.17+.12*lift)
		p.x+=sin(PI*f)*(.33+sin(t*3.5)*.012)
		p.y=maxf(.902,p.y)
		var span=p-past
		cord[n].position=past
		cord[n].basis=Basis(Quaternion(Vector3.UP,span.normalized()))*Basis.from_scale(Vector3(1.,span.length()+.001,1.))
		past=p

func speech(j,t,i,u):
	var face=faces[j]
	var speaking=(i==2 if j==1 else i in [3,4,5,6])
	var cadence=(.58+.42*sin(t*7.18))*(.58+.42*sin(t*26.+sin(t*9.)))
	var strength=cadence*smoothstep(.04,.13,u)*(1.-smoothstep(.82,.94,u)) if speaking else 0.
	face.opening.scale.y=.26+strength*1.07
	face.opening.position.y=.014-.012*strength
	face.lip.position.y=.009-.023*strength
	var blink=1.-smoothstep(.012,.105,absf(fmod(t+j*.63,2.96)-.48))
	var worry=smoothstep(2.9,3.35,t)*(1.-smoothstep(6.,9.,t))
	var seek=.005*sin(.81*t)+.003*tanh(5.*sin(t*2.4))
	for n in 2:
		face.eyes[n].scale.y=clampf(1.-blink-worry*.51,.055,1.)
		face.irises[n].position.x=seek
		face.brows[n].position.y=.151+.011*worry+.003*sin(t*4.)+strength*.005
		face.brows[n].rotation.z=(1 if n else -1)*(.13-.48*worry)

func pose(t,i,u):
	var lift=smoothstep(8.70,10.1,t)*(1.-smoothstep(22.3,24.35,t))
	for j in people.size():
		var worker=people[j]
		var start=3.+.025*(j%5)
		var recoil=smoothstep(start,start+.32,t)*(1.-smoothstep(start+1.,start+2.83,t))
		var breath=sin(t*(2.47+j*.023)+j*3.61)
		var seat=STATIONS[j][3]>0.
		var bend=.16 if not seat else 1.52
		bend+=.55*recoil if not seat else 0.
		var lower=.732*(cos(.16)-cos(bend)) if not seat else 0.
		worker.position.y=(STATIONS[j][3]-.78*worker.scale.y if seat else 0.)-lower
		for n in 2:
			var side=-1 if n==0 else 1
			worker.legs[n].rotation.x=1.5 if seat else bend
			worker.knees[n].rotation.x=-1.48 if seat else -2.*bend
			worker.boots[n].rotation.x=-.02 if seat else bend
			worker.arms[n].rotation=Vector3(.09+recoil*.95+.032*breath,0,side*(.12+.25*recoil))
			worker.elbows[n].rotation=Vector3(.37+.07*breath+1.15*recoil,0,-side*.16)
		worker.spine.position.y=.866+breath*.009
		worker.spine.rotation=Vector3(-.089-.45*recoil-.026*breath,.06*sin(t*.86+j),.026*breath)
		worker.skull.rotation=Vector3(.05+.044*breath-.24*recoil,.3*sin(t*.9+j*2.1),.04*sin(t*1.8+j))
		if j<2: speech(j,t,i,u)
		match j:
			0:
				var toward=smoothstep(5.5,6.55,t)*(1.-smoothstep(8.36,9.5,t))
				worker.spine.rotation.y=-.42*toward
				worker.spine.rotation.x=-.183-.19*recoil+.033*breath+.10*lift
				worker.skull.rotation.y=-.66*toward-.12*lift+.052*sin(t*2.5)
				worker.skull.rotation.x=-.32+.38*lift+breath*.045+.046*absf(sin(4.*t))*lift
				var grip=Vector3(-.26,.294+.23*recoil,-.398).lerp(Vector3(-.124,.51,-.378),lift)
				grip.y+=.011*sin(t*4.5)
				hold(worker,0,grip)
				hand_mic.position=grip
				hand_mic.rotation=Vector3(.28*lift,.23,-.28*lift)
				hold(worker,1,Vector3(.335,.323+.28*recoil,-.382+.14*recoil))
			1:
				var listen=smoothstep(5.1,6.83,t)*(1.-smoothstep(9.3,10.4,t))
				worker.skull.rotation.y=-.5+.74*listen+.11*sin(t*1.05)
				worker.skull.rotation.x=-.21+.31*listen+.035*breath
				hold(worker,1,Vector3(.324,.187,-.21).lerp(Vector3(.258,.768,-.042),listen))
			5:
				worker.skull.rotation=Vector3(-.49+.06*breath,.18,-.24)
				worker.spine.rotation.z=.13
				hold(worker,1,Vector3(.05,.174,-.318))
				hold(worker,0,Vector3(.133,.24,-.316))
			6:
				worker.spine.rotation.x=-.41+.048*breath-.18*recoil
				worker.skull.rotation.x=-.36
				hold(worker,0,Vector3(-.18,.27,-.536+.05*breath))
				hold(worker,1,Vector3(.103,.295,-.518))
			4,7:
				hold(worker,0,Vector3(-.224,.77,-.217))
				worker.skull.rotation.x=-.24+.04*breath
			8,9:
				worker.skull.rotation.y=.45*sin(t*.85+j)
				worker.skull.rotation.x=.23*sin(t*1.46)-.14
	wire_to_desk(t,lift)

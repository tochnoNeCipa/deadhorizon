# The radio operator and the shift trapped on level 12.
extends Node3D
const Kit=preload("res://art/mesh.gd")
const Actor=preload("res://art/actor.gd")
const RUBBER="20282d"
const CHROME="8b9291d1"
const IVORY="ece2c6"
const STATIONS=[
	# x, z, heading away from +Z (radians), seat height or zero
	[-.96,0.,.15,0.],[-1.97,-1.04,.59,0.],[.43,-1.31,-1.85,0.],
	[1.84,-1.30,-2.81,0.],[2.86,-2.62,-1.94,.43],
	[2.52,-4.29,-.81,.39],[1.41,-3.87,1.78,.42],
	[-.68,-3.34,.34,.41],[-2.08,-3.77,1.29,0.],
	[-2.55,-5.34,2.2,0.],[-1.32,-5.99,-.87,0.],[-.40,-5.62,.46,0.]
]
var people=[]
var hand_mic
var cord=[]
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
		var worker=Actor.new().make(self,4,-1,"mine_"+str(j),j<2 or j==5)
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
		headlight(worker.skull,j)
		if j==5:
			var wrap=Kit.new()
			for i in 6: wrap.bar(Vector3.DOWN*(.074+i*.024),Vector3.DOWN*(.103+i*.024),.079-i*.001,"cfc7af" if i!=2 else "8e4b3f",18)
			wrap.attach(worker.elbows[1])
	supports.attach(self)
	mic(people[0].spine)

func headlight(parent,j):
	if j in [1,2,7,8,10,11]:
		var bulb=Kit.new()
		bulb.oval(Vector3.ZERO,Vector3(.019,.019,.003),IVORY)
		bulb.attach(parent,Vector3(0,.137,-.19),"",Kit.glow("d3eeff"))
	if j in [1,8]:
		var lamp=SpotLight3D.new()
		parent.add_child(lamp)
		lamp.position=Vector3(0,.137,-.211)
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
	var reach=clampf(arm.position.distance_to(grip),.06,.667)
	var length=(reach*reach+.328*.328-.34*.34)/(2.*reach)
	var pole=Vector3(-.56 if side==0 else .56,-1.,.12)
	var off=(pole-axis*pole.dot(axis)).normalized()
	var middle=axis*length+off*sqrt(maxf(0.,.328*.328-length*length))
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
	var worker=people[j]
	var speaking=(i==2 if j==1 else i in [3,4,5,6])
	var cadence=(.58+.42*sin(t*7.18))*(.58+.42*sin(t*26.+sin(t*9.)))
	var strength=cadence*smoothstep(.04,.13,u)*(1.-smoothstep(.82,.94,u)) if speaking else 0.
	var blink=1.-smoothstep(.012,.105,absf(fmod(t+j*.63,2.96)-.48))
	var worry=smoothstep(2.9,3.35,t)*(1.-smoothstep(6.,9.,t))
	var seek=.005*sin(.81*t)+.003*tanh(5.*sin(t*2.4))
	worker.rig.express(strength,blink,worry,Vector2(seek*24.,.03*sin(t*1.31)))

func pose(t,i,u):
	var lift=smoothstep(8.70,10.1,t)*(1.-smoothstep(22.3,24.35,t))
	for j in people.size():
		var worker=people[j]
		worker.clock=t
		var start=3.+.025*(j%5)
		var recoil=smoothstep(start,start+.32,t)*(1.-smoothstep(start+1.,start+2.83,t))
		var breath=sin(t*(2.47+j*.023)+j*3.61)
		var seat=STATIONS[j][3]>0.
		var bend=.16 if not seat else 1.52
		bend+=.55*recoil if not seat else 0.
		var lower=.811*(cos(.16)-cos(bend)) if not seat else 0.
		worker.position.y=(STATIONS[j][3]-.78*worker.scale.y if seat else 0.)-lower
		for n in 2:
			var side=-1 if n==0 else 1
			worker.legs[n].rotation.x=1.5 if seat else bend
			worker.knees[n].rotation.x=-1.48 if seat else -2.*bend
			worker.boots[n].rotation.x=-.02 if seat else bend
			worker.arms[n].rotation=Vector3(.09+recoil*.95+.032*breath,0,side*(.12+.25*recoil))
			worker.elbows[n].rotation=Vector3(.37+.07*breath+1.15*recoil,0,-side*.16)
		worker.spine.position.y=.84+breath*.009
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
		worker.rig.follow(worker)
	wire_to_desk(t,lift)

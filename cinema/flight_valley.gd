extends Node3D
const K=preload("res://art/mesh.gd")
const DARK="25333a"
const METAL="70746fd1"
const YELLOW="ebaa41"
const PALE="ddddcc"
const MINE=Vector3(58,0,-44)
var rng=RandomNumberGenerator.new()
var storm=[]
var convoy=[]
var flag
var beacon=[]
var gulls=[]

func build(story,good):
	rng.seed=39871
	scenery(good)
	pad(Vector3.ZERO,true)
	if story!="flight":
		pad(MINE,false)
		adit()
	crossing(story=="dawn")
	birds()

func land_y(x,z):
	var ravine=smoothstep(14.,43.,-z)
	var channel=absf(x-10.*sin(z*.033))
	var shape=smoothstep(11.,35.,channel)
	var heights=sin(x*.16+z*.064)*cos(z*.076)*3.5
	var raw=ravine*lerpf(-8.,1.+heights,shape)+smoothstep(53.,121.,absf(x))*(9.+heights*3.)
	raw+=smoothstep(35.,92.,z)*(13.+heights)
	raw=lerpf(minf(raw,-.4),raw,smoothstep(6.,12.,absf(z+28.)))
	var plain=smoothstep(16.,25.,Vector2(x,z).length())
	var level=smoothstep(17.,25.,Vector2(x-MINE.x,z-MINE.z).length())
	return raw*plain*level

func scenery(good):
	var m=K.new()
	for xi in range(-24,24):
		for zi in range(-40,16):
			var x=xi*6.
			var z=zi*6.
			var a=Vector3(x,land_y(x,z),z)
			var b=Vector3(x+6.,land_y(x+6.,z),z)
			var c=Vector3(x+6.,land_y(x+6.,z+6.),z+6.)
			var d=Vector3(x,land_y(x,z+6.),z+6.)
			var tint=Color("6b6955").darkened(rng.randf_range(.0,.13))
			m.tri(a,b,c,Vector3.UP,tint)
			m.tri(a,c,d,Vector3.UP,tint.lightened(.02))
	# Snow breaks into the darker ridges along a varying rock line.
	for j in 48:
		var angle=TAU*j/48.
		var p=Vector3(sin(angle)*167.,-9.,cos(angle)*164.-63.)
		var high=rng.randf_range(32.,87.)
		var r=rng.randf_range(31.,69.)
		var summit=p+Vector3(rng.randf_range(-13.,13.),high,rng.randf_range(-11.,11.))
		var last=p+Vector3.RIGHT*r
		var snow=last.lerp(summit,.82)
		var first=snow
		for q in range(1,13):
			var next=p+Vector3.RIGHT.rotated(Vector3.UP,q*TAU/12.)*r*rng.randf_range(.83,1.2)
			if q==12: next=p+Vector3.RIGHT*r
			var edge=next.lerp(summit,rng.randf_range(.56,.94)) if q<12 else first
			var n=(last-p).normalized()
			m.tri(last,next,edge,n,Color("534e59"))
			m.tri(last,edge,snow,n,Color("6a656b"))
			m.tri(edge,snow,summit,n,Color("dfcabc") if high>46. else Color("776665"))
			last=next
			snow=edge
	# The channel curves through the flight path. This surface is confined
	# below both landing areas so it never intersects their taxi markings.
	m.box(Vector3(0,-4.44,-124),Vector3(86,.15,221),"548491b8")
	for j in 194:
		var z=rng.randf_range(-211.,-33.)
		m.box(Vector3(10.*sin(z*.033)+rng.randf_range(-11.,11.),-4.349,z),Vector3(rng.randf_range(.22,3.),.011,.076),"a4b7b6")
	m.attach(self)
	var trees=K.new()
	for j in (1340 if good else 630):
		var x=rng.randf_range(-117.,117.)
		var z=rng.randf_range(-177.,78.)
		var p=Vector3(x,land_y(x,z),z)
		if p.length()<17. or p.distance_to(MINE)<18. or absf(z+28.)<7.: continue
		if absf(x)<16. and z>0.: continue
		if p.y< -3.: continue
		var h=rng.randf_range(3.9,10.5)
		p.y-=.64
		trees.bar(p,p+Vector3.UP*h*.54,h*.019,"4f3a2b",4)
		var leaf=Color("253e37").lightened(rng.randf_range(.0,.105))
		for layer in 3:
			trees.tube(p+Vector3.UP*h*(.17+.205*layer),p+Vector3.UP*h*(.633+.196*layer),h*(.215-layer*.037),0.,leaf.lightened(layer*.022),6)
	trees.attach(self)

func sign_at(parent,p,caption,font_size,angle):
	var sign=Label3D.new()
	parent.add_child(sign)
	sign.text=caption
	sign.position=p
	sign.rotation.y=angle
	sign.font_size=72
	sign.pixel_size=font_size/72.
	sign.outline_size=0
	sign.modulate=Color("ffe4a3")
	return sign

func pad(place,main):
	var node=K.node(self,place)
	var deck=K.new()
	var lamps=K.new()
	var guides=K.new()
	for x in 8:
		for z in 8:
			deck.box(Vector3((x-3.5)*2.96,-.072,(z-3.5)*2.96),Vector3(2.943,.158,2.943),Color("4a5356").lightened(rng.randf_range(0.,.08)))
	for i in 64:
		var ang=i*TAU/64.
		var ray=Vector3.RIGHT.rotated(Vector3.UP,ang)
		if i%8!=0: deck.box(ray*5.7+Vector3.UP*.019,Vector3(.29,.016,.57),PALE,0,Vector3(0,ang,0))
		if i%4==0:
			var base=ray*7.36
			deck.bar(base,base+Vector3.UP*.093,.184,RUBBER_TONE,10)
			lamps.tube(base+Vector3.UP*.093,base+Vector3.UP*.192,.126,.069,PALE,10)
		if i%2==0:
			deck.box(ray*8.46+Vector3.UP*.029,Vector3(.26,.014,.085),YELLOW,0,Vector3(0,ang,0))
	for side in [-1,1]:
		deck.box(Vector3(1.25*side,.022,0),Vector3(.52,.017,4.54),PALE)
		for i in 7:
			var x=-9.+3.*i
			deck.box(Vector3(x,.025,side*10.63),Vector3(1.92,.013,.164),YELLOW)
			if i%2==0:
				deck.bar(Vector3(x,0,side*10.63),Vector3(x,.52,side*10.63),.091,METAL)
				guides.bar(Vector3(x,.52,side*10.63),Vector3(x,.74,side*10.63),.101,PALE)
	deck.box(Vector3(0,.023,0),Vector3(2.1,.017,.52),PALE)
	for j in 48:
		var p=Vector3(rng.randf_range(-11.,11.),.014,rng.randf_range(-11.,11.))
		deck.box(p,Vector3(.031,.006,rng.randf_range(.11,.65)),"363a36",0,Vector3(0,rng.randf_range(-.48,.48),0))
	if main:
		deck.box(Vector3(11.05,1.11,3.),Vector3(1.99,2.21,6.53),DARK,.14)
		deck.box(Vector3(10.91,2.49,3.),Vector3(2.42,.69,6.96),DARK,.045)
		sign_at(node,Vector3(9.685,2.49,3.),"КОРДОН    /    07",.51,-PI*.5)
		for i in 19:
			deck.box(Vector3(10.04,1.08,.16+i*.31),Vector3(.11,2.075,.113),METAL)
		var mast=Vector3(9.,0,8.)
		for i in 10:
			deck.bar(mast+Vector3.UP*i,mast+Vector3.UP*(i+1),.088,PALE if i%2 else "e74922")
		for i in 3:
			var tip=mast+Vector3.UP*7.+Vector3.RIGHT.rotated(Vector3.UP,i*TAU/3.)*3.2
			deck.bar(mast+Vector3.UP*8.9,tip-Vector3.UP*7.,.014,METAL)
		guides.bar(mast+Vector3.UP*10.,mast+Vector3.UP*10.25,.12,PALE)
		flag=K.node(node,mast+Vector3.UP*8.)
		var sock=K.new()
		for i in 7:
			sock.tube(Vector3.RIGHT*i*.36,Vector3.RIGHT*(i+1)*.36,.324-i*.026,.298-i*.026,PALE if i%2 else "ee4b1b",12)
		sock.attach(flag)
		for index in 7:
			var p=Vector3(7.6,.51,-10.+index*.814)
			deck.box(p,Vector3(1.27,1.02,.76),"62593e",.055)
			for sign_ in [-1,1]: deck.box(p+Vector3.RIGHT*sign_*.466,Vector3(.096,1.064,.8),DARK,.019)
	deck.attach(node)
	lamps.attach(node,Vector3.ZERO,"",K.glow("61e0c8"))
	beacon.append(guides.attach(node,Vector3.ZERO,"",K.glow("ff6a29")))
	var dust=PlaneMesh.new()
	dust.size=Vector2(24.,24.)
	dust.subdivide_width=32
	dust.subdivide_depth=32
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://cinema/flight_dust.gdshader")
	dust.material=mat
	var cloud=K.show_mesh(node,dust,Vector3.UP*.16)
	cloud.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	storm.append(mat)

const RUBBER_TONE="25292d"

func adit():
	var node=K.node(self,MINE)
	var k=K.new()
	var bulbs=K.new()
	for i in 25:
		var h=rng.randf_range(5.3,12.)
		var z=rng.randf_range(-14.,14.)
		k.blob(Vector3(-16.-rng.randf_range(1.,3.),0,z),Vector3(4.,h,3.9),"564d48",i,8)
	for side in [-1,1]:
		k.box(Vector3(-12.45,1.8,side*2.55),Vector3(6.05,3.6,1.14),"4d4742")
		for j in 6:
			k.box(Vector3(-9.65-j,1.592,side*2.04),Vector3(.245,3.23,.27),"845f44")
		for j in 7:
			var p=Vector3(-9.6,0,side*(3.31+j*1.9))
			k.blob(p,Vector3(2.45,rng.randf_range(3.,7.),1.395),"5d524a",j,8)
	k.box(Vector3(-12.51,3.57,0),Vector3(6.34,1.12,6.54),"453f3c")
	k.box(Vector3(-13.93,1.7,0),Vector3(.57,3.87,5.),"0c1216")
	k.box(Vector3(-9.267,3.464,0),Vector3(.29,.846,5.18),DARK)
	sign_at(node,Vector3(-9.109,3.44,0),"ШТОЛЬНЯ    № 4",.57,PI*.5)
	for j in 3:
		var pt=Vector3(-9.34,2.9,1.38*j-1.38)
		bulbs.bar(pt,pt+Vector3.RIGHT*.118,.114,PALE,10)
	k.attach(node)
	bulbs.attach(node,Vector3.ZERO,"",K.glow("ffca65"))

func crossing(full):
	var bridge=K.new()
	var amber=K.new()
	bridge.box(Vector3(0,-.46,-28),Vector3(141.,1.27,8.58),"42454a")
	for j in range(-14,15):
		bridge.box(Vector3(j*5.,.195,-28.),Vector3(3.,.021,.13),PALE)
		for side in [-1,1]:
			var p=Vector3(j*5.,0,-28.+side*4.)
			bridge.box(p,Vector3(.176,1.94,.179),METAL)
			if j%2==0: bridge.box(p-Vector3.UP*4.,Vector3(1.3,8.,1.33),"615e57")
			amber.box(p+Vector3.UP,Vector3(.221,.11,.22),PALE)
	for side in [-1,1]:
		bridge.box(Vector3(0,.859,-28.+side*4.),Vector3(141.,.21,.149),METAL)
	bridge.attach(self)
	amber.attach(self,Vector3.ZERO,"",K.glow("ff9c51"))
	if not full: return
	var truck=K.new()
	var lights=K.new()
	truck.box(Vector3(0,.88,0),Vector3(7.23,.49,2.27),DARK,.09)
	truck.box(Vector3(-2.3,1.831,0),Vector3(2.37,1.943,2.36),"b14e21",.151)
	truck.box(Vector3(-2.42,2.216,0),Vector3(2.27,.796,2.414),"2c4754b8",.085)
	truck.box(Vector3(-3.516,1.265,0),Vector3(.123,.88,1.39),DARK)
	truck.box(Vector3(1.394,1.995,0),Vector3(4.63,2.314,2.5),"646249",.221)
	for i in 5:
		truck.box(Vector3(-.655+i*1.02,2.,0),Vector3(.083,2.39,2.566),"514d3a",.031)
	for side in [-1,1]:
		lights.box(Vector3(-3.514,1.363,.899*side),Vector3(.121,.23,.29),PALE,.034)
		lights.box(Vector3(-2.354,2.915,.61*side),Vector3(.31,.121,.25),PALE,.037)
		truck.box(Vector3(-2.35,2.171,1.204*side),Vector3(.092,.965,.094),DARK)
		for x in [-2.46,1.,2.68]:
			var p=Vector3(x,.61,side*.826)
			truck.bar(p,p+Vector3.BACK*side*.446,.608,RUBBER_TONE,16)
			truck.bar(p,p+Vector3.BACK*side*.465,.341,METAL,14)
	var cabin=truck.bake()
	var beams=lights.bake(K.glow("ffe292"))
	for j in 5:
		var van=K.node(self)
		K.show_mesh(van,cabin)
		K.show_mesh(van,beams)
		convoy.append(van)

func birds():
	var wing=K.new()
	wing.loft(Vector3.ZERO,[[-.017,.187,.072,0],[0,.267,.127,.026],[.021,.212,.064,.0]],"e2d4b5",8)
	var feather=wing.bake()
	var body=K.new()
	body.oval(Vector3.ZERO,Vector3(.074,.082,.236),"e6dfcc",8)
	body.tube(Vector3(0,.04,-.163),Vector3(0,.03,-.316),.043,0.,YELLOW)
	var core=body.bake()
	for i in 9:
		var root=K.node(self)
		K.show_mesh(root,core)
		var pair=[]
		for s in [-1,1]:
			var bone=K.node(root)
			K.show_mesh(bone,feather,Vector3.RIGHT*.239*s)
			pair.append(bone)
		gulls.append([root,pair])

func animate(t,power,other,phase,u):
	for i in storm.size():
		storm[i].set_shader_parameter("second",t+.83*i)
		storm[i].set_shader_parameter("power",power if i==0 else other)
	for light in beacon: light.visible=fmod(t,.85)<.66
	flag.rotation=Vector3(0,-.69+sin(t*2.63)*.209,-.16+.168*cos(t*6.1))
	for j in convoy.size():
		convoy[j].position=Vector3((24.7-t)*6.+j*11.-25.,.183,-29.64)
	for j in gulls.size():
		var bird=gulls[j]
		bird[0].visible=phase=="break"
		if not bird[0].visible: continue
		var group=1. if j%2 else -1.
		bird[0].position=Vector3(12.-u*33.+group*j*1.32,19.+u*15.+sin(t+j),-36.-u*56.+j*1.08)
		bird[0].rotation=Vector3(.165,.588,-.178*sin(t*.83))
		for s in 2: bird[1][s].rotation.z=(s*2-1)*(.12+.48*sin(t*6.+j*.42))

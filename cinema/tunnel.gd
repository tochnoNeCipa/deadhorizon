# A transmission heard after the second mast comes online. Everything in the
# cutaway is local to this set, including light, rubble and radio electronics.
extends Node3D
const Kit=preload("res://art/mesh.gd")
const Team=preload("res://cinema/tunnel_team.gd")
const BLACK="192226"
const GREY="555d58d1"
const METAL="9c9a83d1"
const WOOD="6d4c38"
const BRASS="b88751d1"
const IVORY="ede4c5"
const SAFETY="d8963e"
const RED="b53922"
var crew=Team.new()
var needle
var bars=[]
var red_led
var green_led
var pendant
var flare
var motes
var rng=RandomNumberGenerator.new()
var sparse=false

func build(g,_chapter):
	rng.seed=2042
	sparse=g.quality==0
	reduced=g.gun.reduced
	cavern()
	communications()
	add_child(crew)
	crew.build()
	lanterns()
	collapse()
	return [
		{"dur":3.,"a":Vector3(-1.84,1.26,1.86),"mid":Vector3(-1.54,1.157,1.67),
			"b":Vector3(-1.41,1.137,1.57),"at":Vector3(-1.44,1.108,.963),"to":Vector3(-1.51,1.133,.973),
			"fov":29.,"end_fov":25.,"speaker":"","text":"","sfx":"hiss","events":[[1.18,"radio",0.,1.25],[1.69,"radio",0.,1.25],[2.47,"knock"]]},
		{"dur":3.1,"a":Vector3(.03,1.61,4.72),"b":Vector3(.79,1.24,3.33),"at":Vector3(.35,1.45,-2.49),
			"to":Vector3(.84,1.54,-4.2),"fov":42.,"roll":1.8,"shake":.021,
			"speaker":"ПРОХОДЧИК","text":"Ложись!","delay":.1,"sfx":"impact","events":[[.74,"thunder"],[1.45,"impact"],[2.39,"knock"]]},
		{"dur":3.,"a":Vector3(-2.47,1.4,.97),"b":Vector3(-1.87,1.61,.34),
			"at":Vector3(-1.87,1.46,-.92),"to":Vector3(-1.8,1.57,-.87),"fov":31.,"end_fov":26.,
			"speaker":"ПРОХОДЧИК","text":"Тихо… В эфире кто-то есть.","sfx":"radio"},
		{"dur":4.3,"a":Vector3(.31,1.72,1.93),"mid":Vector3(.15,1.67,1.49),
			"b":Vector3(-.19,1.54,1.23),"at":Vector3(-.97,1.34,.25),"to":Vector3(-.93,1.58,.21),
			"fov":33.,"end_fov":28.,"speaker":"ФЕЛЬДШЕР","text":"Кордон, это «Белая чайка». Как слышите?","delay":.76,"events":[[.63,"switch"],[.74,"radio"]]},
		{"dur":3.6,"a":Vector3(-1.15,1.37,-2.21),"b":Vector3(.39,1.14,-2.48),
			"at":Vector3(1.58,1.01,-3.85),"to":Vector3(2.29,.941,-4.1),"fov":32.,
			"speaker":"ФЕЛЬДШЕР","text":"В штольне нас двенадцать. Выход завалило.","sfx":"knock"},
		{"dur":4.4,"a":Vector3(-1.52,1.705,1.14),"b":Vector3(-1.026,1.658,.965),
			"at":Vector3(-.923,1.61,.15),"to":Vector3(-.942,1.609,.237),"fov":27.,"end_fov":25.,"shake":.001,
			"speaker":"ФЕЛЬДШЕР","text":"Найдите запись в архиве «Маяка», к северу от города.","sfx":"hiss"},
		{"dur":3.2,"a":Vector3(-.41,1.49,1.43),"b":Vector3(-.535,1.36,1.115),
			"at":Vector3(-.712,.925,.943),"to":Vector3(-.69,.914,.907),"fov":28.,"end_fov":25.,
			"speaker":"ФЕЛЬДШЕР","text":"Там наши координаты. Кордон, приём…","events":[[2.24,"radio",-1.,1.25],[2.72,"radio",-1.,1.25]]}
	]

func cavern():
	var m=Kit.new()
	m.box(Vector3(0,-.124,-2),Vector3(8.,.2,18.),"433c36")
	m.box(Vector3(0,4.52,-2),Vector3(8.,.4,18.),"3b3634")
	m.box(Vector3(0,2.,-10.55),Vector3(8.,5.,.4),"282329")
	# Ribbed timber lining and an old compressed air line on the western wall.
	for side in [-1,1]:
		m.box(Vector3(3.91*side,2.,-2),Vector3(.39,5.,18.),"39373a")
		for n in 12:
			var z=5.-1.3*n
			for row in 5:
				var p=Vector3(3.76*side,.32+row*.92,z)
				m.blob(p,Vector3(.61,1.12,1.3),["4e4a47","45454a","393b41"][(n+row)%3],n-row,7)
			m.blob(Vector3(side*1.73,4.42,z),Vector3(2.74,.53,1.65),"363839",n)
		for n in 6:
			var z=4.-n*2.45
			m.box(Vector3(3.33*side,1.66,z),Vector3(.25,3.32,.26),WOOD,.019)
			m.bar(Vector3(side*3.33,2.73,z),Vector3(side*2.11,3.91,z),.16,"70503b",6)
			m.box(Vector3(3.33*side,.31,z),Vector3(.287,.59,.29),GREY,.013)
			for h in [2.58,2.74,3.03]: m.box(Vector3(side*3.33,h,z),Vector3(.27,.046,.288),GREY)
			m.box(Vector3(side*1.8,3.78,z),Vector3(3.65,.245,.25),WOOD)
		for h in [.4,.71]:
			m.bar(Vector3(3.15*side,h,5),Vector3(3.15*side,h,-10),.104,GREY,10)
			for n in 10:
				m.bar(Vector3(3.15*side,h,4.-1.5*n),Vector3(3.15*side,h,4.075-1.5*n),.135,BRASS,10)
		for height in [2.38,2.49,2.58]:
			var last=Vector3(3.08*side,height,4)
			for n in range(1,56):
				var p=Vector3(last.x,height-absf(sin(n*PI/10.))*(.28+.09*sin(height*100.)),4.-n*.245)
				m.bar(last,p,.021,BLACK if height<2.58 else "a97243",6)
				last=p
		for j in 34:
			var p=Vector3(rng.randf_range(2.45,3.34)*side,.04,rng.randf_range(-7.,4.))
			m.blob(p,Vector3(.116,.157,.219)*rng.randf_range(.28,1.49),"665b51",j)
	# Worn rails standing on cross ties flush with the gravel.
	for i in 23:
		var z=5.-.64*i
		m.box(Vector3(.4,-.043,z),Vector3(1.82,.105,.19),WOOD,.006)
		for x in [-.22,1.02]:
			m.box(Vector3(x,.012,z),Vector3(.218,.022,.138),GREY)
			m.box(Vector3(x-.081,.031,z),Vector3(.024,.033,.033),BRASS)
	for x in [-.22,1.02]:
		m.box(Vector3(x,.039,-2),Vector3(.048,.045,15),GREY)
		m.box(Vector3(x,.061,-2),Vector3(.083,.018,15),"797c7bd1")
	for j in 57:
		var p=Vector3(rng.randf_range(-3.75,3.75),rng.randf_range(-.39,3.9),rng.randf_range(-10.,-8.72))
		m.blob(p,Vector3(1.56,1.44,1.31),["605549","665747","52525b"][j%3],j)
	for j in 30:
		var p=Vector3(rng.randf_range(-2.9,2.93),.1,rng.randf_range(-8.64,-6.77))
		m.blob(p,Vector3(.71,.69,.72)*rng.randf_range(.42,1.67),"665947",j)
	m.box(Vector3(.71,1.52,-7.93),Vector3(5.54,.244,.27),WOOD,.022,Vector3(.1,.13,-.46))
	m.box(Vector3(-3.12,1.87,-3.22),Vector3(.08,.76,1.37),BLACK,.034)
	m.box(Vector3(-3.04,1.88,-3.22),Vector3(.045,.65,1.27),"996530",.01)
	# Rolled blankets and a cream first-aid case by the injured man's feet.
	m.box(Vector3(1.81,.169,-3.21),Vector3(.48,.33,.21),"d5c39a",.036)
	m.box(Vector3(1.81,.21,-3.102),Vector3(.217,.06,.009),RED)
	m.box(Vector3(1.81,.21,-3.102),Vector3(.06,.223,.011),RED)
	for x in [1.64,1.97]: m.box(Vector3(x,.31,-3.101),Vector3(.034,.06,.021),GREY)
	for j in 3:
		var y=.159+j*.231
		m.bar(Vector3(2.54,y,-5.31),Vector3(3.01,y,-5.31),.132,"776d59",13)
		for x in [2.61,2.89]: m.bar(Vector3(x,y,-5.31),Vector3(x+.04,y,-5.31),.141,BLACK,11)
	m.attach(self)

func lettering(p,copy,height,tint,angles=Vector3.ZERO):
	var plate=Label3D.new()
	add_child(plate)
	plate.position=p
	plate.rotation=angles
	plate.font_size=48
	plate.pixel_size=height/48.
	plate.outline_size=0
	plate.modulate=Color(tint)
	plate.text=copy
	plate.shaded=true
	plate.double_sided=false
	plate.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func communications():
	var m=Kit.new()
	# Receiver, test leads and the scribbled postcard from the shift.
	for n in 5: m.box(Vector3(-1.07,.841,.396+n*.168),Vector3(1.93,.102,.166),["8a5e40","805539"][n%2],.009)
	for x in [-1.91,-.25]:
		for z in [.416,1.06]:
			m.box(Vector3(x,.423,z),Vector3(.09,.84,.09),WOOD,.008)
			m.bar(Vector3(x,.12,z),Vector3(x,.796,.723),.035,BRASS,6)
	m.box(Vector3(-1.459,1.089,.775),Vector3(.695,.391,.36),"42504b",.027)
	m.box(Vector3(-1.459,1.092,.953),Vector3(.679,.371,.028),BLACK,.012)
	m.box(Vector3(-1.459,1.093,.969),Vector3(.661,.352,.017),"566154",.007)
	for x in [-1.762,-1.16]:
		for y in [.938,1.247]:
			m.bar(Vector3(x,y,.978),Vector3(x,y,.985),.009,METAL,9)
			m.box(Vector3(x,y,.986),Vector3(.014,.002,.002),BLACK)
	m.box(Vector3(-1.5,1.15,.982),Vector3(.283,.148,.021),BLACK,.013)
	m.box(Vector3(-1.5,1.15,.995),Vector3(.254,.119,.012),"d4be89",.004)
	# The live meter is calibrated along the arc of the moving needle.
	for n in 33:
		var a=-.835+n*.0522
		var d=Vector3(sin(a),cos(a),0)
		var base=Vector3(-1.50,1.093,1.003)
		m.bar(base+d*(.09 if n%4 else .083),base+d*.104,.0017,BLACK if n<26 else RED,6)
	lettering(Vector3(-1.5,1.127,1.004),"мкА",.013,"352d28")
	lettering(Vector3(-1.5,1.063,.979),"НАСТРОЙКА",.011,IVORY)
	lettering(Vector3(-1.28,1.145,.979),"ПРМ",.012,IVORY)
	lettering(Vector3(-1.215,1.145,.979),"ПРД",.012,IVORY)
	lettering(Vector3(-1.28,1.232,.979),"ШАХТА • 12",.019,IVORY)
	for n in 5:
		var a=-.83+n*.415
		var pt=Vector3(-1.5,1.093,1.004)+Vector3(sin(a),cos(a),0)*.071
		lettering(pt,str(n*25),.009,RED if n==4 else "42352c",Vector3(0,0,-a))
	var hand=Kit.new()
	hand.tube(Vector3.ZERO,Vector3.UP*.099,.0037,.001,RED,7)
	hand.bar(Vector3.ZERO,Vector3.BACK*.005,.009,BLACK,12)
	needle=hand.attach(self,Vector3(-1.5,1.093,1.009))
	for i in 11:
		m.box(Vector3(-1.704,1.08+i*.012,.98),Vector3(.062,.006,.009),BLACK,.002)
	for slot in range(6):
		var r=Vector3(-1.77+slot*.009,1.037+slot*.008,.9787)
		m.bar(r,r+Vector3(.038,.019,0),.00076,"9e9075",6)
	for x in [-1.706,-1.523,-1.33]:
		m.bar(Vector3(x,1.009,.975),Vector3(x,1.009,1.007),.052,BLACK,16)
		m.bar(Vector3(x,1.009,1.006),Vector3(x,1.009,1.023),.035,GREY,16)
		m.box(Vector3(x+.008,1.021,1.024),Vector3(.005,.029,.004),IVORY,0,Vector3(0,0,-.61))
	for j in 8:
		m.box(Vector3(-1.334+j*.016,1.187,.98),Vector3(.014,.03,.009),BLACK)
		bars.append(luminous(self,Vector3(-1.334+j*.016,1.187,.985),Vector3(.010,.023,.003),"92ebb0" if j<6 else "ff7943"))
	for x in [-1.279,-1.217]:
		m.bar(Vector3(x,1.113,.976),Vector3(x,1.113,.995),.023,BLACK,15)
	red_led=luminous(self,Vector3(-1.217,1.113,.995),Vector3(.032,.032,.011),"ff622e")
	green_led=luminous(self,Vector3(-1.279,1.113,.995),Vector3(.032,.032,.011),"8efac1")
	m.bar(Vector3(-1.18,1.007,.974),Vector3(-1.18,1.007,1.002),.022,BRASS,11)
	m.bar(Vector3(-1.731,1.27,.746),Vector3(-1.731,1.344,.746),.023,BLACK,11)
	m.tube(Vector3(-1.731,1.344,.746),Vector3(-1.84,2.07,.746),.008,.003,METAL,9)
	m.box(Vector3(-1.458,1.355,.743),Vector3(.284,.033,.041),BLACK,.01)
	for x in [-1.595,-1.321]: m.box(Vector3(x,1.321,.743),Vector3(.028,.076,.043),GREY,.006)
	for i in 41:
		var x=rng.randf_range(-1.95,-.28)
		var z=rng.randf_range(.55,1.125)
		m.box(Vector3(x,.893,z),Vector3(rng.randf_range(.009,.089),.0007,.002),"bd9366")
	# A hand-painted sea horizon, the colony's bird and twelve tally marks.
	m.pivot=Transform3D(Basis(Vector3.UP,-.18),Vector3(-.695,.895,.913))
	m.box(Vector3.ZERO,Vector3(.241,.005,.177),"e1d0aa",.001)
	m.box(Vector3(-.012,.003,0),Vector3(.191,.001,.151),"87aeb4")
	for j in 18:
		var h=.012+j*.0034
		m.box(Vector3(-.012,.004,h),Vector3(.191,.001,.0035),["406373","648c92","658389"][j%3])
	m.bar(Vector3(.047,.004,.001),Vector3(.047,.005,.001),.013,"ffd096",16)
	for side in [-1,1]:
		var left=Vector3(-.025,.006,-.012)
		var wing=left+Vector3(.035*side,0,-.022)
		var tip=left+Vector3(.067*side,0,-.017)
		m.tube(left,wing,.006,.0035,"fff5dd",6)
		m.tube(wing,tip,.0035,.0006,"fff5dd",6)
	for j in 12:
		var p=Vector3(.094,.004,-.068+j*.012)
		m.bar(p,p+Vector3(.015,0,-.004),.0013,"513a31",6)
	m.box(Vector3(-.012,.005,.066),Vector3(.196,.003,.031),"dfd2af")
	lettering(m.pivot*Vector3(-.012,.007,.066),"Скоро домой",.015,"4e463c",Vector3(-PI*.5,-.18,0))
	m.pivot=Transform3D.IDENTITY
	m.bar(Vector3(-.469,.903,.807),Vector3(-.363,.903,.961),.009,SAFETY,6)
	m.tube(Vector3(-.363,.903,.961),Vector3(-.348,.903,.983),.009,.002,IVORY,6)
	m.bar(Vector3(-.348,.903,.983),Vector3(-.346,.903,.986),.002,BLACK,6)
	m.attach(self)

func luminous(parent,p,size,tint):
	var m=Kit.new()
	m.box(Vector3.ZERO,size,tint)
	var node=m.attach(parent,p,"",Kit.glow(tint))
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node

var gauge_light
var swing_light
var armature
var beam_bulb
var fragments=[]
var clouds=[]
var shimmer=[]
var sparks
var puff_texture
var pebbles=[]
var steam_mesh
var reduced=false

func fill(parent,p,tint,power,reach):
	var lamp=OmniLight3D.new()
	parent.add_child(lamp)
	lamp.position=p
	lamp.light_color=Color(tint)
	lamp.light_energy=power
	lamp.omni_range=reach
	return lamp

func lanterns():
	# A hooded work light on the desk and a caged inspection lamp in the crosscut.
	var iron=Kit.new()
	var origin=Vector3(-.205,.909,.50)
	iron.bar(origin,origin+Vector3.UP*.039,.128,GREY,19)
	iron.bar(origin+Vector3.UP*.039,origin+Vector3(.075,.609,-.15),.018,BRASS,12)
	iron.bar(origin+Vector3(.075,.609,-.15),origin+Vector3(-.021,.822,-.084),.017,GREY,12)
	var hood=origin+Vector3(-.021,.822,-.084)
	iron.tube(hood,hood+Vector3.UP*.113,.139,.056,"936239d1",23)
	iron.bar(hood,hood+Vector3.UP*.011,.144,METAL,23)
	iron.attach(self)
	var lamp_glass=Kit.new()
	lamp_glass.oval(Vector3.ZERO,Vector3(.047,.068,.047),IVORY)
	lamp_glass.attach(self,hood,"",Kit.glow("ffe3ad"))
	fill(self,hood+Vector3(-.143,-.055,.094),"ffbe84",1.65,3.9)
	gauge_light=fill(self,Vector3(-1.494,1.21,1.28),"ffe09c",.069,.89)
	# Soft side light warms the radio operator's face and carries down to the photo.
	fill(self,Vector3(-1.74,1.98,1.18),"e6c99e",1.36,3.6)
	var blue=fill(self,Vector3(-2.3,2.69,-2.54),"75c6ff",5.,6.8)
	blue.shadow_enabled=not sparse
	blue.shadow_normal_bias=.76
	blue.shadow_bias=.055
	fill(self,Vector3(-.8,2.38,-7.7),"659fcd",5.72,6.4)
	pendant=Kit.node(self,Vector3(2.31,3.7,-3.33))
	var cage=Kit.new()
	cage.bar(Vector3.ZERO,Vector3.DOWN*1.37,.015,BLACK)
	cage.bar(Vector3.DOWN*1.32,Vector3.DOWN*1.405,.081,GREY,12)
	for i in 8:
		var r=Vector3(.081,0,0).rotated(Vector3.UP,PI*i/4.)
		cage.bar(r+Vector3.DOWN*1.41,r+Vector3.DOWN*1.618,.0054,BLACK,6)
	cage.bar(Vector3.DOWN*1.617,Vector3.DOWN*1.641,.086,GREY,12)
	cage.attach(pendant)
	beam_bulb=luminous(pendant,Vector3.DOWN*1.51,Vector3(.089,.174,.088),"ffb45d")
	swing_light=fill(pendant,Vector3.DOWN*1.66,"ffad69",2.8,4.36)
	flare=fill(self,Vector3(1.31,2.6,-6.01),"ff8a43",0.,4.91)

func soft_disk(tint,billboard):
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.albedo_texture=puff_texture
	mat.albedo_color=tint
	if billboard: mat.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	return mat

func scatter(src,number):
	var cloud=MultiMesh.new()
	cloud.transform_format=MultiMesh.TRANSFORM_3D
	cloud.mesh=src
	cloud.instance_count=number
	var cloud_node=MultiMeshInstance3D.new()
	add_child(cloud_node)
	cloud_node.multimesh=cloud
	cloud_node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return cloud

func collapse():
	armature=Kit.node(self,Vector3(3.21,3.61,-6.44))
	var strut=Kit.new()
	strut.box(Vector3(-1.43,0,0),Vector3(2.91,.162,.17),WOOD,.012)
	for xx in [-.12,-.28,-2.62]:
		strut.box(Vector3(xx,0,0),Vector3(.081,.18,.187),GREY)
		strut.bar(Vector3(xx,.011,.086),Vector3(xx,.011,.115),.02,BRASS,8)
	for n in 7:
		var p=Vector3(-2.78,rng.randf_range(-.07,.05),rng.randf_range(-.07,.08))
		strut.tube(p,p+Vector3(-rng.randf_range(.11,.43),-.05,.01),.029,.002,"cf8857",5)
	strut.attach(armature)
	for j in (15 if sparse else 35):
		var stone=Kit.new()
		var r=rng.randf_range(.035,.29)
		stone.blob(Vector3.ZERO,Vector3(1.,.84,1.11)*r,["594d44","ad967a","5c5751"][j%3],j,6)
		var node=stone.attach(self)
		node.visible=false
		var p=Vector3(rng.randf_range(-.25,2.5),rng.randf_range(3.76,4.14),rng.randf_range(-7.68,-6.86))
		var shift=Vector3(rng.randf_range(-.91,.62),0,rng.randf_range(.11,.79))
		var ground=r+rng.randf_range(.12,.47)
		fragments.append([node,p,shift,ground,3.04+rng.randf_range(0.,1.39),sqrt((p.y-ground)/4.905)])
	puff_texture=GradientTexture2D.new()
	puff_texture.width=64
	puff_texture.height=64
	puff_texture.fill=GradientTexture2D.FILL_RADIAL
	puff_texture.fill_from=Vector2(.5,.5)
	puff_texture.fill_to=Vector2(.5,0)
	var ramp=Gradient.new()
	ramp.set_color(0,Color.WHITE)
	ramp.set_color(1,Color(1,1,1,0))
	ramp.add_point(.47,Color(1,1,1,.39))
	puff_texture.gradient=ramp
	var contact=soft_disk(Color(.034,.027,.024,.65),false)
	for p in Team.STATIONS:
		var quad=QuadMesh.new()
		quad.size=Vector2(1.35,1.)
		quad.material=contact
		var shadow=Kit.show_mesh(self,quad,Vector3(p[0],.019,p[1]))
		shadow.rotation.x=-PI*.5
		shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	steam_mesh=QuadMesh.new()
	steam_mesh.size=Vector2.ONE
	for j in (9 if sparse else 19):
		var n=Kit.show_mesh(self,steam_mesh)
		n.material_override=soft_disk(Color("c09468"),true)
		n.material_override.billboard_keep_scale=true
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var p=Vector3(rng.randf_range(-.2,2.81),rng.randf_range(.58,2.98),rng.randf_range(-7.19,-6.36))
		var drift=Vector3(rng.randf_range(-.97,.59),rng.randf_range(-.58,.63),rng.randf_range(.43,1.42))
		clouds.append([n,p,drift,3.+rng.randf_range(0.,1.6)])
	# Deterministic particles obey pauses and don't outlive the chapter.
	var m=Kit.new()
	m.box(Vector3.ZERO,Vector3.ONE,"ede8cd")
	motes=scatter(m.bake(Kit.glow("b9a590")),58 if sparse else 169)
	for j in motes.instance_count:
		pebbles.append([Vector3(rng.randf_range(-3.,3.),rng.randf_range(.08,3.61),rng.randf_range(-6.5,1.65)),rng.randf_range(.0013,.005)])
	var ember=Kit.new()
	ember.tube(Vector3.ZERO,Vector3.UP,.009,.003,IVORY,5)
	sparks=scatter(ember.bake(Kit.glow("ffc97d")),14 if sparse else 46)
	for j in sparks.instance_count:
		var v=Vector3(rng.randf_range(-4.11,1.17),rng.randf_range(-2.6,1.41),rng.randf_range(-.38,2.13))
		shimmer.append([v,3.19+(j%3)*.452+rng.randf_range(0.,.15)])

func movement(t):
	var dt=maxf(0.,t-3.)
	var impact=smoothstep(0.,.16,dt)*exp(-dt*.43)
	pendant.rotation.z=.39*impact*sin(dt*3.07)+.033*sin(t*1.57)
	pendant.rotation.x=.18*impact*sin(dt*2.4)
	var tremor=.52*impact*maxf(0.,sin(dt*38.4))
	beam_bulb.visible=tremor<.42 or reduced
	swing_light.light_energy=2.84*(1.-tremor) if not reduced else 2.84
	flare.light_energy=0. if reduced else 5.*impact*(.79+.19*sin(t*21.))
	var tilt=1.14*smoothstep(.18,1.46,dt)
	if dt>1.46: tilt+=.099*exp(-(dt-1.46)*2.85)*sin((dt-1.46)*12.)
	armature.rotation.z=tilt
	for a in fragments:
		var piece=a[0]
		var since=t-a[4]
		piece.visible=since>=0.
		if since<0.: continue
		var angle_time=minf(since,a[5]+.42)
		piece.position=a[1]+a[2]*(1.-exp(-angle_time*2.))
		piece.rotation=Vector3(1.2,2.3,3.6)*angle_time
		if since<a[5]:
			piece.position.y=a[1].y-4.905*since*since
		else:
			var arc=since-a[5]
			piece.position.y=a[3]+maxf(0.,arc*(1.98-4.905*arc))
	for puff in clouds:
		var since=t-puff[3]
		var obj=puff[0]
		obj.visible=since>0. and since<7.
		if not obj.visible: continue
		obj.position=puff[1]+puff[2]*(1.-exp(-since))
		obj.scale=Vector3.ONE*(.29+3.65*(1.-exp(-since*.73)))
		obj.material_override.albedo_color=Color(.71,.58,.42,.32*smoothstep(0.,.29,since)*(1.-smoothstep(1.,7.,since)))
	for j in pebbles.size():
		var p=pebbles[j][0]
		p+=Vector3(.085*sin(t*.84+j),.061*cos(t*.93+j*.832),0.)
		p.y=fposmod(p.y-t*.092-.64*(1.-exp(-dt)),3.62)
		var r=pebbles[j][1]
		motes.set_instance_transform(j,Transform3D(Basis.from_scale(Vector3.ONE*r),p))
	sparks.visible_instance_count=0 if dt<.18 or dt>2.39 else shimmer.size()
	if sparks.visible_instance_count==0: return
	for j in shimmer.size():
		var arc=t-shimmer[j][1]
		if arc<0. or arc>.94:
			sparks.set_instance_transform(j,Transform3D(Basis.from_scale(Vector3.ONE*.001),Vector3(0,-2,0)))
			continue
		var v=shimmer[j][0]
		var p=Vector3(1.27,3.32,-6.21)+v*arc+Vector3.DOWN*(4.905*arc*arc)
		var direction=(v+Vector3.DOWN*(9.81*arc)).normalized()
		var axes=Basis(Quaternion(Vector3.UP,direction))*Basis.from_scale(Vector3(1.,.069+.074*arc,1.))
		sparks.set_instance_transform(j,Transform3D(axes,p))

func pose(t,i,u):
	crew.pose(t,i,u)
	movement(t)
	var transmit=t>9.73 and t<23.78
	var pulse=0.
	for stamp in [1.231,1.744,6.14,10.01,23.69,24.17]:
		pulse=maxf(pulse,exp(-absf(t-stamp)*9.))
	var level=.094+.053*sin(t*5.4)+.033*sin(t*11.9)
	if transmit: level+=.346+.107*sin(t*23.)+.142*sin(t*6.81)
	level=clampf(level+.88*pulse,.014,.991)
	needle.rotation.z=.83-level*1.66
	for j in 8: bars[j].visible=level*8.>j
	green_led.visible=not transmit and (t>1.19 or pulse>.16)
	red_led.visible=transmit
	gauge_light.light_energy=.062+.042*level

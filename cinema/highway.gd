# Same stretch of asphalt at three different points in the evacuation.
extends Node3D
const Kit=preload("res://art/mesh.gd")
const Actor=preload("res://art/actor.gd")
const RUST="be492deb"
const STEEL="8a9290d1"
const RUBBER="20222a"
const BONE="e6dcbb"
const AMBER="ffb05a"
const BLACK="151a21"
var scene_id
var jeep
var truck
var wheels=[]
var warning=[]
var people=[]
var giant
var flood
var post
var barrier=[]
var sparks=[]
var relay_led
var last=0.
var dim=false

func build(g,chapter):
	scene_id=chapter
	dim=g.gun.reduced or not g.quality
	valley(g,chapter=="road")
	if chapter=="road": return prologue(g)
	if chapter=="convoy": return memory(g)
	return barricade(g)

func valley(g,long_road):
	var terrain=Kit.new()
	var paint=Kit.new()
	var low=-100.
	var high=136. if long_road else 68.
	var centre=(high+low)*.5
	var span=high-low
	var rng=RandomNumberGenerator.new()
	rng.seed=407
	terrain.box(Vector3(0,-.35,centre),Vector3(350,.54,span+40),"564d38")
	terrain.box(Vector3(0,-.065,centre),Vector3(9.8,.083,span),"655e55")
	terrain.box(Vector3(0,-.055,centre),Vector3(8.2,.11,span),"38373ce5")
	for i in int(span/7.):
		var z=low+i*7.
		terrain.box(Vector3(0,.005,z+1.6),Vector3(.118,.009,3.2),"d2b980")
		for s in [-1,1]:
			terrain.box(Vector3(3.76*s,.005,z+3.5),Vector3(.111,.009,6.99),"b9b3a4")
			for lane in [1.06,2.75]:
				terrain.box(Vector3(lane*s,.002,z+3.5),Vector3(.31,.003,6.99),"313036de")
			# Small patched breaks in the edge of the road.
			for q in 3:
				var x=s*rng.randf_range(3.55,4.32)
				terrain.box(Vector3(x,.011,z+rng.randf()*6.),Vector3(rng.randf_range(.05,.43),.008,.12+q*.34),"4c4746",0,Vector3(0,.26*sin(i+q),0))
			if i%2==0:
				terrain.box(Vector3(s*4.37,.38,z),Vector3(.092,.86,.139),BONE)
				terrain.box(Vector3(s*4.37,.62,z),Vector3(.1,.213,.15),BLACK)
				paint.box(Vector3(s*4.37,.62,z),Vector3(.063,.107,.158),AMBER)
			if i%3==0:
				var pole=Vector3(6.92*s,0,z)
				terrain.tube(pole,pole+Vector3.UP*7.05,.145,.098,"473632")
				terrain.box(pole+Vector3.UP*6.41,Vector3(2.33,.118,.15),STEEL)
				for x in [-.92,.92]:
					var base=pole+Vector3(x,6.66,0)
					terrain.bar(base-Vector3.UP*.26,base,.071,"365351")
					if z+21.>high: continue
					for k in 7:
						var a=k/7.
						var b=(k+1)/7.
						terrain.bar(base+Vector3(0,-sin(PI*a)*.63,a*21.),base+Vector3(0,-sin(PI*b)*.63,b*21.),.025,RUBBER,4)
	terrain.attach(self)
	paint.attach(self,Vector3.ZERO,"",Kit.glow("ffb364"))
	for s in [-1,1]:
		for j in (49 if long_road else 36):
			var x=rng.randf_range(10.,41.)*s
			var z=rng.randf_range(low,high)
			g.plant(self,Vector3(x,-.12,z),rng.randf_range(5.,14.),j%5)
		for j in 13:
			g.mesa(self,Vector3(s*rng.randf_range(39.,85.),-1.,low+20.*j),rng.randf_range(16.,46.))
	# Reuse the game's wind-deformed roadside vegetation in two draw calls.
	for variant in 2:
		var mesh=MultiMesh.new()
		mesh.transform_format=MultiMesh.TRANSFORM_3D
		mesh.mesh=g.shrubs[variant*3]
		mesh.instance_count=360 if g.quality>0 else 145
		for n in mesh.instance_count:
			var root=Vector3((1 if n%2 else -1)*rng.randf_range(4.86,10.),-.077,rng.randf_range(low,high))
			var scale_=rng.randf_range(.48,1.78)
			mesh.set_instance_transform(n,Transform3D(Basis(Vector3.UP,n*1.7).scaled(Vector3.ONE*scale_),root))
		var grass=MultiMeshInstance3D.new()
		grass.multimesh=mesh
		grass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(grass)

func gate(g):
	var steel=Kit.new()
	for s in [-1,1]:
		steel.box(Vector3(s*2.,2,12),Vector3(.35,4,.47),"38454a",.052)
		steel.box(Vector3(s*2.,.52,12),Vector3(.67,1.04,.8),"585e62",.053)
		for j in 3: steel.box(Vector3(s*2.,.26+.278*j,12),Vector3(.7,.093,.825),"d5a54f")
		steel.bar(Vector3(s*2.,3.09,12),Vector3(s*1.35,3.79,12),.083,STEEL)
		g.neon(self,"film_gate",Vector3(s*2.,2.3,12),Vector3(.09,2.32,.5),"7dffd8")
		for j in 4:
			steel.box(Vector3((3.42+j*2.25)*s,.44,12),Vector3(2.14,.92,.62),"68676a",.07)
			for q in 4:
				steel.box(Vector3((2.72+j*2.25+q*.46)*s,.48,12),Vector3(.18,.64,.64),BONE if j%2 else RUST,0,Vector3(0,0,-.43))
	steel.box(Vector3(0,4,12),Vector3(4.51,.79,.51),RUBBER,.05)
	steel.box(Vector3(0,4.47,12),Vector3(4.64,.14,.67),RUST,.041)
	steel.bar(Vector3(2.13,4.49,12),Vector3(2.13,6.14,12),.049,STEEL)
	steel.attach(self)
	g.windsock(self,Vector3(2.16,4.98,12),"d9632c")
	g.sign_text(self,Vector3(0,4,12.269),"ЭВАКУАЦИЯ   07",.37,"aaffe1")
	g.sign_text(self,Vector3(0,4,11.731),"ЭВАКУАЦИЯ   07",.37,"aaffe1",true)
	g.lamp(self,Vector3(0,3.14,12),"55d3b7",2.4,5.6)

func prologue(g):
	gate(g)
	var radio_mast=Kit.node(self,Vector3(-21,0,-44))
	g.tower_art(radio_mast)
	var signpost=Kit.node(self,Vector3(4.65,0,-5))
	var signboard=Kit.new()
	for s in [-1,1]: signboard.bar(Vector3(.87*s,0,0),Vector3(.87*s,2.7,0),.056,STEEL)
	signboard.box(Vector3(0,2.25,0),Vector3(3.1,1.12,.146),BONE,.051)
	signboard.box(Vector3(0,2.25,.08),Vector3(3.02,1.04,.038),"204d50")
	signboard.box(Vector3(0,1.45,0),Vector3(2.81,.39,.14),RUST)
	signboard.attach(signpost)
	signpost.rotation.y=-.34
	g.sign_text(signpost,Vector3(0,2.49,.105),"СЕВЕР    0,1 КМ",.25,"fff4d3")
	g.sign_text(signpost,Vector3(0,2.05,.105),"МИРА    →    64 М",.25,"fff4d3")
	g.sign_text(signpost,Vector3(0,1.45,.077),"КОРДОН   /   07",.18,"fff4d3")
	for pos in [Vector3(2,0,-4),Vector3(-2,0,-10),Vector3(2,0,8)]: g.cargo(Kit.node(self,pos),pos)
	jeep=preload("res://art/rover.gd").new()
	add_child(jeep)
	g.shadow(jeep,Vector3.ZERO,2.,3.6)
	for piece in jeep.tuning: piece.hide()
	for i in 2:
		var lamp=jeep.lamps[i]
		lamp.position.x=(2*i-1)*.721
		lamp.rotation.x=-.11
		lamp.spot_range=26.
		lamp.spot_angle=28.
		lamp.light_energy=4.1
		lamp.show()
	jeep.headglass.material_override=Kit.glow("fff2bf")
	jeep.taillights.show()
	# Radio on the green supply case, matching the player's first pickup.
	var radio=Kit.node(self,Vector3(2,.955,-4))
	var r=Kit.new()
	r.box(Vector3(0,.102,0),Vector3(.367,.201,.144),RUBBER,.021)
	r.box(Vector3(-.052,.11,.073),Vector3(.224,.15,.009),BLACK)
	for i in 13:
		r.box(Vector3(-.148+i*.015,.11,.079),Vector3(.006,.133,.006),STEEL)
	for y in [.067,.148]:
		r.bar(Vector3(.119,y,.068),Vector3(.119,y,.096),.035,"95886dd1",18)
	r.bar(Vector3(-.135,.2,0),Vector3(-.18,.64,0),.004,STEEL)
	r.box(Vector3(0,.187,.076),Vector3(.336,.018,.012),"502419")
	for j in 21: r.box(Vector3(-.157+j*.015,.19,.084),Vector3(.002,.008,.002),BONE)
	r.attach(radio)
	relay_led=g.neon(radio,"dial_light",Vector3(.044,.187,.085),Vector3(.009,.019,.005),AMBER)
	return [
		{"dur":4.,"a":Vector3(-6,16,110),"b":Vector3(-3.4,6.7,68.5),"at":Vector3(0,1,79),"to":Vector3(0,1.3,51),"fov":48.,"end_fov":39.,"ease":.15,"events":[[2.85,"radio"]]},
		{"dur":3.1,"a":Vector3(3.4,.45,51.2),"b":Vector3(2.47,.67,28.6),"at":Vector3(.8,.69,53.),"to":Vector3(.86,.82,26.76),"fov":42.,"ease":0.,"shake":.009,"speaker":"МИРА","text":"Красная машина, приём! Ты меня слышишь?"},
		{"dur":3.4,"a":Vector3(-.91,.5,-4.),"b":Vector3(1.38,.94,-6.1),"at":Vector3(0,2.55,16),"to":Vector3(-.28,1.23,1.74),"fov":26.,"end_fov":33.,"speaker":"ВЫ","text":"Слышу. На дороге ни души. Где все?","events":[[2.4,"brake"]]},
		{"dur":3.8,"a":Vector3(3.42,4.35,6.4),"b":Vector3(1.27,2.31,1.6),"at":Vector3(-.25,1.18,1.6),"to":Vector3(-2,1.31,-5),"fov":44.,"end_fov":35.,"speaker":"МИРА","text":"Забрали тех, кто успел к воротам. А потом погасли вышки.","events":[[2.59,"switch"]]},
		{"dur":3.7,"a":Vector3(2.36,1.18,-3.42),"b":Vector3(1.87,1.17,-3.52),"at":Vector3(2,1.10,-4),"to":Vector3(2,1.11,-3.95),"fov":30.,"sfx":"radio","speaker":"МИРА","text":"На зелёном ящике мой приёмник. Забирай."},
		{"dur":4.4,"a":Vector3(1.45,1.39,-2.02),"b":Vector3(-.12,3.4,2.41),"at":Vector3(3.87,2.11,-5.1),"to":Vector3(-12,9.18,-37.),"aim":Vector3(1.6,1.99,-8.),"fov":42.,"end_fov":48.,"speaker":"МИРА","text":"Мой лагерь справа от дороги. Смотри, там уже зажгли огни.","events":[[2.8,"hiss",-6.]]}
	]

func drive(t):
	var braking=clampf(t-9.,0.,4.)
	var distance=8.5*minf(t,9.)+8.5*braking-1.0625*braking*braking
	var turn=smoothstep(9.48,12.92,t)
	jeep.position=Vector3(-2.*turn,0,88.5-distance)
	jeep.rotation.y=.224*sin(PI*turn)
	jeep.chassis.rotation.x=-.036*sin(braking*.7854)+.011*sin(t*9.)*(1.-turn)
	jeep.chassis.rotation.z=.029*sin(turn*TAU)
	jeep.chassis.position.y=(.009*sin(t*20.)+.004*sin(t*43.))*(1.-turn)
	for j in 4:
		var axle=jeep.axle[j]
		axle.get_child(0).rotation.x=-distance/.433
		if j<2: axle.rotation.y=.13*sin(turn*TAU)
	jeep.brake.visible=t>8.8 and t<13.21
	relay_led.visible=t<14.35 or sin(t*48.)>-.41

func memory(g):
	truck=Kit.node(self)
	var cab=Kit.new()
	var lights=Kit.new()
	cab.box(Vector3(0,.69,-.12),Vector3(2.22,.36,6.75),BLACK,.077)
	cab.box(Vector3(0,1.67,-2.49),Vector3(2.4,1.91,2.09),"aa492ceb",.11)
	cab.box(Vector3(0,2.04,-3.51),Vector3(2.24,.83,.099),"234452b8",.044)
	cab.box(Vector3(0,2.03,-3.572),Vector3(.062,.84,.069),RUBBER)
	cab.box(Vector3(0,1.02,-3.55),Vector3(2.38,.36,.24),RUBBER,.038)
	for j in 6:
		cab.box(Vector3(0,1.145+j*.077,-3.578),Vector3(1.33,.043,.073),STEEL)
	cab.box(Vector3(0,1.982,.93),Vector3(2.44,2.32,4.56),"394e4c",.147)
	cab.box(Vector3(0,1.36,.96),Vector3(2.56,.81,4.61),"63533d",.027)
	for s in [-1,1]:
		cab.box(Vector3(s*1.19,2.03,-2.52),Vector3(.074,.78,1.42),"283f54b8",.026)
		cab.box(Vector3(s*1.216,1.49,-2.38),Vector3(.051,.073,.24),STEEL,.023)
		cab.bar(Vector3(s*1.17,2.05,-3.24),Vector3(s*1.53,2.05,-3.37),.038,STEEL)
		cab.box(Vector3(s*1.53,2.12,-3.37),Vector3(.23,.43,.1),BLACK,.04)
		cab.box(Vector3(s*.536,2.45,3.215),Vector3(.986,1.34,.043),"294143",.016)
		cab.box(Vector3(s*.134,2.36,3.253),Vector3(.043,1.13,.068),STEEL)
		cab.box(Vector3(s*.92,.892,3.24),Vector3(.41,.17,.08),BLACK,.018)
		for j in 7:
			cab.box(Vector3(s*1.214,2.4,-1.13+j*.69),Vector3(.084,1.45,.079),"2e393c",.021)
			cab.box(Vector3(s*1.286,1.33,-1.13+j*.69),Vector3(.048,.874,.085),STEEL)
		for j in 4:
			cab.box(Vector3(s*1.289,1.01+j*.213,.94),Vector3(.025,.018,4.49),RUBBER)
		lights.bar(Vector3(.918*s,1.384,-3.53),Vector3(.918*s,1.384,-3.61),.154,BONE,18)
		for z in [-2.51,1.12,2.43]:
			var wheel=Kit.node(truck,Vector3(s*1.053,.514,z))
			var tyre=Kit.new()
			tyre.bar(Vector3.LEFT*.197,Vector3.RIGHT*.197,.494,RUBBER,28)
			tyre.bar(Vector3.ZERO,Vector3.RIGHT*s*.22,.28,STEEL,21)
			tyre.bar(Vector3.ZERO,Vector3.RIGHT*s*.241,.164,BLACK,17)
			for j in 22:
				var ang=j*TAU/22.
				tyre.box(Vector3(0,.489*cos(ang),.489*sin(ang)),Vector3(.389,.067,.102),"2b2928",.011,Vector3(ang,0,0))
			tyre.attach(wheel)
			wheels.append(wheel)
		var lamp=SpotLight3D.new()
		truck.add_child(lamp)
		lamp.position=Vector3(.92*s,1.383,-3.65)
		lamp.rotation.x=-.12
		lamp.spot_range=29.
		lamp.spot_angle=31.
		lamp.light_color=Color("ffd6a3")
		lamp.light_energy=6.5
		warning.append(g.neon(truck,"truck_red",Vector3(.92*s,.89,3.291),Vector3(.35,.132,.027),"ff4821"))
	cab.box(Vector3(.46,1.37,3.32),Vector3(.614,.418,.201),RUST,.036)
	cab.box(Vector3(.46,1.37,3.424),Vector3(.48,.31,.027),BLACK,.018)
	for j in 4: cab.box(Vector3(.39,1.3+.035*j,3.439),Vector3(.244,.016,.009),STEEL)
	cab.attach(truck)
	lights.attach(truck,Vector3.ZERO,"",Kit.glow("ffebb9"))
	g.sign_text(truck,Vector3(.403,1.473,3.447),"БОРТ  12",.051,"e9e2ae")
	g.sign_text(truck,Vector3(-.59,2.45,3.249),"КОНВОЙ",.179,"ffecab")
	relay_led=g.neon(truck,"black_box",Vector3(.608,1.38,3.451),Vector3(.067,.089,.024),"ff7e44")
	g.lamp(truck,Vector3(.4,1.66,3.82),"ff7332",1.1,1.8)
	g.shadow(truck,Vector3.ZERO,2.9,6.25)
	# A broken line swings down across the route. The party escapes to the right.
	post=Kit.node(self,Vector3(-4.,0.,-6.))
	var beam=Kit.new()
	beam.tube(Vector3.ZERO,Vector3.UP*8.1,.147,.088,"654333")
	beam.box(Vector3(0,7.3,0),Vector3(.18,.151,2.63),STEEL)
	for s in [-1,1]:
		beam.bar(Vector3(0,7.31,s),Vector3(0,7.74,s),.121,"466056")
		beam.bar(Vector3(0,7.74,s),Vector3(.19,8.23,s*1.49),.032,BLACK)
	beam.attach(post)
	flood=g.lamp(self,Vector3(3.16,1.,-5),"89ceff",0.,10.)
	fragments(33,true)
	for j in 4:
		var survivor=Actor.new().make(self,4,-1,"convoy_"+str(j),true)
		survivor.rotation.y=-1.21-.063*j
		survivor.scale=Vector3.ONE*(.87+j*.043)
		g.shadow(survivor,Vector3.ZERO,.73,.59)
		people.append(survivor)
	return [
		{"dur":3.6,"a":Vector3(4.19,1.47,7.56),"b":Vector3(3.5,.61,-.62),"at":Vector3(0,1.59,19),"to":Vector3(0,1.5,6.2),"fov":29.,"speaker":"ДИСПЕТЧЕР","text":"Двенадцатая, вы ушли с маршрута. Что у вас?","sfx":"tape","events":[[2.36,"thunder",-7.]]},
		{"dur":3.4,"a":Vector3(-2.3,4.37,12.7),"b":Vector3(-1.74,2.99,6.65),"at":Vector3(0,3.32,-4.7),"to":Vector3(.73,1.72,-5.46),"fov":47.,"speaker":"ВОДИТЕЛЬ КОЛОННЫ","text":"Провод! Стой, стой!","delay":1.1,"events":[[1.22,"brake"],[2.46,"impact"],[2.59,"hiss"]]},
		{"dur":2.8,"a":Vector3(4.1,.29,-8.61),"b":Vector3(2.08,.47,-8.2),"at":Vector3(1.96,.36,-5.41),"to":Vector3(0,1.27,-3.48),"fov":37.,"shake":.017,"sfx":"radio","events":[[1.6,"switch"]]},
		{"dur":4.2,"a":Vector3(5.51,1.09,4.62),"b":Vector3(9.37,1.43,3.26),"at":Vector3(1.46,1.27,-1.29),"to":Vector3(8.35,1.17,-4.09),"fov":35.,"speaker":"ВОДИТЕЛЬ КОЛОННЫ","text":"Оставляем машины. Все за мной, к водосбросу!","sfx":"steps","events":[[1.41,"steps",-3.,1.22],[2.7,"steps",-7.]]},
		{"dur":4.55,"a":Vector3(1.46,2.04,5.98),"b":Vector3(.7,1.49,4.39),"at":Vector3(.06,1.95,3.24),"to":Vector3(.51,1.39,3.4),"fov":36.,"end_fov":25.,"speaker":"ДИСПЕТЧЕР","text":"Мира, слышишь меня? Мы под мостом. Веди борт по руслу.","sfx":"radio","events":[[3.51,"tape"]]}
	]

func fragments(count,lit):
	var k=Kit.new()
	k.box(Vector3.ZERO,Vector3(.016,.016,.135) if lit else Vector3(.139,.071,.062),"9a6e40")
	var fragment=k.bake(Kit.glow("ffe897") if lit else null)
	for j in count: sparks.append(Kit.show_mesh(self,fragment))

func scatter(t,p,looping):
	for j in sparks.size():
		var grain=sparks[j]
		var age=t-.014*j
		if looping and age>0.: age=fmod(age,.68)
		grain.visible=age>=0. and age<.72 and (t<3.1 or not looping)
		if not grain.visible: continue
		var v=Vector3(sin(j*42.)*3.1,2.3+2.2*absf(cos(j*7.)),cos(j*11.)*3.8)
		grain.position=p+v*age-Vector3.UP*9.8*age*age
		grain.rotation=Vector3(age*6.+j,age*13.,j*2.)
		if grain.position.y<.02: grain.hide()

func flashback(t,dt):
	var brake=clampf(t-3.8,0.,2.4)
	var travel=4.*minf(3.8,t)+4.*brake-4.*brake*brake/4.8
	truck.position.z=20.-travel
	truck.rotation.x=-.049*sin(PI*brake/2.4)
	for wheel in wheels: wheel.rotation.x=-travel/.514
	relay_led.visible=fmod(t,.85)<.62
	for lamp in warning: lamp.visible=t>4.2 and (t<6.7 or fmod(t,1.14)<.61)
	var fall=smoothstep(4.18,6.06,t)
	var bounce=maxf(0.,t-6.06)
	post.rotation.z=-1.54*fall+.14*sin(bounce*10.)*exp(-bounce*4.)
	flood.light_energy=(1. if dim else 3.5+2.6*sin(t*41.)) if t>6.06 and t<8.86 else 0.
	scatter(t-6.06,Vector3(3.81,.33,-5.),true)
	for j in people.size():
		var walker=people[j]
		var age=t-8.09-j*.48
		walker.visible=age>0. and t>=9.8
		if age<=0.: continue
		walker.position=Vector3(1.39+age*1.8,0.,-2.43+j*.63-age*.48)
		walker.animate(dt,1.88,4.)

func barricade(g):
	gate(g)
	giant=Actor.new().make(self,2,-1,"",true)
	giant.scale=Vector3.ONE*2.
	giant.rotation.y=PI
	giant.rest=.116
	giant.walk=0.
	g.shadow(giant,Vector3.ZERO,1.35,1.23)
	for j in 6:
		var other=Actor.new().make(self,1 if j%3==0 else 0,j%4)
		other.rig.use_detail(Actor.Cast.MEDIUM)
		other.rotation.y=PI
		g.shadow(other,Vector3.ZERO,.67,.63)
		people.append(other)
	for s in [-1,1]:
		var edge=Kit.new()
		edge.box(Vector3(2.1*s,.85,0),Vector3(.24,1.7,.3),"57534a",.047)
		edge.box(Vector3(2.1*s,1.57,0),Vector3(.29,.13,.36),AMBER,.019)
		edge.box(Vector3(2.1*s,.115,0),Vector3(.43,.21,1.09),STEEL,.045)
		for i in 4:
			edge.box(Vector3(2.1*s,.49+i*.249,0),Vector3(.251,.127,.31),BLACK)
		for i in 3:
			edge.box(Vector3((3.23+1.84*i)*s,.5,0),Vector3(1.77,1.,.92),"616267",.097)
			for k in 3:
				edge.box(Vector3((2.82+1.84*i+.42*k)*s,.46,.47),Vector3(.23,.7,.024),"dfb44d",0,Vector3(0,0,-.51))
		edge.attach(self)
		warning.append(g.neon(self,"roadblock",Vector3(2.1*s,1.791,0),Vector3(.205,.248,.204),"ff582a"))
		for j in 3:
			var beam=Kit.new()
			beam.box(Vector3.ZERO,Vector3(2.04,.26,.104),"804326",.017)
			beam.box(Vector3(0,0,.055),Vector3(2.04,.24,.012),BONE)
			for k in 6:
				beam.box(Vector3(-.88+.346*k,0,.066),Vector3(.171,.262,.013),RUST,0,Vector3(0,0,-.48))
			for x in [-.917,.917]:
				beam.bar(Vector3(x,0,.065),Vector3(x,0,.098),.037,STEEL,8)
			var piece=beam.attach(self)
			barrier.append(piece)
	flood=SpotLight3D.new()
	add_child(flood)
	flood.position=Vector3(4.46,7.6,5.54)
	flood.light_color=Color("fff3ce")
	flood.light_energy=12.
	flood.spot_range=36.
	flood.spot_angle=24.
	flood.spot_attenuation=.42
	flood.shadow_enabled=g.quality==2
	g.lamp(self,Vector3(-2.9,2.36,-5.3),"ff5328",4.6,9.)
	g.lamp(self,Vector3(.77,3.,-1.),"96c9ff",1.34,7.)
	fragments(32,false)
	return [
		{"dur":2.77,"a":Vector3(-2.68,1.79,1.35),"b":Vector3(-2.38,1.39,.78),"at":Vector3(-2.1,1.76,.0),"to":Vector3(-2.09,1.54,.01),"fov":36.,"sfx":"radio","speaker":"БОРТ 07","text":"Кордон, по дороге к вам кто-то идёт.","events":[[1.57,"impact",-8.,.75],[2.22,"knock",-7.,.52]]},
		{"dur":2.63,"a":Vector3(1.77,.142,-2.68),"b":Vector3(1.56,.24,-.82),"at":Vector3(.4,.36,-5.54),"to":Vector3(.31,.98,-2.43),"fov":39.,"shake":.022,"events":[[.08,"impact",-5.],[.89,"impact",-3.],[1.76,"impact"]]},
		{"dur":1.8,"a":Vector3(-1.56,1.81,.78),"b":Vector3(-.3,1.96,2.45),"at":Vector3(0,2.75,-2.05),"to":Vector3(0,2.39,-1.67),"fov":48.,"sfx":"growl","speaker":"БОРТ 07","text":"От ворот! Быстро!"},
		{"dur":2.5,"a":Vector3(2.6,.64,4.52),"b":Vector3(4.2,1.13,5.63),"at":Vector3(.17,1.43,0.),"to":Vector3(-.1,1.92,-1.28),"fov":45.,"shake":.024,"sfx":"impact","events":[[.08,"thunder",-4.,1.41],[.37,"knock"],[1.7,"switch",1.,.58]]},
		{"dur":3.4,"a":Vector3(-1.56,2.45,.45),"b":Vector3(.31,2.83,.48),"at":Vector3(0,2.29,-.65),"to":Vector3(.01,3.04,-.81),"fov":31.,"end_fov":29.,"speaker":"МИРА","text":"Видишь голубой свет на груди? Бей туда!","sfx":"radio","events":[[2.44,"switch",.1,.64]]},
		{"dur":2.28,"a":Vector3(.3,1.38,6.31),"b":Vector3(-.53,.918,9.23),"at":Vector3(0,1.96,-1.17),"to":Vector3(0.,2.,5.39),"fov":41.,"end_fov":52.,"shake":.011,"sfx":"growl","events":[[1.03,"impact",-2.],[1.64,"impact",1.]]}
	]

func assault(t,dt):
	var approach=minf(t,5.4)
	var smash=smoothstep(6.87,7.26,t)
	var sprint=maxf(0.,t-13.57)
	var advance=1.26*approach+.78*smash+2.17*sprint*sprint
	var speed=1.26 if t<5.4 else 4.34*sprint
	giant.position.z=-8.85+advance
	var windup=smoothstep(5.4,6.72,t)*(1.-smash)
	var exposed=t>7.67 and t<12.4
	giant.heat(1,exposed,windup>.3 or t>=12.4)
	giant.slam=windup
	giant.strike=smash*(1.-smoothstep(7.24,7.95,t))
	giant.brace=smoothstep(12.33,13.53,t)*(1.-smoothstep(13.53,13.98,t))
	giant.dash=smoothstep(13.56,13.9,t)
	giant.dazed=smoothstep(7.5,8.14,t)*(1.-smoothstep(9.43,10.28,t))
	giant.animate(dt,speed,4.)
	giant.skull.rotation.y=.091*sin(t*1.68)
	giant.spine.rotation.x-=.24*smash*(1.-smoothstep(7.21,8.47,t))
	giant.rig.follow(giant)
	for j in people.size():
		var follower=people[j]
		follower.position=Vector3((-1 if j%2 else 1)*(.88+j*.33),0.,-16.-.81*j+.922*t)
		follower.animate(dt,.94,8.)
	for n in barrier.size():
		var board=barrier[n]
		var s=-1. if n<3 else 1.
		var age=clampf(t-7.2-.024*(n%3),0.,1.04)
		var y=.48+.39*(n%3)
		board.position=Vector3(s*(1.+age*(1.3+.4*(n%3))),maxf(.067,y+age*(3.34+.33*(n%3))-7.55*age*age),.053+age*(1.67+.76*(n%3)))
		board.rotation=Vector3(PI*.5*smoothstep(0.,.91,age),s*(.79+1.83*n)*age,.95*s*sin(PI*age/1.04))
	scatter(t-7.2,Vector3(0,1.08,.035),false)
	for j in 2: warning[j].visible=dim or fmod(t+j*.47,.94)<.51
	flood.look_at(Vector3(2.1*cos(t*1.6)*(1.-smoothstep(2.,6.,t)),1.73,giant.position.z),Vector3.UP)

func pose(t,_i,_u):
	var dt=maxf(0.,t-last)
	last=t
	match scene_id:
		"road": drive(t)
		"convoy": flashback(t,dt)
		"breach": assault(t,dt)

extends RefCounted
const Kit=preload("res://art/mesh.gd")
const PLACES=[Vector3(-6,0,-27),Vector3(116,0,-72),Vector3(-321,0,267)]
const NAMES=["Лада • медик","Ян • инженер","Лев • разведчик"]
const PERKS=["Лечение +15 при импульсе","Разряд на 10 м • 2,5 с","Радиус 55 м • заряд 14 с"]
const TINT=["ff7863","ffbd48","62dbef"]
const OFFSETS=[Vector3(-8,0,-5),Vector3(0,0,-11),Vector3(8,0,-5)]
var g
var sites=[]
var crew=[]
var lamps=[]
var people=[]
var broken=[]
var relays=[]
var pending=false
var boot=-1.
var timer=0.
var scan=0.
var origin=Vector3.ZERO
var near=-1
var radius=0.
var flyer
var rotors=[]
var banner=0.
var last=-1
var medic=0.
var whir=AudioStreamPlayer.new()
var lights=[]

func setup(game):
	g=game
	g.add_child(whir)
	whir.stream=g.Sound.weather_fx(true)
	whir.volume_db=-13.
	for i in 3:
		var p=g.land.snap(PLACES[i])
		sites.append(p)
		var root=g.group(g,p)
		var k=Kit.new()
		var steel="566367d1"
		var cloth=["79524a","63633f","354b50"][i]
		for s in [-1,1]:
			k.bar(Vector3(s*1.54,-.12,-1.65),Vector3(s*1.54,2.14,-1.65),.046,steel)
			k.bar(Vector3(s*1.54,2.14,-1.65),Vector3(0,2.74,-1.65),.049,steel)
			k.box(Vector3(s*.795,2.44,-.89),Vector3(1.76,.059,2.07),cloth,0,Vector3(0,0,-s*.37))
		k.box(Vector3(0,1.01,-1.74),Vector3(3.09,2.13,.042),cloth)
		k.box(Vector3(-1,.41,-.86),Vector3(.81,.84,.8),"27383d",.068)
		for j in 4: k.box(Vector3(-1,.29+.065*j,-.448),Vector3(.56,.024,.04),steel)
		k.bar(Vector3(-1,.79,-.88),Vector3(-1,4.4,-.88),.032,steel)
		k.box(Vector3(-1,3.81,-.88),Vector3(.27,.56,.27),"192733",.05)
		k.box(Vector3(.07,1.59,-1.68),Vector3(1.05,.68,.05),"202b30")
		if i==0:
			k.box(Vector3(.07,1.59,-1.64),Vector3(.18,.54,.04),"efe5ca")
			k.box(Vector3(.07,1.59,-1.63),Vector3(.54,.18,.04),"efe5ca")
		elif i==1:
			for j in 4: k.bar(Vector3(-.27+j*.22,1.4,-1.63),Vector3(-.27+j*.22,1.53+j*.09,-1.63),.05,TINT[i])
		else:
			k.bar(Vector3(.07,1.34,-1.63),Vector3(.07,1.85,-1.63),.04,TINT[i])
			for s in [-1,1]: k.bar(Vector3(.07+s*.23,1.43,-1.63),Vector3(.07+s*.23,1.75,-1.63),.04,TINT[i])
		k.attach(root)
		g.collider(root,Vector3(0,1.,-1.74),Vector3(3.09,2.13,.08))
		g.collider(root,Vector3(-1,.41,-.86),Vector3(.81,.84,.8))
		lights.append(g.lamp(root,Vector3(-.65,2.03,-.67),TINT[i],1.5,5.8))
		g.neon(root,"soslamp"+str(i),Vector3(-.65,2.25,-.67),Vector3(.28,.098,.14),TINT[i])
		g.shadow(root,Vector3(0,0,-.87),3.7,2.6)
		var beacon=Kit.new()
		beacon.bar(Vector3.UP*3.71,Vector3.UP*3.93,.211,TINT[i],12)
		lamps.append(beacon.attach(root,Vector3(-1,0,-.88),"",Kit.glow(TINT[i])))
		var npc=g.group(g,p+Vector3(.56,0,-.57))
		var actor=g.Actor.new().make(npc,4,-1,g.Actor.Cast.SPECIALISTS[i])
		actor.rotation.y=PI
		g.locals.append(actor)
		people.append(npc)
		g.shadow(npc,Vector3.ZERO,.86,.74)
	for j in 3: jammer(j)
	build_drone()

func jammer(j):
	var b=StaticBody3D.new()
	g.add_child(b)
	b.position=g.land.snap(sites[2]+OFFSETS[j])
	b.collision_layer=16
	b.collision_mask=0
	b.set_meta("jammer",j)
	var shape=CollisionShape3D.new()
	shape.shape=BoxShape3D.new()
	shape.shape.size=Vector3(.87,1.27,.87)
	shape.position.y=1.35
	b.add_child(shape)
	var k=Kit.new()
	k.bar(Vector3.ZERO,Vector3.UP*2.4,.065,"566367d1")
	k.box(Vector3.UP*1.25,Vector3(.74,.94,.68),"303237",.06)
	for i in 3:
		k.bar(Vector3.UP*(1.85+.2*i)+Vector3.LEFT*.5,Vector3.UP*(1.85+.2*i)+Vector3.RIGHT*.5,.03,"bda589")
	k.attach(b)
	g.neon(b,"jammer",Vector3.UP*1.35,Vector3(.77,.28,.71),"ff442b")
	relays.append(b)

func build_drone():
	flyer=g.group(g,Vector3.ZERO)
	flyer.hide()
	var k=Kit.new()
	k.box(Vector3.ZERO,Vector3(.39,.19,.48),"ba6334eb",.07)
	k.oval(Vector3(0,-.1,-.12),Vector3(.116,.108,.113),"192328")
	for x in [-1,1]:
		for z in [-1,1]:
			var tip=Vector3(x*.33,.03,z*.32)
			k.bar(Vector3.ZERO,tip,.036,"384344")
			k.bar(tip,tip+Vector3.UP*.093,.061,"27313b")
			var blade=Kit.new()
			blade.box(Vector3.ZERO,Vector3(.49,.014,.046),"506369",.006)
			rotors.append(blade.attach(flyer,tip+Vector3.UP*.11))
	k.attach(flyer)
	g.neon(flyer,"eye20",Vector3(0,-.11,-.23),Vector3(.112,.045,.023),"4cfff1")
	g.neon(flyer,"tail20",Vector3(0,.005,.242),Vector3(.18,.026,.016),"4cfff1")

func cooldown():
	return 14. if 2 in crew else 22.

func launch():
	if timer>0.:
		g.say("Дрон заряжается    /    %d с"%ceili(timer))
	else: pending=true

func fire():
	pending=false
	timer=cooldown()
	scan=7.
	origin=g.hero.position
	radius=55. if 2 in crew else 36.
	if 0 in crew: g.hp=minf(100.,g.hp+15.)
	var count=0
	for b in g.foes:
		if b==g.boss or origin.distance_to(b.position)>(10. if 1 in crew else 5.): continue
		if not g.hunt.clear_line(origin+Vector3.UP*1.15,b.position+Vector3.UP): continue
		g.hunt.stagger(b,2.5 if 1 in crew else .9)
		if g.quality>0: g.sparks.impact(b.position+Vector3.UP,Vector3.UP,false)
		count+=1
	whir.play()
	g.say("Сканирование    /    %d м    •    Оглушено %d"%[radius,count])
	flyer.position=g.cam.global_position
	flyer.reset_physics_interpolation()

func route():
	var m=g.map_view
	if crew.size()==3:
		g.say("Все спасены")
		if g.state=="atlas": g.show_page(false,"Все спасены")
		return
	if not m.stops.is_empty():
		if g.state=="atlas": g.show_page(false,"Сначала очисти маршрут")
		else: g.say("Есть маршрут    /    M и Delete для сброса")
		return
	var index=sites.find(m.pin) if m.pin!=null else -1
	for j in 3:
		index=(index+1)%3
		if index not in crew: break
	m.pin=sites[index]
	m.name_pin=NAMES[index]
	if g.state=="atlas":
		m.reset()
		m.center=m.flat(m.pin)
		m.limit()
		m.queue_redraw()
	else: g.say("SOS    /    "+NAMES[index]+"    •    "+PERKS[index])

func rescue(i):
	if i in crew: return
	crew.append(i)
	last=i
	banner=5.
	people[i].position=g.CAMP+Vector3(-4+i*4,0,3.56)
	people[i].reset_physics_interpolation()
	lamps[i].show()
	lamps[i].material_override=Kit.glow("74ffb5")
	if g.map_view.pin==sites[i]:
		if g.map_view.stops.is_empty(): g.map_view.clear_pin()
		else: g.map_view.advance()
	g.tokens+=4
	if i==0: g.meds+=2
	if i==1: g.scrap+=6
	if i==2: g.bolts+=6
	near=-1
	g.save_run(false)
	g.say("В лагере    /    "+NAMES[i]+"    •    +4 жетона")

func use():
	if near<0 or g.driving or g.hero.position.distance_to(sites[near])>3.2: return false
	match near:
		0:
			if g.meds>0:
				g.meds-=1
				rescue(0)
			else: g.say("Удерживай E для перевязки")
		1:
			if boot<0.:
				boot=12.
				g.hunt.sound(sites[1],56.)
				for j in 4:
					for trial in 7:
						var p=g.land.snap(sites[1]+Vector3.RIGHT.rotated(Vector3.UP,j*1.57+trial*.19)*17.)
						if g.clear_space(p,Vector3(1,2,1),0):
							g.enemy(p,2 if j==0 else 3,j==0,false,[],5 if j==3 else 0).remember(sites[1],15.)
							break
			elif boot<=0.: rescue(1)
		2:
			if broken.size()==3: rescue(2)
			else: g.say("Разбей три красных глушителя за навесом")
	return true

func disable(j):
	if j in broken: return
	broken.append(j)
	relays[j].collision_layer=0
	relays[j].hide()
	g.say("Глушители    /    %d из 3"%broken.size())

func info(i):
	if i==0: return "E   Отдать аптечку" if g.meds>0 else "Удерживай E   /   Перевязка"
	if i==1:
		if boot<0.: return "E   Запустить генератор"
		if boot>0.: return "Радиус 15 м    /    %d с"%ceili(boot)
		return "E   Забрать инженера"
	if broken.size()==3: return "E   Забрать разведчика"
	return "Разбей красные блоки   %d / 3"%broken.size()

func tick(d):
	banner=maxf(0.,banner-d)
	timer=maxf(0.,timer-d)
	scan=maxf(0.,scan-d)
	if pending: fire()
	var p=g.hero.position
	near=-1
	for i in 3:
		lights[i].visible=g.quality>0 and p.distance_squared_to(sites[i])<625.
		lights[i].light_energy=.62 if i in crew else 1.92+.27*sin(g.clock*7.)
		if i in crew: continue
		lamps[i].visible=fmod(g.clock,1.6)<.8 or fmod(g.clock,1.6)>1.35
		if p.distance_to(sites[i])<3.2 and not g.driving and g.hunt.clear_line(p+Vector3.UP*1.21,sites[i]+Vector3.UP*1.21): near=i
	if near==0 and g.meds<1 and Input.is_physical_key_pressed(KEY_E) and g.fort.kind<0 and not g.field.primed:
		medic+=d
		if medic>=4.: rescue(0)
	else: medic=0.
	if boot>0. and p.distance_to(sites[1])<=15.: boot=maxf(0.,boot-d)
	flyer.visible=false
	if scan>0. and not g.driving and g.cam.fov>65. and g.quality>0:
		var eye=g.cam.global_position
		var dest=eye+g.hero.basis*Vector3(-1.12,.67+.13*sin(g.clock*4.),-2.23)
		if g.hunt.clear_line(eye,dest):
			flyer.position=dest
			flyer.rotation.y=g.hero.rotation.y
			flyer.rotation.z=.08*sin(g.clock*3.)
			flyer.visible=true
			for blade in rotors: blade.rotation.y+=d*68.

func store():
	return [crew,broken,boot,timer,scan,origin,radius]

func restore(data):
	crew=data[0]
	broken=data[1]
	boot=data[2]
	timer=data[3]
	scan=data[4]
	origin=data[5]
	radius=data[6]
	for i in crew:
		people[i].position=g.CAMP+Vector3(-4+i*4,0,3.56)
		lamps[i].material_override=Kit.glow("74ffb5")
	for j in broken:
		relays[j].collision_layer=0
		relays[j].hide()

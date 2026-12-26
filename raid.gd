extends RefCounted
const Kit=preload("res://art/mesh.gd")
const NAMES=["Ельник","Южный","Станция","Выселки"]
const GOODS=["Аптечки","Патроны","Детали","Пайки"]
const COLOR=["e36453","d19b44","6e91b0","62975a"]
const HOLD=18.
const TRIP=95.
const DROP=9.
const AMOUNTS=[1,20,4,2]
const RADIUS=16.
const GRACE=5.
var g
var sites=[]
var lights=[]
var lids=[]
var boxes=[]
var roof
var alarm=AudioStreamPlayer3D.new()
var beep=0.
var cleared=[]
var failed=[]
var active=-1
var remaining=0.
var grace=GRACE
var waves=0
var cargo=-1
var deadline=0.
var delivered=0
var near=-1

func setup(game):
	g=game
	g.add_child(alarm)
	alarm.stream=g.click.stream
	alarm.pitch_scale=.58
	alarm.max_distance=45.
	alarm.unit_size=8.
	for i in NAMES.size():
		var v=g.land.villages[i]
		var p=Vector3(v.x+7,0,v.y)
		var other=p-Vector3.RIGHT*14.
		if g.Roads.distance(other)>g.Roads.distance(p): p=other
		sites.append(g.land.snap(p))
		depot(i)
	roof=case_mesh(g.rover.chassis,Vector3(0,2.08,-.36))
	roof.scale=Vector3.ONE*.85
	roof.hide()

func case_mesh(parent,p):
	var k=Kit.new()
	k.box(Vector3(0,.18,0),Vector3(1.18,.36,.62),"c5d6d1",.046)
	k.box(Vector3(0,.265,0),Vector3(1.2,.064,.63),"244157")
	for side in [-1,1]:
		k.box(Vector3(side*.405,.18,0),Vector3(.085,.38,.64),"192632")
		k.box(Vector3(0,.16,side*.32),Vector3(.21,.06,.02),"d1493c")
		k.box(Vector3(0,.16,side*.32),Vector3(.06,.21,.02),"d1493c")
	return k.attach(parent,p)

func depot(i):
	var root=g.group(g,sites[i])
	var k=Kit.new()
	k.box(Vector3(0,.39,0),Vector3(2.26,.78,1.36),"213340",.075)
	for s in [-1,1]:
		k.box(Vector3(0,.46,s*.681),Vector3(2.1,.51,.04),COLOR[i],.018)
		for x in [-.94,.94]:
			k.box(Vector3(x,.48,s*.71),Vector3(.12,.64,.07),"455665")
		g.sign_text(root,Vector3(0,.47,s*.72),"РЕЗЕРВ   0"+str(i+1),.18,"fff0c2",s<0)
	k.bar(Vector3(-1.,.66,-.5),Vector3(-1.,2.76,-.5),.054,"24313a")
	k.box(Vector3(-1.,2.65,-.5),Vector3(.32,.14,.32),"1b262f")
	k.attach(root)
	g.collider(root,Vector3(0,.54,0),Vector3(2.32,1.08,1.44))
	var lamp=g.group(root,Vector3(-1.,2.86,-.5))
	g.neon(lamp,"vault_ready",Vector3.ZERO,Vector3(.23,.32,.23),"68edff")
	var alert=g.group(lamp,Vector3.ZERO)
	g.neon(alert,"vault_alert",Vector3.ZERO,Vector3(.29,.36,.29),"ff4d39")
	alert.hide()
	lights.append([lamp,alert])
	var lid=g.group(root,Vector3(0,1.21,-.69))
	k=Kit.new()
	k.box(Vector3(0,0,.69),Vector3(2.35,.17,1.46),COLOR[i],.045)
	for x in [-.96,-.57,.57,.96]:
		k.box(Vector3(x,.09,.69),Vector3(.084,.048,1.41),"334556")
	k.attach(lid)
	lids.append(lid)
	boxes.append(case_mesh(root,Vector3(0,.78,0)))
	g.shadow(root,Vector3.ZERO,2.45,1.56)

func store():
	return [cleared,failed,active,remaining,grace,waves,cargo,deadline,delivered]

func restore(data):
	cleared=data[0]
	failed=data[1]
	active=data[2]
	remaining=data[3]
	grace=data[4]
	waves=data[5]
	cargo=data[6]
	deadline=data[7]
	delivered=data[8]
	visuals(1.)

func visuals(d):
	roof.visible=cargo>=0 and g.driving
	for i in sites.size():
		var opened=i in cleared or (active==i and remaining<=0.)
		lids[i].rotation.x=move_toward(lids[i].rotation.x,-1.45 if opened else 0.,d*3.4)
		lights[i][0].visible=i not in cleared
		lights[i][1].visible=active==i and remaining>0. and sin(g.clock*10.)>0.
		boxes[i].visible=i not in cleared

func local_site():
	if g.driving or g.fort.kind>=0 or g.field.primed: return -1
	for i in sites.size():
		if i not in cleared and g.hero.position.distance_to(sites[i])<2.85:
			if g.hunt.clear_line(g.cam.global_position,sites[i]+Vector3.UP*1.34): return i
	return -1

func route():
	var m=g.map_view
	var i=active
	if cargo<0 and i<0:
		for j in sites.size():
			if j in cleared: continue
			if i<0 or m.distance(sites[j])<m.distance(sites[i]): i=j
	if cargo<0 and i<0:
		if g.state=="atlas": g.show_page(false,"Все склады обследованы")
		else: g.say("Все склады обследованы")
		return
	var dest=g.CAMP if cargo>=0 else sites[i]
	if m.pin!=null and m.pin!=dest and (not m.stops.is_empty() or m.pin not in sites):
		if g.state=="atlas": g.show_page(false,"Сначала очисти маршрут")
		else: g.say("Есть маршрут    /    M и Delete для сброса")
		return
	m.pin=dest
	m.name_pin="Доставка Мире" if cargo>=0 else "Склад • "+NAMES[i]
	m.queue_redraw()

func finish_pin(p):
	var m=g.map_view
	if m.pin==p and m.stops.is_empty(): m.clear_pin()

func command(key):
	if key not in [KEY_E,KEY_K]: return false
	var i=local_site()
	if i<0: return false
	if active==i:
		if remaining<=0. and key==KEY_E: collect(i,true)
		return true
	if key==KEY_E:
		collect(i,false)
	elif i in failed: g.say("Замок сгорел    /    E   Забрать припасы")
	elif active>=0 or cargo>=0: g.say("Сначала заверши текущую вылазку")
	else:
		active=i
		remaining=HOLD
		grace=GRACE
		waves=0
		beep=0.
		g.say("Тревога!    Держись в радиусе 16 м")
	return true

func collect(i,full):
	var amount=AMOUNTS[i]*(3 if full else 1)
	match i:
		0: g.meds+=amount
		1: g.rounds+=amount
		2: g.scrap+=amount
		3: g.meals+=amount
	cleared.append(i)
	var m=g.map_view
	var tracked=m.pin==sites[i] and m.stops.is_empty()
	finish_pin(sites[i])
	if full:
		active=-1
		cargo=i
		deadline=TRIP
		if tracked or m.pin==null: route()
	g.say(GOODS[i]+"   +%d"%amount+("   /   Кейс для Миры" if full else ""))
	near=-1
	visuals(0.)
	g.save_run(false)

func spawn_wave():
	var p=sites[active]
	g.hunt.sound(p,64.)
	for j in range(2+waves):
		if g.foes.size()>=25: break
		for trial in 16:
			var angle=waves*1.7+j*2.4+trial*.31
			var q=g.land.snap(p+Vector3.RIGHT.rotated(Vector3.UP,angle)*(23.+trial*.52))
			if q.distance_to(g.hero.position)<12.: continue
			if not g.clear_space(q,Vector3(1.,2.1,1.),0.): continue
			var runner=waves>0 and j==0
			var kind=g.CALLER if waves==1 and j==1 else (g.GUARD if waves==2 and j==1 else 0)
			g.enemy(q,2 if runner else (5 if kind==g.GUARD else 3),runner,false,[],kind).remember(g.hero.position,18.,true)
			break
	waves+=1

func tick(d):
	var p=g.hero.position
	if active>=0 and remaining>0.:
		beep-=d
		if beep<=0.:
			alarm.position=sites[active]+Vector3.UP*2.4
			alarm.play()
			beep=.63
		if p.distance_to(sites[active])>RADIUS:
			grace=maxf(0.,grace-d)
			if grace<=0.:
				failed.append(active)
				active=-1
				g.say("Замок сгорел    /    Доступен только внешний запас")
				g.save_run(false)
		else:
			grace=GRACE
			if waves<3 and remaining<=HOLD-6.*waves: spawn_wave()
			remaining=maxf(0.,remaining-d)
			if remaining<=0.: g.say("Сейф открыт    /    E   Забрать кейс")
	elif cargo>=0:
		deadline=maxf(0.,deadline-d)
		if p.distance_to(g.CAMP)<=DROP or deadline<=0.:
			if p.distance_to(g.CAMP)<=DROP:
				delivered+=1
				g.tokens+=8
				g.fuel=minf(100.,g.fuel+25.)
				g.say("Доставка    +8 жетонов    +25% топлива")
			else: g.say("Срок доставки истёк    /    Припасы у тебя")
			if g.map_view.name_pin=="Доставка Мире": finish_pin(g.CAMP)
			cargo=-1
			g.save_run(false)
	near=local_site()
	visuals(d)

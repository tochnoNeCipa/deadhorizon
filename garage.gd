extends RefCounted
const Kit=preload("res://art/mesh.gd")
const SITES=[Vector3(-43,0,-6),Vector3(70,0,-168),Vector3(111,0,154)]
const PARTS=["Экофильтр","Силовой бампер","Турбина"]
const EFFECT=["Расход топлива −25%","Меньше потерь скорости при таране","Форсаж на 2 с дольше"]
var g
var locations=[]
var beacons=[]
var found=[]
var near=-1
var progress=0.
var charge=1.
var boosting=false
var depleted=false
var tow=0.

func setup(game):
	g=game
	for site in SITES:
		var p=g.land.snap(site)
		locations.append(p)
		var base=g.group(g,p)
		var k=Kit.new()
		k.box(Vector3(0,.47,0),Vector3(1.8,.94,1.12),"343d45",.05)
		k.box(Vector3(0,.98,0),Vector3(1.94,.13,1.21),"bf6628",.04)
		for s in [-1,1]:
			for j in 3:
				k.box(Vector3(0,.26+.24*j,.56*s),Vector3(1.53,.21,.04),"af4b22")
				k.box(Vector3(0,.31+.24*j,.59*s),Vector3(.69,.04,.03),"ccd1b2")
			k.bar(Vector3(.78*s,1,0),Vector3(.78*s,2.9,0),.05,"394247")
		k.box(Vector3(0,2.46,0),Vector3(1.97,.7,.15),"192e35",.04)
		for s in [-1,1]:
			g.sign_text(base,Vector3(0,2.46,.09*s),"СЕРВИС",.31,"ffce78",s<0)
		for h in [1.3,1.54,1.78]:
			k.tube(Vector3(.26,h-.23,0),Vector3(.26,h,0),.44,.44,"20242b",12)
		k.attach(base)
		g.collider(base,Vector3(0,.5,0),Vector3(1.9,1.,1.18))
		var lamp=g.group(base,Vector3.ZERO)
		g.neon(lamp,"pit_strip",Vector3(0,2.87,0),Vector3(1.97,.09,.17),"ffc054")
		beacons.append(lamp)

func restore(data):
	found=data[0]
	charge=data[1]
	depleted=data[2]
	for i in found: beacons[i].hide()

func tick(d):
	var previous=near
	near=-1
	if not g.driving and not g.field.primed and g.fort.kind<0:
		for i in locations.size():
			if i not in found and g.hero.position.distance_to(locations[i])<2.9:
				near=i
				break
	if near!=previous or near<0 or g.down(KEY_E)==0 or g.hurt>.71 or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		progress=0.
		return
	if progress==0.: g.hunt.sound(locations[near],48.)
	progress+=d
	if progress<3.: return
	var index=found.size()
	g.relay.finish_pin(locations[near])
	found.append(near)
	beacons[near].hide()
	near=-1
	progress=0.
	g.scrap+=2
	g.say(PARTS[index]+"    /    "+EFFECT[index])
	g.save_run(false)

func throttle(d,allowed):
	if g.down(KEY_E)==0 and charge>0.: depleted=false
	boosting=allowed and not depleted and charge>0. and g.down(KEY_E)>0
	if boosting:
		charge=maxf(0.,charge-d/(5. if found.size()>=3 else 3.))
		if charge==0.: depleted=true
	elif g.down(KEY_E)==0 and absf(g.speed)>3.:
		charge=minf(1.,charge+d/14.)

# Recovery searches the closest clear stretch of road, excluding the car itself.
func recover(d):
	if g.down(KEY_X)==0 or absf(g.speed)>.5 or g.down(KEY_W)+g.down(KEY_S)>0:
		tow=0.
		return
	if tow<0.: return
	tow+=d
	if tow<2.: return
	tow=-1.
	var q=PhysicsShapeQueryParameters3D.new()
	q.shape=BoxShape3D.new()
	q.shape.size=Vector3(2.6,2.2,5.2)
	q.collision_mask=7
	q.exclude=[g.car.get_rid()]
	var road=g.Roads.nearest(Vector2(g.car.position.x,g.car.position.z))
	var a=road[1][0]
	var b=road[1][1]
	var axis=a.direction_to(b)
	var heading=Vector3(axis.x,0,axis.y)
	if heading.dot(-g.car.basis.z)<0.: heading=-heading
	var basis=Basis.looking_at(heading,Vector3.UP)
	for offset in [0,6,-6,12,-12,18,-18,24,-24]:
		var v=road[0]+axis*offset
		if (v-a).dot(v-b)>0. or maxf(absf(v.x),absf(v.y))>496.: continue
		var p=g.land.snap(Vector3(v.x,0,v.y))
		if p.distance_to(g.car.position)>38.: continue
		q.transform=Transform3D(basis,p+Vector3.UP*1.05)
		if not g.get_world_3d().direct_space_state.intersect_shape(q,1).is_empty(): continue
		g.car.transform=Transform3D(basis,p)
		g.speed=0.
		g.slip=0.
		g.align_car()
		g.hero.transform=g.car.transform
		g.car.reset_physics_interpolation()
		g.hero.reset_physics_interpolation()
		g.say("Машина на дороге")
		return
	g.say("Нет свободного участка дороги в 38 м")

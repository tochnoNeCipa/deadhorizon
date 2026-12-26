# Optional air drops. Their order is entirely up to the player.
extends Node3D
const Kit=preload("res://art/mesh.gd")
const SITES=[Vector3(1.82,0,-48),Vector3(65.82,0,-154),Vector3(-62.18,0,118)]
const NAMES=["Просека","Север","Карьерная дорога"]
const PARTS=["Дальномер","Усиленные плечи","Быстрый взвод"]
const DURATION=5.6
const DARK="223642"
const PAINT="cb5726"
const BRIGHT="f9b452"
const WHITE="e7e1c9"
var g
var progress=[-1.,-1.,-1.]
var looted=[]
var tracked=-1
var rigs=[]
var canopies=[]
var lids=[]
var lights=[]
var plumes=[]
var solid=[null,null,null]
var near=-1
var banner=""
var banner_time=0.

func rank():
	return looted.size()

func _ready():
	g=get_parent()
	var case_mesh=Kit.new()
	var lid=Kit.new()
	var straps=Kit.new()
	case_mesh.box(Vector3(0,.14,0),Vector3(1.65,.22,1.32),DARK,.05)
	case_mesh.box(Vector3(0,.56,0),Vector3(1.55,.76,1.22),PAINT,.075)
	case_mesh.box(Vector3(0,.904,0),Vector3(1.43,.1,1.11),DARK,.03)
	lid.box(Vector3(0,.08,.61),Vector3(1.61,.22,1.28),BRIGHT,.054)
	lid.box(Vector3(0,.17,.61),Vector3(1.36,.082,1.),PAINT,.028)
	for s in [-1,1]:
		for x in [-.59,.59]:
			case_mesh.box(Vector3(x,.548,s*.62),Vector3(.11,.745,.038),DARK)
			case_mesh.box(Vector3(x,.75,s*.658),Vector3(.18,.17,.043),WHITE,.012)
		case_mesh.box(Vector3(0,.47,.63*s),Vector3(.68,.35,.04),DARK,.012)
		case_mesh.box(Vector3(.78*s,.55,0),Vector3(.047,.5,.89),DARK,.022)
		lid.box(Vector3(.589*s,.19,.61),Vector3(.102,.098,1.25),DARK,.012)
		lid.box(Vector3(.14*s,.232,.58),Vector3(.36,.038,.11),WHITE,.008,Vector3(0,s*.55,0))
		for j in 3: case_mesh.box(Vector3(.806*s,.55,-.24+j*.24),Vector3(.03,.29,.11),BRIGHT,.005,Vector3(.24,0,0))
		straps.box(Vector3(0,.515,s*.667),Vector3(.47,.082,.038),WHITE)
		straps.box(Vector3(s*.82,.76,0),Vector3(.045,.069,.74),WHITE)
	var chute=Kit.new()
	for j in 24:
		var a=j*TAU/24.
		var z=(j+1)*TAU/24.
		var left=Vector3(cos(a),0,sin(a))
		var right=Vector3(cos(z),0,sin(z))
		var accent=WHITE if j%6<2 else (BRIGHT if j%2 else PAINT)
		var prev=left*.17+Vector3.UP*7.7
		var edge=right*.17+Vector3.UP*7.7
		for row in 5:
			var t=(row+1)*PI/10.
			var r=3.21*sin(t)
			var y=5.52+2.19*cos(t)
			var p=left*r+Vector3.UP*y
			var q=right*r+Vector3.UP*y
			var normal=((left+right)*.5*sin(t)+Vector3.UP*cos(t)).normalized()
			chute.face(prev,edge,q,p,normal,Color(accent))
			chute.face(prev,edge,q,p,-normal,Color(accent).darkened(.24))
			prev=p
			edge=q
		if j%2==0:
			chute.bar(prev,Vector3(signf(left.x)*.68,.92,signf(left.z)*.57),.013,WHITE,4)
	var f=Kit.new()
	f.blob(Vector3.ZERO,Vector3.ONE,"e5ae60",2,6)
	var cloud=f.bake(Kit.glow("ff9947"))
	var plate=case_mesh.bake()
	var hinge=lid.bake()
	var cover=chute.bake()
	var strips=straps.bake(Kit.glow("7df2e8"))
	for p in SITES:
		var rig=Kit.node(self,p)
		Kit.show_mesh(rig,plate)
		rigs.append(rig)
		lids.append(Kit.show_mesh(rig,hinge,Vector3(0,.928,-.61)))
		canopies.append(Kit.show_mesh(rig,cover))
		lights.append(Kit.show_mesh(rig,strips))
		var plume=Kit.node(rig,Vector3(.57,1.,-.39))
		for j in 12:
			var spark=Kit.show_mesh(plume,cloud)
			spark.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		plumes.append(plume)
		rig.hide()

func cycle():
	if rank()==3: return
	for i in range(tracked+1,3):
		if i not in looted:
			tracked=i
			return
	tracked=-1

func brief():
	if rank()==3: return "Все модули установлены"
	return "Следующий модуль    /    "+PARTS[rank()]

func claim():
	if near<0 or g.driving or near in looted or progress[near]<DURATION: return false
	if not in_reach(near): return false
	looted.append(near)
	banner=PARTS[rank()-1].to_upper()
	banner_time=4.
	g.bolts+=4
	g.tokens+=2
	g.scrap+=3
	g.say("Груз    +4 болта    +3 детали    +2 жетона")
	g.relay.finish_pin(SITES[near])
	if tracked==near: tracked=-1
	near=-1
	g.save_run(false)
	return true

func deploy(i):
	progress[i]=0.
	for side in [-1,1]:
		var point=SITES[i]+Vector3(-1.45,0,side*8.2)
		if g.hero.position.distance_to(point)<5.: point.z+=side*9.
		if g.foes.size()<25 and g.clear_space(point,Vector3(.91,1.87,.91),0):
			var mind=g.enemy(point,2 if side==1 else 3,side==1)
			mind.remember(SITES[i],6.)
	if g.ttl<=0.: g.say("Груз на парашюте    /    J    Выбрать на компасе")

func place_cover(i):
	# Wait for whoever stood underneath the canopy to leave before enabling collision.
	var pos=SITES[i]
	var size=Vector3(1.60,1.20,1.27)
	if not g.clear_space(pos,size+Vector3(.08,0,.08),0): return
	var body=StaticBody3D.new()
	add_child(body)
	body.position=pos
	body.add_to_group("cover")
	var box=CollisionShape3D.new()
	box.shape=BoxShape3D.new()
	box.shape.size=size
	box.position.y=.61
	body.add_child(box)
	solid[i]=body

func in_reach(i):
	var target=SITES[i]+Vector3.UP*.94
	if g.hero.position.distance_to(SITES[i])>=3.: return false
	var excluded=[g.hero.get_rid()]
	if solid[i]!=null: excluded.append(solid[i].get_rid())
	var ray=PhysicsRayQueryParameters3D.create(g.cam.global_position,target,9,excluded)
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

func tick(d):
	near=-1
	banner_time=maxf(0.,banner_time-d)
	for i in SITES.size():
		var pos=SITES[i]
		var dist=g.hero.position.distance_to(pos)
		if progress[i]<0. and dist<68.: deploy(i)
		if progress[i]<0.: continue
		var old=progress[i]
		progress[i]=minf(DURATION+1.5,old+d)
		if old<DURATION and progress[i]>=DURATION:
			g.hunt.sound(pos,16.,true)
			if dist<42.: g.sparks.impact(pos+Vector3.UP*.2,Vector3.UP,false)
		if progress[i]>=DURATION and solid[i]==null and dist<85.:
			place_cover(i)
		var claimed=i in looted
		var rig=rigs[i]
		var first=not rig.visible
		rig.visible=dist<150.
		if not rig.visible: continue
		var t=progress[i]
		var rem=maxf(0.,1.-t/DURATION)
		rig.position=pos+Vector3(1.15*sin(t*1.53)*rem,rem*16.8,.52*sin(t*2.)*rem)
		rig.rotation.z=.123*sin(t*2.36)*rem
		if first: rig.reset_physics_interpolation()
		var chute=canopies[i]
		chute.visible=t<DURATION+1.
		if chute.visible:
			var fold=smoothstep(DURATION,DURATION+1.,t)
			chute.scale=Vector3(1.-.95*fold,1.-.97*fold,1.-.95*fold)
			chute.position.x=-2.4*fold
		lids[i].rotation.x=move_toward(lids[i].rotation.x,-1.83 if claimed else 0.,d*3.7)
		lights[i].visible=not claimed
		var plume=plumes[i]
		plume.visible=not claimed and rem==0 and dist<85
		if plume.visible:
			for j in (5 if g.quality==0 else 12):
				var puff=plume.get_child(j)
				var u=fposmod(g.clock*.57+j*.383,1.)
				puff.position=Vector3(u*u*.89+sin(j*2.4)*.16*u,u*4.1,.17*cos(j*3.1)*u)
				puff.scale=Vector3.ONE*(.025+.102*sin(PI*u))
			for j in range(5,12): plume.get_child(j).visible=g.quality>0
		if not claimed and rem==0 and in_reach(i):
			near=i

func store():
	return [progress,looted,tracked]

func restore(data):
	progress=data[0]
	looted=data[1]
	tracked=data[2]
	for i in looted: lids[i].rotation.x=-1.83

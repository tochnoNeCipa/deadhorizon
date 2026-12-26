# Projectiles use swept segments, so even thin walls stop a bolt.
extends Node3D
const Kit=preload("res://art/mesh.gd")
const Bow=preload("res://art/bow.gd")
const GRAVITY=Vector3(0,-9.8,0)
var g
var shaft
var lure
var flights=[]
var embedded=[]
var beacon
var pulse=0.
var remaining=0.
var primed=false
var arc=[]
var range_m=0.
var correction=Vector2.ZERO
var ping
var ping_ring

func _ready():
	g=get_parent()
	shaft=Bow.arrow().bake()
	var k=Kit.new()
	k.bar(Vector3.DOWN*.075,Vector3.UP*.075,.064,"dc6027",10)
	for y in [-.08,.04]: k.bar(Vector3.UP*y,Vector3.UP*(y+.028),.068,"213243",10)
	k.bar(Vector3.UP*.08,Vector3.UP*.101,.048,"7dffe1")
	lure=k.bake()
	beacon=Kit.show_mesh(self,lure)
	beacon.hide()
	ping=AudioStreamPlayer3D.new()
	beacon.add_child(ping)
	ping.stream=g.click.stream
	ping.volume_db=-4
	ping.unit_size=8
	ping.max_distance=38.
	ping.pitch_scale=1.32
	ping_ring=MeshInstance3D.new()
	beacon.add_child(ping_ring)
	var torus=TorusMesh.new()
	torus.inner_radius=.96
	torus.outer_radius=1.
	torus.rings=32
	torus.ring_segments=4
	torus.material=Kit.glow("72ffd8")
	ping_ring.mesh=torus
	ping_ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func speed():
	return 76. if g.supplies.rank()>=2 else 55.

func vector(decoy):
	if decoy: return -g.cam.global_basis.z*15.+Vector3.UP*4.9
	return -g.cam.global_basis.z*speed()

func launch(decoy):
	var obj=Kit.show_mesh(self,lure if decoy else shaft)
	obj.position=g.cam.global_position
	obj.visible=false
	var v=vector(decoy)
	flights.append([obj,obj.position,v,decoy,0.])
	if decoy:
		g.gun.toss=.48
		g.gun.inspect_time=0.
		g.cooldown=.48
		g.say("Приманка брошена")

func hit_test(a,b):
	var ray=PhysicsRayQueryParameters3D.create(a,b,27,[g.hero.get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(ray)

func predict():
	arc.clear()
	range_m=0.
	var a=g.cam.global_position
	if primed:
		var v=vector(true)
		for i in 48:
			var dt=.072
			var b=a+v*dt+GRAVITY*(dt*dt*.5)
			var hit=hit_test(a,b)
			if hit: b=hit.position
			if not g.cam.is_position_behind(b): arc.append(g.cam.unproject_position(b))
			if hit: break
			a=b
			v+=GRAVITY*dt
	elif g.bow_aim and g.supplies.rank()>=1:
		var hit=hit_test(a,a-g.cam.global_basis.z*130.)
		if hit:
			range_m=a.distance_to(hit.position)
			var flight=range_m/speed()
			correction=g.cam.unproject_position(hit.position+GRAVITY*(.5*flight*flight))

func recoverable(point,direction):
	var obj=Kit.show_mesh(self,shaft)
	obj.position=point-direction*.51
	obj.basis=Basis.looking_at(direction,Vector3.RIGHT if absf(direction.y)>.985 else Vector3.UP)
	obj.reset_physics_interpolation()
	embedded.append([obj,point,direction])
	if embedded.size()>30:
		var oldest=embedded.pop_front()
		oldest[0].queue_free()

func land(hit,dir,decoy):
	var pos=hit.position
	var body=hit.collider
	var enemy=g.foes.has(body)
	if decoy:
		beacon.position=pos+hit.normal*.09
		if enemy: beacon.position.y=g.land.height(pos)+.085
		beacon.reset_physics_interpolation()
		beacon.show()
		remaining=5.
		pulse=0.
		return
	if g.quality>0: g.sparks.impact(pos,hit.normal,enemy)
	g.impact(hit,4,false)
	if enemy or body.has_meta("jammer") or body.has_meta("supply") or body==g.car:
		pos.y=g.land.height(pos)+.035
		dir=(dir*Vector3(1.,0.,1.)+Vector3.DOWN*.69).normalized()
		pos-=dir*.05
	recoverable(pos,dir)

func tick(d):
	predict()
	for i in range(flights.size()-1,-1,-1):
		var f=flights[i]
		var b=f[1]+f[2]*d+GRAVITY*(d*d*.5)
		var hit=hit_test(f[1],b)
		f[4]+=d
		if hit or f[4]>4.5 or absf(b.x)>504. or absf(b.z)>504.:
			if hit: land(hit,f[2].normalized(),f[3])
			f[0].queue_free()
			flights.remove_at(i)
			continue
		f[1]=b
		f[2]+=GRAVITY*d
		var obj=f[0]
		if f[3]:
			obj.position=b
			obj.rotate_x(d*9.)
		else:
			var dir=f[2].normalized()
			obj.position=b-dir*.55
			obj.basis=Basis.looking_at(dir,Vector3.RIGHT if absf(dir.y)>.985 else Vector3.UP)
		if not obj.visible:
			obj.visible=true
			obj.reset_physics_interpolation()
	if remaining>0:
		remaining=maxf(0.,remaining-d)
		pulse-=d
		if pulse<=0:
			g.hunt.sound(beacon.position,26.,true)
			ping.play()
			pulse=.8
		ping_ring.scale=Vector3.ONE*(.16+1.5*(.8-pulse))
		ping_ring.visible=pulse>.22
		if remaining<=0.: beacon.hide()
	if g.driving: return
	for i in range(embedded.size()-1,-1,-1):
		var e=embedded[i]
		if g.hero.position.distance_to(e[1])>2.3: continue
		if not g.hunt.clear_line(g.cam.global_position,e[1]-e[2]*.14): continue
		e[0].queue_free()
		embedded.remove_at(i)
		g.bolts+=1
		g.say("Болт подобран    +1")

func store():
	var saved=[]
	for e in embedded: saved.append([e[1],e[2]])
	var moving=[]
	for f in flights: moving.append(f.slice(1))
	return [saved,beacon.position,remaining,pulse,moving]

func restore(data):
	for pair in data[0]: recoverable(pair[0],pair[1])
	beacon.position=data[1]
	remaining=data[2]
	pulse=data[3]
	beacon.visible=remaining>0.
	for f in data[4]:
		var obj=Kit.show_mesh(self,lure if f[2] else shaft,f[0])
		obj.visible=false
		flights.append([obj]+f)

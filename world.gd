extends "res://art/structures.gd"

var meshes={}
var sectors={}
var items={}
var taken={}
var towers=[Vector3(-182,0,-155),Vector3(216,0,-221),Vector3(262,0,147),Vector3(-169,0,208)]
var names=["Лесопилка","Северная ТЭЦ","Сухой порт","Карьер"]
var home=Vector3(0,0,12)
var mint="76ffca"
var rust="ce5734"

func group(parent,p):
	var n=Node3D.new()
	parent.add_child(n)
	n.position=p
	return n

func part(parent,p,s,c,cone=false,solid=false):
	var base=parent
	if solid:
		base=StaticBody3D.new()
		parent.add_child(base)
		base.add_to_group("cover")
		base.position=p
		var hit=CollisionShape3D.new()
		hit.shape=BoxShape3D.new()
		hit.shape.size=s
		base.add_child(hit)
	var m=MeshInstance3D.new()
	base.add_child(m)
	if not solid: m.position=p
	var key=c+str(cone)+str(solid)
	if not meshes.has(key):
		var mat=StandardMaterial3D.new()
		mat.albedo_color=Color(c)
		if c in [mint,"ff4020","ffda77"]:
			mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		var shape
		if cone:
			shape=CylinderMesh.new()
			shape.top_radius=0
			shape.bottom_radius=.5
			shape.height=1
			shape.radial_segments=7
		else: shape=BoxMesh.new()
		if solid and not cone and mat.shading_mode!=BaseMaterial3D.SHADING_MODE_UNSHADED:
			var form=Kit.new()
			form.box(Vector3.ZERO,Vector3.ONE,c,.025)
			shape=form.bake()
		else: shape.material=mat
		meshes[key]=shape
	m.mesh=meshes[key]
	m.scale=s
	return m

func block(n,p,s,c):
	return part(n,p,s,c,false,true)

func crate(n,p):
	if taken.has(p): return
	var b=group(n,p)
	items[p]=b
	cargo(b,p)

func mast(p):
	var n=group(self,p)
	tower_art(n)
	for x in [-1,1]:
		collider(n,Vector3(x,9,0),Vector3(.28,18,.28))
	collider(n,Vector3.UP,Vector3(1.6,2,.8))
	return part(n,Vector3(0,1.4,0),Vector3(1.3,.6,1.04),"ffda77")

func sector(k):
	var origin=Vector3(k.x*64,0,k.y*64)
	var n=group(self,Vector3.ZERO)
	sectors[k]=n
	var dry=k.y>0
	ground(n,origin,dry)
	for hut in land.huts:
		if Vector2i(roundi(hut.x/64.),roundi(hut.z/64.))==k:
			var yaw=0.
			for v in land.villages:
				if absf(hut.z-v.y-9.)<.01: yaw=PI
			building(n,hut,yaw,0)
			crate(n,hut)
	if k==Vector2i(1,0): return
	var rng=RandomNumberGenerator.new()
	rng.seed=521+k.x*3391+k.y*20743
	if k.y in [-2,-3] and abs(k.x)<=1:
		for x in [-1,1]:
			for z in [-1,1]:
				var site=origin+Vector3(x*16,0,z*16)
				building(n,site,PI if z==1 else 0,rng.randi_range(1,4))
				crate(n,site)
		return
	for record in sites.get(k,[]):
		var p=record[0]
		var i=record[1]
		var h=record[2]
		if i<2:
			crate(n,p)
		elif i<5:
			var b=group(n,p)
			b.rotation.y=i*PI/2
			workshop(b)
			collider(b,Vector3(0,2,-4),Vector3(9,4,.3))
			for x in [-4,4]: collider(b,Vector3(x,2,0),Vector3(.3,4,8))
			collider(b,Vector3(0,4,0),Vector3(9,.35,9))
			crate(n,p)
		elif dry:
			collider(n,p+Vector3.UP*h*.13,Vector3(h*.52,h*.29,h*.46))
			mesa(n,p,h)
		else:
			collider(n,p+Vector3.UP*h*.25,Vector3(.46,h*.5,.46))
			queue_tree(n,p,h*1.23,4+(i%3) if i%4==0 else (i+int(abs(p.x)))%4)

	finish_grove(n,origin)

var sites={}
var footprints=[]
func populate():
	for x in range(-8,9):
		for z in range(-8,9):
			var k=Vector2i(x,z)
			if k==Vector2i(1,0) or (z in [-2,-3] and abs(x)<=1): continue
			var rng=RandomNumberGenerator.new()
			rng.seed=521+x*3391+z*20743
			var used=[]
			sites[k]=[]
			var dry=z>0
			for i in (15 if dry else 31):
				var a=rng.randf_range(-31,31)
				var b=rng.randf_range(-31,31)
				var p=Vector3(x*64+a,0,z*64+b)
				var radius=6.3 if i in [2,3,4] else (3.6 if dry else 1.25)
				if maxf(absf(a),absf(b))>32.-radius: continue
				if Roads.distance(p)<minf(8.9,4.5+radius) or absf(p.x-land.river(p.z))<16.: continue
				if absf(p.x)<9. and absf(p.z)<42.: continue
				var skip=false
				for t in towers+[home,Vector3(2,0,194),Vector3(-62,0,118)]:
					if p.distance_to(t)<(19. if t in towers else 13.)+radius: skip=true
				for v in land.villages:
					if Vector2(p.x,p.z).distance_to(v)<27.: skip=true
				for prev in used:
					if p.distance_to(prev[0])<radius+prev[1]: skip=true
				if skip: continue
				p=land.snap(p)
				if i in [2,3,4]:
					if not level_site(p,5.,.13): continue
				var h=rng.randf_range(3.,9.)
				for stop in preload("res://garage.gd").SITES:
					if p.distance_to(stop)<radius+3.: skip=true
				if absf(p.x-23.)<16.+radius and absf(p.z+293.)<16.+radius: skip=true
				used.append([p,radius])
				if skip: continue
				if i in [2,3,4]: footprints.append(p)
				sites[k].append([p,i,h])

func level_site(p,radius,tolerance):
	for x in [-radius,0,radius]:
		for z in [-radius,0,radius]:
			if absf(land.height(p+Vector3(x,0,z))-p.y)>tolerance: return false
	return true

func stream(p):
	var center=Vector2i(roundi(p.x/64),roundi(p.z/64))
	for k in sectors.keys():
		if abs(k.x-center.x)>2 or abs(k.y-center.y)>2:
			for pos in items.keys():
				if items[pos].get_parent()==sectors[k]: items.erase(pos)
			surfaces.erase(sectors[k].get_instance_id())
			sectors[k].queue_free()
			sectors.erase(k)
	for x in range(-2,3):
		for y in range(-2,3):
			var k=center+Vector2i(x,y)
			if not sectors.has(k): sector(k)

func building(parent,p,yaw,floors):
	var base=group(parent,p)
	base.rotation.y=yaw
	architecture(base,floors)
	collider(base,Vector3(0,1.6,-4),Vector3(8,3.2,.24))
	for side in [-1,1]:
		collider(base,Vector3(side*4,1.6,0),Vector3(.24,3.2,8))
		collider(base,Vector3(side*2.5,1.6,4),Vector3(3,3.2,.24))
	collider(base,Vector3(0,3.3,0),Vector3(8.6,.24,8.6))
	if floors: collider(base,Vector3(0,3.45+1.5*floors,0),Vector3(8,3*floors,8))
	furnish(base)
	base.reset_physics_interpolation()

var broken={}
var stock={}
func furnish(base):
	var p=base.position
	if broken.has(p): return
	var case_body=StaticBody3D.new()
	base.add_child(case_body)
	case_body.add_to_group("cover")
	case_body.position=Vector3(2.65,.65,1.9)
	var col=CollisionShape3D.new()
	col.shape=BoxShape3D.new()
	col.shape.size=Vector3(1.15,1.3,1.15)
	case_body.add_child(col)
	if Kit.library.has("loot"): Kit.instance(case_body,"loot")
	else:
		var k=Kit.new()
		k.box(Vector3.ZERO,col.shape.size,"8f562e",.04)
		for y in [-.5,.5]: k.box(Vector3.UP*y,Vector3(1.19,.13,1.19),"393b34")
		for side in [-1,1]:
			k.box(Vector3(0,0,side*.59),Vector3(.95,.12,.04),"ffda77",0,Vector3(0,0,side*.78))
		k.attach(case_body,Vector3.ZERO,"loot")
	case_body.set_meta("supply",p)
	stock[p]=case_body
	case_body.tree_exiting.connect(func():
		if stock.get(p)==case_body: stock.erase(p))

func shatter(body):
	var key=body.get_meta("supply")
	if broken.has(key): return false
	broken[key]=true
	for i in 7:
		var chip=part(self,body.global_position,Vector3(.15,.24,.15),"a97645")
		var anim=chip.create_tween()
		anim.tween_property(chip,"position",chip.position+Vector3(randf_range(-1,1),randf(),randf_range(-1,1)),.15)
		anim.tween_property(chip,"position:y",.08,.24)
		anim.tween_callback(chip.queue_free)
	body.queue_free()
	return true

# Each relay has a silhouette, cover and a cache on its own side of the road.
func relay_yards():
	for i in 4:
		var p=towers[i]+[Vector3(7,0,8),Vector3(-10,0,-6),Vector3(9,0,-7),Vector3(-9,0,-7)][i]
		var base=group(self,p)
		var k=Kit.new()
		footprints.append(p)
		match i:
			0:
				for side in [-1,1]:
					for x in [-4,0,4]:
						k.box(Vector3(x,2.6,side*3),Vector3(.31,5.2,.31),"61412c")
						collider(base,Vector3(x,2.6,side*3),Vector3(.31,5.2,.31))
					k.box(Vector3(0,5.5,side*1.85),Vector3(9.6,.26,3.95),"864a35",0,Vector3(side*.26,0,0))
					for j in 4:
						for r in range(4-j):
							var a=Vector3(-3.7,.45+j*.76,side*(.7+r*.94+j*.47))
							k.bar(a,a+Vector3.RIGHT*7.4,.46,"6d4528",9)
							for end in [-1,1]:
								var c=a+Vector3.RIGHT*(3.7+3.71*end)
								k.bar(c,c+Vector3.RIGHT*.03,.39,"dda563",9)
				collider(base,Vector3(0,1.3,0),Vector3(7.4,2.6,7.6))
			1:
				for x in [-3,3]:
					for j in 7:
						var a=Vector3(x,j*4,0)
						k.tube(a,a+Vector3.UP*4,2.-j*.14,1.86-j*.14,"ad472e" if j%2==0 else "e0d8be",12)
						k.bar(a,a+Vector3.UP*.17,2.1-j*.14,"354650",12)
					collider(base,Vector3(x,14,0),Vector3(3.6,28,3.6))
					neon(base,"plant_red",Vector3(x,28.2,0),Vector3(.46,.45,.46),"ff5533")
				k.box(Vector3(0,2.5,2.6),Vector3(10,5,3),GUNMETAL)
				collider(base,Vector3(0,2.5,2.6),Vector3(10,5,3))
				for x in range(-4,5): k.box(Vector3(x,3.3,4.15),Vector3(.69,1.4,.12),"eaaa49")
			2:
				for j in 3:
					var a=Vector3(0,1.4+j*2.8,.0)
					var col=["22617b","b55739","bc903a"][j]
					k.box(a,Vector3(9.5,2.8,3.4),col,.065)
					for s in [-1,1]:
						for x in range(-9,10):
							k.box(a+Vector3(x*.5,0,s*1.71),Vector3(.19,2.58,.12),col)
						k.box(a+Vector3(0,1.3,s*1.72),Vector3(9.5,.15,.12),"253544")
				collider(base,Vector3(0,4.2,0),Vector3(9.5,8.4,3.6))
				sign_text(base,Vector3(0,4.2,1.81),"ПОРТ    07",.94,"fff4cd")
			3:
				for x in [-3,3]:
					k.box(Vector3(x,5,0),Vector3(.65,10,.65),"d68b2d")
					collider(base,Vector3(x,5,0),Vector3(.7,10,.7))
				k.box(Vector3(0,10,0),Vector3(9,1.1,3.8),"323e49")
				for z in [-1.4,1.4]:
					k.bar(Vector3(-4,.2,z),Vector3(3,10,z),.18,"eda542")
					k.bar(Vector3(4,.2,z),Vector3(-3,10,z),.18,"eda542")
				k.box(Vector3(0,6.5,0),Vector3(3,1,14),"995539",0,Vector3(.55,0,0))
				for x in [-1,1]: mesa(base,Vector3(x*3,0,2),5.)
				collider(base,Vector3(0,1.4,1),Vector3(8,2.8,5))
		k.attach(base)
		crate(self,p+Vector3.BACK*5.8)

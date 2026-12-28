extends Node3D
const Kit=preload("res://art/mesh.gd")
var noise_map
const Roads=preload("res://roads.gd")
var land=preload("res://relief.gd").new()
var surfaces={}
var shrubs=[]
var windmat
var grove=preload("res://art/grove.gd").new()
const GRASS_RANGE=[23.,43.,66.]
var density=1:
	set(value):
		density=value
		if windmat: windmat.set_shader_parameter("horizon",GRASS_RANGE[density])
var contact
var cloth=ShaderMaterial.new()
var wetness=0.0:
	set(value):
		if is_equal_approx(wetness,value): return
		wetness=value
		if windmat: windmat.set_shader_parameter("weather",value)
		for mat in grove.materials: mat.set_shader_parameter("weather",value)
		if cloth.shader: cloth.set_shader_parameter("weather",value)

func setup_land():
	var noise=FastNoiseLite.new()
	noise.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.seed=4491
	noise.frequency=.026
	noise.fractal_octaves=4
	var atlas=noise.get_seamless_image(512,512,false,false,.15)
	atlas.generate_mipmaps()
	noise_map=ImageTexture.create_from_image(atlas)
	grove.setup(noise_map)
	cloth.shader=preload("res://art/pennant.gdshader")
	windmat=ShaderMaterial.new()
	windmat.shader=preload("res://art/wind.gdshader")
	var shade=Image.create(64,64,false,Image.FORMAT_RGBA8)
	for x in 64:
		for y in 64:
			var d=Vector2(x-31.5,y-31.5).length()/31.5
			shade.set_pixel(x,y,Color(.055,.075,.10,.53*pow(maxf(0,1.-d*d),3)))
	shade.generate_mipmaps()
	contact=PlaneMesh.new()
	contact.size=Vector2.ONE*2
	contact.material=StandardMaterial3D.new()
	contact.material.albedo_texture=ImageTexture.create_from_image(shade)
	contact.material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	contact.material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	for j in 6: flora(j)
	rushes()
	fern()

func shadow(parent,p,w,h):
	var sm=Kit.show_mesh(parent,contact,p+Vector3.UP*.013)
	sm.scale=Vector3(w,1,h)
	sm.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sm.visibility_range_end=44
	return sm

func ground(n,origin,dry):
	var city=origin.z<=-128 and origin.z>=-192 and abs(origin.x)<70
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://art/ground.gdshader")
	mat.set_shader_parameter("noise_tex",noise_map)
	mat.set_shader_parameter("wet",wetness)
	Roads.bind_tile(mat,origin)
	surfaces[n.get_instance_id()]=mat
	land.tile(n,origin,mat)
	reflectors(n,origin)
	scatter(n,origin,dry,city)
	if origin.x==0 and origin.z in [-128.,-192.]: roadside(n,origin,true)

func flora(index):
	var rng=RandomNumberGenerator.new()
	rng.seed=2026+index
	var k=Kit.new()
	var palette=["52623c","87904c","697744","bd945b","84643d","af7d47"]
	for j in 18:
		var angle=rng.randf()*TAU
		var radial=Vector3(sin(angle),0,cos(angle))
		var p=radial*rng.randf_range(.06,.51)-Vector3.UP*.047
		var w=radial.cross(Vector3.UP)*rng.randf_range(.009,.026)
		var length=rng.randf_range(.18,.51)
		var reach=radial*rng.randf_range(.076,.29)
		var mid=p+reach*.29+Vector3.UP*length*.68
		var tip=p+reach+Vector3.UP*length
		var tint=Color(palette[index]).darkened(rng.randf()*.28)
		var i=k.v.size()
		k.put(p-w,Vector3.UP,tint.darkened(.62))
		k.put(p+w,Vector3.UP,tint.darkened(.62))
		k.put(mid-w*.65,Vector3.UP,tint)
		k.put(mid+w*.65,Vector3.UP,tint)
		k.put(tip,Vector3.UP,tint.lightened(.19))
		k.ids.append_array(PackedInt32Array([i,i+1,i+2,i+1,i+3,i+2,i+2,i+3,i+4]))
		if j%5==0:
			var stem=p+Vector3.UP*(length+.19)+radial*.12
			k.tri(p-w*.5,p+w*.5,stem,radial,tint)
			for side in [-1,1]:
				var start=stem-Vector3.UP*.086
				var seed=stem+Vector3.UP*.038+w*side
				k.tri(start,stem+w*side*1.36,seed,radial,Color("d2b376"))
	if index in [2,5]:
		for j in 3:
			var p=Vector3(rng.randf_range(-.26,.26),rng.randf_range(.34,.62),rng.randf_range(-.24,.24))
			k.tri(Vector3.ZERO,p,p+Vector3.RIGHT*.017,Vector3.BACK,Color("697a33"))
			for petal in 6:
				var a=petal*TAU/6.
				var d=Vector3(sin(a),.26,cos(a))*.056
				var w=d.cross(Vector3.UP)*.29
				k.tri(p,p+d-w,p+d+w,Vector3.UP,Color("dba043" if j%2 else "eee1ba"))
	shrubs.append(k.bake(windmat))

func fern():
	var k=Kit.new()
	for j in 9:
		var a=j*2.4
		var dir=Vector3(sin(a),0.,cos(a))
		var size_=.36+.11*sin(7.*j)
		var root=Vector3.DOWN*.06
		var arch=root+dir*size_*.36+Vector3.UP*size_*.76
		var tip=root+dir*size_+Vector3.UP*size_*.64
		var side=dir.cross(Vector3.UP)
		var green=Color("53632d").darkened(.18*sin(a))
		k.face(root-side*.009,root+side*.009,arch+side*.007,arch-side*.007,dir,green)
		k.tri(arch-side*.008,arch+side*.008,tip,Vector3.UP,green)
		for i in 6:
			var t=i/6.
			var stem=arch.lerp(tip,t)
			for s in [-1,1]:
				var end=stem+(side*s+dir*.62)*size_*(.25-.16*t)
				k.tri(stem,stem+dir*.051,end,Vector3.UP,green.lightened(.12*t))
	shrubs.append(k.bake(windmat))

func rushes():
	# One shared clump for the silt strip. Each stalk is two crossed strips.
	var k=Kit.new()
	for j in 13:
		var a=j*2.4
		var lean=Vector3(sin(a),0,cos(a))
		var root=lean*(.18+.14*sin(4.*j))-Vector3.UP*.09
		var head=root+lean*.14+Vector3.UP*(.99+.22*sin(j*1.67))
		var leaf=root+lean*.48+Vector3.UP*(.56+.12*cos(a))
		var w=lean.cross(Vector3.UP)
		var c=Color("6e813a").darkened(.12+.11*cos(3.*j))
		k.tri(root-w*.042,root+w*.042,leaf,Vector3.UP,c)
		k.face(root-w*.018,root+w*.018,head+w*.01,head-w*.01,lean,c.lightened(.15))
		k.face(root-lean*.018,root+lean*.018,head+lean*.01,head-lean*.01,w,c)
		if j%3==0:
			k.bar(head-Vector3.UP*.12,head+Vector3.UP*.064,.032,"8a5632",5)
	shrubs.append(k.bake(windmat))

func reed_banks(buf,origin):
	if absf(origin.x-146.)>68.: return
	var r=RandomNumberGenerator.new()
	r.seed=573+int(origin.z)*213
	for side in [-1,1]:
		for i in 24:
			var z=origin.z+r.randf_range(-31.8,31.8)
			var x=land.river(z)+side*r.randf_range(9.2,12.8)
			if x-origin.x< -32. or x-origin.x>=32.: continue
			var point=land.snap(Vector3(x,0,z))
			if Roads.distance(point)<6. or point.y<-.72: continue
			var scale_factor=.85+.22*sin(z*.74)
			var axis=Basis(Vector3.UP,z*4.).scaled(Vector3.ONE*scale_factor)
			buf.append(Transform3D(axis,point-origin))

func scatter(n,origin,dry,city):
	# Deterministic instances never consume the pickup generator's random sequence.
	var r=RandomNumberGenerator.new()
	r.seed=int(origin.x*127+origin.z*981)+2210
	var buf=[[],[],[],[]]
	for j in (105 if city else 580):
		var a=r.randf_range(-31.9,31.9)
		var b=r.randf_range(-31.9,31.9)
		var site=origin+Vector3(a,0,b)
		if Roads.distance(site)<4. or absf(site.x-land.river(site.z))<12.: continue
		if (Vector2(site.x,site.z)-Vector2(0,4)).length()<12: continue
		var hidden=false
		for hut in land.huts:
			if absf(site.x-hut.x)<5 and absf(site.z-hut.z)<5: hidden=true
		if hidden: continue
		if city and maxf(absf(abs(a)-16),absf(abs(b)-16))<6: continue
		if origin.x==64 and origin.z==0 and b>6 and b<23 and abs(a)<19: continue
		var s=r.randf_range(.36,1.28)*( .61 if dry else 1.)
		var which=0 if j%3==0 else (1 if j%7 else 2)
		buf[which].append(Transform3D(Basis(Vector3.UP,r.randf()*TAU).scaled(Vector3.ONE*s),Vector3(a,land.height(site),b)))
	reed_banks(buf[3],origin)
	for i in 4:
		if buf[i].is_empty(): continue
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=shrubs[6 if i==3 else i+(3 if dry else 0)]
		mm.instance_count=buf[i].size()
		for j in mm.instance_count: mm.set_instance_transform(j,buf[i][j])
		var mi=MultiMeshInstance3D.new()
		n.add_child(mi)
		mi.position=origin
		mi.multimesh=mm
		mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.add_to_group("meadow")
		set_detail(mi)
		mi.reset_physics_interpolation()

func set_detail(mi):
	# The whole tile is culled only once its closest corner is past the
	# shader fade, avoiding grass appearing in blocks when crossing a boundary.
	mi.visibility_range_end=GRASS_RANGE[density]+47.
	mi.multimesh.visible_instance_count=int(mi.multimesh.instance_count*[.33,.77,1.0][density])

func plant(parent,p,height,variant):
	# The highway set places trees individually in its own coordinate system.
	var tree=Kit.show_mesh(parent,grove.tree(variant),p)
	tree.scale=Vector3.ONE*height
	tree.rotation.y=p.x
	tree.reset_physics_interpolation()
	shadow(parent,p,height*.39,height*.39)

func queue_tree(parent,p,height,variant):
	if not parent.has_meta("grove"): parent.set_meta("grove",{})
	var groups=parent.get_meta("grove")
	if not groups.has(variant): groups[variant]=[]
	var rotation_=Basis(Vector3.UP,p.x)
	groups[variant].append(Transform3D(rotation_.scaled(Vector3.ONE*height),p))

func forest_batch(parent,origin,mesh,instances):
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=mesh
	mm.instance_count=instances.size()
	for i in instances.size():
		var tr=instances[i]
		tr.origin-=origin
		mm.set_instance_transform(i,tr)
	var mi=MultiMeshInstance3D.new()
	mi.multimesh=mm
	mi.position=origin
	mi.extra_cull_margin=.26
	parent.add_child(mi)
	mi.reset_physics_interpolation()
	return mi

func finish_grove(parent,origin):
	if not parent.has_meta("grove"): return
	var groups=parent.get_meta("grove")
	parent.remove_meta("grove")
	var contacts=[]
	var floor_plants=[]
	for kind in groups:
		forest_batch(parent,origin,grove.tree(kind),groups[kind])
		for tr in groups[kind]:
			var p=tr.origin
			var radius=tr.basis.y.length()*.302
			# Match the slope of the terrain beneath the trunk.
			var x=Vector3.RIGHT*radius
			var z=Vector3.BACK*radius
			x.y=(land.height(p+x)-land.height(p-x))*.5
			z.y=(land.height(p+z)-land.height(p-z))*.5
			contacts.append(Transform3D(Basis(x,Vector3.UP,z),p+Vector3.UP*.019))
			for j in 4:
				var a=p.x*1.3+j*2.4
				var spot=land.snap(p+Vector3(cos(a),0.,sin(a))*(.58+.314*j))
				var size_=1.12+.44*sin(a*7.4)
				floor_plants.append(Transform3D(Basis(Vector3.UP,a).scaled(Vector3.ONE*size_),spot))
	var ao=forest_batch(parent,origin,contact,contacts)
	ao.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ao.visibility_range_end=79
	var herbs=forest_batch(parent,origin,shrubs[7],floor_plants)
	herbs.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	herbs.add_to_group("meadow")
	set_detail(herbs)

func mesa(parent,p,h):
	var key="stone"+str(int(absf(p.x))%4)
	if not Kit.library.has(key):
		var k=Kit.new()
		for j in 5:
			var pos=Vector3(.28*cos(j*1.43),.07,.28*sin(j*1.43))
			k.blob(pos,Vector3(.27,.18,.22),"94735e60" if j%2 else "72574a60",j+int(abs(p.x)),11)
		for layer in 3:
			var w=.49-.063*layer
			k.blob(Vector3(.035*layer,.101+layer*.112,-.014*layer),Vector3(w,.245,w*.92),["634e4160","83635360","986f5260"][layer],int(abs(p.z))+layer,13)
		Kit.library[key]=k.bake()
	var rock=Kit.instance(parent,key,p)
	rock.scale=Vector3.ONE*h
	shadow(parent,p,h*.84,h*.84)

func roadside(n,o,city):
	var key="utilities" if not city else "lamps"
	if not Kit.library.has(key):
		var k=Kit.new()
		for z in [-16,16]:
			var p=Vector3(-3.86,0,z)
			k.tube(p,p+Vector3.UP*7.4,.135,.086,"503c33",7)
			for h in [.63,1.1,6.19]: k.bar(p+Vector3.UP*h,p+Vector3.UP*(h+.14),.14,"e9bd77")
			if city:
				k.bar(p+Vector3.UP*7.3,p+Vector3(2.5,7.7,0),.072,"393b46")
				k.box(p+Vector3(2.5,7.66,0),Vector3(1,.16,.36),"29363f")
				k.box(p+Vector3(2.5,7.56,0),Vector3(.85,.06,.3),"ffdd94")
			else:
				k.box(p+Vector3.UP*6.84,Vector3(2.7,.135,.155),"453936")
				for x in [-1.19,.0,1.19]:
					k.bar(p+Vector3(x,6.9,0),p+Vector3(x,7.15,0),.071,"617579")
					var last=p+Vector3(x,7.15,0)
					for j in range(1,9):
						var next=p+Vector3(x,7.15-.85*sin(PI*j/8.),j*4.)
						k.bar(last,next,.019,"242536",4)
						last=next
		for side in [-1,1]:
			for z in [-27,-7,7,27]:
				var p=Vector3(side*3.28,0,z)
				k.box(p+Vector3.UP*.38,Vector3(.11,.76,.12),"d4c4a5")
				k.box(p+Vector3.UP*.63,Vector3(.119,.17,.13),"393540")
				k.box(p+Vector3.UP*.65,Vector3(.12,.064,.14),"ed7337")
		Kit.library[key]=k.bake()
	var support=Kit.instance(n,key,o)
	support.reset_physics_interpolation()

func reflectors(n,origin):
	var k=Kit.new()
	for e in Roads.segments:
		var dir=e[0].direction_to(e[1])
		var length=e[0].distance_to(e[1])
		for i in range(12,int(length)-8,20):
			for side in [-1,1]:
				var pt=e[0]+dir*i+dir.orthogonal()*side*4.05
				var delta=pt-Vector2(origin.x,origin.z)
				if delta.x< -32 or delta.x>=32 or delta.y< -32 or delta.y>=32: continue
				if absf(pt.x)<6. and pt.y> -224. and pt.y<30.: continue
				if absf(pt.x-land.river(pt.y))<19.: continue
				var p=land.snap(Vector3(pt.x,0,pt.y))
				k.box(p+Vector3.UP*.38,Vector3(.12,.85,.12),"cec9aa")
				k.box(p+Vector3.UP*.64,Vector3(.13,.23,.13),"24313c")
				k.box(p+Vector3.UP*.67,Vector3(.14,.075,.14),"ff9a42")
	if not k.v.is_empty(): k.attach(n)

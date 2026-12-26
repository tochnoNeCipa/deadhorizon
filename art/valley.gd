extends Node3D
const Kit=preload("res://art/mesh.gd")
var noise_map
const Roads=preload("res://roads.gd")
var land=preload("res://relief.gd").new()
var surfaces={}
var shrubs=[]
var windmat
var density=1
var contact
var cloth=ShaderMaterial.new()
var wetness=0.0:
	set(value):
		if is_equal_approx(wetness,value): return
		wetness=value
		if windmat: windmat.set_shader_parameter("weather",value)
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
	var palette=["426a45","839650","4d824e","ca994c","8d683e","c48e45"]
	for j in 16:
		var angle=rng.randf()*TAU
		var radial=Vector3(sin(angle),0,cos(angle))
		var p=radial*rng.randf_range(.06,.53)-Vector3.UP*.041
		var w=radial.cross(Vector3.UP)*rng.randf_range(.026,.065)
		var tip=p+radial*rng.randf_range(.12,.31)+Vector3.UP*rng.randf_range(.16,.48)
		var tint=Color(palette[index]).darkened(rng.randf()*.34)
		var i=k.v.size()
		k.put(p-w,Vector3.UP,tint.darkened(.53))
		k.put(p+w,Vector3.UP,tint.darkened(.53))
		k.put(tip,Vector3.UP,tint.lightened(.25))
		k.ids.append_array(PackedInt32Array([i,i+1,i+2]))
	if index in [2,5]:
		for j in 3:
			var p=Vector3(rng.randf_range(-.26,.26),rng.randf_range(.34,.62),rng.randf_range(-.24,.24))
			k.tri(Vector3.ZERO,p,p+Vector3.RIGHT*.027,Vector3.BACK,Color("697a33"))
			k.face(p+Vector3.LEFT*.066,p+Vector3.FORWARD*.063,p+Vector3.RIGHT*.065,p+Vector3.BACK*.068,Vector3.UP,Color("ffca55" if j%2 else "ffe7b1"))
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
	mi.visibility_range_end=[26,53,82][density]
	mi.multimesh.visible_instance_count=int(mi.multimesh.instance_count*[.33,.77,1.0][density])

func plant(parent,p,height,variant):
	var id="spruce"+str(variant)
	if not Kit.library.has(id):
		var m=Kit.new()
		var r=RandomNumberGenerator.new()
		r.seed=34+variant
		if variant<4:
			m.tube(Vector3.ZERO,Vector3.UP*.85,.035,.012,"594238")
			var needle=Color(["283f31","3b533e","283f39","415a40"][variant])
			for tier in 10:
				var y=.19+tier*.081
				var width=.265*(1.-tier*.092)
				var branches=8-tier/3
				for j in branches:
					var a=j*TAU/branches+tier*2.4+r.randf_range(-.18,.18)
					var dir=Vector3(sin(a),0,cos(a))
					var side=dir.cross(Vector3.UP)
					var reach=width*r.randf_range(.71,1.18)
					var base=Vector3.UP*(y+r.randf_range(-.016,.016))
					var tip=base+dir*reach-Vector3.UP*reach*.32
					var top=base+Vector3.UP*width*.61
					var shade=needle.lightened(tier*.011).darkened(r.randf()*.19)
					for s in [-1,1]:
						var wing=base+(dir*.49+side*s*.32-Vector3.UP*.22)*reach
						m.tri(top,tip,wing,Vector3.UP,shade)
						m.tri(base,wing,tip,Vector3.DOWN,shade.darkened(.34))
						var tuft=wing+(dir*.28+side*s*.07-Vector3.UP*.18)*reach
						m.tri(wing,tuft,tip+Vector3.UP*.085*reach,Vector3.UP,shade.lightened(.04))
						m.tri(top,wing,base,side*s,shade.darkened(.18))
			m.tube(Vector3.UP*.84,Vector3.UP*1.025,.047,0,needle,8)
		else:
			m.tube(Vector3.ZERO,Vector3.UP*.72,.05,.024,"59433b")
			var col=["a75e32","bb883d","607044"][variant-4]
			for j in 7:
				var a=j*2.4
				var end=Vector3(cos(a)*.22,r.randf_range(.5,.75),sin(a)*.22)
				m.tube(Vector3.UP*.28,end,.022,.01,"594238",5)
				for tw in 3:
					var off=Vector3(cos(a+tw*2.09)*.098,tw*.062,sin(a+tw*2.09)*.098)
					m.blob(end+off,Vector3(.159,.167,.155),Color(col).darkened(r.randf()*.28),j+tw)
			m.blob(Vector3.UP*.81,Vector3(.33,.29,.33),Color(col).lightened(.09),variant)
		Kit.library[id]=m.bake()
	var tree=Kit.instance(parent,id,p)
	tree.scale=Vector3.ONE*height
	tree.rotation.y=p.x
	tree.reset_physics_interpolation()
	shadow(parent,p,height*.39,height*.39)

func mesa(parent,p,h):
	var key="stone"+str(int(absf(p.x))%4)
	if not Kit.library.has(key):
		var k=Kit.new()
		for j in 5:
			var pos=Vector3(.28*cos(j*1.43),.07,.28*sin(j*1.43))
			k.blob(pos,Vector3(.27,.18,.22),"94735e" if j%2 else "72574a",j+int(abs(p.x)),11)
		for layer in 3:
			var w=.49-.063*layer
			k.blob(Vector3(.035*layer,.101+layer*.112,-.014*layer),Vector3(w,.245,w*.92),["634e41","836353","986f52"][layer],int(abs(p.z))+layer,13)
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

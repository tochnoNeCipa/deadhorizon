extends RefCounted
const Roads=preload("res://roads.gd")
const Kit=preload("res://art/mesh.gd")
const CROSSES=[-336,-192,0,160]
const N=257
var levels=PackedFloat32Array()
var paper

var villages=[Vector2(-236,-96),Vector2(284,207),Vector2(-321,282),Vector2(346,-146)]
var huts=[]
var river_line=PackedVector2Array()

func river(z):
	return 146.+13.*sin(z*.021)+7.*sin(z*.043)

func dome(x,z,cx,cz,radius):
	var u=maxf(0.,1.-((x-cx)*(x-cx)+(z-cz)*(z-cz))/float(radius*radius))
	return u*u

func build(towers):
	Roads.build()
	var noise=FastNoiseLite.new()
	noise.seed=893
	noise.frequency=.008
	noise.fractal_octaves=2
	var img=Image.create(N,N,false,Image.FORMAT_RGB8)
	levels.resize(N*N)
	for j in N:
		var z=j*4-512
		var crossing=INF
		for row in CROSSES: crossing=minf(crossing,absf(z-row))
		river_line.append(Vector2(river(z),z))
		for i in N:
			var x=i*4-512
			var p=Vector2(x,z)
			var bank=absf(x-river(z))
			var n=noise.get_noise_2d(x,z)
			var h=7.+n*7.+4.*sin(x*.03)*cos(z*.026)
			h+=32.*dome(x,z,-128,-64,129)+39.*dome(x,z,-316,-311,192)
			h+=29.*dome(x,z,264,-93,120)+42.*dome(x,z,388,299,166)
			h+=26.*dome(x,z,-214,102,125)+36.*dome(x,z,-96,375,162)
			h+=16.*dome(x,z,74,277,101)+25.*dome(x,z,360,-381,148)
			h=maxf(0.,h)
			var margin=minf(absf(x)-12.,p.distance_to(Vector2(40,7))-51.)
			margin=minf(margin,maxf(absf(x)-101.,absf(z+160.)-71.))
			margin=minf(margin,p.distance_to(Vector2(-62,118))-16.)
			margin=minf(margin,p.distance_to(Vector2(23,-293))-24.)
			for t in towers: margin=minf(margin,p.distance_to(Vector2(t.x,t.z))-23.)
			for v in villages: margin=minf(margin,p.distance_to(v)-28.)
			h*=smoothstep(0.,100.,margin)*smoothstep(0.,88.,bank-19.)
			h-=1.35*(1.-smoothstep(4.,14.,bank))*smoothstep(4.,12.,crossing)
			levels[j*N+i]=h
			var tint=Color("164354").lerp(Color("41776c"),clampf(.4+n,0.,1.))
			tint=tint.lerp(Color("803e46").lerp(Color("c07750"),.5+n*.45),smoothstep(-16.,75.,z+n*55.))
			if abs(x)<96 and z>=-224 and z<=-96: tint=Color("3f486d")
			tint=tint.lerp(Color("e5bd90"),minf(.63,h*.016))
			var shade=(levels[j*N+maxi(i-1,0)]-h)*.095+(levels[maxi(j-1,0)*N+i]-h)*.055
			if h>3. and fmod(h,5.)<.6: shade-=.16
			img.set_pixel(i,j,tint*clampf(.96+shade,.58,1.31))
	paper=ImageTexture.create_from_image(img)
	for v in villages:
		for dx in [-14,0,14]:
			for dz in [-9,9]:
				var p=Vector3(v.x+dx,0.,v.y+dz)
				if Roads.distance(p)>8.: huts.append(p)

func node(i,j):
	return levels[clampi(j,0,256)*N+clampi(i,0,256)]

# Exact interpolation along the same diagonal used for mesh and collision.
func height(p):
	var x=p.x*.25+128.
	var z=p.z*.25+128.
	var i=floori(x)
	var j=floori(z)
	var u=x-i
	var v=z-j
	var a=node(i,j)
	var b=node(i+1,j+1)
	return a*(1.-maxf(u,v))+b*minf(u,v)+absf(u-v)*(node(i+1,j) if u>v else node(i,j+1))

func snap(p):
	return Vector3(p.x,height(p),p.z)

func tile(parent,origin,material):
	var k=Kit.new()
	for i in 16:
		for j in 16:
			var a=origin+Vector3(i*4-32,0,j*4-32)
			var b=snap(a+Vector3.RIGHT*4)
			var c=snap(a+Vector3(4,0,4))
			var d=snap(a+Vector3.BACK*4)
			a=snap(a)
			k.tri(a,b,c,Vector3.UP,Color.WHITE)
			k.tri(a,c,d,Vector3.UP,Color.WHITE)
	var mesh=k.bake(material)
	var m=Kit.show_mesh(parent,mesh)
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var body=StaticBody3D.new()
	parent.add_child(body)
	body.collision_layer=8
	body.collision_mask=0
	var shape=CollisionShape3D.new()
	body.add_child(shape)
	shape.shape=mesh.create_trimesh_shape()

func channel(g):
	var water=Kit.new()
	for z in range(-512,512,4):
		var a=Vector3(river(z),-.48,z)
		var b=Vector3(river(z+4),-.48,z+4)
		var side=Vector3.RIGHT*15
		water.face(a-side,a+side,b+side,b-side,Vector3.UP,Color.WHITE)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://art/stream.gdshader")
	water.attach(g,Vector3.ZERO,"",mat)
	for z in CROSSES:
		var bridge=g.group(g,Vector3(river(z),0,z))
		var k=Kit.new()
		for s in [-1,1]:
			var p=Vector3(0,.48,s*3.77)
			k.box(p+Vector3.UP*.22,Vector3(31,.22,.2),"5b7480")
			k.box(p-Vector3.UP*.44,Vector3(31,.32,.48),"394752")
			g.collider(bridge,p,Vector3(31,1.,.35))
			for x in range(-15,16,3):
				k.box(Vector3(x,.16,p.z),Vector3(.29,1.62,.32),"445464")
				k.box(Vector3(x,.89,p.z),Vector3(.31,.19,.35),"ffc15a")
		k.attach(bridge)

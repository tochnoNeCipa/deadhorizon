# Two shared branch masks and seven unit-height tree meshes for the entire valley.
extends RefCounted
const Kit=preload("res://art/mesh.gd")
const SIZE=192
var meshes={}
var materials=[]
var r=RandomNumberGenerator.new()
var uv=PackedVector2Array()

func setup(grain):
	for broad in [false,true]:
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://art/canopy.gdshader")
		mat.set_shader_parameter("grain",grain)
		mat.set_shader_parameter("spray",spray(broad))
		materials.append(mat)

func stroke(img,a,b,width):
	var steps=maxi(1,ceili(a.distance_to(b)))
	for j in range(steps+1):
		var p=a.lerp(b,float(j)/steps)
		var w=width if j<steps*.7 else maxi(1,width-1)
		var x=roundi(p.x)-w/2
		var y=roundi(p.y)-w/2
		if x>=0 and y>=0 and x+w<=SIZE and y+w<=SIZE:
			img.fill_rect(Rect2i(x,y,w,w),Color.WHITE)

func spray(broad):
	r.seed=7432 if broad else 2843
	var img=Image.create(SIZE,SIZE,false,Image.FORMAT_R8)
	var root=Vector2(SIZE*.5,1.)
	stroke(img,root,root+Vector2(0.,183.),4)
	# From the midrib out to each small side shoot. Needles taper at the
	# extremities; the broadleaf version has pointed paired leaflets.
	for j in (8 if broad else 14):
		for side in [-1,1]:
			var h=(float(j)+r.randf_range(.13,.87))/(8. if broad else 14.)
			var a=root+Vector2(0.,149.*h)
			var w=(68.-31.*h)*r.randf_range(.79,1.11)
			var b=a+Vector2(w*side,33.+r.randf_range(-10.,9.))
			stroke(img,a,b,3)
			for q in (6 if broad else 12):
				var dist=r.randf_range(.05,.98)
				var c=a.lerp(b,dist)
				var axis=(b-a).normalized().rotated((1. if q%2 else -1.)*r.randf_range(.39,1.04))
				var d=c+axis*r.randf_range(12.,23.)
				if broad:
					var wing=axis.orthogonal()*r.randf_range(3.,7.)
					for i in range(-4,5):
						var m=c.lerp(d,.57)+wing*i*.25
						stroke(img,c,m,3)
						stroke(img,m,d,3)
				else:
					stroke(img,c,d,2)
					stroke(img,c.lerp(d,.45),d+axis.orthogonal()*4.,1)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func bough(k,start,tip,wing,outward,color):
	var i=k.v.size()
	# Opaque vertex alpha tags bark, half-alpha tags the leaf mask.
	var dark=Color(color.darkened(.34),.5)
	var light=Color(color,.5)
	var n=(Vector3.UP*.87+outward*.58).normalized()
	k.put(start-wing,n,dark)
	k.put(start+wing,n,dark)
	k.put(tip+wing*.95,(n+wing.normalized()*.22).normalized(),light)
	k.put(tip-wing*.95,(n-wing.normalized()*.22).normalized(),light)
	k.ids.append_array(PackedInt32Array([i,i+1,i+2,i,i+2,i+3]))
	uv.resize(i+4)
	uv[i]=Vector2.ZERO
	uv[i+1]=Vector2.RIGHT
	uv[i+2]=Vector2.ONE
	uv[i+3]=Vector2.DOWN

func tree(kind):
	if meshes.has(kind): return meshes[kind]
	r.seed=2987+kind
	var k=Kit.new()
	uv=PackedVector2Array()
	var bark=Color("635141" if kind<4 else "806754")
	k.tube(Vector3.DOWN*.042,Vector3.UP*.069,.049,.025,bark.darkened(.14),10)
	k.tube(Vector3.UP*.068,Vector3.UP*.38,.025,.019,bark,10)
	k.tube(Vector3.UP*.379,Vector3.UP*(.98 if kind<4 else .82),.019,.003,bark,7)
	for j in 6:
		var a=j*TAU/6.+r.randf_range(-.35,.35)
		var foot=Vector3(cos(a),0.,sin(a))*r.randf_range(.057,.116)
		k.tube(Vector3.UP*.051+foot*.14,foot-Vector3.UP*.019,.017,.004,bark,5)
		# Snapped lower branches leave the trunk clear around player height.
		var stub=Vector3.UP*r.randf_range(.144,.31)
		k.tube(stub,stub+foot*.68+Vector3.UP*.015,.005,.001,bark,4)
	if kind<4: fir(k,kind)
	else: deciduous(k,kind,bark)
	uv.resize(k.v.size())
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=k.v
	arrays[Mesh.ARRAY_NORMAL]=k.n
	arrays[Mesh.ARRAY_COLOR]=k.c
	arrays[Mesh.ARRAY_INDEX]=k.ids
	arrays[Mesh.ARRAY_TEX_UV]=uv
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	mesh.surface_set_material(0,materials[0 if kind<4 else 1])
	meshes[kind]=mesh
	return mesh

func fir(k,kind):
	var needle=Color(["39523a","475e3f","334c43","536247"][kind])
	var bottom=[.28,.35,.20,.39][kind]
	var spread=[.223,.256,.198,.242][kind]
	for level in 12:
		var t=level/12.
		var y=lerpf(bottom,.99,t)
		var count=8-level/3
		for j in count:
			var a=j*TAU/count+level*2.4+r.randf_range(-.24,.24)
			var axis=Vector3(sin(a),0.,cos(a))
			var side=axis.cross(Vector3.UP)
			var length=spread*(1.-t*.88)*r.randf_range(.77,1.21)
			var base=Vector3.UP*(y+r.randf_range(-.014,.014))
			var drop=lerpf(-.39,.29,t)+r.randf_range(-.17,.12)
			var end=base+(axis+Vector3.UP*drop)*length
			var tint=needle.lerp(Color("95a568"),t*.31).darkened(r.randf()*.17)
			var width=length*.44+.018
			for sign_ in [-1,1]:
				var wing=(side*.87+Vector3.UP*sign_*.49)*width
				bough(k,base,end,wing,axis,tint)
			if level<7:
				var split=end+axis*length*.12-Vector3.UP*length*.25
				bough(k,base.lerp(end,.38),split,side*width*.63,axis,tint.darkened(.09))
	for j in 4:
		var a=j*PI*.25
		bough(k,Vector3.UP*.858,Vector3.UP*1.033,Vector3(sin(a),0.,cos(a))*.051,Vector3.UP,needle.lightened(.105))

func deciduous(k,kind,bark):
	var tint=Color(["a96734","c1984a","738149"][kind-4])
	for j in 14:
		var t=j/14.
		var a=j*2.4
		var axis=Vector3(cos(a),0.,sin(a))
		var side=axis.cross(Vector3.UP)
		var base=Vector3.UP*(.263+.47*t)
		var reach=axis*r.randf_range(.167,.247)*(1.-t*.67)
		var elbow=base+reach*.56+Vector3.UP*r.randf_range(.102,.18)
		k.tube(base,elbow,.012,.006,bark,5)
		for fork in [-1,0,1]:
			var end=elbow+reach*.44+side*(fork*.078)+Vector3.UP*r.randf_range(.065,.153)
			k.tube(elbow,end,.006,.001,bark,4)
			var color=tint.darkened(r.randf_range(.03,.24)).lightened(t*.093)
			for u in 4:
				var dir=axis.rotated(Vector3.UP,(u-1.5)*.89)
				var tip=end+dir*.112+Vector3.UP*r.randf_range(.023,.146)
				var wing=dir.cross(Vector3.UP).rotated(dir,u*1.14)*.097
				bough(k,elbow.lerp(end,.58),tip,wing,dir,color)

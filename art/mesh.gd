# A small flat-shaded mesh builder. Only parts with independent animation
# receive their own MeshInstance3D. Local geometry is in metres.
extends RefCounted

var v=PackedVector3Array()
var n=PackedVector3Array()
var c=PackedColorArray()
var ids=PackedInt32Array()
var pivot=Transform3D.IDENTITY
static var palette:ShaderMaterial
static var library={}

func color(col):
	return col if col is Color else Color(col)

func put(p,normal,tint):
	v.append(pivot*p)
	n.append(pivot.basis*normal)
	c.append(tint)

func face(a,b,d,e,normal,tint):
	var i=v.size()
	put(a,normal,tint)
	put(b,normal,tint)
	put(d,normal,tint)
	put(e,normal,tint)
	if (b-a).cross(d-a).dot(normal)<0:
		ids.append_array(PackedInt32Array([i,i+1,i+2,i,i+2,i+3]))
	else:
		ids.append_array(PackedInt32Array([i,i+2,i+1,i,i+3,i+2]))

func tri(a,b,d,outer,tint):
	var normal=(d-a).cross(b-a).normalized()
	if normal.is_zero_approx(): return
	var i=v.size()
	if normal.dot(outer)<0:
		normal=-normal
		ids.append_array(PackedInt32Array([i,i+2,i+1]))
	else:
		ids.append_array(PackedInt32Array([i,i+1,i+2]))
	put(a,normal,tint)
	put(b,normal,tint)
	put(d,normal,tint)

func box(p,size,col,bevel=0.0,rot=Vector3.ZERO):
	var tint=color(col)
	var r=Basis.from_euler(rot)
	var s=size*.5
	var f=minf(bevel,minf(s.x,minf(s.y,s.z))*.88)
	var inner=s-Vector3.ONE*f
	for j in 3:
		var a=r[j]
		var b=r[(j+1)%3]
		var d=r[(j+2)%3]
		var u=b*inner[(j+1)%3]
		var w=d*inner[(j+2)%3]
		for side in [-1,1]:
			var m=p+a*side*s[j]
			face(m+u+w,m-u+w,m-u-w,m+u-w,a*side,tint)
			if f>0:
				for other in [-1,1]:
					var q=m+u*other
					var end=q+(b*other-a*side)*f
					face(q-w,q+w,end+w,end-w,(a*side+b*other)*.70710678,tint)
					for t in 4: n[n.size()-4+t]=pivot.basis*(a*side if t<2 else b*other)
	if f>0:
		for x in [-1,1]:
			for y in [-1,1]:
				for z in [-1,1]:
					var normal=r*Vector3(x,y,z)
					var q=p+r*(Vector3(x,y,z)*inner)
					tri(q+r.x*x*f,q+r.y*y*f,q+r.z*z*f,normal,tint)
					for t in 3: n[n.size()-3+t]=pivot.basis*(r[t]*[x,y,z][t])

# Capped taper between any two points.
func tube(a,b,r1,r2,col,sides=8):
	var axis=(b-a).normalized()
	var x=axis.cross(Vector3.UP if abs(axis.y)<.97 else Vector3.RIGHT).normalized()
	var z=axis.cross(x)
	var tint=color(col)
	var slope=axis*((r1-r2)/maxf(.00001,a.distance_to(b)))
	var prev=x
	for j in range(1,sides+1):
		var angle=j*TAU/sides
		var dir=x*cos(angle)+z*sin(angle)
		var p=a+prev*r1
		var q=a+dir*r1
		var u=b+dir*r2
		var w=b+prev*r2
		if r1>0: tri(a,p,q,-axis,tint)
		if r2>0: tri(b,u,w,axis,tint)
		if r2==0:
			tri(p,q,b,dir+prev,tint)
		else:
			face(p,q,u,w,(q-p).cross(w-p).normalized(),tint)
			var na=pivot.basis*(prev+slope).normalized()
			var nb=pivot.basis*(dir+slope).normalized()
			n[-4]=na
			n[-3]=nb
			n[-2]=nb
			n[-1]=na
		prev=dir

func bar(a,b,r,col,sides=7):
	tube(a,b,r,r,col,sides)

func blob(p,s,col,seed_id=0,segments=7):
	var tint=color(col)
	var rings=[]
	for k in 2:
		var ring=[]
		for j in segments:
			var ang=(float(j)+k*.43)*TAU/segments+seed_id
			var h=sin(j*23.7+k*3.81+seed_id*4.81)
			var radius=.78+.16*cos(ang*4.7+seed_id)
			ring.append(p+s*Vector3(cos(ang)*radius,k*.74-.37+.22*h,sin(ang)*radius))
		rings.append(ring)
	for j in segments:
		var a=rings[0][j-1]
		var b=rings[0][j]
		var d=rings[1][j-1]
		var e=rings[1][j]
		tri(a,b,p-s*Vector3(.1,.93,.1),Vector3.DOWN,tint.darkened(.23))
		tri(a,b,d,a-p,tint.darkened(.11))
		tri(b,e,d,e-p,tint)
		tri(e,d,p+s*Vector3(.12,.94,.04),Vector3.UP,tint.lightened(.04))

# Cross sections from bottom to top: height, half width, depth radius, Z offset.
func loft(origin,rows,col,count=16):
	var start=v.size()
	for i in rows.size():
		var row=rows[i]
		var lo=rows[maxi(i-1,0)]
		var hi=rows[mini(i+1,rows.size()-1)]
		for j in count:
			var x=cos(j*TAU/count)
			var z=sin(j*TAU/count)
			var tangent=Vector3(-z*row[1],0,x*row[2])
			var vertical=Vector3(x*(hi[1]-lo[1]),hi[0]-lo[0],hi[3]-lo[3]+z*(hi[2]-lo[2]))
			put(origin+Vector3(x*row[1],row[0],z*row[2]+row[3]),vertical.cross(tangent).normalized(),color(col))
			if i>0:
				var a=start+(i-1)*count+j
				var b=start+(i-1)*count+(j+1)%count
				ids.append_array(PackedInt32Array([a,b,a+count,b,b+count,a+count]))
	for i in [0,rows.size()-1]:
		var row=rows[i]
		var h=start+i*count
		for j in range(1,count-1):
			ids.append_array(PackedInt32Array([h,h+j+1,h+j] if i==0 else [h,h+j,h+j+1]))

func oval(p,s,col,count=12):
	var rows=[]
	for i in 9:
		var a=(i-4)*.39
		rows.append([sin(a)*s.y,cos(a)*s.x,cos(a)*s.z,0.])
	loft(p,rows,col,count)

func bake(material=null):
	var buf=[]
	buf.resize(Mesh.ARRAY_MAX)
	buf[Mesh.ARRAY_VERTEX]=v
	buf[Mesh.ARRAY_NORMAL]=n
	buf[Mesh.ARRAY_COLOR]=c
	buf[Mesh.ARRAY_INDEX]=ids
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,buf)
	if not palette:
		palette=ShaderMaterial.new()
		palette.shader=preload("res://art/pigment.gdshader")
	mesh.surface_set_material(0,material if material else palette)
	return mesh

static func node(parent,pos=Vector3.ZERO):
	var obj=Node3D.new()
	parent.add_child(obj)
	obj.position=pos
	return obj

static func show_mesh(parent,mesh,pos=Vector3.ZERO):
	var m=MeshInstance3D.new()
	parent.add_child(m)
	m.mesh=mesh
	m.position=pos
	return m

func attach(parent,pos=Vector3.ZERO,key="",mat=null):
	var mesh=bake(mat)
	if key!="": library[key]=mesh
	return show_mesh(parent,mesh,pos)

static func instance(parent,key,pos=Vector3.ZERO):
	return show_mesh(parent,library[key],pos)

static func glow(col):
	var key="lit_"+col
	if not library.has(key):
		var m=StandardMaterial3D.new()
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color=Color(col)
		library[key]=m
	return library[key]

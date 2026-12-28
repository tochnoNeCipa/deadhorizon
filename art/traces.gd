# Transient tracks live in two bounded buffers. Boot prints survive a passing
# car, and old positions are never connected across a tow or a respawn.
extends RefCounted
var surface=ShaderMaterial.new()
var wheels
var boots
var wheel_id=0
var boot_id=0
var previous=[]
var age=0.
var enabled=false
const WHEEL_COUNT=320
const BOOT_COUNT=240

func setup(g):
	surface.shader=preload("res://art/traces.gdshader")
	surface.set_shader_parameter("noise_tex",g.noise_map)
	wheels=batch(g,WHEEL_COUNT)
	boots=batch(g,BOOT_COUNT)

func batch(g,count):
	var node=MultiMeshInstance3D.new()
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	var plane=PlaneMesh.new()
	plane.size=Vector2.ONE
	plane.material=surface
	mm.mesh=plane
	mm.instance_count=count
	mm.visible_instance_count=0
	node.custom_aabb=AABB(Vector3(-520,-2,-520),Vector3(1040,84,1040))
	node.multimesh=mm
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
	g.add_child(node)
	return mm

func stamp(g,mm,index,p,along,width,strength,kind):
	var lateral=Vector3.UP.cross(along).normalized()*width
	lateral.y=g.land.height(p+lateral*.5)-g.land.height(p-lateral*.5)
	var up=along.cross(lateral).normalized()
	var tr=Transform3D(Basis(lateral,up,along),p+Vector3.UP*.013)
	mm.set_instance_transform(index,tr)
	mm.set_instance_custom_data(index,Color(age,strength,kind,1.))
	if index>=mm.visible_instance_count: mm.visible_instance_count=index+1

func tick(g,d):
	age+=d*(1.+g.wetness*1.6)
	if g.quality==0:
		if enabled:
			wheels.visible_instance_count=0
			boots.visible_instance_count=0
			wheel_id=0
			boot_id=0
			previous.clear()
			enabled=false
		return
	enabled=true
	surface.set_shader_parameter("age",age)
	if not g.driving:
		previous.clear()
		step(g,g.hero,false)
		return
	for i in 2:
		var p=g.land.snap(g.rover.to_global(g.rover.axle[i+2].position))
		if previous.size()<=i:
			previous.append(p)
			continue
		var a=previous[i]
		var span=a.distance_to(p)
		if span<.29: continue
		previous[i]=p
		if span>1.25 or minf(p.y,a.y)<-.44: continue
		var soil=smoothstep(2.86,4.3,g.Roads.contact_distance(p))
		var slide=maxf(smoothstep(.094,.5,absf(g.slip)),1. if g.handbrake else 0.)
		var pressure=maxf(soil*(.32+.49*g.saturation),slide*.71)
		if pressure<.06: continue
		var mid=a.lerp(p,.5)
		if absf(mid.y-g.land.height(mid))>.025: continue
		stamp(g,wheels,wheel_id,mid,(p-a)*(1.+.023/span),.29,pressure,0.)
		wheel_id=(wheel_id+1)%WHEEL_COUNT

func step(g,body,infected):
	if not enabled or g.saturation<.2 or not body.is_on_floor(): return
	var p=body.position
	if infected and p.distance_squared_to(g.hero.position)>625.: return
	var big=body==g.boss
	var delta=p-body.get_meta("last_boot",p)
	delta.y=0.
	if delta.length_squared()<(.89 if big else .29):
		if not body.has_meta("last_boot"): body.set_meta("last_boot",p)
		return
	body.set_meta("last_boot",p)
	if delta.length_squared()>4. or p.y<-.4 or absf(p.y-g.land.height(p))>.035: return
	if g.Roads.distance(p)<3.36 or (absf(p.x)<96. and absf(p.z+160.)<64.): return
	var side=-body.get_meta("foot_side",1.)
	body.set_meta("foot_side",side)
	var size_=1.62 if big else 1.
	var back=-delta.normalized()
	p=g.land.snap(p+Vector3.UP.cross(back)*(.107*side*size_))
	var along=back.rotated(Vector3.UP,side*.093)*(.35*size_)
	along.y=g.land.height(p+along*.5)-g.land.height(p-along*.5)
	stamp(g,boots,boot_id,p,along,.16*size_,.73*g.saturation,1. if infected else .5)
	boot_id=(boot_id+1)%BOOT_COUNT

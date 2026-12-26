extends Node3D
const Kit=preload("res://art/mesh.gd")
var flock=[]
var wings=[]
var leaf
var leaves
var motes

func _ready():
	var wing=Kit.new()
	wing.tri(Vector3.ZERO,Vector3(.53,.03,-.24),Vector3(.48,0,.115),Vector3.DOWN,Color("162736"))
	wing.tri(Vector3(.48,0,.115),Vector3(.53,.03,-.24),Vector3(1.13,-.18,.179),Vector3.DOWN,Color("1f2b38"))
	var surface=wing.bake(Kit.glow("273443"))
	var rng=RandomNumberGenerator.new()
	rng.seed=7817
	for i in 11:
		var bird=Kit.node(self,Vector3(i*2.36-12,rng.randf_range(-2.,2.),absf(i-5)*2.26+rng.randf_range(-1,1)))
		bird.scale=Vector3.ONE*rng.randf_range(.43,.72)
		var left=Kit.show_mesh(bird,surface)
		var right=Kit.show_mesh(bird,surface)
		right.rotation.y=PI
		left.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		right.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		flock.append(bird)
		wings.append([left,right])
	leaf=Kit.new()
	leaf.tri(Vector3(-.018,0,0),Vector3(.018,0,0),Vector3(0,.08,0),Vector3.BACK,Color("dd9144"))
	leaf.tri(Vector3(-.018,0,0),Vector3(.018,0,0),Vector3(0,-.05,.034),Vector3.FORWARD,Color("e5af4d"))
	leaves=field(leaf.bake(),4.2,62,Vector3(.8,-.47,.26),1.7)
	var speck=Kit.new()
	speck.blob(Vector3.ZERO,Vector3.ONE*.028,"ffeeab",4,4)
	motes=field(speck.bake(Kit.glow("ffdf82")),3.3,80,Vector3(.34,.72,.31),.53)

func field(mesh,lifespan,amount,dir,v):
	var ps=CPUParticles3D.new()
	ps.mesh=mesh
	ps.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	ps.emission_box_extents=Vector3(13,3,13)
	ps.gravity=Vector3.ZERO
	ps.amount=amount
	ps.lifetime=lifespan
	ps.direction=dir
	ps.initial_velocity_min=v*.72
	ps.initial_velocity_max=v
	ps.angular_velocity_min=55
	ps.angular_velocity_max=155
	ps.spread=21
	ps.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ps.emitting=false
	return ps

func follow(parent):
	parent.add_child(leaves)
	parent.add_child(motes)
	leaves.position.y=3.2
	motes.position.y=1.8

func tick(p,t,night,wet,rich):
	position=Vector3(p.x+39*sin(t*.12-.06),p.y+14+2*sin(t*.54),p.z-41+6*cos(t*.12))
	rotation.y=-1.2+.17*sin(t*.29)
	visible=not night and not wet
	for i in flock.size():
		var phase=t*5.7+i*2.046
		var flap=.16+.49*sin(phase)*smoothstep(-.55,.4,cos(.61*t+i*.22))
		flock[i].rotation.x=cos(phase)*.081
		wings[i][0].rotation.z=flap
		wings[i][1].rotation.z=flap
	leaves.emitting=rich and not wet and not night
	motes.emitting=rich and not wet and night

extends Node3D
const Kit=preload("res://art/mesh.gd")
var live=[]
var idle=[]
var chip
var spark
var shell
var fleck

func _ready():
	var k=Kit.new()
	k.blob(Vector3.ZERO,Vector3.ONE,"c29763",4,5)
	chip=k.bake()
	var j=Kit.new()
	j.bar(Vector3.DOWN*.028,Vector3.UP*.028,.011,"efb14e")
	j.bar(Vector3.UP*.022,Vector3.UP*.026,.012,"512d1b")
	shell=j.bake()
	var m=Kit.new()
	m.tube(Vector3.ZERO,Vector3.UP,.14,0.,"ffdb69",5)
	spark=m.bake(Kit.glow("ffcc61"))
	fleck=m.bake(Kit.glow("ff7e31"))

func bit(mesh,p,velocity,size,spin,life):
	if live.size()>90: return
	var obj
	if idle.is_empty():
		obj=Kit.show_mesh(self,mesh)
		obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	else:
		obj=idle.pop_back()
		obj.mesh=mesh
		obj.show()
	obj.position=p
	obj.rotation=Vector3(randf(),randf(),randf())*PI
	obj.scale=Vector3.ONE*size
	obj.reset_physics_interpolation()
	live.append([obj,velocity,spin,life,size])

func impact(pos,normal,actor):
	for j in (8 if actor else 5):
		var v=normal*randf_range(1.,2.5)+Vector3(randf_range(-1.6,1.6),randf_range(-1.,2.),randf_range(-1.6,1.6))
		bit((fleck if actor else spark) if j%2 else chip,pos+normal*.022,v,.107 if j%2 else .04,Vector3(8,17,-6),randf_range(.11,.31))

func eject(cam):
	bit(shell,cam.global_position+cam.global_basis*Vector3(.245,-.155,-.52),cam.global_basis*Vector3(randf_range(1.2,2.3),1.3,-.11),1.0,Vector3(28,-13,24),.85)

func tick(d):
	for i in range(live.size()-1,-1,-1):
		var b=live[i]
		var obj=b[0]
		b[3]-=d
		if b[3]<=0.:
			obj.hide()
			idle.append(obj)
			live.remove_at(i)
			continue
		b[1].y-=d*10.
		obj.position+=b[1]*d
		var floor_y=get_parent().land.height(obj.position)+.022
		if obj.position.y<floor_y:
			obj.position.y=floor_y
			b[1].y=absf(b[1].y)*.32
			b[1]*=.82
		obj.rotation+=b[2]*d
		obj.scale=Vector3.ONE*b[4]*minf(1.,b[3]*10.)

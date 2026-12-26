# A single ground-aligned warning mesh per boss. Refresh only when a strike
# starts, including an in-progress wind-up restored from a save.
extends MeshInstance3D
const Kit=preload("res://art/mesh.gd")
var last_action=0
var dye=StandardMaterial3D.new()

func _ready():
	top_level=true
	global_transform=Transform3D.IDENTITY
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dye.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	dye.cull_mode=BaseMaterial3D.CULL_DISABLED
	hide()

func strip(form,ground,a,b,width):
	var across=(b-a).cross(Vector3.UP).normalized()*width*.5
	var rise=Vector3.UP*.075
	form.face(ground.snap(a+across)+rise,ground.snap(a-across)+rise,
		ground.snap(b-across)+rise,ground.snap(b+across)+rise,Vector3.UP,Color.WHITE)

func prepare(ground,p,action,aim,reach,lane):
	var form=Kit.new()
	if lane>0.:
		var right=aim.cross(Vector3.UP)
		for side in [-1.,1.]:
			var edge=p+right*lane*side
			for j in 17:
				strip(form,ground,edge+aim*j,edge+aim*(j+.76),.115)
			for j in 5:
				var tip=p+aim*(j*3.+2.5)
				strip(form,ground,tip-aim*.78+right*side*.79,tip,.147)
	else:
		for j in 40:
			var a=Vector3.FORWARD.rotated(Vector3.UP,j*TAU/40.)
			var b=Vector3.FORWARD.rotated(Vector3.UP,(j+.81)*TAU/40.)
			strip(form,ground,p+a*reach,p+b*reach,.15)
			if j%4==0: strip(form,ground,p+a*(reach-.6),p+a*reach,.135)
	mesh=form.bake(dye)
	last_action=action
	show()

func progress(t,wave):
	var base=Color("66cdff") if wave else Color("ffba43")
	dye.albedo_color=base.lerp(Color("ff4d33"),smoothstep(.55,.97,t))

func clear():
	if last_action:
		hide()
		last_action=0

extends Node3D
const Kit=preload("res://art/mesh.gd")
const BLACK="181a1b"
const DARK="303436"
const STEEL="52606b"
const METAL="a2a29ed1"
const RED="92382aeb"
const FIRE="ae4830eb"
const BONE="ffe6aa"
const GLASS="253f4ab8"
var chassis
var axle=[]
var steering
var screen
var wiper
var lamp
var roll=0.0
var last_speed=0.0
var suspension=0.0
var steer=0.0
var shadow
var brake
var city_glass
var speed_needle
var f_needle

func _ready():
	chassis=Kit.node(self)
	var k=Kit.new()
	# Floor pan and enamel bodywork
	k.box(Vector3(0,.47,0),Vector3(1.78,.31,4.12),BLACK,.056)
	k.box(Vector3(0,.822,0),Vector3(1.96,.69,4.06),RED,.082)
	k.box(Vector3(0,1.113,-1.45),Vector3(1.88,.148,1.14),FIRE,.042)
	k.box(Vector3(0,1.21,-1.35),Vector3(1.03,.055,.75),RED,.026)
	k.box(Vector3(0,1.88,.535),Vector3(1.87,.087,2.88),BLACK,.04)
	k.box(Vector3(0,1.945,.535),Vector3(1.86,.128,2.868),BONE,.06)
	for i in 5:
		k.box(Vector3((i-2)*.275,2.013,.515),Vector3(.076,.018,2.53),BONE,.009)
	for j in 6:
		k.box(Vector3(0,1.237,-1.16-j*.052),Vector3(.69,.015,.026),DARK,.005)
	# Rear hatch, mirrors, gaskets and bumpers
	k.box(Vector3(0,1.535,1.844),Vector3(1.85,.822,.27),RED,.063)
	k.box(Vector3(0,1.531,1.989),Vector3(1.62,.61,.061),BLACK,.021)
	k.box(Vector3(0,1.535,2.023),Vector3(1.5,.49,.021),GLASS,.009)
	k.box(Vector3(0,.85,2.023),Vector3(1.54,.68,.09),FIRE,.035)
	k.box(Vector3(-.56,.88,2.077),Vector3(.32,.058,.06),BLACK,.014)
	k.box(Vector3(-.48,.668,2.08),Vector3(.44,.144,.032),BONE)
	for j in 6:
		k.box(Vector3(-.644+j*.06,.668,2.099),Vector3(.036,.065+(j%2)*.026,.01),DARK)
	k.box(Vector3(0,.83,-2.043),Vector3(1.94,.435,.11),BLACK,.04)
	for j in 8:
		k.box(Vector3(-.443+j*.127,.835,-2.115),Vector3(.042,.32,.068),METAL,.009)
	k.box(Vector3(0,1.135,0),Vector3(1.94,.066,3.81),FIRE)
	for s in [-1,1]:
		k.box(Vector3(s*.63,1.19,-1.45),Vector3(.133,.009,1.043),BONE)
		k.box(Vector3(s*.75,1.19,-1.45),Vector3(.041,.009,1.043),BLACK)
		for j in 3:
			k.box(Vector3(s*.986,.749,-.51+j*.153),Vector3(.014,.205,.097),BONE if j==0 else FIRE,0,Vector3(.39,0,0))
		k.box(Vector3(0,.442,s*2.05),Vector3(2.04,.22,.21),DARK,.043)
		k.box(Vector3(0,.43,s*2.16),Vector3(1.23,.123,.056),STEEL,.02)
		k.box(Vector3(s*.943,1.52,.477),Vector3(.052,.77,.12),DARK)
		k.box(Vector3(s*.96,.9,.25),Vector3(.064,.068,3.14),BONE)
		k.box(Vector3(s*.963,.555,0),Vector3(.112,.176,2.32),BLACK)
		k.box(Vector3(s*.976,1.01,.21),Vector3(.07,.062,.25),DARK,.016)
		k.box(Vector3(s*.954,.838,.47),Vector3(.068,.626,.021),"753326")
		k.bar(Vector3(s*.985,.342,-.75),Vector3(s*.985,.342,.75),.064,STEEL)
		k.box(Vector3(s*.903,1.46,-.86),Vector3(.083,1.05,.097),DARK,.016,Vector3(.317,0,0))
		k.box(Vector3(s*.89,1.51,1.56),Vector3(.142,.89,.29),RED)
		k.box(Vector3(s*.933,1.14,.344),Vector3(.08,.085,2.58),BLACK)
		k.box(Vector3(s*.92,1.79,.387),Vector3(.117,.13,2.58),RED)
		k.bar(Vector3(s*.87,1.28,-.77),Vector3(s*1.16,1.39,-.83),.038,BLACK)
		k.box(Vector3(s*1.139,1.41,-.79),Vector3(.224,.246,.115),DARK,.03)
		k.box(Vector3(s*1.139,1.41,-.72),Vector3(.18,.201,.035),METAL)
		k.box(Vector3(s*.859,.826,2.047),Vector3(.209,.448,.127),RUBBER,.026)
		k.box(Vector3(s*.859,.941,2.119),Vector3(.161,.131,.045),BRASS)
		k.box(Vector3(s*.859,.681,2.119),Vector3(.161,.062,.045),BONE)
		k.bar(Vector3(s*.721,.832,-1.99),Vector3(s*.721,.832,-2.155),.179,STEEL,12)
		for z in [-1.315,1.315]:
			for j in 14:
				var a=(j-6.5)*.195
				k.box(Vector3(s*.944,.37+.54*cos(a),z+.54*sin(a)),Vector3(.302,.113,.132),DARK,.012,Vector3(a,0,0))
				if j%2: k.bar(Vector3(s*1.09,.37+.54*cos(a),z+.54*sin(a)),Vector3(s*1.104,.37+.54*cos(a),z+.54*sin(a)),.012,METAL,6)
		for door in [-.69,.55,1.43]:
			k.box(Vector3(s*.982,.866,door),Vector3(.009,.511,.012),BLACK)
		for door in [.36,1.24]:
			k.box(Vector3(s*.991,1.037,door),Vector3(.048,.036,.197),METAL,.014)
		k.bar(Vector3(s*.651,1.239,-.956),Vector3(s*.042,1.245,-.986),.012,BLACK)
		k.bar(Vector3(s*.706,1.98,-.745),Vector3(s*.706,1.98,1.54),.047,BLACK)
		k.bar(Vector3(s*.706,2.135,-.745),Vector3(s*.706,2.135,1.54),.032,DARK)
		for z in [-.704,0.1,1.49]: k.bar(Vector3(s*.706,1.98,z),Vector3(s*.706,2.135,z),.033,DARK)
	for j in 7: k.bar(Vector3(-.71,2.03,-.71+j*.364),Vector3(.71,2.03,-.71+j*.364),.037,BLACK)
	k.pivot=Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3(-.23,2.26,.81))
	k.loft(Vector3.ZERO,[[-.606,.2,.12,0],[-.57,.335,.183,0],[-.49,.391,.212,0],[-.36,.399,.211,0],[-.31,.377,.19,0],[-.21,.389,.219,0],[.112,.393,.222,0],[.322,.377,.19,0],[.4,.387,.209,0],[.54,.366,.193,0],[.62,.284,.139,0]],"626348",24)
	k.pivot=Transform3D.IDENTITY
	for z in [.50,1.132]:
		for seg in 16:
			var a=TAU*seg/16
			var b=TAU*(seg+1)/16
			k.bar(Vector3(-.23+.39*cos(a),2.26+.204*sin(a),z),Vector3(-.23+.39*cos(b),2.26+.204*sin(b),z),.019,BLACK)
		k.box(Vector3(-.23,2.46,z),Vector3(.12,.037,.078),METAL,.012)
	k.box(Vector3(.41,2.24,.46),Vector3(.42,.41,.77),RED,.051)
	for x in [.32,.41,.50]:
		k.bar(Vector3(x,2.45,.312),Vector3(x,2.523,.37),.02,DARK)
		k.bar(Vector3(x,2.523,.37),Vector3(x,2.523,.67),.02,DARK)
		k.bar(Vector3(x,2.523,.67),Vector3(x,2.44,.728),.02,DARK)
	k.bar(Vector3(.41,2.429,.19),Vector3(.41,2.492,.19),.068,STEEL,16)
	for s in [-1,1]:
		k.bar(Vector3(.622,2.24+.134*s,.155),Vector3(.622,2.24-.134*s,.765),.019,FIRE)
	k.bar(Vector3(.816,1.68,1.63),Vector3(.99,2.919,1.96),.014,BLACK)
	for x in [-.56,-.21,.21,.56]:
		k.bar(Vector3(x,2.097,-.788),Vector3(x,2.097,-.894),.119,DARK,10)
		k.bar(Vector3(x,2.097,-.89),Vector3(x,2.097,-.91),.094,BONE,10)
	k.attach(chassis)
	var glass=Kit.new()
	glass.box(Vector3(0,1.512,-.854),Vector3(1.76,.793,.037),GLASS,0,Vector3(.32,0,0))
	for side in [-1,1]: glass.box(Vector3(.896*side,1.46,.39),Vector3(.042,.6,2.31),GLASS)
	city_glass=glass.attach(chassis)
	var light=Kit.new()
	var red=Kit.new()
	for s in [-1,1]:
		light.bar(Vector3(s*.721,.832,-2.14),Vector3(s*.721,.832,-2.169),.133,BONE,12)
		red.box(Vector3(s*.859,.805,2.138),Vector3(.163,.124,.031),"ff5c35")
	light.attach(chassis,Vector3.ZERO,"",Kit.glow("ffe8b0"))
	brake=red.attach(chassis,Vector3.ZERO,"",Kit.glow("ff572a"))
	var rim=Kit.new()
	rim.pivot=Transform3D(Basis(Vector3.BACK,-PI*.5),Vector3.ZERO)
	rim.loft(Vector3.ZERO,[[-.17,.218,.218,0],[-.18,.302,.302,0],[-.164,.378,.378,0],[-.135,.415,.415,0],[-.09,.426,.426,0],[.09,.426,.426,0],[.135,.415,.415,0],[.164,.378,.378,0],[.18,.302,.302,0],[.17,.218,.218,0]],BLACK,40)
	rim.pivot=Transform3D.IDENTITY
	rim.bar(Vector3.LEFT*.183,Vector3.RIGHT*.183,.238,METAL,36)
	rim.bar(Vector3.LEFT*.185,Vector3.RIGHT*.185,.211,DARK,36)
	rim.bar(Vector3.LEFT*.198,Vector3.RIGHT*.198,.085,STEEL,24)
	for s in [-1,1]:
		for j in 36:
			var a=TAU*(j+.25*s)/36
			rim.box(Vector3(s*.072,.425*cos(a),.425*sin(a)),Vector3(.137,.027,.05),"262725",0,Vector3(a,.24*s,0))
		for j in 8:
			var a=TAU*j/8
			rim.box(Vector3(.188*s,.142*cos(a),.142*sin(a)),Vector3(.022,.152,.049),METAL,.008,Vector3(a,0,0))
			rim.bar(Vector3(.197*s,.062*cos(a),.062*sin(a)),Vector3(.212*s,.062*cos(a),.062*sin(a)),.012,BONE,6)
	var tire=rim.bake()
	for z in [-1.315,1.315]:
		for x in [-.922,.922]:
			var knuckle=Kit.node(self,Vector3(x,.432,z))
			Kit.show_mesh(knuckle,tire)
			axle.append(knuckle)
	var spare=Kit.show_mesh(chassis,tire,Vector3(.21,1.069,2.207))
	spare.rotation.y=PI/2
	lamp=SpotLight3D.new()
	chassis.add_child(lamp)
	lamp.position=Vector3(0,.96,-2.25)
	lamp.rotation.x=-.084
	lamp.spot_angle=38
	lamp.spot_range=36
	lamp.light_color=Color("ffdfaf")
	lamp.light_energy=8
	lamp.visible=false
	cockpit()

const RUBBER="131d27"
const BRASS="ff962f"
func cockpit():
	screen=Kit.node(chassis)
	var k=Kit.new()
	k.box(Vector3(0,1.067,-.706),Vector3(1.89,.325,.46),DARK,.05)
	k.box(Vector3(0,1.168,-.31),Vector3(1.8,.055,.31),BLACK,.022)
	k.box(Vector3(0,1.166,-.616),Vector3(1.71,.176,.261),BLACK,.041)
	k.box(Vector3(0,1.222,-.573),Vector3(.602,.17,.245),STEEL,.05)
	k.box(Vector3(.229,1.79,-.671),Vector3(.324,.11,.045),BLACK,.016)
	k.box(Vector3(.229,1.79,-.643),Vector3(.302,.088,.018),STEEL)
	k.bar(Vector3(.229,1.82,-.71),Vector3(.229,1.95,-.76),.015,DARK)
	for s in [-1,1]:
		k.bar(Vector3(.183*s,1.265,-.503),Vector3(.183*s,1.265,-.429),.082,DARK,16)
		k.bar(Vector3(.183*s,1.265,-.429),Vector3(.183*s,1.265,-.42),.073,BLACK,16)
		for j in 13:
			var a=-2.2+j*.365
			k.box(Vector3(s*.183+.058*sin(a),1.265+.058*cos(a),-.413),Vector3(.004,.015,.005),BONE,0,Vector3(0,0,-a))
	k.attach(screen)
	steering=Kit.node(screen,Vector3(0,1.065,-.347))
	var wheel=Kit.new()
	for j in 20:
		var a=TAU*j/20
		var b=TAU*(j+1)/20
		wheel.bar(Vector3(.194*cos(a),.194*sin(a),0),Vector3(.194*cos(b),.194*sin(b),0),.021,BRASS if j in [4,5] else DARK,7)
	wheel.box(Vector3.ZERO,Vector3(.378,.042,.029),BLACK,.013)
	wheel.bar(Vector3.FORWARD*.023,Vector3.BACK*.032,.069,BLACK)
	wheel.attach(steering)
	steering.rotation.x=-.48
	var sweep=Kit.new()
	sweep.bar(Vector3.ZERO,Vector3.UP*.505,.009,BLACK)
	sweep.box(Vector3(0,.548,0),Vector3(.028,.361,.021),DARK)
	wiper=sweep.attach(screen,Vector3(-.221,1.189,-.915))
	var needle=Kit.new()
	needle.box(Vector3(0,.025,0),Vector3(.006,.056,.005),BRASS)
	speed_needle=needle.attach(screen,Vector3(-.183,1.265,-.403),"",Kit.glow("ffa043"))
	f_needle=needle.attach(screen,Vector3(.183,1.265,-.403),"",Kit.glow("ffa043"))
	screen.visible=false

func update(g,d):
	camera_motion(g,d)
	var onboard=g.driving
	var speed=g.speed if onboard else 0.0
	screen.visible=onboard and not chase
	city_glass.visible=not onboard or chase
	lamp.visible=onboard and (cos(g.clock*.024)<.32 or g.light.visible)
	roll=fmod(roll-speed*d/.433,TAU)
	steer=lerpf(steer,(g.down(KEY_A)-g.down(KEY_D))*.45 if onboard else 0.,d*8)
	brake.visible=onboard and (g.handbrake or g.down(KEY_SPACE)>0 or absf(speed)<absf(last_speed)-.1)
	for i in 4:
		if i<2: axle[i].rotation.y=steer
		axle[i].get_child(0).rotation.x=roll
	suspension=lerpf(suspension,clampf(speed-last_speed,-.3,.3)*.06,d*6)
	last_speed=speed
	chassis.rotation=Vector3(suspension,0,steer*speed*.004-g.slip*.06)
	chassis.position.y=sin(g.clock*16.)*minf(.012,absf(speed)*.00063)
	steering.rotation.z=steer*2.1
	speed_needle.rotation.z=2.14-absf(speed)*.16
	f_needle.rotation.z=2.14-g.fuel*.043
	wiper.rotation.z=-1.53 if g.wetness<.65 else -.41+sin(g.clock*5.)*1.15

var chase=false
var boom
var tail_view
var spray=[]
func camera_setup(env):
	boom=SpringArm3D.new()
	add_child(boom)
	boom.position=Vector3.UP*1.77
	boom.rotation.x=-.245
	boom.margin=.18
	boom.spring_length=6.3
	boom.add_excluded_object(get_parent().get_rid())
	tail_view=Camera3D.new()
	boom.add_child(tail_view)
	tail_view.environment=env
	tail_view.fov=68
	tail_view.near=.12
	boom.set_process_internal(false)
	boom.set_physics_process_internal(false)
	for side in [-1,1]:
		var dust=CPUParticles3D.new()
		add_child(dust)
		dust.position=Vector3(side*.88,.105,1.6)
		dust.amount=24
		dust.lifetime=.48
		dust.direction=Vector3(.17*side,.21,1.)
		dust.gravity=Vector3.DOWN
		dust.initial_velocity_min=1.7
		dust.initial_velocity_max=3.9
		dust.spread=16
		dust.scale_amount_min=.45
		dust.scale_amount_max=1.42
		dust.mesh=QuadMesh.new()
		dust.mesh.size=Vector2.ONE*.61
		var m=StandardMaterial3D.new()
		var alpha=GradientTexture2D.new()
		alpha.fill=GradientTexture2D.FILL_RADIAL
		alpha.fill_from=Vector2(.5,.5)
		alpha.fill_to=Vector2(.5,1.)
		alpha.gradient=Gradient.new()
		alpha.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,0)])
		m.albedo_texture=alpha
		m.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m.blend_mode=BaseMaterial3D.BLEND_MODE_MIX
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.vertex_color_use_as_albedo=true
		dust.mesh.material=m
		var ramp=Gradient.new()
		ramp.colors=PackedColorArray([Color(1,1,1,.22),Color(1,1,1,0)])
		dust.color_ramp=ramp
		dust.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		dust.emitting=false
		spray.append(dust)

func camera_toggle(on,g):
	chase=on
	boom.set_physics_process_internal(on)
	if on:
		tail_view.position.z=boom.spring_length
		tail_view.make_current()
		tail_view.reset_physics_interpolation()
	else: g.cam.make_current()

func camera_motion(g,d):
	if chase:
		var target=Vector3(-.239-absf(g.speed)*.001,-steer*.37,0.)
		boom.rotation=boom.rotation.lerp(target,clampf(d*4.4,0,1))
		tail_view.fov=move_toward(tail_view.fov,68.+minf(absf(g.speed)*.36,10.)+(4. if g.garage.boosting else 0.),d*25.)
	for ps in spray:
		ps.emitting=chase and absf(g.speed)>6 and g.quality>0
		ps.mesh.material.albedo_color=Color("acd5e1") if g.wetness>.54 or g.car.position.y<-.48 else Color("c7ac82")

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
var wipers=[]
var sweep_time=0.
var drive_time=0.
var glass_drops
var lamps=[]
var reverse
var taillights
var headglass
var backup
var rear_view
var back_cam=false
var on_board=false
var torch_power=0.
var display
var indicators=[]
var tuning=[]
var wheel_angle=[0.,0.,0.,0.]
var springs=Vector3.ZERO
var spring_speed=Vector3.ZERO
var wheel_fx=preload("res://art/wheel_fx.gd").new()
var body_mesh
var paint
var dirt_load=.08
var shafts=[]
var scatter=ShaderMaterial.new()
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
	# Ladder frame, rear recovery clevises, mudguards and lamp cages.
	for side in [-1,1]:
		var x=.556*side
		k.box(Vector3(x,.29,0),Vector3(.086,.089,3.71),DARK,.01)
		for z in [-.819,1.818]:
			k.box(Vector3(side*.94,.286,z),Vector3(.35,.37,.044),BLACK,.009,Vector3(-.134,0,0))
			k.box(Vector3(side*.94,.21,z+.036),Vector3(.264,.017,.012),STEEL)
		for dir in [-1,1]:
			k.bar(Vector3(x+.061*dir,.395,2.164),Vector3(x+.061*dir,.275,2.23),.018,METAL)
		k.bar(Vector3(x-.061,.275,2.23),Vector3(x+.061,.275,2.23),.018,METAL)
		for j in 4:
			k.bar(Vector3(side*.751,.636+.119*j,2.169),Vector3(side*.958,.636+.119*j,2.169),.007,STEEL,6)
		k.bar(Vector3(side*.958,.626,2.164),Vector3(side*.958,1.004,2.164),.013,DARK)
	for j in 5:
		k.box(Vector3(0,1.343+.091*j,2.036),Vector3(1.45,.004,.004),"3c3735")
	k.bar(Vector3(-.33,1.251,2.06),Vector3(-.509,1.52,2.071),.014,DARK)
	k.bar(Vector3(-.729,1.55,2.068),Vector3(-.212,1.48,2.068),.012,BLACK)
	body_mesh=k.attach(chassis)
	var glass=Kit.new()
	glass.box(Vector3(0,1.512,-.854),Vector3(1.76,.793,.037),GLASS,0,Vector3(.32,0,0))
	for side in [-1,1]: glass.box(Vector3(.896*side,1.46,.39),Vector3(.042,.6,2.31),GLASS)
	city_glass=glass.attach(chassis)
	var light=Kit.new()
	var red=Kit.new()
	var white=Kit.new()
	var tail=Kit.new()
	for s in [-1,1]:
		light.bar(Vector3(s*.721,.832,-2.14),Vector3(s*.721,.832,-2.169),.133,BONE,12)
		red.box(Vector3(s*.859,.805,2.138),Vector3(.163,.124,.031),"ff5c35")
		white.box(Vector3(s*.859,.681,2.15),Vector3(.158,.064,.027),BONE)
		tail.box(Vector3(s*.859,.943,2.146),Vector3(.157,.092,.026),RED)
	red.box(Vector3(0,1.856,2.029),Vector3(.64,.042,.019),RED)
	headglass=light.attach(chassis,Vector3.ZERO,"",Kit.glow("9b9281"))
	taillights=tail.attach(chassis,Vector3.ZERO,"",Kit.glow("a3180d"))
	taillights.hide()
	reverse=white.attach(chassis,Vector3.ZERO,"",Kit.glow("f5ffff"))
	reverse.hide()
	brake=red.attach(chassis,Vector3.ZERO,"",Kit.glow("ff572a"))
	brake.hide()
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
	for z in [-1.315,1.315]:
		var differential=Kit.new()
		differential.bar(Vector3(-.87,.384,z),Vector3(.87,.384,z),.07,STEEL,12)
		differential.oval(Vector3(0,.384,z),Vector3(.214,.166,.195),DARK)
		differential.attach(self)
	for i in 2:
		var lamp=SpotLight3D.new()
		add_child(lamp)
		lamp.position=Vector3(0,.87,-2.23)
		lamp.light_color=Color("ffe1b2")
		lamp.spot_angle_attenuation=1.5
		lamp.spot_attenuation=.87
		lamp.shadow_enabled=false
		lamp.hide()
		lamps.append(lamp)
	backup=SpotLight3D.new()
	add_child(backup)
	backup.position=Vector3(0,.81,2.49)
	backup.rotation=Vector3(-.19,PI,0)
	backup.spot_angle=49.
	backup.spot_range=13.
	backup.light_color=Color("dae9ff")
	backup.light_energy=3.8
	backup.hide()
	accessories()
	cockpit()

const RUBBER="131d27"
const BRASS="ff962f"
# The visual upgrades track the number of serviced stations, independent of order.
func accessories():
	var snorkel=Kit.new()
	snorkel.bar(Vector3(.94,1.019,-1.16),Vector3(.94,1.96,-.83),.063,DARK)
	snorkel.box(Vector3(.946,1.99,-.89),Vector3(.158,.133,.218),BLACK,.023)
	for j in 4:
		snorkel.box(Vector3(.94,1.95+.025*j,-1.004),Vector3(.131,.009,.012),METAL)
	tuning.append(snorkel.attach(chassis))
	var bumper=Kit.new()
	for s in [-1,1]:
		bumper.bar(Vector3(s*.485,.39,-2.22),Vector3(s*.485,1.062,-2.245),.062,DARK)
		bumper.bar(Vector3(s*.485,1.062,-2.245),Vector3(s*.942,.597,-2.224),.039,STEEL)
	for y in [.535,1.062]:
		bumper.bar(Vector3(-.485,y,-2.245),Vector3(.485,y,-2.245),.055,STEEL)
	tuning.append(bumper.attach(chassis))
	var pipes=Kit.new()
	for s in [-1,1]:
		pipes.bar(Vector3(s*.781,.34,1.87),Vector3(s*.781,.335,2.22),.119,METAL,16)
		pipes.bar(Vector3(s*.781,.335,2.21),Vector3(s*.781,.335,2.23),.096,BLACK,16)
	tuning.append(pipes.attach(chassis))
	for item in tuning: item.hide()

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
	var lcd=Kit.new()
	lcd.box(Vector3(0,1.266,-.429),Vector3(.183,.106,.023),BLACK,.006)
	lcd.attach(screen)
	display=Label3D.new()
	screen.add_child(display)
	display.font_size=42
	display.pixel_size=.00092
	display.position=Vector3(0,1.28,-.407)
	display.outline_size=0
	display.modulate=Color("b6f3dd")
	display.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var dot=Kit.new()
	dot.box(Vector3.ZERO,Vector3(.031,.008,.006),BONE)
	for i in 3:
		indicators.append(dot.attach(screen,Vector3((i-1)*.048,1.241,-.41),"",Kit.glow(["61ceff","ff5936","69ffab"][i])))
	var sweep=Kit.new()
	sweep.bar(Vector3.ZERO,Vector3.UP*.505,.009,BLACK)
	sweep.box(Vector3(0,.445,0),Vector3(.024,.47,.018),DARK)
	for x in [-.54,.21]:
		var pivot=Kit.node(screen,Vector3(x,1.161,-.969))
		pivot.rotation.x=.32
		var blade=sweep.attach(pivot,Vector3(0,0,-.044))
		blade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wipers.append(blade)
	glass_drops=MeshInstance3D.new()
	glass_drops.mesh=QuadMesh.new()
	glass_drops.mesh.size=Vector2(1.76,.793)
	glass_drops.material_override=ShaderMaterial.new()
	glass_drops.material_override.shader=preload("res://art/windscreen.gdshader")
	glass_drops.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glass_drops.position=Vector3(0,1.512,-.854)
	glass_drops.rotation.x=.32
	screen.add_child(glass_drops)
	var needle=Kit.new()
	needle.box(Vector3(0,.025,0),Vector3(.006,.056,.005),BRASS)
	speed_needle=needle.attach(screen,Vector3(-.183,1.265,-.403),"",Kit.glow("ffa043"))
	f_needle=needle.attach(screen,Vector3(.183,1.265,-.403),"",Kit.glow("ffa043"))
	screen.visible=false

func illumination(g,speed):
	# The same F switch commands high beams while driving. Suppress the
	# hand light inside the cabin so the dashboard never washes out.
	if on_board!=g.driving:
		on_board=g.driving
		if on_board:
			torch_power=g.light.light_energy
			g.light.light_energy=0.
		else:
			g.light.light_energy=torch_power
			g.cam.rotation.y=0.
			g.cam.rotation.z=0.
	var high=on_board and g.light.visible
	var lit=on_board and (high or cos(g.clock*.024)<.32 or g.wetness>.58)
	var braking=on_board and (g.handbrake or g.down(KEY_SPACE)>0. or speed*g.down(KEY_S)>0. or speed*g.down(KEY_W)<0. or absf(speed)<absf(last_speed)-.1)
	headglass.material_override=Kit.glow("fff4d6" if lit else "9b9281")
	taillights.visible=lit or braking
	brake.visible=braking
	reverse.visible=on_board and speed<-.18
	backup.visible=reverse.visible
	var beams=lit and g.quality>0 and not back_cam
	if beams:
		scatter.set_shader_parameter("haze",(.013+.026*g.wetness)*(1.23 if high else 1.))
	for i in 2:
		var beam=lamps[i]
		shafts[i].visible=beams
		var dual=g.quality>0
		beam.visible=lit and (dual or i==0)
		if not beam.visible: continue
		var side=float(i*2-1) if dual else 0.
		beam.position.x=.721*side
		beam.rotation=Vector3(-.046 if high else -.095,steer*.35-side*.076,0.)
		beam.spot_range=61. if high else 36.
		beam.spot_angle=(26. if high else 34.)+(0. if dual else 5.)
		beam.light_energy=(6.1 if high else 4.)*(1. if dual else 1.87)

func instruments(g,d,speed):
	var wet=smoothstep(.52,.82,g.wetness)
	drive_time+=d
	if wet>.05 or sweep_time>.0:
		sweep_time+=d*lerpf(3.1,6.6,wet)
		if sweep_time>=TAU: sweep_time=0.
	var sweep=-.44-1.035*cos(sweep_time)
	for wiper in wipers: wiper.rotation.z=sweep
	glass_drops.visible=wet>.0 and g.quality>0
	if glass_drops.visible:
		glass_drops.material_override.set_shader_parameter("blade",sweep)
		glass_drops.material_override.set_shader_parameter("drive_time",drive_time)
		glass_drops.material_override.set_shader_parameter("moisture",wet)
	steering.rotation.z=steer*2.1
	speed_needle.rotation.z=lerpf(speed_needle.rotation.z,2.14-absf(speed)*.122,clampf(d*14.,0.,1.))
	f_needle.rotation.z=2.14-g.fuel*.043
	var label="%s  %03d"%["R" if speed<-.18 else ("D" if speed>.18 else "N"),roundi(absf(speed)*3.6)]
	if label!=display.text: display.text=label
	indicators[0].visible=g.light.visible
	indicators[1].visible=g.fuel<15.
	indicators[2].visible=g.garage.boosting

func update(g,d):
	var speed=g.speed if g.driving else 0.0
	steer=lerpf(steer,(g.down(KEY_A)-g.down(KEY_D))*.45 if g.driving else 0.,1.-exp(-10.*d))
	illumination(g,speed)
	for i in tuning.size(): tuning[i].visible=i<g.garage.found.size()
	ride_motion(g,d,speed)
	update_finish(g)
	last_speed=speed
	camera_motion(g,d)
	screen.visible=g.driving and not chase and not back_cam
	city_glass.visible=not screen.visible
	if screen.visible: instruments(g,d,speed)

var chase=false
var boom
var tail_view

# Weighted body displacement, pitch and roll over four separate contacts.
# Suspension travel is cosmetic. The gameplay collider follows the road plane.
func ride_motion(g,d,speed):
	var goal=Vector3.ZERO
	var loose_sum=0.
	var water_sum=0.
	var braking=g.handbrake and g.driving
	var transfer=clampf((speed-last_speed)/maxf(.001,d),-38.,38.) if g.driving else 0.
	var frame=global_transform
	for i in 4:
		var hub=axle[i]
		var at=hub.position
		var side=signf(at.x)
		var wheel=frame*Vector3(at.x,0.,at.z)
		var surface=g.land.height(wheel)
		var loose=smoothstep(2.92,4.5,g.Roads.contact_distance(wheel))
		var depth=clampf(-.48-surface,0.,.94)
		loose_sum+=loose
		water_sum+=depth
		# World-anchored corrugations reach the rear axle after the front.
		var tread=sin(3.2*wheel.x+4.1*wheel.z)*sin(1.57*wheel.z-2.17*wheel.x)
		var travel=(surface-wheel.y)/maxf(.65,frame.basis.y.y)+tread*(.004+loose*.03)
		travel=clampf(travel,-.117,.089)
		hub.position.y=.432+travel
		goal+=Vector3(travel,-signf(at.z)*travel/1.315,side*travel/.922)*.25
		var turn_factor=1.+.35*side*tan(steer)
		if i<2: hub.rotation.y=atan(tan(steer)/turn_factor)
		if not braking or i<2:
			wheel_angle[i]=fmod(wheel_angle[i]-speed*turn_factor*d/.433,TAU)
		hub.get_child(0).rotation.x=wheel_angle[i]
		wheel_fx.contact(i,g,hub.position,loose,depth)
	goal.y+=clampf(transfer*.0019,-.059,.042)
	goal.z-=clampf(steer*absf(speed)*.005-g.slip*.035,-.067,.067)
	# Implicit damped spring remains stable on long physics steps.
	spring_speed=(spring_speed+(goal-springs)*d*202.)/(1.+d*18.+d*d*202.)
	springs+=spring_speed*d
	suspension=clampf(springs.y,-.066,.052)
	chassis.rotation=Vector3(suspension,0,clampf(springs.z,-.074,.074))
	chassis.position.y=springs.x
	var mud_rate=loose_sum*.25*absf(speed)*(.0015+.004*g.saturation)
	var wash_rate=g.wetness*.015+water_sum*.15
	dirt_load=clampf(dirt_load+d*(mud_rate-wash_rate),0.,1.)

func update_finish(g):
	# Copy weather and lighting uniforms, keep this vehicle's dirt local.
	if not paint:
		paint=Kit.palette.duplicate()
		body_mesh.material_override=paint
	for key in [&"rain",&"evening",&"detail",&"bounce"]:
		paint.set_shader_parameter(key,Kit.palette.get_shader_parameter(key))
	paint.set_shader_parameter("grime",dirt_load if g.quality>0 else 0.)


func camera_setup(env):
	rear_view=Camera3D.new()
	add_child(rear_view)
	rear_view.environment=env
	rear_view.position=Vector3(0,1.83,2.18)
	rear_view.rotation=Vector3(-.248,PI,0.)
	rear_view.fov=81.
	rear_view.near=.055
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
	# This path only runs for the playable vehicle, never the cinematic prop.
	wheel_fx.setup(self)
	scatter.shader=preload("res://art/headlamp.gdshader")
	var cone=Kit.new()
	cone.tube(Vector3.ZERO,Vector3.FORWARD*17.,.16,4.075,Color.WHITE,20)
	var volume=cone.bake(scatter)
	for lamp in lamps:
		var shaft=Kit.show_mesh(lamp,volume)
		shaft.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		shaft.hide()
		shafts.append(shaft)

func camera_toggle(on,g):
	chase=on
	back_cam=false
	boom.set_physics_process_internal(on)
	if on:
		tail_view.position.z=boom.spring_length
		tail_view.make_current()
		tail_view.reset_physics_interpolation()
	else: g.cam.make_current()

func camera_motion(g,d):
	var reduced=g.gun.reduced
	if chase:
		var slip=clampf(g.slip,-.53,.53)
		var glance=0. if reduced else steer*clampf(g.speed*.09,-1.,1.)*.275
		var target=Vector3(-.271-absf(g.speed)*.0008,glance+slip*.44,-rotation.z*.76)
		boom.rotation=boom.rotation.lerp(target,1.-exp(-5.4*d))
		boom.spring_length=move_toward(boom.spring_length,6.6+minf(absf(g.speed)*.038,1.26),d*2.)
		var broaden=0. if reduced else minf(absf(g.speed)*.3,9.)+(3. if g.garage.boosting else 0.)
		tail_view.fov=move_toward(tail_view.fov,68.+broaden,d*25.)
	elif g.driving:
		var reversing=g.speed<(-.15 if back_cam else -.92)
		if reversing and not rear_view.current:
			rear_view.make_current()
			rear_view.reset_physics_interpolation()
		elif not reversing and back_cam:
			g.cam.make_current()
		back_cam=reversing
		var turn=0. if reduced else steer*clampf(g.speed*.09,-1.,1.)
		var tilt=0. if reduced else rotation.z*.54+chassis.rotation.z*.44
		g.cam.rotation.z=lerpf(g.cam.rotation.z,tilt,1.-exp(-7.*d))
		g.cam.rotation.y=lerpf(g.cam.rotation.y,turn*.31,1.-exp(-7.*d))
		g.cam.rotation.x=rotation.x-.121+(0. if reduced else suspension*.52)
		rear_view.rotation.y=PI+turn*.24

extends Node3D

const Kit=preload("res://art/mesh.gd")
const CONSOLE=Vector3(0,0,5)
const CORE=Vector3(0,0,-5)
const IRON="38464ae0"
const SLATE="394748"
const BLACK="192328"
const IVORY="c8c5ad"
const SIGNAL="cb5423eb"
const YELLOW="e9ae3b"
const CYAN="77fff1"
const RED="ff4d28"
const MINT="6cf9bc"

var dish=Node3D.new()
var tape=Node3D.new()
var panels=[]
var indicators=[]
var blinkers=[]
var screens=[]
var unlocked=false
var elapsed=0.
var opening=0.

func setup(g):
	var shell=Kit.new()
	var lights=Kit.new()
	var doors=Kit.new()
	archive(g,shell,lights)
	entry(g,shell,lights,doors)
	yard(g,shell,lights)
	receiver(shell)
	shell.attach(self)
	var lum=lights.attach(self,Vector3.ZERO,"",Kit.glow("ffe4a3"))
	lum.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var door_mesh=doors.bake()
	for side in [-1,1]:
		var body=AnimatableBody3D.new()
		body.sync_to_physics=false
		body.collision_mask=0
		body.add_to_group("cover")
		add_child(body)
		var shape=CollisionShape3D.new()
		shape.shape=BoxShape3D.new()
		shape.shape.size=Vector3(.96,2.77,.24)
		body.add_child(shape)
		Kit.show_mesh(body,door_mesh)
		panels.append(body)
	set_doors(0.)
	reset_physics_interpolation()

func solid(g,k,p,sz,color):
	k.box(p,sz,color)
	g.collider(self,p,sz)

func archive(g,k,lights):
	# Inner face of the back wall is over four metres behind the tape.
	solid(g,k,Vector3(0,2,-10),Vector3(11.35,4,.34),SLATE)
	solid(g,k,Vector3(0,4,-5),Vector3(11.8,.36,10.8),IRON)
	solid(g,k,Vector3(0,3.37,0),Vector3(2.02,1.24,.32),SLATE)
	k.box(Vector3(0,.002,-5),Vector3(10.66,.024,9.84),"474c48")
	for s in [-1,1]:
		solid(g,k,Vector3(5.5*s,2,-5),Vector3(.34,4,10),SLATE)
		solid(g,k,Vector3(3.23*s,2,0),Vector3(4.54,4,.34),IRON)
		k.box(Vector3(s*3.27,1.17,.19),Vector3(4.46,.33,.05),SIGNAL)
		k.box(Vector3(s*5.68,1.17,-5),Vector3(.06,.33,10),SIGNAL)
		k.box(Vector3(s*1.09,1.4,.18),Vector3(.22,2.8,.4),BLACK)
		for j in 5:
			k.box(Vector3(s*(1.42+j*.94),2.01,.21),Vector3(.074,3.84,.105),"647475")
			k.box(Vector3(s*5.695,2.,-1.-j*2.),Vector3(.15,3.93,.1),"647475")
		# Banks of analogue receivers, punched strips and reel cabinets.
		solid(g,k,Vector3(s*4.84,1.32,-5.9),Vector3(.99,2.64,6.4),BLACK)
		for j in 5:
			var z=-8.4+1.25*j
			var x=4.32*s
			k.box(Vector3(x,1.31,z),Vector3(.09,2.41,1.18),SLATE)
			for row in 5:
				var h=.44+row*.404
				k.box(Vector3(x-.06*s,h,z),Vector3(.065,.34,1.06),IRON if row%2 else BLACK)
				k.box(Vector3(x-.106*s,h,z+.22),Vector3(.045,.077,.39),IVORY)
				if (j+row)%3==0: lights.box(Vector3(x-.106*s,h,z-.33),Vector3(.045,.054,.115),IVORY)
			for reel in [-1,1]:
				var p=Vector3(x,2.27,z+.265*reel)
				k.bar(p,p-Vector3.RIGHT*.112*s,.182,IVORY,12)
				k.bar(p,p-Vector3.RIGHT*.135*s,.062,BLACK)
		k.box(Vector3(s*1.27,.019,-4.8),Vector3(.08,.007,8.85),YELLOW)
		for i in 3:
			k.box(Vector3(s*2.26,3.73,-2.15-i*2.85),Vector3(1.53,.16,.39),BLACK)
			lights.box(Vector3(s*2.26,3.638,-2.15-i*2.85),Vector3(1.35,.034,.23),IVORY)
	# The recording can be removed without erasing the playback deck.
	solid(g,k,Vector3(0,.54,-6.36),Vector3(2.15,1.08,1.),IRON)
	k.box(Vector3(0,1.09,-6.36),Vector3(2.21,.097,1.09),BLACK,.029)
	for i in 9: k.box(Vector3(i*.194-.78,.71,-5.827),Vector3(.107,.28,.085),SIGNAL if i==2 else BLACK)
	add_child(tape)
	tape.position=Vector3(0,1.16,-6.36)
	var cartridge=Kit.new()
	cartridge.box(Vector3.UP*.255,Vector3(.89,.49,.24),"361f1a",.04)
	cartridge.box(Vector3(0,.26,.127),Vector3(.8,.39,.028),YELLOW,.009)
	for s in [-1,1]:
		cartridge.bar(Vector3(.19*s,.265,.13),Vector3(.19*s,.265,.16),.134,BLACK,16)
		cartridge.bar(Vector3(.19*s,.265,.14),Vector3(.19*s,.265,.166),.058,IVORY)
	cartridge.attach(tape)
	g.neon(tape,"archive_tape",Vector3(0,.035,.15),Vector3(.76,.039,.03),CYAN)
	k.box(Vector3(0,2.04,-9.79),Vector3(7.62,2.52,.11),"223033")
	g.sign_text(self,Vector3(0,2.76,-9.698),"98,4  МГц     /     НЕ ОТКЛЮЧАТЬ",.31,"e4d6ad")
	g.sign_text(self,Vector3(-1.66,1.89,-9.69),"ГОВОРИ. МЫ СЛЫШИМ.",.225,"fe8963")
	g.sign_text(self,Vector3(-1.72,1.4,-9.69),"ПОВТОРЯЙ КАЖДЫЙ ЧАС",.19,"dad3b0")
	for i in 26:
		var p=Vector3(.21+i*.123,1.62,-9.711)
		var amplitude=.055+.47*absf(sin(i*6.91)*cos(i*.39))
		k.box(p,Vector3(.057,amplitude*2.,.029),IVORY if i%5 else YELLOW)
	g.lamp(self,Vector3(0,2.82,-5.91),"8ed7e7",1.88,7.2)

func entry(g,k,lights,doors):
	k.box(Vector3(0,3.49,.26),Vector3(8.1,1.05,.265),BLACK,.043)
	g.sign_text(self,Vector3(0,3.51,.415),"РАДИООБСЕРВАТОРИЯ",.465,"fcecc2")
	g.sign_text(self,Vector3(-3.25,2.35,.328),"АРХИВ",.27,"f7d795")
	g.sign_text(self,Vector3(3.26,2.35,.328),"98,4",.28,"f7d795")
	k.box(Vector3(0,2.835,.63),Vector3(3.44,.137,1.66),SIGNAL)
	lights.box(Vector3(0,2.746,1.2),Vector3(1.48,.043,.23),IVORY)
	g.lamp(self,Vector3(0,2.47,1.03),"ffc476",1.37,5.5)
	doors.box(Vector3.ZERO,Vector3(.96,2.75,.23),SLATE,.035)
	for s in [-1,1]:
		doors.box(Vector3(s*.402,0,0),Vector3(.065,2.68,.25),BLACK)
		for i in 6:
			doors.box(Vector3(0,-1.+.36*i,s*.115),Vector3(.71,.29,.033),IRON,.012)
		doors.box(Vector3(0,.046,s*.145),Vector3(.817,.23,.043),YELLOW)
		for i in 3:
			doors.box(Vector3(i*.234-.234,.046,s*.173),Vector3(.102,.274,.013),BLACK,0,Vector3(0,0,-.58))
		indicators.append(g.neon(self,"archive_lock",Vector3(s*1.085,1.64,.389),Vector3(.076,1.38,.043),RED))
	# Operator terminal stands beside the path leading to the sliding shutters.
	var origin=CONSOLE+Vector3(1.17,0,-.88)
	solid(g,k,origin+Vector3.UP*.75,Vector3(1.18,1.5,.88),BLACK)
	k.box(origin+Vector3.UP*.71,Vector3(1.2,1.1,.9),SIGNAL,.045)
	k.box(origin+Vector3(0,1.51,0),Vector3(1.36,.16,1.02),IRON,.026)
	k.box(origin+Vector3(0,1.92,-.24),Vector3(1.2,.73,.38),BLACK,.035)
	k.box(origin+Vector3(0,1.94,-.026),Vector3(1.02,.55,.062),"1d3939",.025)
	for j in 12:
		var x=j*.072-.396
		screens.append(g.neon(self,"archive_band",origin+Vector3(x,1.94,.014),Vector3(.042,.39,.015),MINT))
	for j in 4:
		var knob=origin+Vector3(j*.242-.36,1.56,.23)
		k.bar(knob,knob+Vector3.UP*.107,.083,IVORY if j==3 else BLACK)
	k.bar(origin+Vector3(.56,1.41,-.38),origin+Vector3(.56,2.91,-.38),.027,IVORY)
	g.neon(self,"tuning_antenna",origin+Vector3(.56,2.94,-.38),Vector3(.069,.096,.069),MINT)
	g.sign_text(self,origin+Vector3(0,.92,.47),"НАСТРОЙКА",.148,"f7dec4")

func yard(g,k,lights):
	for side in [-1,1]:
		var mast=Vector3(11.*side,0,-9.3 if side<0 else 8.55)
		solid(g,k,mast+Vector3.UP*.53,Vector3(1.82,1.06,1.82),SLATE)
		for corner in 3:
			var offset=Vector3.RIGHT.rotated(Vector3.UP,TAU*corner/3.)*.71
			var next=offset.rotated(Vector3.UP,TAU/3.)
			k.bar(mast+offset,mast+offset+Vector3.UP*12.3,.076,IVORY)
			for j in 6:
				var p=mast+Vector3.UP*(1.+1.83*j)
				k.bar(p+offset,p+next,.053,BLACK,5)
				k.bar(p+offset,p+next+Vector3.UP*1.83,.045,SIGNAL,5)
		k.box(mast+Vector3.UP*12.2,Vector3(1.55,.23,1.55),BLACK)
		k.bar(mast+Vector3.UP*12.2,mast+Vector3.UP*15.5,.08,IVORY)
		blinkers.append(g.neon(self,"station_beacon",mast+Vector3.UP*15.5,Vector3(.35,.49,.35),RED))
		for j in 3:
			var p=mast+Vector3.UP*(13.+.67*j)
			var d=Vector3(.76-.15*j,0,.29)
			k.bar(p-d,p+d,.061,SIGNAL)
		g.shadow(self,mast,2.,2.)
		# Angled approach with open centre lane and hard cover at both flanks.
		for i in 2:
			var offset=Vector3((5.+i*3.)*side,0,9.-i*5.+side)
			solid(g,k,offset+Vector3.UP*.59,Vector3(3.9,1.18,.87),"807b6d")
			k.box(offset+Vector3.UP*1.16,Vector3(3.93,.19,.91),IRON)
			for j in 6:
				k.box(offset+Vector3(j*.61-1.52,.65,.444),Vector3(.26,.49,.03),YELLOW,0,Vector3(0,0,-.66))
			for s in [-1,1]:
				lights.box(offset+Vector3(s*1.72,1.18,.474),Vector3(.21,.073,.067),IVORY)
			g.shadow(self,offset,3.2,1.24)
		for i in 4:
			k.box(Vector3(side*2.26,.014,2.47+i*2.73),Vector3(.121,.022,1.82),YELLOW)
		k.box(Vector3(side*2.17,.014,13.62),Vector3(.24,.022,1.1),IVORY,0,Vector3(0,-side*.5,0))
	g.shadow(self,Vector3(0,0,-4.88),7.,7.)

# Paraboloid oriented along local +Z. Its four feed struts converge at the focus.
func reflector_point(r,angle):
	return Vector3(r*cos(angle),r*sin(angle),r*r/17.)

func receiver(k):
	k.tube(Vector3(0,4.12,-5),Vector3(0,7.27,-5),2.66,1.73,SLATE,20)
	k.bar(Vector3(0,7.26,-5),Vector3(0,7.79,-5),2.21,SIGNAL,24)
	for side in [-1,1]:
		k.bar(Vector3(side*1.73,7.74,-5),Vector3(side*1.73,10.64,-5),.22,IRON)
		k.bar(Vector3(side*1.73,10.47,-5),Vector3(0,10.47,-5),.29,BLACK)
	add_child(dish)
	dish.position=Vector3(0,10.47,-5)
	var bowl=Kit.new()
	const SEGMENTS=32
	const RADIUS=6.4
	for i in SEGMENTS:
		var a=TAU*i/SEGMENTS
		var b=TAU*(i+1)/SEGMENTS
		for j in 6:
			var inner=.46+(RADIUS-.46)*j/6.
			var outer=.46+(RADIUS-.46)*(j+1)/6.
			var p=reflector_point(inner,a)
			var q=reflector_point(outer,a)
			var r=reflector_point(outer,b)
			var s=reflector_point(inner,b)
			var normal=(q-p).cross(s-p).normalized()
			var shade=Color(["c9c9b8","bcc2b8","d0cec1"][(i+j*2)%3])
			bowl.face(p,q,r,s,normal,shade)
			bowl.face(s,r,q,p,-normal,Color("697579"))
			if i%2==0: bowl.bar(p,q,.038,IRON,5)
			if j==5: bowl.bar(q,r,.095,SIGNAL if i%8<3 else IVORY,6)
			if j==2: bowl.bar(q,r,.044,IRON,5)
		if i%4==0:
			var rear=reflector_point(RADIUS,a)
			bowl.bar(Vector3.FORWARD*.66,rear,.071,SLATE,6)
			bowl.bar(rear*.55+Vector3.FORWARD*.297,reflector_point(RADIUS*.55,a),.065,SLATE,5)
		if i%8==4:
			bowl.bar(reflector_point(4.93,a),Vector3.BACK*4.32,.078,BLACK)
	bowl.bar(Vector3.FORWARD*.77,Vector3.BACK*.21,.59,BLACK,16)
	bowl.bar(Vector3.BACK*3.85,Vector3.BACK*4.55,.42,SIGNAL,16)
	bowl.bar(Vector3.BACK*4.54,Vector3.BACK*4.85,.26,BLACK,12)
	bowl.attach(dish)
	dish.rotation=Vector3(-.58,-.42,0)

func set_doors(fraction):
	for index in panels.size():
		panels[index].position=Vector3((-1 if index==0 else 1)*(.48+fraction*1.02),1.38,0)

func unlock():
	if unlocked: return
	unlocked=true
	for lamp in indicators: lamp.material_override=Kit.glow(MINT)
	if elapsed<=0.:
		opening=1.
		set_doors(1.)
		for panel in panels: panel.reset_physics_interpolation()

func collect():
	tape.hide()

func tick(d):
	elapsed+=d
	if unlocked and opening<1.:
		opening=minf(1.,opening+d)
		set_doors(smoothstep(0.,1.,opening))
	var heading=.48 if unlocked else -.42+.14*sin(elapsed*.33)
	dish.rotation.y=move_toward(dish.rotation.y,heading,d*.41)
	for i in blinkers.size(): blinkers[i].visible=fmod(elapsed+i*.41,2.)<.4
	for i in screens.size():
		screens[i].scale.y=.84 if unlocked else .24+.66*absf(sin(elapsed*4.5+i*.69))
	if tape.visible: tape.position.y=1.16+.016*sin(elapsed*2.)

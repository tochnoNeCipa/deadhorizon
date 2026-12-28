extends Node3D

const K = preload("res://art/mesh.gd")
const IRON = "716d60d1"
const DARK = "1e2727"
const BOARD = "45403a"
const PAPER = "d7bf91"
var rx_light
var second_hand
var dust
var pennants = []

func build():
	var m = K.new()
	m.box(Vector3(0,-.05,0),Vector3(5.,.1,5.),BOARD)
	m.box(Vector3(0,2.537,-.24),Vector3(4.4,.074,3.91),"34352d")
	# Two open side windows frame the tents, pines and guy lines beyond.
	for s in [-1,1]:
		for h in [.35,1.06,2.18]:
			m.box(Vector3(2.03*s,h,-.02),Vector3(.09,.097,3.62),BOARD,.018)
		for z in [-1.61,-.834,.07,1.72]:
			m.box(Vector3(2.03*s,1.25,z),Vector3(.084,2.5,.093),"4c4135",.008)
		for j in 8:
			m.box(Vector3(2.02*s,j*.136+.067,-.02),Vector3(.076,.132,3.62),BOARD)
		for i in 18:
			var p = Vector3(s*(5.+fposmod(i*9.35,13.)),-1.,i-10.)
			var h = 3.+sin(i)*1.5
			m.bar(p,p+Vector3.UP*h,.12,"403428")
			for j in 3:
				m.tube(p+Vector3.UP*(1.+j*.88),p+Vector3.UP*(h+j*.75),1.37-j*.29,.04,"293f37",10)
		m.box(Vector3(4.1*s,.576,.05),Vector3(2.2,1.13,3.1),"4f573f")
		for end in [-1,1]:
			m.box(Vector3(4.1*s+end*.55,1.33,.05),Vector3(1.39,.048,3.26),"646246",0.,Vector3(0,0,-end*.41))
	for i in 24:
		var x = (i-11.5)*.18
		m.box(Vector3(x,1.25,-1.72),Vector3(.176,2.5,.077),["2a3633","31403b","334337"][i%3])
		for y in [.84,2.14]:
			m.bar(Vector3(x,y,-1.68),Vector3(x,y,-1.669),.01,IRON)
	for y in [.276,.759,2.192,2.39]:
		m.box(Vector3(0,y,-1.65),Vector3(4.26,.091,.091),BOARD)
	# Shelved archives. Numbers, tabs and dog-eared corners break the grid.
	for k in 4:
		var y = .62+k*.4
		m.box(Vector3(1.247,y,-1.423),Vector3(1.366,.043,.448),BOARD,.007)
		for j in 13:
			var x = .684+.092*j
			var h = .275+.051*cos(j+k*9.)
			m.box(Vector3(x,y+h*.5+.027,-1.474),Vector3(.088,h,.36),["633a31","686745","273c39","374346"][posmod(j+3*k,4)],.006)
			m.box(Vector3(x,y+h-.042,-1.289),Vector3(.05,.08,.011),PAPER)
			m.bar(Vector3(x,y+.085,-1.291),Vector3(x,y+.085,-1.276),.016,IRON,12)
	for x in [.584,1.906]:
		m.box(Vector3(x,1.067,-1.37),Vector3(.044,2.135,.383),DARK)
	m.box(Vector3(-.91,1.46,-1.62),Vector3(1.49,1.05,.098),"614433")
	m.box(Vector3(-.91,1.46,-1.562),Vector3(1.431,.993,.025),"946645")
	for j in 7:
		var p = Vector3(-1.46+.345*(j%4),1.676-.43*floor(j/4.)+.068*sin(j*3.64),-1.54)
		var a = .151*cos(j*3.97)
		m.box(p,Vector3(.25,.3,.012),PAPER,0.,Vector3(0,0,a))
		m.box(p+Vector3(0,.025,.009),Vector3(.222,.2,.009),["434946","56534a","293d41"][j%3],0.,Vector3(0,0,a))
		for i in 4:
			m.tube(p+Vector3(-.056+.042*i,-.046,.016),p+Vector3(-.052+.04*i,.076-.013*i,.016),.05,.001,"262f2f",5)
		m.bar(p+Vector3.UP*.137,p+Vector3(0,.137,.02),.012,"9b3223",10)
	for j in 5:
		m.bar(Vector3(-1.49+.2*j,1.36+.193*sin(j),-1.49),Vector3(-1.49+.2*(j+1),1.36+.193*sin(j+1),-1.49),.004,"c3502a")
	clock_face(m)
	counter(m)
	light_strings(m)
	m.attach(self)
	omni(Vector3(-.727,1.623,.653),"ffbc75",1.17,1.67)
	omni(Vector3(.587,1.81,-.691),"66bee7",1.66,2.17)
	rx_light = omni(Vector3(.517,1.171,.69),"ffa566",.18,.6)
	var motes = K.new()
	var rng = RandomNumberGenerator.new()
	rng.seed = 816
	for i in 97:
		var p = Vector3(rng.randf_range(-1.25,1.28),rng.randf_range(1.,2.33),rng.randf_range(-1.5,.537))
		motes.oval(p,Vector3.ONE*rng.randf_range(.0006,.0023),"f4c387",5)
	dust = motes.attach(self,Vector3.ZERO,"",K.glow("e0c48e"))
	dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func counter(m):
	for j in 6:
		m.box(Vector3(0,.887,.401+j*.171),Vector3(3.414,.076,.17),["835537","81583d","805334"][j%3],.0035)
		for s in [-1,1]:
			m.bar(Vector3(s*1.572,.923,.401+j*.171),Vector3(s*1.572,.926,.401+j*.171),.01,IRON,10)
		for i in 12:
			var x = 1.54*sin(23.*i-j*8.1)
			m.box(Vector3(x,.9251,.393+j*.171+.061*cos(11.*i)),Vector3(.11+.085*sin(i),.0005,.0017),"684530")
	for s in [-1,1]:
		for z in [.415,1.102]:
			m.box(Vector3(s*1.5,.44,z),Vector3(.088,.88,.083),BOARD)
	# Counterbalanced task light, ceramic mug and a ring-stained shift ledger.
	m.bar(Vector3(-1.18,.926,.531),Vector3(-1.18,.991,.531),.127,DARK,24)
	for z in [.488,.567]:
		m.bar(Vector3(-1.18,.991,z),Vector3(-1.296,1.479,z),.018,IRON)
		m.bar(Vector3(-1.296,1.479,z),Vector3(-.818,1.883,z),.017,IRON)
		m.bar(Vector3(-1.257,1.48,z),Vector3(-.811,1.853,z),.01,IRON)
	m.bar(Vector3(-1.296,1.479,.445),Vector3(-1.296,1.479,.617),.043,DARK)
	var base = Vector3(-.787,1.872,.529)
	var low = Vector3(-.719,1.712,.538)
	m.tube(base,low,.057,.151,"435646",32)
	m.bar(low,low+Vector3(.007,-.015,.001),.152,IRON,32)
	var bulb = K.new()
	bulb.oval(low+Vector3(.012,-.029,.002),Vector3(.084,.038,.084),PAPER,20)
	bulb.attach(self,Vector3.ZERO,"",K.glow("ffe3b1"))
	var tea = Vector3(-.782,.929,.872)
	m.bar(tea,tea+Vector3.UP*.129,.071,"cdbd9b",24)
	m.bar(tea+Vector3.UP*.12,tea+Vector3.UP*.131,.073,"34474b",24)
	m.bar(tea+Vector3.UP*.13,tea+Vector3.UP*.132,.065,"412619",24)
	for j in 10:
		var a = PI*j/10.
		var b = PI*(j+1)/10.
		m.bar(tea+Vector3(-.064-.047*sin(a),.069+.045*cos(a),0),tea+Vector3(-.064-.047*sin(b),.069+.045*cos(b),0),.008,"cdbd9b")
	for j in 5:
		m.box(Vector3(.976,.942+j*.031,.753),Vector3(.246,.032,.329),BOARD,.004,Vector3(0,.22*sin(j),0))
		m.box(Vector3(.976,.941+j*.031,.753),Vector3(.245,.021,.33),PAPER,.002,Vector3(0,.22*sin(j),0))

func clock_face(m):
	var anchor = Vector3(.162,1.949,-1.55)
	m.bar(anchor,anchor+Vector3.BACK*.054,.225,DARK,48)
	anchor.z += .057
	m.bar(anchor-Vector3.BACK*.01,anchor,.209,"c2b18d",48)
	for j in 60:
		var a = j*TAU/60.
		m.box(anchor+Vector3(sin(a)*.181,cos(a)*.181,.002),Vector3(.006,.017 if j%5 else .04,.003),DARK,0.,Vector3(0,0,-a))
	m.bar(anchor,anchor+Vector3(-.091,-.041,.005),.012,DARK)
	m.bar(anchor,anchor+Vector3(.134,-.071,.005),.008,DARK)
	var hand = K.new()
	hand.bar(Vector3.DOWN*.031,Vector3.UP*.147,.004,"c22b1c")
	second_hand = hand.attach(self,anchor+Vector3.BACK*.017)

func light_strings(m):
	var lights = K.new()
	var prev = Vector3(-2.,2.309,-.91)
	for i in 21:
		var p = Vector3(-2.+i*.2,2.309-.214*sin(PI*i/20.),-.91)
		if i: m.bar(prev,p,.009,DARK)
		prev = p
		if i%2:
			m.bar(p,p+Vector3.DOWN*.061,.019,DARK)
			lights.oval(p+Vector3.DOWN*.073,Vector3(.023,.035,.023),PAPER)
		elif i<6:
			var tag = K.new()
			tag.box(Vector3.DOWN*.13,Vector3(.136,.25,.004),PAPER)
			tag.box(Vector3(0,-.111,.003),Vector3(.117,.17,.003),"324f54")
			pennants.append(tag.attach(self,p))
	lights.attach(self,Vector3.ZERO,"",K.glow("ffd084"))

func omni(p,color,power,distance):
	var bulb = OmniLight3D.new()
	add_child(bulb)
	bulb.position = p
	bulb.light_color = Color(color)
	bulb.light_energy = power
	bulb.omni_range = distance
	return bulb

func pose(t,strength):
	dust.position = Vector3(.069*sin(t*.44),.083*cos(t*.464),.05*sin(t*.271))
	rx_light.light_energy = .128+.068*strength
	second_hand.rotation.z = -TAU*floorf(t+17.)/60.
	for j in pennants.size():
		pennants[j].rotation.x = .26*sin(t*2.04+j*.63)+.11*sin(t*4.53)

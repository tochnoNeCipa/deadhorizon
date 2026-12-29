extends Node3D
const K = preload("res://art/mesh.gd")
const Actor = preload("res://cinema/mira_actor.gd")
const Room = preload("res://cinema/mira_room.gd")
const BRASS = "aa8655d1"
const IRON = "85847dd1"
const ASH = "22272a"
const PAPER = "e6cca2"
var mira = Actor.new()
var dispatch = false
var shots = []
var room = Room.new()
var key
var needle
var lamp
var bars = []
var player_hand
var cassette
var wheels = []
var play_key
var shaft

func build(_g, chapter):
	dispatch = chapter=="dispatch"
	add_child(room)
	room.build()
	add_child(mira)
	mira.build()
	transceiver()
	if dispatch:
		deck()
		shots = [
			{"dur":3.4,"a":Vector3(-.56,1.375,1.335),"b":Vector3(-.467,1.349,1.08),
				"at":Vector3(-.169,1.147,.88),"to":Vector3(-.19,1.023,.625),"fov":32.,"end_fov":28.,
				"speaker":"ВЫ","text":"«Белая чайка». Здесь координаты штольни.","events":[[1.62,"tape"]]},
			{"dur":4.3,"a":Vector3(-.192,1.414,.707),"b":Vector3(-.09,1.327,.832),
				"at":Vector3(-.19,1.026,.585),"to":Vector3(-.189,1.03,.642),"fov":31.,"end_fov":23.,
				"speaker":"ЗАПИСЬ","text":"Нас двенадцать. Все живы. Мы у старого входа.","delay":.61,"events":[[.38,"switch"],[.56,"hiss"]]},
			{"dur":3.9,"a":Vector3(.477,1.504,.707),"b":Vector3(.281,1.564,.708),
				"at":Vector3(-.05,1.596,.116),"to":Vector3(.008,1.601,.157),"fov":32.,"end_fov":29.,
				"speaker":"МИРА","text":"Двенадцать… В один борт не поместимся.","delay":.61},
			{"dur":4.4,"a":Vector3(-.487,1.174,1.23),"b":Vector3(-.573,1.503,1.366),
				"at":Vector3(.289,1.037,.467),"to":Vector3(.059,1.515,.119),"fov":33.,"aim":Vector3(.129,1.565,.191),
				"speaker":"МИРА","text":"База, нужен второй вертолёт. Передаю координаты.","events":[[.16,"switch"],[3.96,"radio"]]},
			{"dur":4.7,"a":Vector3(-.617,1.627,1.026),"b":Vector3(-.147,1.645,.815),
				"at":Vector3(.067,1.611,.127),"to":Vector3(-.024,1.616,.13),"fov":33.,"end_fov":30.,
				"speaker":"ДИСПЕТЧЕР","text":"Координаты принял. Второй борт идёт за ними.","sfx":"radio"}
		]
	else:
		field_map()
		shots = [
			{"dur":3.8,"a":Vector3(.943,1.215,1.247),"b":Vector3(.441,1.119,1.139),
				"at":Vector3(.55,1.074,.747),"to":Vector3(.529,1.066,.748),"fov":28.,"end_fov":25.,
				"speaker":"МИРА","text":"Колонна, я Кордон. Ответьте хоть кто-нибудь.","sfx":"radio","events":[[3.21,"switch"],[3.4,"hiss"]]},
			{"dur":3.6,"a":Vector3(.664,1.578,.908),"b":Vector3(.19,1.59,.855),
				"at":Vector3(.057,1.594,.118),"to":Vector3(-.014,1.608,.131),"fov":32.,"end_fov":31.,
				"speaker":"МИРА","text":"Третьи сутки слушаю этот треск.","delay":.67},
			{"dur":4.,"a":Vector3(-.69,1.493,1.848),"b":Vector3(-.41,1.425,1.503),
				"at":Vector3(.042,1.324,.279),"to":Vector3(-.084,1.319,.175),"fov":41.,
				"speaker":"МИРА","text":"Водитель успел сбросить рацию с крыши."},
			{"dur":4.1,"a":Vector3(-.51,1.591,1.094),"b":Vector3(-.21,1.486,.742),
				"at":Vector3(-.142,.935,.724),"to":Vector3(-.184,.935,.612),"fov":33.,"end_fov":26.,
				"speaker":"МИРА","text":"Поищи её в Северном квартале. На первом этаже, у лестницы.","events":[[1.06,"knock"]]},
			{"dur":4.6,"a":Vector3(-.563,1.608,1.036),"b":Vector3(-.109,1.638,.808),
				"at":Vector3(-.038,1.573,.121),"to":Vector3(.019,1.612,.126),"fov":35.,"end_fov":31.,
				"speaker":"МИРА","text":"Если услышишь их, скажи, что я всё ещё здесь.","delay":.48}
		]
	return shots

func inscription(parent,p,turn,caption,h,color=PAPER):
	var l = Label3D.new()
	parent.add_child(l)
	l.position = p
	l.rotation = turn
	l.text = caption
	l.pixel_size = h/47.
	l.font_size = 60
	l.outline_size = 0
	l.modulate = Color(color)
	l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func transceiver():
	var m = K.new()
	m.box(Vector3(.558,1.046,.574),Vector3(.423,.24,.326),"3d5149",.018)
	m.box(Vector3(.558,1.041,.736),Vector3(.411,.214,.021),ASH,.008)
	m.box(Vector3(.558,1.041,.747),Vector3(.393,.2,.005),"41494a",.002)
	for x in [.375,.742]:
		m.bar(Vector3(x,.958,.749),Vector3(x,.958,.798),.008,IRON)
		m.bar(Vector3(x,1.123,.749),Vector3(x,1.123,.798),.008,IRON)
		m.bar(Vector3(x,.958,.798),Vector3(x,1.123,.798),.008,IRON)
	for i in 12:
		m.box(Vector3(.688,.973+i*.013,.75),Vector3(.069,.006,.004),ASH)
		m.box(Vector3(.691,1.167,.467+i*.019),Vector3(.096,.002,.008),ASH)
	for x in [.387,.731]:
		for y in [.953,1.127]:
			m.bar(Vector3(x,y,.75),Vector3(x,y,.754),.004,IRON,10)
			m.box(Vector3(x,y,.754),Vector3(.006,.001,.001),ASH)
	m.box(Vector3(.523,1.087,.752),Vector3(.237,.083,.012),ASH,.005)
	var backlight = K.new()
	backlight.box(Vector3(.523,1.088,.759),Vector3(.222,.063,.002),"f8c776")
	backlight.attach(self,Vector3.ZERO,"",K.glow("f8c776"))
	for j in 53:
		var h = .007 if j%5 else .014
		m.box(Vector3(.419+j*.004,1.06+h*.5,.761),Vector3(.001,h,.001),"654434")
	inscription(self,Vector3(.521,1.094,.762),Vector3.ZERO,"94   96   98   100   102",.013,"503e31")
	m.box(Vector3(.504,1.09,.763),Vector3(.002,.06,.001),"933322")
	# Signal strength meter with an actual pivot below the dial.
	m.box(Vector3(.465,1.008,.754),Vector3(.128,.071,.01),"202324",.003)
	m.box(Vector3(.465,1.009,.76),Vector3(.116,.06,.002),"d4cbab")
	for j in 17:
		var a = (j-8)*.093
		var p = Vector3(.465,.973,.762)+Vector3(sin(a),cos(a),0)*.058
		m.box(p,Vector3(.002,.006,.001),"a63524" if j>12 else ASH,0.,Vector3(0,0,-a))
	var pointer = K.new()
	pointer.bar(Vector3.UP*.008,Vector3.UP*.061,.0012,"992710")
	needle = pointer.attach(self,Vector3(.465,.973,.765))
	for i in 2:
		var p = Vector3(.566+i*.058,1.008,.749)
		m.bar(p,p+Vector3.BACK*.008,.028,IRON,28)
		m.bar(p+Vector3.BACK*.008,p+Vector3.BACK*.033,.024,ASH,24)
		m.box(p+Vector3(-.005,.011,.034),Vector3(.003,.016,.002),PAPER,0.,Vector3(0,0,.36))
	inscription(self,Vector3(.592,.964,.751),Vector3.ZERO,"УНЧ     КАНАЛ",.009)
	for j in 10:
		var led = K.new()
		led.box(Vector3.ZERO,Vector3(.003,.004,.007),PAPER)
		bars.append(led.attach(self,Vector3(.417+j*.011,.965,.752),"",K.glow("ff644b" if j>7 else "7aefb1")))
	var bulb = K.new()
	bulb.oval(Vector3.ZERO,Vector3.ONE*.01,PAPER)
	lamp = bulb.attach(self,Vector3(.689,1.127,.756),"",K.glow("ff4b20"))
	# Spring-loaded transmit paddle within reach of her left hand.
	m.box(Vector3(.266,.947,.475),Vector3(.125,.044,.186),ASH,.008)
	m.bar(Vector3(.223,1.003,.41),Vector3(.298,1.003,.41),.014,BRASS,12)
	for x in [.235,.291]:
		m.box(Vector3(x,.978,.41),Vector3(.012,.062,.026),IRON)
	var button = K.new()
	button.box(Vector3(0,0,.038),Vector3(.026,.011,.098),BRASS,.004)
	button.bar(Vector3(0,0,.069),Vector3(0,.035,.069),.028,"912f1c",24)
	key = button.attach(self,Vector3(.263,1.003,.41))
	for j in 14:
		m.bar(Vector3(.263,.971+j*.002,.479),Vector3(.263,.973+j*.002,.479),.012 if j%2 else .008,IRON,12)
	m.attach(self)

func field_map():
	var m = K.new()
	m.box(Vector3(-.179,.928,.746),Vector3(.691,.004,.603),"dfcaa0")
	for j in 16:
		m.box(Vector3(-.494+.042*j,.9303,.74),Vector3(.001,.0004,.56),"aba580")
		if j<13: m.box(Vector3(-.179,.9304,.488+j*.042),Vector3(.655,.0004,.001),"aba580")
	for j in 22:
		var p = Vector3(.056+.027*sin(.37*j),.9308,.482+j*.025)
		m.box(p,Vector3(.011,.0006,.031),"688a87",0.,Vector3(0,.42*cos(.37*j),0))
	for x in range(-3,4):
		for z in 4:
			m.box(Vector3(-.177+x*.046,.931,.503+z*.036),Vector3(.036,.0006,.024),"746f5f")
	for j in 35:
		var a = j*TAU/35.
		m.box(Vector3(-.177+.048*sin(a),.932,.61+.038*cos(a)),Vector3(.011,.0009,.003),"b52a20",0.,Vector3(0,a,0))
	for j in 12:
		var x = -.177+.065*smoothstep(3.,7.,float(j))
		m.box(Vector3(x,.932,.665+.021*j),Vector3(.003,.001,.015),"a42e21",0.,Vector3(0,.72 if j in [4,5,6] else 0.,0))
	inscription(self,Vector3(-.173,.933,.707),Vector3(-PI*.5,0,0),"СЕВЕРНЫЙ КВАРТАЛ",.017,"493a34")
	inscription(self,Vector3(-.117,.933,.939),Vector3(-PI*.5,0,0),"КОРДОН 07",.021,"493a34")
	m.bar(Vector3(-.465,.941,.781),Vector3(-.397,.941,.95),.008,"bd5e26")
	m.tube(Vector3(-.465,.941,.781),Vector3(-.473,.941,.759),.008,.001,PAPER)
	m.attach(self)

func deck():
	var m = K.new()
	m.box(Vector3(-.19,.965,.622),Vector3(.288,.08,.344),"3a4040",.012)
	m.box(Vector3(-.19,1.005,.624),Vector3(.264,.009,.32),IRON,.004)
	m.box(Vector3(-.19,1.011,.64),Vector3(.214,.005,.151),ASH,.002)
	for j in 6:
		m.box(Vector3(-.19,1.011,.727+j*.009),Vector3(.22,.003,.004),ASH)
	for j in 5:
		if j!=2: m.box(Vector3(-.29+j*.05,1.017,.513),Vector3(.044,.019,.048),ASH,.004)
	var play = K.new()
	play.box(Vector3.ZERO,Vector3(.044,.019,.048),"bd4722",.003)
	play_key = play.attach(self,Vector3(-.19,1.017,.513))
	m.attach(self)
	cassette = K.node(self)
	var tape = K.new()
	tape.box(Vector3.ZERO,Vector3(.19,.023,.123),"351f1d",.005)
	tape.box(Vector3(0,.012,0),Vector3(.178,.002,.102),PAPER)
	tape.box(Vector3(0,.013,.033),Vector3(.178,.001,.013),"d55e22")
	inscription(cassette,Vector3(0,.014,-.036),Vector3(-PI*.5,0,0),"БЕЛАЯ ЧАЙКА",.012,"462d21")
	for s in [-1,1]:
		var p = Vector3(.043*s,.014,.001)
		tape.bar(p-Vector3.UP*.002,p,.023,ASH,24)
		var hub = K.new()
		hub.bar(Vector3.ZERO,Vector3.UP*.001,.014,IRON,18)
		for i in 3:
			hub.box(Vector3(0,.001,0),Vector3(.026,.001,.003),PAPER,0.,Vector3(0,i*PI/3.,0))
		hub.bar(Vector3.UP*.001,Vector3.UP*.002,.006,ASH,16)
		wheels.append(hub.attach(cassette,p))
	tape.attach(cassette)
	player_hand = K.show_mesh(self,preload("res://art/cast/cassette_hand.res"))
	var fabric = StandardMaterial3D.new()
	fabric.vertex_color_use_as_albedo = true
	fabric.roughness = .76
	player_hand.material_override = fabric

func pose(t,i,u):
	var line = shots[i]
	var speaking = 0.
	if line.speaker=="МИРА":
		var sec = u*line.dur
		speaking = smoothstep(0.,.18,sec-line.get("delay",.22))*(1.-smoothstep(line.dur-.58,line.dur-.32,sec))
	var concern = .64
	var relief = 0.
	var look
	var lean
	var down
	var reach
	var press
	if dispatch:
		var slide = smoothstep(.26,1.66,t)
		cassette.position = Vector3(-.19+.13*(1.-slide),1.025+.139*(1.-slide),.64+.457*(1.-slide))
		cassette.rotation = Vector3(.13,.26,-.09)*(1.-slide)
		var release = smoothstep(1.8,2.9,t)
		player_hand.position = cassette.position+Vector3(.035,.055,.14)+Vector3(.248,.095,.719)*release
		player_hand.rotation = Vector3(.091,-PI+.12,.093)
		player_hand.visible = t<2.96
		press = smoothstep(3.67,3.8,t)
		play_key.position.y = 1.017-.007*press
		for j in 2: wheels[j].rotation.y = maxf(0.,t-3.81)*(5.+j)
		reach = smoothstep(2.65,3.59,t)*(1.-smoothstep(4.1,4.92,t))
		down = smoothstep(11.63,11.77,t)*(1.-smoothstep(15.46,15.59,t))
		var listen = smoothstep(8.42,9.37,t)
		var glance = smoothstep(10.15,11.75,t)*(1.-smoothstep(16.25,18.45,t))
		look = Vector2(-.2+.204*listen+.352*glance,-.534+.518*listen-.296*glance)
		relief = smoothstep(16.94,19.09,t)
		concern = .78*(1.-relief)
		lean = .92-.54*listen+.28*glance
	else:
		down = 1.-smoothstep(3.11,3.29,t)
		var glance = smoothstep(3.9,5.01,t)
		var point = smoothstep(9.78,11.38,t)*(1.-smoothstep(15.47,16.61,t))
		look = Vector2(.397-.386*glance-.22*point,-.33+.336*glance-.57*point)
		lean = .37+.61*point
		relief = .15*smoothstep(16.,19.,t)
		reach = smoothstep(10.97,12.38,t)*(1.-smoothstep(14.47,15.43,t))
		press = smoothstep(12.27,12.45,t)*(1.-smoothstep(13.64,14.12,t))
	mira.act(t,look,.044*sin(t*1.29),speaking,concern,relief,lean)
	var right = Vector3(-.322,1.093 if dispatch else .988,.30)
	var tip = Vector3(-.222,1.083-.008*press,.341) if dispatch else Vector3(-.209,1.005-.01*press,.429)
	right = right.lerp(tip,reach)
	right.y += .061*sin(reach*PI)
	mira.reach(0,right,Vector3(.243 if dispatch else .24,.16*(1.-reach),0.))
	mira.reach(1,Vector3(.295,1.139-.057*down,.306),Vector3(.196,0.,0.))
	key.rotation.x = down*.159
	var rx = 1. if dispatch and i==4 else .13
	var strength = maxf(rx,down)*(.65+.19*sin(t*18.83)+.143*sin(t*30.64))
	needle.rotation.z = .694-1.442*strength
	lamp.visible = down>.55
	for j in bars.size(): bars[j].visible = strength*10.>j
	room.pose(t,strength)

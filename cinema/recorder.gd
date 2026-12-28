# Archive 12. Live transport -> test bench -> shift roster -> plotter -> copy.
extends Node3D
const K = preload("res://art/mesh.gd")
const DARK = "1a2024"
const BODY = "3a484a"
const ALLOY = "acb5a8d2"
const BRASS = "c99752d1"
const WHITE = "ebdfbd"
const CYAN = "64edcf"
const VERMILION = "ce4321"
const TOP = Vector3(-PI*.5,0,0)
const COURSE = [Vector3(.408,1.017,.359),Vector3(.464,1.017,.304),Vector3(.583,1.017,.304),Vector3(.654,1.017,.235),Vector3(.749,1.017,.235)]
var reels = []
var rolls = []
var heads
var needles = []
var scope = ShaderMaterial.new()
var copier
var green
var light
var carriage
var pen
var trail = []
var dot
var dust
var bands = []
var rng = RandomNumberGenerator.new()

func build(_game,_chapter):
	rng.seed=98412
	room()
	transport()
	bench()
	roster()
	plotter()
	hatch()
	return [
		{"dur":3.6,"a":Vector3(-.53,1.145,.222),"b":Vector3(-.774,1.403,.523),
			"mid":Vector3(-.448,1.241,.312),"at":Vector3(-.42,1.157,-.015),"to":Vector3(-.516,1.339,-.009),
			"fov":30.,"end_fov":33.,"speaker":"ФЕЛЬДШЕР    /    ЗАПИСЬ","text":"Мира… Ты просила оставить тебе схему.","delay":.78,
			"events":[[.45,"switch"],[.61,"tape"],[1.91,"hiss",-7.]]},
		{"dur":4.2,"a":Vector3(-.022,1.32,.368),"b":Vector3(.702,1.365,.412),
			"at":Vector3(.165,1.306,-.06),"to":Vector3(.57,1.31,-.051),"fov":31.,"end_fov":28.,
			"speaker":"ФЕЛЬДШЕР    /    ЗАПИСЬ","text":"Слушай трубу. Два коротких удара. Вот так.",
			"events":[[.09,"hiss",-6.],[2.77,"switch",-1.,.6],[3.16,"switch",-1.,.68]]},
		{"dur":3.6,"a":Vector3(-.671,1.391,.685),"b":Vector3(-.382,1.428,.474),
			"at":Vector3(-.58,1.013,.304),"to":Vector3(-.398,1.024,.278),"fov":31.,"end_fov":26.,"roll":-2.,
			"speaker":"ФЕЛЬДШЕР    /    ЗАПИСЬ","text":"Костя снова на ногах. Нас по-прежнему двенадцать.","sfx":"radio"},
		{"dur":4.1,"a":Vector3(.353,1.562,.655),"b":Vector3(.828,1.459,.367),
			"at":Vector3(.469,1.017,.304),"to":Vector3(.741,1.017,.237),"fov":32.,"end_fov":28.,
			"speaker":"ФЕЛЬДШЕР    /    ЗАПИСЬ","text":"Квадрат К-7. Старая штольня у водосброса.",
			"events":[[.14,"tape",-4.,.71],[1.91,"tape",-6.,.88],[3.31,"radio"]]},
		{"dur":3.8,"a":Vector3(.199,1.164,.598),"b":Vector3(.009,1.493,.456),
			"at":Vector3(.095,1.079,.142),"to":Vector3(.083,1.094,.332),"fov":27.,"end_fov":26.,
			"speaker":"ВЫ","text":"К-7. Нужно отнести кассету Мире.","delay":.83,
			"events":[[.11,"switch"],[.33,"tape"],[1.35,"switch",-5.]]}
	]

func label(parent,p,words,h,tint=WHITE,turn=Vector3.ZERO):
	var l=Label3D.new()
	parent.add_child(l)
	l.text=words
	l.position=p
	l.rotation=turn
	l.pixel_size=h/48.
	l.font_size=60
	l.outline_size=0
	l.modulate=Color(tint)
	l.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func lit(parent,p,size,col):
	var m=K.new()
	m.box(Vector3.ZERO,size,col)
	var node=m.attach(parent,p,"",K.glow(col))
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node

func fill(p,col,energy,radius):
	var bulb=OmniLight3D.new()
	add_child(bulb)
	bulb.position=p
	bulb.light_color=Color(col)
	bulb.light_energy=energy
	bulb.omni_range=radius
	return bulb

func room():
	var m=K.new()
	m.box(Vector3(0,.47,0),Vector3(2.228,.944,1.135),BODY,.016)
	m.box(Vector3(0,.966,0),Vector3(2.31,.068,1.19),DARK,.011)
	m.box(Vector3(0,1.298,-.304),Vector3(1.911,.596,.399),DARK,.023)
	for i in 3:
		m.box(Vector3(-.67+i*.67,1.26,-1.324),Vector3(.65,2.53,.372),"253337")
		for j in 8:
			var p=Vector3(-.67+i*.67,.121+j*.296,-1.114)
			m.box(p,Vector3(.616,.269,.065),BODY)
			m.box(p+Vector3(-.115,0,.036),Vector3(.194,.053,.015),WHITE)
			lit(self,p+Vector3(.212,0,.04),Vector3(.052,.016,.013),CYAN if j%3 else "ffd391")
	for i in 66:
		var p=Vector3(rng.randf_range(-1.,1.),1.0003,rng.randf_range(.025,.586))
		m.box(p,Vector3(rng.randf_range(.011,.047),.00045,.0007),"675a46")
	for s in [-1,1]:
		var x=s*.915
		m.box(Vector3(x,1.293,-.094),Vector3(.048,.551,.041),"955434",.008)
		for y in [1.047,1.52]:
			m.bar(Vector3(x,y,-.072),Vector3(x,y,-.061),.01,ALLOY,12)
	m.attach(self)
	var d=K.new()
	for j in 172:
		var p=Vector3(rng.randf_range(-1.,1.),rng.randf_range(1.055,1.793),rng.randf_range(-.119,.673))
		d.oval(p,Vector3.ONE*rng.randf_range(.00033,.0013),WHITE,5)
	dust=d.attach(self,Vector3.ZERO,"",K.glow("e7cfa4"))
	dust.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fill(Vector3(-.738,1.768,.324),"ffad62",.84,1.73)
	fill(Vector3(.683,1.75,.559),"92d6ff",.71,1.084)
	light=fill(Vector3(.561,1.361,.084),CYAN,.22,.61)

func transport():
	var m=K.new()
	m.box(Vector3(-.425,1.302,-.096),Vector3(.882,.558,.026),"434f50",.01)
	m.box(Vector3(-.42,1.332,-.081),Vector3(.754,.409,.014),DARK,.007)
	for s in [-1,1]:
		var x=-.42+s*.172
		var p=Vector3(x,1.371,-.07)
		# A wound brown pack is visible through the six magnesium spokes.
		m.bar(p,p+Vector3.BACK*.044,.127 if s<0 else .114,"502b22",64)
		for j in 9:
			var r=.107-j*.0074
			var last=Vector3(r,0,0)
			for n in range(1,41):
				var v=Vector3(cos(TAU*n/40.),sin(TAU*n/40.),0)*r
				m.bar(p+last+Vector3.BACK*.044,p+v+Vector3.BACK*.044,.00079,"633d2a",4)
				last=v
		var spool=K.new()
		for j in 6:
			var a=j*TAU/6.
			spool.pivot=Transform3D(Basis(Vector3.BACK,a),Vector3.ZERO)
			spool.box(Vector3(.08,0,0),Vector3(.116,.023,.008),ALLOY,.0025)
			spool.box(Vector3(.083,0,.004),Vector3(.068,.008,.002),BODY)
			spool.bar(Vector3(.031,0,.003),Vector3(.031,0,.014),.004,BRASS,12)
			for n in 10:
				var u=TAU*n/60.
				spool.box(Vector3(.135*cos(u),.135*sin(u),0),Vector3(.01,.015,.008),
						VERMILION if j==1 and n<4 else ALLOY,0.,Vector3(0,0,u))
		spool.pivot=Transform3D.IDENTITY
		spool.bar(Vector3.FORWARD*.005,Vector3.BACK*.009,.042,ALLOY,40)
		spool.bar(Vector3.BACK*.009,Vector3.BACK*.017,.023,DARK,32)
		spool.bar(Vector3.BACK*.017,Vector3.BACK*.023,.012,BRASS,24)
		spool.box(Vector3(0,0,.023),Vector3(.021,.004,.001),DARK)
		reels.append(spool.attach(self,p+Vector3.BACK*.052))
		var feed=-.42+s*.278
		var roller=K.new()
		roller.bar(Vector3.FORWARD*.027,Vector3.BACK*.021,.032,"231b1b",32)
		roller.bar(Vector3.BACK*.021,Vector3.BACK*.026,.026,ALLOY,32)
		roller.bar(Vector3.BACK*.026,Vector3.BACK*.031,.008,BRASS,16)
		roller.box(Vector3(.015,0,.026),Vector3(.009,.003,.001),DARK)
		rolls.append(roller.attach(self,Vector3(feed,1.18,-.039)))
		var start=Vector3(x+s*(.127 if s<0 else .114),1.373,-.049)
		var end=Vector3(feed+s*.032,1.18,-.049)
		m.box((start+end)*.5,Vector3(.0012,start.distance_to(end),.039),"643321",0.,Vector3(0,0,(end.x-start.x)/.193))
		for j in 4:
			var center=Vector3(-.42+s*(.132+.026*j),1.089,-.048)
			m.bar(center,center+Vector3.BACK*.031,.009,ALLOY,12)
			m.bar(center+Vector3.BACK*.03,center+Vector3.BACK*.032,.004,DARK,8)
	m.box(Vector3(-.42,1.148,-.049),Vector3(.557,.0013,.039),"5f3727")
	var unit=K.new()
	unit.box(Vector3(0,-.049,0),Vector3(.248,.045,.069),BODY,.006)
	for j in 3:
		var x=(j-1)*.072
		unit.box(Vector3(x,-.023,0),Vector3(.056,.046,.051),ALLOY,.007)
		unit.box(Vector3(x,-.018,.026),Vector3(.036,.018,.002),BRASS)
		unit.box(Vector3(x,-.018,.027),Vector3(.004,.018,.002),DARK)
		unit.box(Vector3(x,-.047,.035),Vector3(.027,.007,.002),"fcd78c")
	heads=unit.attach(self,Vector3(-.42,1.148,-.04))
	for j in 24:
		var x=-.781+j*.021
		m.box(Vector3(x,1.567,-.077),Vector3(.012,.004,.005),DARK)
	label(self,Vector3(-.446,1.042,-.079),"МАЯК    /    ЛЕНТОПРОТЯЖНЫЙ МЕХАНИЗМ",.0145)
	m.attach(self)

func bench():
	var m=K.new()
	m.box(Vector3(.475,1.302,-.089),Vector3(.791,.56,.032),BODY,.006)
	for j in 2:
		var p=Vector3(.155+j*.141,1.312,-.065)
		m.box(p,Vector3(.136,.109,.021),DARK,.005)
		m.box(p+Vector3.BACK*.011,Vector3(.127,.096,.007),"eac78d")
		var pivot=p+Vector3(0,-.033,.019)
		for i in 23:
			var a=(i-11)*.077
			var q=pivot+Vector3(sin(a),cos(a),0)*.068
			m.box(q,Vector3(.002,.011 if i%5==0 else .006,.001),DARK if i<16 else VERMILION,0.,Vector3(0,0,-a))
		var dial=K.new()
		dial.tube(Vector3.ZERO,Vector3.UP*.072,.0019,.00088,"923023")
		dial.bar(Vector3.ZERO,Vector3.BACK*.005,.007,DARK,12)
		needles.append(dial.attach(self,pivot+Vector3.BACK*.002))
		var plug=Vector3(p.x,1.178,-.074)
		m.bar(plug,plug+Vector3.BACK*.031,.043,DARK,24)
		m.bar(plug+Vector3.BACK*.031,plug+Vector3.BACK*.036,.034,ALLOY,24)
		m.box(plug+Vector3(-.006,.017,.037),Vector3(.003,.019,.002),DARK,0.,Vector3(0,0,.39))
	for j in 14:
		var p=Vector3(.11+j*.017,1.402,-.069)
		m.box(p,Vector3(.015,.023,.016),DARK)
		bands.append(lit(self,p+Vector3.BACK*.009,Vector3(.009,.017,.003),CYAN if j<10 else "ff8541"))
	var screen=MeshInstance3D.new()
	screen.mesh=QuadMesh.new()
	screen.mesh.size=Vector2(.361,.245)
	screen.material_override=scope
	scope.shader=preload("res://cinema/recorder_crt.gdshader")
	screen.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	screen.position=Vector3(.572,1.321,-.039)
	add_child(screen)
	m.box(Vector3(.572,1.321,-.063),Vector3(.4,.287,.043),DARK,.017)
	for j in 5:
		var p=Vector3(.812,1.219+j*.05,-.072)
		m.bar(p,p+Vector3.BACK*.043,.02,ALLOY,18)
		m.bar(p+Vector3.BACK*.042,p+Vector3.BACK*.051,.015,DARK,18)
	label(self,Vector3(.572,1.149,-.071),"КАНАЛ  00     /     12     /     МАЯК",.014)
	m.attach(self)

func roster():
	# The gull and twelve strokes repeat the handmade card in the tunnel.
	var m=K.new()
	m.box(Vector3(-.49,1.005,.283),Vector3(.554,.009,.358),"96644c",.004)
	m.box(Vector3(-.49,1.011,.283),Vector3(.528,.005,.341),"e2d2ac")
	m.box(Vector3(-.61,1.015,.28),Vector3(.226,.002,.191),"81a2ab")
	for j in 12:
		m.box(Vector3(-.61,1.016,.29+.0064*j),Vector3(.226,.0013,.0065),["43677b","568492","649377"][j%3])
	m.bar(Vector3(-.537,1.015,.279),Vector3(-.537,1.018,.279),.016,"f5b470",32)
	for s in [-1,1]:
		var a=Vector3(-.611,1.018,.263)
		var b=a+Vector3(s*.043,0,-.027)
		m.tube(a,b,.006,.004,"fff7d4",9)
		m.tube(b,b+Vector3(.04*s,0,.008),.004,.0009,"fff7d4",9)
	label(self,Vector3(-.607,1.015,.404),"БЕЛАЯ ЧАЙКА",.017,"43322c",TOP)
	label(self,Vector3(-.356,1.015,.159),"СМЕНА    /    12",.016,"49372f",TOP)
	for i in 12:
		var p=Vector3(-.441+.053*(i%4),1.015,.218+.069*floori(i/4.))
		m.bar(p,p+Vector3.BACK*.031,.0018,"a03d24")
		m.bar(p+Vector3(.012,0,.027),p+Vector3(.026,0,.027),.001,"835c40")
		var t=p+Vector3(.021,.004,.006)
		m.bar(t-Vector3.UP*.004,t,.017,"90724cd1",20)
		m.bar(t,t+Vector3.UP*.0009,.015,BRASS,20)
		m.bar(t+Vector3.FORWARD*.011,t+Vector3(0,.0014,-.011),.0021,DARK,10)
		label(self,t+Vector3(0,.0017,.002),"%02d"%(i+1),.0088,"453021",TOP)
	# A stamped diagonal across the paper, pencil resting in the spine.
	m.bar(Vector3(-.763,1.022,.164),Vector3(-.742,1.022,.367),.007,"c49a50",6)
	m.tube(Vector3(-.742,1.022,.367),Vector3(-.741,1.022,.389),.007,.001,WHITE,8)
	m.attach(self)

func plotter():
	var m=K.new()
	m.box(Vector3(.597,1.006,.286),Vector3(.628,.012,.363),IRON_TINT,.005)
	m.box(Vector3(.597,1.013,.286),Vector3(.579,.003,.329),"20465b")
	for i in 18:
		m.box(Vector3(.325+i*.032,1.015,.282),Vector3(.00069,.0005,.309),"537987")
		if i<10: m.box(Vector3(.598,1.015,.138+i*.032),Vector3(.553,.0005,.00069),"537987")
	# Tunnel survey, paired rails and hatched contour lines.
	for j in 5:
		var prev=Vector3(.362,1.016,.145+j*.01)
		for i in 33:
			var next=Vector3(.381+i*.015,1.016,.174+j*.013+.031*sin(i*.25+j*.1))
			m.bar(prev,next,.00078,"6f9bac",5)
			prev=next
	for i in 26:
		var x=.354+i*.02
		m.box(Vector3(x,1.016,.409),Vector3(.004,.0005,.031),"9fbdaf")
	for z in [.4,.42]:
		m.box(Vector3(.602,1.016,z),Vector3(.538,.00053,.003),"93acaa")
	for i in 4:
		var a=COURSE[i]
		var b=COURSE[i+1]
		var delta=b-a
		for side in [-1,1]:
			var off=Vector3.UP.cross(delta).normalized()*.014*side
			m.bar(a+off,b+off,.00113,WHITE,6)
		var path=K.node(self,a)
		var dye=K.new()
		dye.bar(Vector3.ZERO,Vector3.BACK*delta.length(),.0024,"ff9253",7)
		dye.attach(path,Vector3.ZERO,"",K.glow("ff9663"))
		path.rotation.y=atan2(delta.x,delta.z)
		trail.append(path)
	for j in 24:
		var a=j*TAU/24.
		m.box(COURSE[4]+Vector3(.027*sin(a),0,.027*cos(a)),Vector3(.007,.001,.002),WHITE,0.,Vector3(0,a,0))
	label(self,Vector3(.762,1.017,.288),"К-7    ШТОЛЬНЯ",.018,WHITE,TOP)
	label(self,Vector3(.492,1.017,.268),"ВОДОСБРОС",.013,WHITE,TOP)
	for x in [.301,.892]:
		m.bar(Vector3(x,1.044,.106),Vector3(x,1.044,.447),.008,ALLOY,12)
	carriage=K.node(self)
	var rail=K.new()
	rail.bar(Vector3(.299,1.042,-.046),Vector3(.896,1.042,-.046),.008,ALLOY,14)
	for x in [.299,.896]: rail.box(Vector3(x,1.045,-.046),Vector3(.026,.032,.047),DARK,.006)
	rail.attach(carriage)
	pen=K.node(carriage)
	var cursor=K.new()
	cursor.box(Vector3(0,1.043,-.046),Vector3(.063,.042,.036),DARK,.005)
	cursor.box(Vector3(0,1.046,-.023),Vector3(.024,.016,.04),ALLOY)
	cursor.bar(Vector3(0,1.034,0),Vector3(0,1.086,0),.009,BRASS,16)
	cursor.tube(Vector3(0,1.018,0),Vector3(0,1.035,0),.001,.008,DARK,16)
	cursor.attach(pen)
	dot=lit(self,COURSE[4]+Vector3.UP*.001,Vector3(.014,.002,.014),"ff802a")
	m.attach(self)

const IRON_TINT="52616bd1"
func hatch():
	var m=K.new()
	m.box(Vector3(.087,1.097,-.023),Vector3(.329,.189,.263),BODY,.012)
	m.box(Vector3(.087,1.071,.111),Vector3(.293,.101,.018),DARK,.006)
	m.box(Vector3(.087,1.068,.122),Vector3(.234,.072,.012),"0c0d0f")
	label(self,Vector3(.078,1.154,.111),"АРХИВ    12",.019)
	green=lit(self,Vector3(.21,1.154,.113),Vector3(.023,.011,.009),CYAN)
	m.attach(self)
	copier=K.node(self)
	var tray=K.new()
	tray.box(Vector3(0,1.045,-.085),Vector3(.221,.017,.355),"24252a",.003)
	tray.box(Vector3(0,1.051,.092),Vector3(.221,.029,.011),ALLOY,.004)
	tray.box(Vector3(0,1.066,0),Vector3(.19,.023,.123),"36231f",.005)
	tray.box(Vector3(0,1.078,0),Vector3(.178,.002,.102),WHITE)
	tray.box(Vector3(0,1.079,.033),Vector3(.178,.001,.013),VERMILION)
	label(copier,Vector3(0,1.081,-.036),"БЕЛАЯ ЧАЙКА",.012,"462d21",TOP)
	for s in [-1,1]:
		var p=Vector3(.043*s,1.08,.001)
		tray.bar(p-Vector3.UP*.002,p,.023,DARK,24)
		tray.bar(p,p+Vector3.UP*.001,.014,ALLOY,18)
		for j in 3: tray.box(p+Vector3.UP*.0015,Vector3(.026,.001,.003),WHITE,0.,Vector3(0,j*PI/3.,0))
		tray.bar(p+Vector3.UP*.001,p+Vector3.UP*.0021,.006,DARK,16)
	tray.attach(copier)

func pose(t,_i,_u):
	var playing=smoothstep(.45,.74,t)*(1.-smoothstep(14.76,15.58,t))
	var run=clampf(t-.54,0.,14.84)
	var pulse=exp(-absf(t-6.37)*18.)+exp(-absf(t-6.76)*18.)
	var energy=playing*(.47+.18*sin(9.*t)+.12*sin(17.8*t)+.11*cos(6.3*t))
	for j in 2:
		reels[j].rotation.z=run*(1.55+.16*j)
		rolls[j].rotation.z=run*6.17
		needles[j].rotation.z=.77-1.5*clampf(energy+.08*playing*sin(t*19.+j)+.6*pulse,0.,1.)
	for j in bands.size(): bands[j].visible = float(j)<(energy+pulse)*14.
	heads.position.y=1.123+.024*playing
	scope.set_shader_parameter("clock_s",t)
	scope.set_shader_parameter("level",energy)
	scope.set_shader_parameter("pulse",pulse)
	light.light_energy=.117+.21*energy+.14*pulse
	var progress=4.*smoothstep(11.54,14.49,t)
	var pos=COURSE[0]
	for j in 4:
		var length_=clampf(progress-j,0.,1.)
		var delta=COURSE[j+1]-COURSE[j]
		pos+=delta*length_
		trail[j].scale.z=maxf(.0001,length_)
	carriage.position.z=pos.z
	pen.position.x=pos.x
	pen.position.y=.018*smoothstep(14.49,14.75,t)
	dot.visible=t>14.51
	green.visible=t>15.56
	copier.position=Vector3(.087,0.,.011+.321*smoothstep(16.02,16.91,t))
	dust.position=Vector3(.037*sin(t*.96),.045*sin(.57*t),.026*cos(.65*t))

# Portrait rig. Local +Z faces the visitor, and the counter is at Y = 0.925 m.
extends Node3D

const K = preload("res://art/mesh.gd")
const SKIN = "c98763"
const HAIR = "392424"
const COAT = "df5125"
const HEM = "9d371e"
const WOOL = "224651"
const WIRE = "212428"
const NICKEL = "9d988ad2"
const STITCH = "eabd76"
var chest
var head
var plait
var eyelids = []
var pupils = []
var brows = []
var lips
var corners = []
var arms = []
var shade = StandardMaterial3D.new()

func build():
	# Separate dry material for the sheltered fabric, hair and skin.
	shade.vertex_color_use_as_albedo = true
	shade.roughness = 0.86
	chest = K.node(self, Vector3(0,1.01,0))
	head = K.node(chest,Vector3(0,.519,0))
	tailor()
	portrait()
	for s in [-1,1]:
		var upper = sleeve(true)
		var fore = sleeve(false)
		var hand = glove(s)
		arms.append([upper,fore,hand])

func tailor():
	var m = K.new()
	m.loft(Vector3.ZERO,[[-.44,.173,.141,0],[-.111,.168,.136,0],[-.09,.176,.147,0],
			[.003,.171,.131,.009],[.095,.162,.13,.011],[.177,.185,.145,.016],
			[.249,.203,.152,.02],[.312,.211,.128,.004],[.366,.209,.104,0],
			[.401,.173,.097,-.013],[.432,.093,.085,-.008]],COAT,32)
	m.loft(Vector3.ZERO,[[.389,.069,.071,0],[.48,.058,.062,.002],[.55,.062,.072,.018]],SKIN,24)
	# The scarf overlaps the jacket and hides the pivot when she bows her head.
	m.loft(Vector3.ZERO,[[.309,.07,.084,.05],[.336,.122,.127,.026],[.358,.143,.144,.012],
			[.378,.153,.135,.007],[.401,.149,.134,.005],[.414,.157,.14,.003],
			[.459,.119,.117,0],[.482,.109,.114,0],[.488,.098,.101,.005]],WOOL,32)
	for i in 4:
		var last
		for j in 17:
			var a = (j-8)*.15
			var q = Vector3(sin(a)*(.151-.004*i),.362+i*.021+.019*sin(a*2.+.52*i),.014+cos(a)*(.14-.005*i))
			if j>0: m.bar(last,q,.006,["315965","1f3f44","345664","284455"][i])
			last = q
	m.box(Vector3(.073,.296,.161),Vector3(.091,.191,.02),WOOL,.007,Vector3(.013,0,.39))
	for i in 6:
		m.bar(Vector3(.085+i*.011,.208+i*.004,.166),Vector3(.102+i*.011,.176+i*.004,.165),.004,"41757a")
	for s in [-1,1]:
		var x = s*.133
		m.bar(Vector3(x,.028,.105),Vector3(x*.91,.226,.149),.023,"473b30")
		m.bar(Vector3(x*.91,.226,.149),Vector3(x,.398,.059),.023,"4b4033")
		m.bar(Vector3(x,.398,.059),Vector3(x,.404,-.083),.024,"594737")
		m.box(Vector3(x,.073,.139),Vector3(.09,.102,.043),HEM,.014,Vector3(0,s*.16,0))
		m.box(Vector3(x,.115,.162),Vector3(.093,.025,.012),"b84e27",.005,Vector3(0,s*.16,0))
		m.bar(Vector3(x,.115,.165),Vector3(x,.115,.174),.007,NICKEL)
		m.bar(Vector3(.072*s,.178,.146),Vector3(.044*s,.32,.144),.005,HEM)
	for i in 25:
		var z = .143+.031*sin(float(i)/24.*2.5)
		m.box(Vector3(0,.013+i*.0125,z),Vector3(.019,.013,.01),HEM)
		m.box(Vector3(.002 if i%2 else -.002,.013+i*.0125,z+.006),Vector3(.007,.005,.003),NICKEL)
	m.box(Vector3(-.108,.253,.172),Vector3(.102,.043,.012),"4d4135",.005,Vector3(0,-.18,.047))
	m.box(Vector3(-.108,.253,.179),Vector3(.093,.034,.003),"d2be98",0.,Vector3(0,-.18,.047))
	m.attach(chest,Vector3.ZERO,"",shade)
	var patch = Label3D.new()
	chest.add_child(patch)
	patch.position = Vector3(-.108,.253,.182)
	patch.rotation = Vector3(0,-.18,.047)
	patch.font_size = 50
	patch.pixel_size = .00044
	patch.outline_size = 0
	patch.modulate = Color("372825")
	patch.text = "МИРА"

func portrait():
	var m = K.new()
	m.loft(Vector3.ZERO,[[-.011,.021,.023,.054],[-.003,.039,.04,.049],
		[.012,.061,.061,.037],[.027,.073,.074,.031],[.044,.078,.083,.024],
		[.065,.087,.095,.013],[.081,.094,.102,.004],[.1,.096,.104,0],
		[.117,.096,.109,0],[.151,.095,.11,0],[.18,.087,.104,0],
		[.206,.071,.081,0],[.227,.02,.024,0]],SKIN,36)
	m.loft(Vector3.ZERO,[[.057,.007,.009,.106],[.063,.015,.013,.112],[.069,.017,.015,.114],
			[.074,.014,.015,.115],[.093,.01,.01,.107],[.122,.009,.008,.101]],"cc8860",18)
	for s in [-1,1]:
		m.oval(Vector3(s*.011,.064,.12),Vector3(.004,.0018,.003),"7b4437")
		# Freckles follow the cheek contour.
		for i in 13:
			var x = s*(.023+.043*fposmod(.617*i,.99))
			var y = .071+.013*sin(5.37*i+s)
			var z = .006+.101*sqrt(1.-pow(x/.093,2))
			m.oval(Vector3(x,y,z),Vector3.ONE*(.0011+.00053*cos(i)),"ab6648",6)
		m.oval(Vector3(s*.094,.079,-.001),Vector3(.018,.038,.026),SKIN)
		m.oval(Vector3(s*.095,.047,.01),Vector3(.006,.009,.006),STITCH)
		eye(s)
	# Lip line, moving lower lip and a pair of lifted corners on the last reply.
	lips = K.node(head,Vector3(0,.036,.106))
	var mouth = K.new()
	mouth.oval(Vector3.ZERO,Vector3(.022,.006,.003),"512934",16)
	mouth.oval(Vector3(0,-.004,.001),Vector3(.017,.0025,.003),"b75e50",16)
	mouth.attach(lips,Vector3.ZERO,"",shade)
	for s in [-1,1]:
		m.oval(Vector3(s*.009,.04,.106),Vector3(.012,.003,.003),"934339")
		var edge = K.node(head,Vector3(s*.018,.036,.105))
		var mark = K.new()
		mark.bar(Vector3.ZERO,Vector3(s*.01,.0,-.002),.00195,"7b352f",8)
		mark.attach(edge,Vector3.ZERO,"",shade)
		corners.append(edge)
	# Headset, cloth cap and strands make a readable silhouette in profile.
	m.oval(Vector3(0,.113,-.067),Vector3(.111,.125,.085),HAIR,28)
	for s in [-1,1]:
		for j in 4:
			var pos = Vector3(.087*s,.163,.05-.016*j)
			var end = Vector3((.087+.004*j)*s,.042+.015*j,.028-.009*j)
			m.tube(pos,end,.021,.004,"48281d" if j%2 else HAIR,10)
		var p = Vector3(s*.109,.093,0)
		m.bar(p-Vector3.RIGHT*s*.015,p+Vector3.RIGHT*s*.014,.057,WIRE,24)
		m.tube(p+Vector3.RIGHT*s*.014,p+Vector3.RIGHT*s*.031,.055,.041,"375253",24)
		m.bar(p+Vector3.RIGHT*s*.032,p+Vector3.RIGHT*s*.034,.029,"273538",24)
		for j in 5:
			m.box(p+Vector3(s*.035,-.014+j*.007,0),Vector3(.002,.002,.036),"758382")
	m.bar(Vector3(.14,.089,0),Vector3(.128,.032,.079),.004,WIRE)
	m.bar(Vector3(.128,.032,.079),Vector3(.059,.032,.151),.004,WIRE)
	m.oval(Vector3(.053,.032,.155),Vector3(.019,.011,.013),"212226")
	m.loft(Vector3.ZERO,[[.149,.112,.13,-.002],[.156,.122,.135,-.003],[.198,.122,.135,-.006],
			[.209,.113,.125,-.008],[.239,.103,.116,-.017],[.274,.07,.084,-.042],
			[.292,.041,.057,-.066],[.299,.016,.016,-.07]],"af4022",36)
	for j in 68:
		var a = TAU*j/68.
		var off = Vector3(sin(a)*.121,0,cos(a)*.134)
		m.bar(off+Vector3(0,.156,-.003),off+Vector3(0,.198,-.006),.0036,"bd4926",6)
		if j%8==0:
			m.bar(off*.925+Vector3(0,.208,-.009),off*.85+Vector3(0,.239,-.017),.002,HEM)
			m.bar(off*.85+Vector3(0,.239,-.017),off*.61+Vector3(0,.274,-.042),.002,HEM)
	m.box(Vector3(-.044,.179,.124),Vector3(.045,.035,.008),"e4bc7c",.003,Vector3(0,-.31,0))
	m.bar(Vector3(-.056,.184,.125),Vector3(-.044,.176,.13),.0024,"68412c")
	m.bar(Vector3(-.044,.176,.13),Vector3(-.03,.186,.134),.0024,"68412c")
	for s in [-1,1]:
		m.bar(Vector3(.134*s,.107,0),Vector3(.128*s,.206,-.012),.008,WIRE)
		m.bar(Vector3(.128*s,.206,-.012),Vector3(.085*s,.283,-.026),.008,WIRE)
		m.bar(Vector3(.085*s,.283,-.026),Vector3(0,.303,-.031),.009,WIRE)
	m.attach(head,Vector3.ZERO,"",shade)
	plait = K.node(head,Vector3(-.06,.066,-.099))
	var braid = K.new()
	for j in 10:
		var taper = 1.-j*.053
		braid.oval(Vector3(cos(j*PI)*.009,-j*.018,-.009*j),Vector3(.032,.035,.029)*taper,HAIR if j%2 else "502a21")
	braid.bar(Vector3(0,-.16,-.079),Vector3(0,-.17,-.083),.024,COAT)
	braid.attach(plait,Vector3.ZERO,"",shade)

func eye(s):
	var eye_root = K.node(head,Vector3(s*.042,.1,.094))
	eye_root.rotation.y = s*.455
	var lid = K.node(eye_root)
	eyelids.append(lid)
	var white = K.new()
	white.oval(Vector3.ZERO,Vector3(.024,.0105,.006),"edcfa9",24)
	for j in 10:
		var a = j*PI/10.
		var b = (j+1)*PI/10.
		white.bar(Vector3(cos(a)*.024,sin(a)*.01,.002),Vector3(cos(b)*.024,sin(b)*.01,.002),.0019,HAIR)
	white.attach(lid,Vector3.ZERO,"",shade)
	var iris = K.node(lid)
	var pupil = K.new()
	pupil.oval(Vector3.ZERO,Vector3(.009,.01,.003),"323022",16)
	pupil.oval(Vector3(0,-.001,.0014),Vector3(.007,.008,.002),"53664a",16)
	pupil.oval(Vector3(0,0,.0028),Vector3(.004,.006,.0014),"1a1814",16)
	pupil.oval(Vector3(-.002,.003,.004),Vector3(.0016,.0016,.001),"fff4d3",8)
	pupil.attach(iris,Vector3.ZERO,"",shade)
	pupils.append(iris)
	var arch = K.node(eye_root,Vector3(0,.021,.004))
	brows.append(arch)
	var brow = K.new()
	brow.tube(Vector3(-s*.025,-.002,.003),Vector3(.012*s,.004,.001),.0039,.0048,HAIR)
	brow.tube(Vector3(.012*s,.004,.001),Vector3(.033*s,-.002,-.003),.0048,.001,HAIR)
	brow.attach(arch,Vector3.ZERO,"",shade)

func sleeve(upper):
	# Each sleeve is built along its bone, with a soft overlap at the elbow.
	var link = K.node(self)
	var m = K.new()
	if upper:
		m.loft(Vector3.ZERO,[[-.36,.055,.061,0],[-.32,.072,.079,0],[-.28,.067,.074,0],
				[-.254,.074,.08,0],[-.204,.073,.078,0],[-.117,.079,.086,0],
				[-.034,.081,.091,0],[.018,.075,.083,0],[.049,.052,.057,0],[.066,.018,.022,0]],COAT,22)
		m.bar(Vector3.DOWN*.1,Vector3.DOWN*.14,.088,HEM,22)
		m.bar(Vector3.DOWN*.109,Vector3.DOWN*.13,.0888,STITCH,22)
	else:
		m.loft(Vector3.ZERO,[[-.266,.043,.048,0],[-.238,.058,.058,0],[-.217,.054,.056,0],
				[-.19,.064,.066,0],[-.16,.058,.06,0],[-.086,.074,.078,0],
				[-.04,.067,.069,0],[0,.071,.069,0],[.038,.057,.058,0],[.06,.025,.024,0]],COAT,22)
		m.bar(Vector3.DOWN*.249,Vector3.DOWN*.29,.051,WOOL,20)
		m.bar(Vector3.DOWN*.244,Vector3.DOWN*.254,.058,HEM,20)
	m.attach(link,Vector3.ZERO,"",shade)
	return link

func glove(s,visitor=false):
	var wrist = K.node(self)
	var m = K.new()
	var glove_color = "443b30" if visitor else WOOL
	m.box(Vector3(0,0,.045),Vector3(.09,.048,.108),glove_color,.018)
	m.box(Vector3(0,.024,.032),Vector3(.076,.009,.053),WIRE,.004)
	for i in 3:
		m.bar(Vector3(-.027,.03,.027+.01*i),Vector3(.027,.03,.027+.01*i),.0025,"656154")
	for j in 4:
		var x = s*(-.032+.021*j)
		var a = Vector3(x,0,.076)
		var b = Vector3(x,-.001,.116)
		var pointed = j==0 and not visitor
		var c = Vector3(x,-.004 if pointed else -.014,.158 if pointed else .145-.007*j)
		var d = c+Vector3(0,-.007 if pointed else -.014,.021 if pointed else .01)
		m.bar(a,b,.012,glove_color,10)
		m.tube(b,c,.0105,.009,SKIN if not visitor else "b48862",10)
		m.bar(c,d,.0088,SKIN if not visitor else "b48862",10)
		m.oval(d,Vector3(.0086,.0087,.0095),SKIN if not visitor else "b48862")
		if pointed: m.oval(d+Vector3(0,.007,0),Vector3(.005,.002,.008),"e7aa8a")
	m.bar(Vector3(-s*.026,0,.039),Vector3(-s*.059,-.01,.074),.017,glove_color)
	m.bar(Vector3(-s*.059,-.01,.074),Vector3(-s*.066,-.022,.104),.012,SKIN)
	if visitor:
		m.tube(Vector3(0,0,-.01),Vector3(0,.052,-.41),.049,.082,"475238",20)
		m.bar(Vector3(0,0,-.004),Vector3(0,.005,-.042),.053,"383a2c",20)
	m.attach(wrist,Vector3.ZERO,"",shade)
	return wrist

# Analytic two-link IK. The wrist is locked to the prop while Mira breathes.
func reach(j,wrist,tilt):
	var s = 2*j-1
	var shoulder = chest.transform*Vector3(.199*s,.342,.012)
	var axis = (wrist-shoulder).normalized()
	var d = clampf(wrist.distance_to(shoulder),.08,.616)
	var along = (.335*.335-.285*.285+d*d)/(2.*d)
	var pole = Vector3(.5*s,-.83,-.3)
	var elbow = shoulder+axis*along+(pole-axis*pole.dot(axis)).normalized()*sqrt(maxf(0.,.335*.335-along*along))
	var joints = arms[j]
	joints[0].transform = Transform3D(Basis(Quaternion(Vector3.DOWN,(elbow-shoulder).normalized())),shoulder)
	joints[1].transform = Transform3D(Basis(Quaternion(Vector3.DOWN,(wrist-elbow).normalized())),elbow)
	joints[2].position = wrist
	joints[2].rotation = tilt

func act(t,look,tilt,speech,concern,relief,lean):
	chest.position.y = 1.01+.004*sin(t*2.04)
	chest.rotation.x = .036+lean*.088+.008*sin(t*1.83)
	chest.rotation.y = look.x*.16
	head.rotation = Vector3(-look.y*.84+.009*sin(t*2.21)+speech*.012,look.x+.013*sin(t*1.37),tilt+.008*cos(t*1.42))
	plait.rotation = Vector3(-.5*head.rotation.x,sin(t*2.3)*.061,.3*head.rotation.y)
	var blink = 0.
	for moment in [1.87,4.16,7.62,10.21,14.28,17.3,19.86]:
		blink = maxf(blink,1.-smoothstep(.019,.108,absf(t-moment)))
	for i in 2:
		var s = 2*i-1
		eyelids[i].scale.y = (1.-.966*blink)*(1.-.21*relief+.068*concern)
		pupils[i].position = Vector3(-s*.003+clampf(look.x*.015,-.007,.007)+.0008*sin(t*6.7),clampf(look.y*.009,-.004,.002),.0054)
		brows[i].rotation.z = s*(.046-.23*concern+.06*relief)
		brows[i].position.y = .022+concern*.002+speech*.0014
		corners[i].rotation.z = s*(.59*relief-.16*concern)
	var opening = speech*(.34+.32*pow(sin(t*12.8),2)+.29*absf(sin(t*8.4)))
	lips.scale = Vector3(1.+.1*relief-.22*opening,.33+1.12*opening,1.)
	lips.position.y = .037-.004*opening

extends "res://art/valley.gd"
const GUNMETAL="253744d1"
const BONE="e8dfc2"
const PAINT="c44c24eb"
const RUBBER="18222b"
const BRASS="e39e39"

func lamp(parent,p,col,power,radius):
	var light=OmniLight3D.new()
	parent.add_child(light)
	light.position=p
	light.light_color=Color(col)
	light.light_energy=power
	light.omni_range=radius
	light.distance_fade_enabled=true
	light.distance_fade_begin=24
	light.distance_fade_length=12
	return light

func neon(parent,key,pos,sz,col):
	if Kit.library.has(key): return Kit.instance(parent,key,pos)
	var k=Kit.new()
	k.box(Vector3.ZERO,sz,col)
	var m=k.attach(parent,pos,key,Kit.glow(col))
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m

func cargo(parent,p):
	var key="cache"
	if Kit.library.has(key):
		Kit.instance(parent,key)
	else:
		var k=Kit.new()
		k.box(Vector3(0,.42,0),Vector3(1.28,.76,.84),"405646",.083)
		k.box(Vector3(0,.69,0),Vector3(1.31,.07,.86),RUBBER,.023)
		k.box(Vector3(0,.805,0),Vector3(1.34,.19,.88),"6a7553",.055)
		k.box(Vector3(0,.91,0),Vector3(.55,.025,.56),"485740")
		k.box(Vector3(0,.929,0),Vector3(.125,.02,.38),BONE)
		k.box(Vector3(0,.931,0),Vector3(.4,.021,.12),BONE)
		for side in [-1,1]:
			k.box(Vector3(side*.48,.455,0),Vector3(.18,.91,.924),RUBBER,.024)
			k.box(Vector3(0,.405,side*.43),Vector3(.52,.31,.03),"203532",.01)
			k.box(Vector3(0,.37,side*.466),Vector3(.35,.053,.08),"bba675",.016)
			for x in [-1,1]:
				k.box(Vector3(x*.48,.45,side*.485),Vector3(.22,.22,.057),GUNMETAL,.016)
				k.box(Vector3(x*.48,.45,side*.518),Vector3(.145,.06,.008),BONE)
				k.box(Vector3(x*.61,.135,side*.39),Vector3(.12,.18,.12),RUBBER,.02)
		k.attach(parent,Vector3.ZERO,key)
	for side in [-1,1]: neon(parent,"cacheline",Vector3(side*.48,.46,0),Vector3(.077,.922,.942),"65ffcb")
	shadow(parent,Vector3.ZERO,1.48,1.08)

func furnish_mesh(k):
	k.box(Vector3(2.9,.4,-2.7),Vector3(1.4,.78,1.9),"6141331e")
	k.box(Vector3(2.9,.85,-2.7),Vector3(1.54,.15,2),"be84501e",.025)
	k.box(Vector3(2.9,1.2,-2.7),Vector3(.8,.56,.47),GUNMETAL,.056)
	k.box(Vector3(2.85,1.2,-2.46),Vector3(.54,.38,.03),"437078")
	for i in 2: k.bar(Vector3(3.21,1.12+i*.15,-2.53),Vector3(3.21,1.12+i*.15,-2.41),.042,BONE)
	for x in [-3.6,-2.2]: k.box(Vector3(x,1.1,2.8),Vector3(.1,2.2,.65),"273336")
	for y in [.18,1.07,2.1]: k.box(Vector3(-2.9,y,2.8),Vector3(1.45,.1,.65),"92795d1e")
	for j in 5: k.box(Vector3(-3.37+j*.2,1.4,2.8),Vector3(.16,.4+.08*(j%3),.48),[BRASS,PAINT,GUNMETAL][j%3])
	k.box(Vector3(-3,.46,2.8),Vector3(.74,.53,.55),"c69259")
	k.box(Vector3(0,3.1,0),Vector3(1.45,.08,.25),"ffda77")
	k.box(Vector3(.0,.015,0),Vector3(7.93,.04,7.93),"66544b1e")
	for i in 13: k.box(Vector3(i*.6-3.6,.037,0),Vector3(.015,.008,7.93),"3a3637")

func old_shops(base,floors):
	# Small local landmarks. Their geometry shares the same walls and doorway.
	var id=posmod(roundi(base.position.x/16.)+roundi(base.position.z/8.)+floors,4)
	var key="shop_"+str(id)
	if not Kit.library.has(key):
		var k=Kit.new()
		var hue=["366858","ac6634","366977","8a3530"][id]
		k.box(Vector3(0,3.18,5.13),Vector3(3.25,.62,.11),GUNMETAL)
		k.box(Vector3(0,3.18,5.2),Vector3(3.11,.49,.05),hue)
		k.box(Vector3(0,3.49,5.15),Vector3(3.31,.046,.22),BONE)
		k.box(Vector3(-2.57,1.63,-3.81),Vector3(2.19,1.32,.085),RUBBER)
		k.box(Vector3(-2.57,1.63,-3.753),Vector3(2.06,1.21,.042),hue)
		# Notice board, notes and a red string between marked locations.
		for j in 6:
			var x=-3.27+.66*(j%3)
			var y=1.36+floorf(j/3.)*.54
			var paper=["d9c990","eadbc1","b0a581"][(j+id)%3]
			k.box(Vector3(x,y,-3.718),Vector3(.36,.39,.02),paper,0,Vector3(0,0,.18*sin(j+id)))
			k.box(Vector3(x,y+.067,-3.7),Vector3(.24,.038,.018),RUBBER)
			k.box(Vector3(x,y-.026,-3.7),Vector3(.2,.015,.02),RUBBER)
		k.bar(Vector3(-3.27,1.48,-3.678),Vector3(-2.61,2.02,-3.678),.013,PAINT,4)
		k.bar(Vector3(-2.61,2.02,-3.678),Vector3(-1.95,1.49,-3.678),.013,PAINT,4)
		Kit.library[key]=k.bake()
	Kit.instance(base,key)
	sign_text(base,Vector3(0,3.18,5.239),["АПТЕКА","МАСТЕРСКАЯ","СВЯЗЬ","ПРОДУКТЫ"][id],.245,"fff0c7")

func architecture(base,floors):
	var key="apartment"+str(floors)
	if Kit.library.has(key): Kit.instance(base,key)
	else:
		var k=Kit.new()
		furnish_mesh(k)
		var paint="87452e1e" if floors==0 else ["83989910","d3996210","9b665210","69878210"][floors%4]
		k.box(Vector3(0,1.6,-4),Vector3(8,3.2,.24),paint)
		for side in [-1,1]:
			k.box(Vector3(side*4,1.6,0),Vector3(.24,3.2,8),paint)
			k.box(Vector3(side*2.5,1.6,4),Vector3(3,3.2,.24),paint)
			k.box(Vector3(side*2.5,2,4.14),Vector3(1.95,1.15,.06),RUBBER)
			k.box(Vector3(side*2.5,2,4.18),Vector3(1.78,.96,.035),"38515f80")
			k.box(Vector3(side*2.5,2,4.22),Vector3(.07,1.1,.05),BONE)
			k.box(Vector3(side*2.5,1.4,4.19),Vector3(2.18,.125,.38),BONE)
			k.box(Vector3(side*2.51,.4,4.14),Vector3(3,.8,.25),GUNMETAL)
			k.box(Vector3(side*4.10,.41,0),Vector3(.25,.88,8),GUNMETAL)
			k.box(Vector3(side*1,1.45,4.16),Vector3(.19,2.9,.2),RUBBER)
			k.box(Vector3(side*4,1.6,4.07),Vector3(.29,3.2,.31),GUNMETAL)
			k.box(Vector3(side*2.6,1.97,4.26),Vector3(1.69,.14,.07),"8557391e",0,Vector3(0,0,side*.37))
			k.bar(Vector3(side*4.24,.32,-3.64),Vector3(side*4.24,3.21,-3.64),.065,"5c605dd1",10)
			for h in [1.01,2.7]:
				k.box(Vector3(side*4.197,h,-3.64),Vector3(.22,.045,.166),RUBBER)
			for z in [-1.9,1.9]:
				k.box(Vector3(side*4.141,2,z),Vector3(.08,1.22,1.72),GUNMETAL)
				k.box(Vector3(side*4.19,2,z),Vector3(.032,1.075,1.6),"34465880")
				k.box(Vector3(side*4.23,2,z),Vector3(.068,1.12,.063),BONE)
				k.box(Vector3(side*4.23,2.23,z),Vector3(.068,.062,1.66),BONE)
				k.box(Vector3(side*4.24,1.39,z),Vector3(.31,.11,1.89),"938e81")
			if floors==0:
				for j in 14:
					k.box(Vector3(side*4.124,.93+j*.166,0),Vector3(.012,.014,8),"543527")
					k.box(Vector3(side*2.5,.93+j*.166,4.124),Vector3(2.99,.014,.012),"543527")
		k.box(Vector3(0,3.3,0),Vector3(8.6,.24,8.6),"353d43")
		k.box(Vector3(0,2.9,4.5),Vector3(3,.17,1.4),PAINT)
		k.box(Vector3(0,2.79,4.48),Vector3(2.9,.08,1.35),"532f2a")
		if floors>0:
			k.box(Vector3(0,3.45+1.5*floors,0),Vector3(8,3*floors,8),paint)
			for face in 4:
				k.pivot=Transform3D(Basis(Vector3.UP,face*PI/2),Vector3.ZERO)
				for j in floors:
					var y=5+j*3
					k.box(Vector3(0,y-1.42,4.04),Vector3(8.21,.16,.155),BONE)
					for x in [-2.45,0,2.45]:
						k.box(Vector3(x,y,4.04),Vector3(1.66,1.66,.1),"2b3944")
						k.box(Vector3(x,y+.02,4.10),Vector3(1.48,1.43,.035),["34465880","3a515580","58768580","18243080"][posmod(int(x)+face+j,4)])
						k.box(Vector3(x,y,4.15),Vector3(.072,1.53,.12),GUNMETAL)
						k.box(Vector3(x,y-.83,4.16),Vector3(1.86,.098,.34),BONE)
					if (j+face)%2==0:
						k.box(Vector3(-1.2,y-1.1,4.41),Vector3(4.78,.23,1.13),GUNMETAL)
						k.box(Vector3(-1.2,y-.86,4.97),Vector3(4.78,.29,.09),PAINT if j%3==0 else "49726e")
						for rod in 17: k.box(Vector3(-3.51+rod*.29,y-.47,4.97),Vector3(.034,.56,.043),GUNMETAL)
						for x in [-3.55,1.15]: k.box(Vector3(x,y-.62,4.5),Vector3(.085,.86,1.1),GUNMETAL)
						k.box(Vector3(-1.2,y-.2,4.97),Vector3(4.82,.09,.12),BONE)
				k.bar(Vector3(3.63,.18,4.29),Vector3(3.63,3.7+3*floors,4.29),.092,"53443c",5)
			k.pivot=Transform3D.IDENTITY
			var top=3.5+floors*3
			k.box(Vector3(0,top,0),Vector3(8.5,.3,8.5),"393f41")
			k.box(Vector3(-1,top+.65,1),Vector3(2.8,1.2,2),"53605b")
			k.bar(Vector3(2,top,-1),Vector3(2,top+3.1,-1),.061,GUNMETAL)
			for i in 3: k.box(Vector3(2,top+2.1+i*.37,-1),Vector3(1.7-i*.4,.075,.09),RUBBER)
		else:
			for side in [-1,1]:
				k.box(Vector3(side*2.15,4.15,0),Vector3(4.65,.25,9),PAINT,0,Vector3(0,0,-side*.34))
				for j in 13:
					k.box(Vector3(side*2.15,4.28,j*.72-4.32),Vector3(4.68,.086,.078),"6a3328",0,Vector3(0,0,-side*.34))
				k.tri(Vector3(-4.15,3.38,side*4.09),Vector3(4.15,3.38,side*4.09),Vector3(0,4.89,side*4.09),Vector3(0,0,side),Color("68372a"))
			k.box(Vector3(-2,4.6,-2),Vector3(.7,2.8,.7),"424047")
			k.box(Vector3(-2,6,-2),Vector3(.83,.19,.83),RUBBER)
			k.box(Vector3(-2,.36,-2),Vector3(2,.72,1),"bd92611e")
		k.attach(base,Vector3.ZERO,key)
	if floors>0: old_shops(base,floors)
	neon(base,"porch",Vector3(0,2.72,4.45),Vector3(1,.06,.2),"87ffce")
	lamp(base,Vector3(0,2.67,.8),"ffb75a",1.1,5)
	shadow(base,Vector3(0,0,2),7,6)

func workshop(base):
	if Kit.library.has("workshop"): Kit.instance(base,"workshop")
	else:
		var m=Kit.new()
		m.box(Vector3(0,2,-4),Vector3(9,4,.3),"85766610")
		for x in [-4,4]:
			m.box(Vector3(x,2,0),Vector3(.3,4,8),"85878110")
			m.box(Vector3(x*.99,2,4),Vector3(.43,4,.42),GUNMETAL)
			for j in 12:
				m.box(Vector3(x,2,j*.65-3.7),Vector3(.394,4,.071),"4c6163")
			m.box(Vector3(x,1,0),Vector3(.44,1.6,8),"b45230")
		m.box(Vector3(0,4,0),Vector3(9,.35,9),"ad4626")
		m.box(Vector3(0,3.5,4),Vector3(8,.45,.25),"e5b45e")
		for i in 14:
			m.box(Vector3(-3.72+i*.57,3.5,4.16),Vector3(.22,.5,.05),RUBBER,0,Vector3(0,0,-.53))
		m.attach(base,Vector3.ZERO,"workshop")
	neon(base,"works",Vector3(0,3.22,4),Vector3(2.75,.08,.29),"ffcf75")

func windsock(parent,offset,hue):
	var key="cloth_"+hue
	if not Kit.library.has(key):
		var k=Kit.new()
		for i in 18:
			var x=i*.165
			var span=.165
			for j in 4:
				var y=j*.275
				var c=Color(BONE if i in [1,2] or j==1 and i<12 else hue)
				if i==0: c=Color(GUNMETAL)
				var a=Vector3(x,y,0)
				var b=Vector3(x+span,y,0)
				var d=b+Vector3.UP*.275
				var e=a+Vector3.UP*.275
				if i==17 and j==0: b.y+=.16
				if i==17 and j==3: d.y-=.18
				k.face(a,b,d,e,Vector3.BACK,c)
		Kit.library[key]=k.bake(cloth)
	var flag=Kit.instance(parent,key,offset)
	flag.custom_aabb=AABB(Vector3(0,-.5,-.7),Vector3(3.1,1.9,1.4))
	flag.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func relay_badge(parent):
	var idx=get("towers").find(parent.position)
	if idx<0 or idx>=4: return
	var hue=["407c59","ca4a33","257392","cb8a27"][idx]
	var k=Kit.new()
	k.bar(Vector3(1.7,17.96,0),Vector3(1.7,21.62,0),.054,GUNMETAL)
	k.box(Vector3(0,3.31,.47),Vector3(2.86,.74,.08),GUNMETAL)
	k.box(Vector3(0,3.32,.526),Vector3(2.75,.64,.042),hue)
	for s in [-1,1]:
		k.box(Vector3(1.14*s,3.31,.31),Vector3(.065,1.09,.31),RUBBER)
	k.attach(parent)
	windsock(parent,Vector3(1.73,20.42,0),hue)
	sign_text(parent,Vector3(0,3.34,.562),"0%d   %s"%[idx+1,get("names")[idx].to_upper()],.206,"fff1ce")

func tower_art(parent):
	relay_badge(parent)
	if Kit.library.has("radio"): Kit.instance(parent,"radio")
	else:
		var k=Kit.new()
		for side in [-1,1]:
			for j in 9:
				var color=PAINT if j%3 else BONE
				var pos=Vector3(side,2*j,0)
				k.bar(pos,pos+Vector3.UP*2,.15,color)
				k.bar(pos,pos+Vector3(-side*2,2,0),.058,color)
				k.bar(pos,pos+Vector3(-side*2,0,0),.064,color)
				k.bar(pos,Vector3(0,2*j+2,-1.5),.079,color)
			k.bar(Vector3(side*.32,0,.33),Vector3(side*.32,18,.33),.04,"873b31")
		for i in 44: k.bar(Vector3(-.32,i*.4,.33),Vector3(.32,i*.4,.33),.026,GUNMETAL)
		k.bar(Vector3(0,0,-1.5),Vector3(0,18,-1.5),.12,GUNMETAL)
		for h in [8,17.9]:
			k.box(Vector3(0,h,0),Vector3(3.5,.24,3.5),GUNMETAL)
			for side in [-1,1]:
				k.box(Vector3(side*1.72,h+.9,0),Vector3(.09,.08,3.5),BRASS)
				for z in [-1.6,0,1.6]: k.box(Vector3(side*1.72,h+.45,z),Vector3(.08,.9,.08),BRASS)
				k.box(Vector3(side*1.4,h-1.8,-.35),Vector3(.6,2.6,.3),BONE)
		k.bar(Vector3.UP*18,Vector3.UP*22,.098,RUBBER)
		for j in 5: k.bar(Vector3(-1.3,19+j*.5,0),Vector3(1.3,19+j*.5,0),.064,PAINT)
		k.tube(Vector3(-1.2,11,0),Vector3(-2.4,11.5,0),.2,1.38,BONE,12)
		k.bar(Vector3(-2.4,11.5,0),Vector3(-3.1,11.8,0),.08,GUNMETAL)
		k.box(Vector3.UP,Vector3(1.7,2.1,.9),"384344",.08)
		k.box(Vector3(0,.58,.46),Vector3(1.4,.48,.12),RUBBER)
		for i in 6: k.box(Vector3(-.53+i*.22,.6,.53),Vector3(.095,.29,.078),BRASS)
		k.attach(parent,Vector3.ZERO,"radio")
	neon(parent,"aviation",Vector3.UP*22,Vector3(.48,.7,.48),"ff4530")
	shadow(parent,Vector3.ZERO,3,2)

func sign_text(parent,p,text,width,col,reverse=false):
	var t=Label3D.new()
	parent.add_child(t)
	t.text=text
	t.font_size=52
	t.pixel_size=width/52.
	t.modulate=Color(col)
	t.outline_size=0
	t.position=p
	t.double_sided=false
	t.visibility_range_end=42
	t.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if reverse: t.rotation.y=PI

func checkpoint(p):
	var root=Kit.node(self,p)
	var k=Kit.new()
	for x in [-1,1]:
		collider(root,Vector3(2*x,2,0),Vector3(.34,4,.35))
		k.box(Vector3(2*x,2,0),Vector3(.34,4,.48),GUNMETAL,.04)
		k.box(Vector3(2*x,.53,0),Vector3(.6,1.06,.8),"4d5456",.069)
		for j in 3:
			k.box(Vector3(2*x,j*.28+.24,0),Vector3(.62,.089,.84),BRASS)
		k.box(Vector3(x*2.18,3.92,0),Vector3(.42,.4,.58),RUBBER)
		k.bar(Vector3(2.18*x,4.,0),Vector3(2.18*x,4.4,0),.085,STEEL)
		for z in [-.253,.253]:
			neon(root,"exit",Vector3(x*2,2.33,z),Vector3(.086,2.36,.031),"80ffcd")
		k.bar(Vector3(2*x,3.17,0),Vector3(1.33*x,3.83,0),.08,BRASS)
	k.bar(Vector3(2.18,4.38,0),Vector3(2.18,6.21,0),.057,STEEL)
	k.box(Vector3.UP*4,Vector3(4.42,.77,.49),RUBBER,.055)
	k.box(Vector3.UP*4.44,Vector3(4.62,.131,.65),PAINT,.04)
	k.box(Vector3.UP*3.61,Vector3(3.15,.11,.53),"506069")
	neon(root,"exithead",Vector3.UP*3.526,Vector3(2.62,.056,.26),"71ffcc")
	k.attach(root)
	for d in [-1,1]: sign_text(root,Vector3(0,4,.267*d),"ЭВАКУАЦИЯ   07",.395,"aaffe1",d<0)
	lamp(root,Vector3.UP*3.08,"55ffb3",2.3,5.8)
	windsock(root,Vector3(2.2,4.98,0),"d9632c")
	fast_sign(Vector3(4.65,0,-5),false)
	fast_sign(Vector3(-4.71,0,-108),true)

func fast_sign(p,city):
	var root=Kit.node(self,p)
	var k=Kit.new()
	for x in [-1,1]:
		k.bar(Vector3(x*.87,0,0),Vector3(x*.87,2.77,0),.065,STEEL)
	k.box(Vector3(0,2.29,0),Vector3(3,1.03,.146),BONE,.045)
	k.box(Vector3(0,2.29,.082),Vector3(2.93,.949,.044),"184449",.015)
	k.box(Vector3(0,1.536,0),Vector3(2.78,.4,.14),PAINT,.036)
	k.attach(root)
	sign_text(root,Vector3(0,2.5,.127),"СЕВЕР     0,1 КМ" if not city else "СЕВЕРНЫЙ",.251,"e0e8d9")
	sign_text(root,Vector3(0,2.08,.127),"МИРА    →    64 М" if not city else "КВАРТАЛ",.249,"e0e8d9")
	sign_text(root,Vector3(0,1.54,.083),"КОРДОН    /    07",.185,"ffeabd")
	root.rotation.y=-.36 if not city else .27

func dressing(p):
	var stand=Kit.node(self,p)
	var k=Kit.new()
	for j in 13:
		k.box(Vector3(j*.376-2.25,.56,-.512),Vector3(.36,1.05,.12),"83412b" if j%3==0 else "995731")
	k.box(Vector3(0,1.109,0),Vector3(5.29,.094,1.32),"513d34",.031)
	for s in [-1,1]:
		k.box(Vector3(2.18*s,.6,-.6),Vector3(.12,1.05,.105),DARK)
		k.bar(Vector3(3*s,3.38,-.05),Vector3(s*2.27,3.96,-.05),.084,GUNMETAL)
		k.box(Vector3(s*1.65,.563,-.6),Vector3(.202,.75,.094),BRASS,0,Vector3(0,0,-s*.41))
		k.box(Vector3(s*1.71,.563,-.6),Vector3(.75,.18,.094),BRASS,0,Vector3(0,0,-s*.41))
		k.box(Vector3(s*1.8,1.483,0),Vector3(.82,.68,.8),"4b5c51",.046)
		for j in [-1,1]: k.box(Vector3(s*1.8+j*.24,1.49,0),Vector3(.11,.7,.83),RUBBER)
	k.box(Vector3(0,.611,-.62),Vector3(2.19,.63,.08),DARK,.027)
	k.box(Vector3(0,3.55,-1.98),Vector3(4.44,.8,.115),GUNMETAL,.046)
	k.box(Vector3(0,3.55,-2.05),Vector3(4.34,.71,.064),"763421",.025)
	sign_text(stand,Vector3(0,.61,-.677),"ОБМЕН",.36,"ffde99",true)
	sign_text(stand,Vector3(0,3.55,-2.091),"ПРИВАЛ    07",.479,"ffdfae",true)
	for x in [-1,1]:
		k.box(Vector3(x*1.36,3.98,-1.54),Vector3(.053,.62,1.01),RUBBER)
	for i in 16:
		k.box(Vector3(i*.44-3.3,4.09,0),Vector3(.424,.26,5.08),PAINT if i%2 else "e8b66f")
	for x in [-1,1]:
		var last=Vector3(x*2.97,3.74,-.66)
		for j in range(1,12):
			var next=Vector3(x*(2.97+.969*j),3.74-1.15*sin(j*PI/11.),-.66)
			k.bar(last,next,.02,DARK,4)
			k.box(next-Vector3.UP*.076,Vector3(.08,.178,.08),DARK)
			neon(stand,"fairy",next-Vector3.UP*.226,Vector3(.115,.139,.115),"ffdf87")
			last=next
		lamp(stand,Vector3(6.85*x,2.24,-1.1),"ff933a",2.05,7)
		lamp(stand,Vector3(13*x,2.51,-.6),"ffc075",1.56,5.9)
	lamp(stand,Vector3(0,2.4,-1.62),"ffb664",2.35,6.55)
	k.attach(stand)
	shadow(stand,Vector3.ZERO,4.8,2.62)

const STEEL="596369"
const DARK="222929"
func collider(parent,p,size):
	var base=StaticBody3D.new()
	parent.add_child(base)
	base.add_to_group("cover")
	base.position=p
	var hit=CollisionShape3D.new()
	hit.shape=BoxShape3D.new()
	hit.shape.size=size
	base.add_child(hit)


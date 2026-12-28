# Passenger version of the rescue helicopter. The port side is built around
# an actual opening, with a sliding rail and a lit, recessed cabin.
extends Node3D
const K=preload("res://art/mesh.gd")
const IVORY="e8e1cdeb"
const DARK="242930"
const STEEL="696d68d1"
const GLASS="263f4ab8"
const RUBBER="171b20"
var hatch
var rotor
var tail
var strobe
var lamp
var cone
var lamp_rig

func build(second,detailed):
	var paint="16776eeb" if second else "e04523eb"
	var m=K.new()
	var inside=K.new()
	var door=K.new()
	# Uniform forward section for the instrument deck. The lip lands at z=-1.
	m.loft(Vector3(0,0,-1.8),[[-.99,.61,.65,.15],[-.8,.99,1.05,.2],[-.37,1.19,1.43,.06],[.05,1.18,1.45,.06],[.75,1.04,1.08,.1],[.99,.74,.84,.16]],IVORY,28)
	m.oval(Vector3(0,.29,-1.98),Vector3(1.16,.77,1.37),GLASS,32)
	m.loft(Vector3(0,0,1.69),[[-1.,.81,.48,-.12],[-.64,1.07,.86,-.03],[.32,1.12,.95,.0],[.88,.89,.73,-.06],[1.,.74,.51,0]],IVORY,24)
	m.box(Vector3(0,-.87,.06),Vector3(2.25,.28,2.63),IVORY,.114)
	m.box(Vector3(0,.95,.04),Vector3(2.26,.26,2.64),IVORY,.108)
	m.box(Vector3(1.057,0,0),Vector3(.17,1.78,2.56),paint,.06)
	m.oval(Vector3(0,1.08,.42),Vector3(.87,.47,1.64),paint,20)
	m.bar(Vector3(0,1.1,.21),Vector3(0,1.86,.21),.119,STEEL,12)
	m.bar(Vector3(0,1.72,.21),Vector3(0,1.91,.21),.26,DARK,12)
	inside.box(Vector3(0,-.699,0),Vector3(2.18,.065,2.46),DARK)
	inside.box(Vector3(.88,.015,.05),Vector3(.27,1.62,2.35),"161f26",.065)
	for z in [-.576,.315]:
		inside.box(Vector3(.63,.17,z),Vector3(.25,.83,.759),"484b45",.08)
		inside.box(Vector3(.349,-.225,z),Vector3(.716,.115,.759),"3c4540",.05)
		inside.box(Vector3(.532,.653,z),Vector3(.21,.246,.469),RUBBER,.047)
		inside.bar(Vector3(.472,.49,z-.196),Vector3(.251,-.144,z+.097),.034,DARK)
		inside.box(Vector3(.257,-.139,z+.094),Vector3(.07,.101,.123),STEEL,.018)
	inside.bar(Vector3(-.925,.69,-.968),Vector3(-.925,.69,.962),.032,"e49d39")
	var cabin=OmniLight3D.new()
	add_child(cabin)
	cabin.position=Vector3(-.531,.532,.043)
	cabin.omni_range=2.185
	cabin.light_color=Color("ffb156")
	cabin.light_energy=.91
	var uplight=K.new()
	uplight.box(Vector3(-.71,.764,.016),Vector3(.172,.047,.714),IVORY)
	uplight.attach(self,Vector3.ZERO,"",K.glow("ffda8f"))
	for j in 11:
		inside.box(Vector3(-.886,-.661,-.85+j*.17),Vector3(.39,.017,.025),STEEL)
	for z in [-1.04,1.04]:
		m.box(Vector3(-1.052,.04,z),Vector3(.176,1.75,.23),paint,.034)
		m.bar(Vector3(-1.195,-.45,z),Vector3(-1.195,.64,z),.034,"fab44b")
		for y in [-.451,.64]: m.bar(Vector3(-1.195,y,z),Vector3(-1.,y,z),.032,STEEL)
		m.bar(Vector3(-1.11,-.84,z),Vector3(-1.49,-1.21,z),.045,STEEL)
	m.box(Vector3(-1.44,-1.194,0),Vector3(.21,.063,2.13),STEEL,.022)
	m.box(Vector3(-1.55,-1.192,0),Vector3(.02,.056,2.09),"e1a639")
	m.box(Vector3(-1.154,.854,.76),Vector3(.08,.118,3.57),DARK,.02)
	inside.attach(self)
	hatch=K.node(self)
	for s in [-1.,1.]:
		var part=door if s<0 else m
		var x=-1.246 if s<0 else 1.137
		part.box(Vector3(x,-.035,0),Vector3(.11,1.691,2.05),paint,.048)
		part.box(Vector3(x+s*.058,-.443,0),Vector3(.022,.586,.154),IVORY)
		part.box(Vector3(x+s*.063,-.443,0),Vector3(.024,.154,.586),IVORY)
		for z in [-.445,.445]:
			part.box(Vector3(x+s*.044,.29,z),Vector3(.059,.75,.808),RUBBER,.027)
			part.box(Vector3(x+s*.064,.29,z),Vector3(.066,.662,.73),GLASS,.029)
		for z in [-.926,.926]:
			for j in 9:
				part.bar(Vector3(x,-.716+j*.17,z),Vector3(x+s*.063,-.716+j*.17,z),.0123,STEEL,6)
		part.box(Vector3(x+s*.057,-.168,-.684),Vector3(.041,.103,.297),DARK,.012)
		part.box(Vector3(x+s*.09,-.16,-.684),Vector3(.04,.04,.22),STEEL,.012)
		m.bar(Vector3(s*.63,.965,-2.05),Vector3(s*.83,.055,-2.926),.038,IVORY)
		m.bar(Vector3(s*.14,-.149,-3.219),Vector3(s*.56,.355,-3.201),.015,DARK)
		m.bar(Vector3(s*1.098,-1.578,-2.02),Vector3(s*1.098,-1.578,2.05),.073,RUBBER,12)
		m.bar(Vector3(s*1.098,-1.578,-2.02),Vector3(s*1.098,-1.24,-2.52),.071,RUBBER,12)
		for z in [-1.18,1.16]:
			m.bar(Vector3(s*.515,-.75,z),Vector3(s*1.098,-1.59,z),.083,STEEL,10)
			m.bar(Vector3(s*1.098,-1.574,z-.15),Vector3(s*1.098,-1.574,z+.15),.084,STEEL,12)
		m.bar(Vector3(s*.49,1.096,.94),Vector3(s*.54,1.123,2.192),.222,STEEL,16)
		m.bar(Vector3(s*.54,1.123,2.192),Vector3(s*.54,1.123,2.213),.184,RUBBER,16)
		for j in 6:
			m.box(Vector3(s*.866,1.096,.24+j*.094),Vector3(.058,.26,.053),DARK)
		var nav=K.new()
		nav.oval(Vector3(s*1.056,.741,-1.213),Vector3(.065,.059,.108),IVORY)
		nav.attach(self,Vector3.ZERO,"",K.glow("fb4e3f" if s<0 else "53f8b4"))
	m.bar(Vector3(0,1.036,-1.94),Vector3(0,.78,-3.058),.044,IVORY)
	m.bar(Vector3(0,.78,-3.058),Vector3(0,-.14,-3.338),.044,IVORY)
	m.tube(Vector3(0,.21,1.75),Vector3(0,.812,7.136),.66,.179,paint,16)
	m.box(Vector3(0,1.413,6.88),Vector3(.19,2.72,.74),IVORY,.079,Vector3(.37,0,0))
	m.box(Vector3(0,2.219,7.19),Vector3(.206,.45,.76),paint,.028,Vector3(.37,0,0))
	m.box(Vector3(0,.888,5.66),Vector3(3.213,.09,.622),DARK,.035)
	for j in 3:
		var a=Vector3(0,.21,1.75).lerp(Vector3(0,.812,7.136),.54+.065*j)
		m.tube(a,a+Vector3(0,.02,.18),.422-.031*j,.406-.031*j,IVORY,16)
	m.attach(self)
	door.attach(hatch)
	var number=Label3D.new()
	number.text="08" if second else "07"
	number.font_size=96
	number.pixel_size=.004
	number.outline_size=0
	number.position=Vector3(-1.324,-.49,.654)
	number.rotation.y=-PI*.5
	hatch.add_child(number)
	rotor=K.node(self,Vector3(0,1.862,.21))
	tail=K.node(self,Vector3(-.24,1.41,6.966))
	var blades=K.new()
	var fan=K.new()
	for i in 4:
		blades.pivot=Transform3D(Basis(Vector3.UP,i*PI*.5),Vector3.ZERO)
		blades.bar(Vector3.ZERO,Vector3.RIGHT*.9,.075,STEEL)
		blades.box(Vector3(3.336,0,0),Vector3(5.84,.061,.279),DARK)
		blades.box(Vector3(6.13,0,0),Vector3(.267,.068,.283),"fcd36b")
		fan.pivot=Transform3D(Basis(Vector3.RIGHT,i*PI*.5),Vector3.ZERO)
		fan.box(Vector3(0,.533,0),Vector3(.049,1.012,.148),DARK)
		fan.box(Vector3(0,1.007,0),Vector3(.054,.13,.152),paint)
	blades.attach(rotor)
	fan.attach(tail)
	var bulb=K.new()
	bulb.oval(Vector3.ZERO,Vector3(.108,.096,.108),IVORY)
	strobe=bulb.attach(self,Vector3(0,2.722,7.407),"",K.glow("ff4427"))
	lamp_rig=K.node(self,Vector3(0,-.935,-1.69))
	bulb.attach(lamp_rig,Vector3.ZERO,"",K.glow("fffbd5"))
	lamp=SpotLight3D.new()
	lamp.light_color=Color("fff1ca")
	lamp.light_energy=8.
	lamp.spot_angle=17.
	lamp.spot_range=40.
	lamp.spot_attenuation=.57
	lamp_rig.add_child(lamp)
	if detailed:
		# Light falloff is encoded into the beam from its core to the ground.
		var veil=K.new()
		for i in 28:
			var p=Vector3.RIGHT.rotated(Vector3.FORWARD,TAU*i/28.)
			var q=Vector3.RIGHT.rotated(Vector3.FORWARD,TAU*(i+1)/28.)
			for j in 3:
				var end=Vector3.FORWARD*27.
				var r=3.5+j*1.78
				veil.face(p*.11,q*.11,end+q*r,end+p*r,p,Color(1.,.95,.8,.031))
				veil.c[-1].a=0.
				veil.c[-2].a=0.
		var mat=StandardMaterial3D.new()
		mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.vertex_color_use_as_albedo=true
		cone=veil.attach(lamp_rig,Vector3.ZERO,"",mat)
		cone.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func fly(t,p,angle,opening,spot):
	position=p
	rotation=angle
	rotor.rotation.y=t*25.4
	tail.rotation.x=-t*59.2
	strobe.visible=fmod(t,1.07)<.153
	hatch.position.z=opening*2.04
	lamp_rig.visible=spot!=null
	if spot!=null:
		var ray=spot-lamp_rig.global_position
		lamp_rig.look_at(spot,Vector3.RIGHT if absf(ray.normalized().y)>.97 else Vector3.UP)
		if cone: cone.scale=Vector3.ONE*clampf(ray.length()/27.,.038,1.)

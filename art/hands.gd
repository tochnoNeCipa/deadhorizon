extends Node3D
const Kit=preload("res://art/mesh.gd")
const BLACK="17202a"
const GUN="313e4a"
const BLUE="506070"
const LIGHT="85929a"
const TAN="b78446"
const WOOD="803b24"
const STRIPE="e57432"
const DOT="52ffd9"
const LENGTH=[.286,.693,.605,.798,.645]
var bow=preload("res://art/bow.gd").new()
var aim=0.
var toss=0.
var models=[]
var slides=[]
var mags=[]
var muzzle
var effect
var gloves=[]
var arms=[]
var mat=ShaderMaterial.new()
var held=0
var sway=Vector2.ZERO
var phase=0.0
var weight=0.0
var sprint=0.0
var draw_time=.0
var punch=0.0
var kick_time=2.0
var roll=0.0
var fall=0.0
var vprev=0.
var breath=0.
var reduced=false
var inspect_time=0.0

func _ready():
	mat.shader=preload("res://art/first_person.gdshader")
	for i in 4:
		build(i)
	add_child(bow)
	bow.assemble(mat)
	models.append(bow)
	for side in [-1,1]:
		var glove=Kit.new()
		glove.oval(Vector3.ZERO,Vector3(.058,.058,.079),"393a35",16)
		glove.box(Vector3(.049*side,.008,.01),Vector3(.024,.091,.098),"575340",.011)
		for j in 4:
			glove.oval(Vector3(.055*side,.029,-.046+j*.026),Vector3(.018,.025,.013),"232a2a")
			glove.box(Vector3(-.023*side,.024,-.063+j*.03),Vector3(.075,.048,.026),"25282b",.009)
		glove.tube(Vector3(.021*side,.018,.029),Vector3(.04*side,.064,-.04),.032,.021,"6a5b46")
		glove.box(Vector3(.06*side,-.012,.036),Vector3(.016,.024,.032),STRIPE,.004)
		gloves.append(glove.attach(self,Vector3.ZERO,"",mat))
		var arm=Kit.new()
		arm.tube(Vector3.ZERO,Vector3.BACK,.068,.092,"485856",9)
		for j in range(3):
			arm.bar(Vector3.BACK*(.085+j*.093),Vector3.BACK*(.15+j*.093),.076,["202b35","c67732","263137"][j],9)
		arm.tube(Vector3.BACK*.41,Vector3.BACK*.71,.083,.103,"586657",9)
		arm.bar(Vector3.BACK*.72,Vector3.BACK*.78,.104,"343839",9)
		arms.append(arm.attach(self,Vector3.ZERO,"",mat))
	var blaze=Kit.new()
	for i in 7:
		var dir=Vector3(cos(i*TAU/7),sin(i*TAU/7),-.45)
		blaze.tube(Vector3.ZERO,dir*(.139 if i%2 else .083),.031,.0,"ffcf45",5)
	blaze.tube(Vector3.BACK*.04,Vector3.FORWARD*.35,.076,0.,"fff69e",8)
	muzzle=blaze.attach(self,Vector3.ZERO,"",Kit.glow("ffdd82"))
	effect=OmniLight3D.new()
	add_child(effect)
	effect.omni_range=4.0
	effect.light_color=Color("ffab52")
	effect.light_cull_mask=1
	effect.shadow_enabled=false
	for m in find_children("*","MeshInstance3D",true,false):
		m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.layers=2
	equip(0)
	draw_time=0.0

func build(i):
	var mount=Kit.node(self)
	models.append(mount)
	var body=Kit.new()
	var action=Kit.new()
	var clip=Kit.new()
	var long=i!=0
	var accent=[GUN,WOOD,"91764d","537064"][i]
	var length=LENGTH[i]
	var main=action if i==0 else body
	body.box(Vector3(0,-.086,.03),Vector3(.056,.16,.081),BLACK,.01,Vector3(-.18,0,0))
	body.box(Vector3(0,-.026,-.046),Vector3(.059,.053,.203),accent,.009)
	body.box(Vector3(0,-.077,-.059),Vector3(.029,.008,.106),GUN)
	body.box(Vector3(0,-.057,-.098),Vector3(.03,.052,.012),BLACK)
	body.box(Vector3(0,-.065,-.04),Vector3(.015,.038,.014),LIGHT,.002,Vector3(.51,0,0))
	if long:
		body.box(Vector3(0,.0,-.064),Vector3(.088,.099,.33),GUN,.013)
		body.box(Vector3(0,.035,-.061),Vector3(.091,.055,.32),accent,.01)
		body.box(Vector3(0,-.03,.155),Vector3(.071,.092,.15),BLACK,.012)
		body.bar(Vector3(0,.005,-.16),Vector3(0,.005,-length),.023,BLACK,12)
		body.bar(Vector3(0,.005,-length+.068),Vector3(0,.005,-length),.033,GUN,12)
		for j in 3:
			var t=-length+.019*j+.009
			body.bar(Vector3(0,.005,t),Vector3(0,.005,t+.007),.034,BLACK,10)
		for s in [-1,1]:
			for z in [-.185,-.021,.069]:
				body.bar(Vector3(s*.043,.035,z),Vector3(s*.049,.035,z),.006,LIGHT,12)
				body.bar(Vector3(s*.049,.035,z),Vector3(s*.05,.035,z),.003,BLACK,6)
			for j in 7:
				body.box(Vector3(.046*s,.014,-.14+j*.016),Vector3(.009,.017,.008),GUN,.002)
		for j in 11: body.box(Vector3(0,.065,.071-j*.024),Vector3(.062,.016,.013),BLACK,.003)
		for side in [-1,1]:
			body.box(Vector3(.046*side,.014,-.095),Vector3(.006,.025,.123),BLACK)
			for j in 4:
				body.box(Vector3(.046*side,-.018,.028-j*.031),Vector3(.007,.027,.014),BLUE)
			body.bar(Vector3(side*.035,-.02,.05),Vector3(side*.05,-.02,.05),.009,LIGHT)
		if i==1:
			body.bar(Vector3(0,-.048,-.13),Vector3(0,-.048,-.61),.023,GUN)
			action.box(Vector3(0,-.041,-.401),Vector3(.09,.081,.212),WOOD,.016)
			for j in 8:
				action.box(Vector3(0,-.041,-.488+.024*j),Vector3(.093,.085,.009),"462a22",.004)
			for j in 5:
				var z=-.03*j
				body.bar(Vector3(-.053,-.017,z),Vector3(-.053,.062,z),.014,"bb4129",8)
				body.bar(Vector3(-.053,.05,z),Vector3(-.053,.064,z),.015,BRASS,8)
			clip.bar(Vector3(0,-.078,-.15),Vector3(0,-.078,-.23),.018,"ac442b")
		else:
			body.box(Vector3(0,0,-.349),Vector3(.085,.093,.25),accent,.018)
			for j in 7:
				body.box(Vector3(0,.041,-.25-.029*j),Vector3(.078,.023,.016),BLACK)
				body.box(Vector3(0,-.012,-.25-.029*j),Vector3(.087,.02,.015),GUN)
			action.bar(Vector3(.018,.024,-.075),Vector3(.091,.024,-.075),.009,BLUE)
			action.bar(Vector3(.091,.024,-.085),Vector3(.091,.024,-.061),.015,BLACK)
			clip.box(Vector3(0,-.147,-.145),Vector3(.067,.206,.098),BLACK,.009,Vector3(.14,0,0))
			for j in 5: clip.box(Vector3(0,-.105-.025*j,-.14-.003*j),Vector3(.07,.013,.103),GUN,.003)
			clip.box(Vector3(0,-.213,-.154),Vector3(.073,.026,.108),STRIPE)
	else:
		action.box(Vector3(0,.027,-.086),Vector3(.073,.085,.311),BLUE,.013)
		action.bar(Vector3(0,.027,-.21),Vector3(0,.027,-length),.026,BLACK,10)
		action.box(Vector3(0,.026,.069),Vector3(.055,.048,.011),BLACK,.004)
		action.box(Vector3(0,.068,-.071),Vector3(.052,.008,.085),BLACK,.003)
		action.box(Vector3(0,.07,-.076),Vector3(.047,.008,.067),GUN,.003)
		for j in 7:
			action.box(Vector3(0,.023,.046-j*.011),Vector3(.075,.059,.004),BLACK,0,Vector3(-.21,0,0))
		clip.box(Vector3(0,-.11,.029),Vector3(.047,.138,.069),GUN,.009)
		clip.box(Vector3(0,-.175,.046),Vector3(.065,.017,.088),STRIPE,.006)
	if i==3:
		for z in [.025,-.13]:
			body.box(Vector3(0,.091,z),Vector3(.052,.045,.036),BLACK,.004)
			body.bar(Vector3(0,.136,z-.012),Vector3(0,.136,z+.012),.057,GUN,12)
		body.bar(Vector3(0,.136,.124),Vector3(0,.136,-.276),.046,BLACK,16)
		for z in [.124,-.234]:
			body.bar(Vector3(0,.136,z-.057),Vector3(0,.136,z),.062,GUN,16)
			body.bar(Vector3(0,.136,z-.051),Vector3(0,.136,z-.044),.063,BRASS,16)
		body.bar(Vector3(0,.136,.124),Vector3(0,.136,.127),.05,"285463",16)
		body.bar(Vector3(0,.136,.127),Vector3(0,.136,.129),.041,"132f44",16)
		body.bar(Vector3(0,.166,-.069),Vector3(0,.21,-.069),.029,GUN,12)
	elif i==2:
		body.box(Vector3(0,.081,.003),Vector3(.096,.038,.078),GUN,.009)
		for side in [-1,1]:
			body.box(Vector3(.039*side,.129,0),Vector3(.012,.076,.05),BLACK,.004)
		body.box(Vector3(0,.165,0),Vector3(.084,.012,.05),BLACK,.005)
		body.box(Vector3(0,.09,.044),Vector3(.067,.012,.011),STRIPE)
	else:
		for side in [-1,1]:
			main.box(Vector3(.023*side,.079,.042),Vector3(.021,.025,.031),BLACK,.004)
			main.box(Vector3(.023*side,.082,.059),Vector3(.009,.009,.003),DOT)
	if i!=3:
		main.box(Vector3(0,.05,-length+.068),Vector3(.02,.073,.023),BLACK,.003)
		main.box(Vector3(0,.088,-length+.068),Vector3(.011,.021,.01),DOT)
	if i==1: body.box(Vector3(0,.067,-.402),Vector3(.016,.012,.37),GUN)
	body.attach(mount,Vector3.ZERO,"",mat)
	slides.append(action.attach(mount,Vector3.ZERO,"",mat))
	mags.append(clip.attach(mount,Vector3.ZERO,"",mat))

const BRASS="dd9d37"

func equip(i):
	for j in models.size(): models[j].visible=j==i
	held=i
	aim=0.
	toss=0.
	inspect_time=0.0
	draw_time=.36
	kick_time=2.0
	muzzle.visible=false
	effect.visible=false
	punch=0.0

func shoot(melee):
	if melee:
		punch=.44
	else:
		kick_time=0.
		roll=randf_range(-.03,.03)

func look(delta):
	sway=(sway+delta*.00068).limit_length(.058)

func animate(dt,g,moving,running):
	if g.driving or g.loading>0 or g.cam.fov<60 or kick_time<.15 or punch>.23:
		inspect_time=0.
	inspect_time=maxf(0.,inspect_time-dt)
	var grounded=g.hero.is_on_floor()
	var velocity=g.hero.velocity.y
	var amplitude=.14 if reduced else 1.0
	if grounded and vprev< -3: fall=clampf(-vprev*.005,0.,.083)
	vprev=velocity
	fall=lerpf(fall,0,dt*10)
	kick_time+=dt
	breath+=dt*2.31
	draw_time=maxf(0,draw_time-dt)
	punch=maxf(0,punch-dt)
	weight=lerpf(weight,1.0 if moving and grounded else 0.,dt*9)
	toss=maxf(0.,toss-dt)
	aim=move_toward(aim,1. if g.bow_aim else 0.,dt*7.)
	amplitude*=lerpf(1.,.43,g.stance)*(1.-aim*.89)
	sprint=lerpf(sprint,1.0 if running and kick_time>.34 and punch==0 and g.loading==0 else 0.,dt*10)
	phase+=(14.7 if running else lerpf(9.6,6.1,g.stance))*dt*weight
	sway=sway.lerp(Vector2.ZERO,dt*9)
	var enter=smoothstep(0.,.36,draw_time)
	var u=1.-g.loading
	var tilt=smoothstep(0.,.23,u)*(1.-smoothstep(.72,1.,u))
	var taking=smoothstep(.05,.26,u)*(1.-smoothstep(.69,.93,u))
	var leave=smoothstep(.24,.44,u)*(1.-smoothstep(.49,.7,u))
	var hit=sin(punch*PI/.44)
	var snap=[1.,1.52,.58,1.65,.34][held]*exp(-kick_time*16.)*(1.-exp(-kick_time*160.))
	var recoil=snap*clamp(cos(kick_time*15.),-.6,1.)
	var y=sin(phase*2.)*.008*weight+sin(breath)*.002
	var x=sin(phase)*weight*.018
	if held!=4:
		var slide=slides[held]
		slide.position.z=0.0
		if held==1:
			slide.position.z=.113*smoothstep(.15,.33,kick_time)*(1.-smoothstep(.34,.49,kick_time))
		else:
			slide.position.z=.078*snap
			if held==0 and g.mag==0 and u>.93: slide.position.z=.044
		mags[held].position=Vector3(-.095,-.315,.096)*leave
		mags[held].rotation.z=-leave*.43
	if held==4: tilt*=.53
	var hold=Vector3(.184,-.162,-.516) if held==0 else Vector3(.213,-.213,-.541)
	if held==4: hold=Vector3(.148,-.184,-.482)
	position=hold+Vector3(x-sway.x,-fall+y+sway.y-clampf(velocity*.003,-.02,.02),0)*amplitude
	position+=Vector3(-.05*tilt-.16*hit,.068*tilt-.195*enter-.047*sprint+.116*hit,.092*recoil+.114*tilt-.245*hit*hit)
	rotation=Vector3(.033+.198*recoil-.44*enter+.19*tilt-.17*sprint-.089*hit,.207+.41*hit+.43*tilt+.36*sprint+enter*.57,-.04-.73*tilt+roll*snap-.31*sprint)
	rotation+=amplitude*Vector3(sway.y*1.6+y*.78,sway.x*1.5,x*2.15-.04*g.down(KEY_D)+.04*g.down(KEY_A))
	if held==4:
		position=position.lerp(Vector3(0.,-.111,-.474+.04*recoil),aim)
		rotation=rotation.lerp(Vector3(.037*recoil,0,0),aim)
	position.y-=sin(toss*PI/.48)*.093
	if inspect_time>0:
		var elapsed=2.05-inspect_time
		var show=smoothstep(0.,.35,elapsed)*smoothstep(0.,.36,inspect_time)
		var turn=smoothstep(.64,1.36,elapsed)
		var pos=Vector3(.113,-.072,-.482) if held==0 else Vector3(.274,-.065,-.72)
		position=position.lerp(pos,show)
		rotation=rotation.lerp(Vector3(0.,1.38+.14*turn,-.49+.86*turn),show)
	var flame=kick_time<.051 and held!=4 and not quiet[held]
	muzzle.visible=flame
	effect.visible=flame
	muzzle.position=Vector3(0,.014,-LENGTH[held]-.04)
	if held==1 and not hardware.is_empty() and hardware[1][0].visible: muzzle.position.z-=.081
	if g.sidestep>0. and not reduced:
		var duck=sin(PI*g.sidestep/.245)
		position.y-=duck*.092
		rotation.z+=duck*.14*g.evade_dir.dot(g.hero.basis.x)
	muzzle.rotation.z=kick_time*41.
	muzzle.scale=Vector3.ONE*(.74+snap*.32)
	effect.position=muzzle.position
	if held==4 or quiet[held]: snap=0.
	effect.light_energy=3.8*snap
	mat.set_shader_parameter("flare",snap)
	mat.set_shader_parameter("daylight",smoothstep(-.45,.36,cos(g.clock*.024)))
	var wrist=Vector3(-.053,-.064,-.013) if held==0 else Vector3(-.042,-.066,-.352)
	if held==1: wrist.z+=slides[held].position.z
	if held!=4: wrist=wrist.lerp(Vector3(-.049,-.153,.031 if held==0 else -.142)+mags[held].position,taking)
	if held==4: wrist=bow.pose(g,u,kick_time)
	if toss>0.:
		var fling=1.-toss/.48
		var p=Vector3(-.421,.073,-.159).lerp(Vector3(-.303,.131,-.687),smoothstep(.06,.49,fling))
		wrist=wrist.lerp(p,smoothstep(.0,.18,fling)*(1.-smoothstep(.46,1.,fling)))
	for i in 2:
		var grasp=wrist if i==0 else Vector3(.033,-.096,.053)
		gloves[i].position=grasp
		gloves[i].rotation=Vector3(-.27,-.4,.26-taking*.52) if i==0 else Vector3(-.1,.22,-.06)
		var elbow=transform.affine_inverse()*(Vector3(-.24,-.42,.055) if i==0 else Vector3(.42,-.45,.076))
		var joint=grasp+Vector3(0,-.032,.046)
		arms[i].transform=Transform3D(Basis.looking_at(joint-elbow),joint)
		arms[i].scale.z=joint.distance_to(elbow)

# Small accessory surfaces stay on their moving parts through reload and inspection.
var hardware=[]
var quiet=[false,false,false,false,false]

func attachments(fitted):
	if hardware.is_empty():
		for weapon in 4:
			var row=[]
			for part in 3:
				var obj=make_accessory(weapon,part)
				obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				obj.layers=2
				row.append(obj)
			hardware.append(row)
	for i in 4:
		for j in 3: hardware[i][j].visible=(fitted[i] & (1<<j))!=0
	quiet[0]=hardware[0][0].visible
	quiet[2]=hardware[2][2].visible

func make_accessory(i,j):
	var k=Kit.new()
	var parent=models[i]
	var z=-LENGTH[i]
	if (i==0 and j==0) or (i==2 and j==2):
		if i==0: parent=slides[i]
		var y=.027 if i==0 else .005
		k.bar(Vector3(0,y,z+.023),Vector3(0,y,z-.173),.041,"2e363b",20)
		for n in 7:
			var t=z-.013-n*.023
			k.bar(Vector3(0,y,t),Vector3(0,y,t-.006),.043,"151b20",20)
		k.bar(Vector3(0,y,z-.17),Vector3(0,y,z-.179),.036,BLUE,20)
		k.bar(Vector3(0,y,z-.179),Vector3(0,y,z-.182),.017,BLACK,16)
	elif i==0 and j==1:
		parent=mags[i]
		k.box(Vector3(0,-.205,.048),Vector3(.055,.069,.075),BLACK,.009)
		k.box(Vector3(0,-.24,.048),Vector3(.061,.012,.081),TAN,.004)
	elif i==0:
		parent=slides[i]
		for s in [-1,1]:
			k.box(Vector3(.037*s,.025,-.136),Vector3(.011,.056,.146),TAN,.005)
			for t in 5: k.box(Vector3(.043*s,.039,-.092-.022*t),Vector3(.003,.021,.008),GUN,0,Vector3(-.26,0,0))
		k.box(Vector3(0,.066,-.15),Vector3(.055,.012,.118),TAN,.005)
	elif i==1 and j==0:
		k.bar(Vector3(0,.005,z+.031),Vector3(0,.005,z-.081),.035,LIGHT,18)
		for n in 4:
			var t=z-.019*n
			k.bar(Vector3(0,.005,t),Vector3(0,.005,t-.012),.036,BLACK,18)
		k.bar(Vector3(0,.005,z-.081),Vector3(0,.005,z-.082),.026,BLACK,18)
	elif i==1 and j==1:
		parent=slides[i]
		k.box(Vector3(0,-.064,-.407),Vector3(.108,.08,.221),"485859",.009)
		for t in 6: k.box(Vector3(0,-.065,-.487+.032*t),Vector3(.11,.081,.013),BLACK,.005)
	elif i==1:
		k.bar(Vector3(0,-.048,-.6),Vector3(0,-.048,-.726),.026,TAN,14)
		k.bar(Vector3(0,-.048,-.693),Vector3(0,-.048,-.734),.029,BLACK,14)
	elif i==2 and j==0:
		parent=mags[i]
		k.box(Vector3(0,-.297,-.17),Vector3(.071,.121,.098),BLACK,.008,Vector3(.23,0,0))
		for t in 4: k.box(Vector3(0,-.26-.025*t,-.161-.006*t),Vector3(.073,.011,.103),GUN,.003)
		k.box(Vector3(0,-.357,-.183),Vector3(.078,.018,.11),TAN,.005)
	elif i==2:
		k.bar(Vector3(0,.013,-.457),Vector3(0,.013,-.504),.048,BLUE,16)
		k.bar(Vector3(0,.013,-.465),Vector3(0,.013,-.477),.051,BRASS,16)
		k.bar(Vector3(0,.041,-.479),Vector3(0,.072,-.479),.022,BLACK,12)
	elif j==0:
		k.bar(Vector3(0,.136,-.286),Vector3(0,.136,-.382),.068,BLUE,24)
		for n in 4:
			var t=-.31-.018*n
			k.bar(Vector3(0,.136,t),Vector3(0,.136,t-.008),.071,BLACK,24)
		k.bar(Vector3(.04,.136,-.085),Vector3(.087,.136,-.085),.024,BRASS,16)
		k.box(Vector3(0,.15,.133),Vector3(.046,.004,.003),DOT)
		k.box(Vector3(0,.137,.133),Vector3(.004,.033,.003),DOT)
	elif j==1:
		parent=slides[i]
		k.bar(Vector3(.08,.024,-.078),Vector3(.121,-.034,-.071),.012,LIGHT)
		k.oval(Vector3(.122,-.034,-.071),Vector3(.028,.025,.031),TAN)
	else:
		parent=mags[i]
		for s in [-1,1]: k.bar(Vector3(.032*s,-.181,-.157),Vector3(.032*s,-.292,-.157),.008,TAN)
		k.bar(Vector3(-.032,-.292,-.157),Vector3(.032,-.292,-.157),.008,TAN)
	return k.attach(parent,Vector3.ZERO,"",mat)

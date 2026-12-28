# The last transmission, played on a dedicated miniature of the evacuation
# corridor. Every pose is derived from the shot clock, including the vehicles.
extends Node3D
const Airframe=preload("res://cinema/flight_airframe.gd")
const Valley=preload("res://cinema/flight_valley.gd")
const Crew=preload("res://cinema/tunnel_team.gd")
const Mira=preload("res://cinema/mira_actor.gd")
const Actor=preload("res://art/actor.gd")
const K=preload("res://art/mesh.gd")
const MINE=Valley.MINE
const REST=Vector3(0,1.655,0)
const FIRST=Vector3(-7,13,21)
const GLIDE=Vector3(-.3,3.07,2.1)
const PASS=Vector3(0,16,-53)
const WING=Vector3(19,19,-45)
var story
var lead
var escort
var land
var medic
var mira
var legs
var team=[]
var flare
var red
var list=[]

func build(g,chapter):
	story=chapter
	land=Valley.new()
	add_child(land)
	land.build(story,g.quality>0)
	lead=Airframe.new()
	add_child(lead)
	lead.build(false,g.quality>0)
	if story!="flight":
		escort=Airframe.new()
		add_child(escort)
		escort.build(true,g.quality>0)
		work_shift()
	if story=="dawn": specialists()
	legs=Actor.new().make(self,3)
	legs.spine.hide()
	mira=Mira.new()
	add_child(mira)
	mira.build()
	list=[
		{"cue":"approach","dur":3.5,"a":Vector3(-16,13,4),"b":Vector3(-10,3.54,-7),"mid":Vector3(-16,7,-5),
		 "at":FIRST,"to":GLIDE,"aim":Vector3(-1,6,8),"ease":0.,"fov":44.,"end_fov":40.,"roll":-2.,
		 "speaker":"БОРТ 07","text":"Кордон, вижу ваши огни. Иду на посадку.","delay":.62,"sfx":"radio"},
		{"cue":"skids","dur":2.5,"a":Vector3(-3.6,.32,-1.6),"b":Vector3(-2.48,.24,-2.75),
		 "at":Vector3(-1.3,1.86,.9),"to":Vector3(-1.14,.3,-1.61),"aim":Vector3(-1.19,.03,-1.75),
		 "fov":42.,"shake":.006,"speaker":"","text":"","events":[[1.78,"impact",-8.,.68],[2.05,"switch",-5.,.65]]}
	]
	if story=="dawn":
		list.append({"cue":"friends","dur":2.9,"a":Vector3(-5.44,1.23,4.67),"b":Vector3(-2.91,1.57,3.94),
			"at":Vector3(-3.5,1.21,0),"to":Vector3(-1.26,1.54,.12),"fov":36.,"end_fov":33.,
			"speaker":"ЛАДА","text":"Ян, помоги Льву. Я за вами!","sfx":"steps","events":[[1.37,"steps",-1.,1.12],[2.5,"knock",-4.,.73]]})
	var call="Больше никого не вижу. Уходим."
	if story=="second": call="Восьмой, вы у штольни? Приём."
	if story=="dawn": call="Мои на борту. Восьмой, как у вас?"
	list.append({"cue":"last","dur":3.8,"a":Vector3(-6.31,1.515,-.781),"b":Vector3(-4.31,1.51,-2.15),
		"mid":Vector3(-5.58,1.66,-1.64),"at":Vector3(-4.47,1.55,0),"to":Vector3(-1.04,1.48,.04),
		"aim":Vector3(-4.44,1.54,.01),"fov":28.,"end_fov":38.,"speaker":"МИРА","text":call,
		"events":[[.22,"radio",-6.],[1.98,"steps"],[3.46,"knock",-4.,.68]]})
	if story=="flight":
		list.append({"cue":"silence","dur":3.7,"a":Vector3(-3.74,1.73,-1.42),"b":Vector3(-3.03,1.62,.66),
			"at":Vector3(-1.17,1.45,.01),"to":Vector3(-1.28,1.35,.36),"fov":38.,"end_fov":29.,
			"speaker":"БОРТ 07","text":"Белая чайка, вы меня слышите?","sfx":"radio","events":[[1.44,"switch",-1.,.65],[2.32,"impact",-8.],[2.81,"hiss"]]})
		list.append({"cue":"empty","dur":3.5,"a":Vector3(-8.6,1.08,-5.94),"b":Vector3(-12.26,.68,1.26),
			"at":Vector3(0,1.35,0),"to":Vector3(1.5,6.8,-6.4),"aim":Vector3(0,1.35,0),"fov":44.,
			"speaker":"БОРТ 07","text":"Ответа нет. На обратный круг топлива не хватит.","sfx":"engine"})
	else:
		list.append({"cue":"signal","dur":3.7,"a":MINE+Vector3(-3.2,1.23,2.44),"b":MINE+Vector3(-5.86,1.53,1.37),
			"at":MINE+Vector3(-8.34,1.705,0),"to":MINE+Vector3(-7.62,1.66,.08),"fov":41.,"end_fov":32.,
			"speaker":"ФЕЛЬДШЕР","text":"Вот они! Дайте ещё огня, пусть нас увидят!","sfx":"hiss","events":[[.65,"switch"],[1.24,"hiss",-2.,1.4]]})
		list.append({"cue":"found","dur":3.5,"a":MINE+Vector3(-8.7,1.56,-.637),"b":MINE+Vector3(-7.81,2.54,-3.36),
			"at":MINE+Vector3(3.11,5.63,3.58),"to":MINE+Vector3(0,1.52,0),"aim":MINE+Vector3(0,1.53,0),
			"fov":46.,"speaker":"БОРТ 08","text":"Вижу красный огонь. Чайка, это за вами!","sfx":"radio","events":[[2.94,"impact",-9.,.6]]})
	if story=="dawn":
		list.append({"cue":"road","dur":3.7,"a":Vector3(-13,1.58,-39),"b":Vector3(2.81,4.47,-44.),
			"at":Vector3(3.,2.98,-28.),"to":Vector3(-4.,3.92,-28.),"fov":36.,"end_fov":40.,"roll":-1.2,
			"speaker":"КОЛОННА","text":"Замыкающий на мосту. Все пять машин вышли!","sfx":"engine","events":[[1.82,"engine",-3.,.89]]})
	else:
		list.append({"cue":"climb","dur":3.7,"a":Vector3(-11.61,10.,-29.),"b":Vector3(-12.,16.4,-68.),
			"at":Vector3(4.,8.,-11.),"to":Vector3(4.1,17.,-51.),"fov":34.,"roll":1.45,
			"speaker":"БОРТ 07" if story=="flight" else "БОРТ 08",
			"text":"Кордон, отбой. Оставляю частоту открытой." if story=="flight" else "Седьмой, мы в воздухе! Все двенадцать со мной.",
			"sfx":"radio"})
	var final_words="Если кто-нибудь услышит нас… мы на связи."
	if story=="second": final_words="Мира, у нас тут первый раз за неделю видно небо."
	if story=="dawn": final_words="Двенадцать из штольни. Колонна. Наши. Все живы."
	list.append({"cue":"break","dur":4.6,"a":Vector3(4.,21.2,-25.),"b":Vector3(-1.7,37.,-66.),
		"mid":Vector3(12.,25.,-46.),"at":Vector3(4.,17.,-54.),"to":Vector3(-19.,32.,-138.),
		"fov":40.,"end_fov":33.,"ease":.13,"speaker":"ФЕЛЬДШЕР" if story=="second" else "МИРА",
		"text":final_words,"delay":.32,"sfx":"radio"})
	return list

func specialists():
	for j in 3:
		var model=Actor.new().make(self,4)
		var pack=K.new()
		match j:
			0:
				pack.bar(Vector3(-.18,.66,.316),Vector3(.18,.66,.316),.097,"49694d",14)
				pack.bar(Vector3(-.213,.48,.252),Vector3(-.22,.91,.282),.023,"313739")
			1:
				pack.box(Vector3(0,.35,.363),Vector3(.339,.246,.14),"eb992e",.029)
				pack.box(Vector3(0,.36,.442),Vector3(.245,.102,.03),"3c4645")
			2:
				pack.box(Vector3(0,.376,.366),Vector3(.339,.291,.107),"f1e6d3",.026)
				for dims in [Vector3(.213,.057,.021),Vector3(.057,.213,.02)]:
					pack.box(Vector3(0,.376,.423),dims,"cb4328")
		pack.attach(model.spine)
		team.append(model)

func work_shift():
	medic=Crew.new()
	add_child(medic)
	medic.position=MINE
	medic.build()
	# Bring the exact helmets and faces from the underground scene outside.
	for n in medic.get_children():
		if n not in medic.people: n.hide()
	medic.hand_mic.hide()
	flare=K.node(medic.people[0].spine)
	var stick=K.new()
	stick.bar(Vector3.DOWN*.12,Vector3.UP*.18,.038,"be391d",10)
	stick.bar(Vector3.UP*.173,Vector3.UP*.224,.041,"292c2c",10)
	stick.attach(flare)
	var hot=K.new()
	hot.oval(Vector3(0,.279,0),Vector3(.078,.13,.078),"ff491b")
	hot.attach(flare,Vector3.ZERO,"",K.glow("ff5327"))
	red=OmniLight3D.new()
	red.omni_range=5.
	red.light_color=Color("ff5127")
	red.position.y=.34
	flare.add_child(red)

func shift_pose(t,is_signal,u):
	var h=smoothstep(.09,.49,u) if is_signal else 1.
	red.light_energy=(3.1+1.26*h)*(1.+.15*sin(t*32.)+.067*sin(t*43.))
	for j in medic.people.size():
		var person=medic.people[j]
		var x=-7.63-(1.-h)*.71 if j==0 else -8.97-floorf((j-1)/3.)*.99
		var stride=smoothstep(.69+.013*j,1.,u)*(.873-.031*j) if not is_signal else 0.
		x+=stride
		var z=0. if j==0 else (((j-1)%3)-1)*1.06+.192*sin(j)
		person.position=Vector3(x,.029,z)
		person.rotation.y=-PI*.5+.136*z
		person.clock=t
		person.walk=x*4.28
		person.gait=.57 if stride>0. else 0.
		person.animate(0.,0.,8.)
		person.skull.rotation.x=.231+.13*sin(t+j)
		if j<2: medic.speech(j,t,3 if is_signal else 0,u)
		if j==0:
			var grip=Vector3(-.364-.127*h,.319+.571*h+.04*sin(t*9.),-.284+.059*sin(t*3.8))
			medic.hold(person,0,grip)
			flare.position=grip
			flare.rotation.z=.44-.32*h+sin(6.*t)*.087
		elif j%3==0 or j==1:
			person.arms[1].rotation=Vector3(2.14+.22*sin(t*7.+j),0,.53+.226*sin(t*5.+j))
			person.elbows[1].rotation.x=.681

func board(t,actor,x,lane):
	var gait=clampf((-x-.61)*1.44,0.,1.)
	var climb=smoothstep(-2.1,-.69,x)
	actor.clock=t
	actor.rotation.y=-PI*.5
	actor.gait=.83*gait
	actor.walk=x*4.4
	actor.animate(0.,2.5,7.)
	actor.position=Vector3(x,.02+climb*.947,lane*(1.-climb))
	actor.spine.rotation.x-=.545*climb
	actor.spine.position.y-=.236*climb
	actor.arms[1].rotation.x+=.94*climb

func last_passenger(t,u):
	var turn=smoothstep(.325,.585,u)
	var moving=smoothstep(.397,.985,u)
	var x=-4.465+moving*3.609
	var crouch=smoothstep(-2.13,-1.01,x)
	board(t,legs,x,0.)
	legs.rotation.y=lerpf(1.278,-PI*.5,turn)
	mira.position=legs.position
	mira.position.y-=.248*crouch
	mira.position.y+=.031*sin(x*7.21)*moving
	mira.rotation.y=legs.rotation.y-PI
	var voice=smoothstep(.043,.12,u)*(1.-smoothstep(.57,.69,u))
	mira.act(t,Vector2(.084+.468*turn,.06-.24*turn),-.052,voice,.39,turn*.73,crouch*4.1)
	var sign_wave=smoothstep(.021,.123,u)*(1.-smoothstep(.235,.451,u))
	mira.reach(0,Vector3(-.274-.206*sign_wave,.824+.83*sign_wave,.146+.126*sign_wave),Vector3(1.12-2.4*sign_wave,0,.27))
	mira.reach(1,Vector3(.26,.92+.461*crouch,.186+.291*crouch),Vector3(1.33-.916*crouch,0,-.13))

func pose(t,i,u):
	var cue=list[i].cue
	var turn=Vector3.ZERO
	var p=REST
	var door=0.
	var second_door=0.
	var target=null
	var near_dust=.66
	var far_dust=0.
	var q=MINE+REST
	var turn2=Vector3.ZERO
	var look2=null
	var k=smoothstep(0.,1.,u)
	var wide=cue in ["climb","road","break"]
	mira.visible=cue=="last" or cue=="silence"
	legs.visible=cue=="last"
	for j in team.size():
		var x=-3.46+u*5.46-1.24*j
		team[j].visible=cue=="friends" and x<-.583
		if team[j].visible: board(t,team[j],x,-.358+j*.352)
	if medic:
		medic.visible=cue in ["signal","found"]
		escort.visible=cue=="found" or wide
		if medic.visible: shift_pose(t,cue=="signal",u)
	match cue:
		"approach":
			p=FIRST.bezier_interpolate(Vector3(-3.,8.33,12.4),Vector3(-.76,5.05,6.03),GLIDE,u)
			turn=Vector3(.12-.037*u,-.403+.302*u,.12*(1.-u))
			target=Vector3(4.*sin(t*1.88),0.,-6.+5.*k)
			near_dust=.021+.83*k
		"skids":
			var down=pow(maxf(0.,1.-u/.754),2.)
			p=REST.lerp(GLIDE,down)
			turn=Vector3(.083,-.101,0.)*down
			door=smoothstep(.796,1.,u)
		"friends","last":
			door=1.
			if cue=="last": last_passenger(t,u)
		"silence":
			door=1.-smoothstep(.284,.645,u)
			# She turns back toward the runway, then rests her hand on the overhead rail.
			mira.rotation.y=-1.16
			mira.position=Vector3(-.461,.583,-.027)
			mira.act(t,Vector2(-.137+u*.24,-.148+.194*u),-.073,0.,.76,.02,.637)
			var rail=Vector3(-.925,2.345,-.076)
			mira.reach(0,mira.transform.affine_inverse()*rail,Vector3(-.83,.18,.38))
			mira.reach(1,Vector3(.21,1.03,.294),Vector3(.44,.13,0.))
		"empty":
			p=REST+Vector3(1.5,5.16,-6.4)*u*u
			turn=Vector3(-.143*k,-.21*k,-.061*k)
			near_dust=.716-.382*k
		"found":
			var left=pow(maxf(0.,1.-u/.85),2.)
			q+=Vector3(3.11,5.72,3.58)*left
			turn2=Vector3(.119,.432,-.057)*left
			look2=MINE+Vector3(-6.68+2.43*k,0.,-.451)
			far_dust=.24+.48*k
			second_door=smoothstep(.837,.999,u)
		"climb","road":
			p=Vector3(1.5,6.815,-6.4).lerp(PASS,u)
			q=Vector3(53.,9.,-43.).lerp(WING,u)
			turn=Vector3(-.115,-.068+.168*u,.132*sin(u*PI))
			turn2=Vector3(-.129,1.37-.83*k,-.14)
			near_dust=.28*(1.-k)
		"break":
			p=PASS.bezier_interpolate(Vector3(-4.,21.,-74.),Vector3(-13.,31.,-104.),Vector3(-26.,35.,-132.),u)
			q=WING.bezier_interpolate(Vector3(10.,22.,-65.),Vector3(6.,28.,-92.),Vector3(-8.,30.,-119.),u)
			turn=Vector3(-.073,.106+.31*k,.185*sin(PI*u))
			turn2=Vector3(-.086,.54-.17*sin(PI*u),-.146+.223*k)
			near_dust=0.
	lead.fly(t,p,turn,door,target)
	if escort and escort.visible: escort.fly(t+.26,q,turn2,second_door,look2)
	land.animate(t,near_dust,far_dust,cue,u)

extends Node3D

# All positions in the camp's local frame, with the fronts facing the market.
const Kit=preload("res://art/mesh.gd")
const STEEL="879497d1"
const IRON="344147d1"
const DECK="6c5140"
const DARK="182330"
const WHITE="efebd7"
const RUBBER="212326"
const SIGNAL=["ff806e","ffc567","73ede8"]
const CANVAS=["98433e","b97130","306378"]
const TITLE=["ЛАЗАРЕТ","АВТОСЕРВИС","ДОЗОР"]
var g
var posts=[null,null,null,null]
var waiting=[]
var search
var beam
var signal_light

func setup(game):
	g=game
	set_physics_process(false)

func sync(built,delivered):
	for i in 4:
		var active=delivered if i==3 else i in built
		if active and posts[i]==null:
			if i==3: radio()
			else: post(i)
		elif not active and posts[i]!=null:
			posts[i].queue_free()
			posts[i]=null
			if i==3:
				search=null
				beam=null
				signal_light=null
	set_physics_process(search!=null or not waiting.is_empty())

# A parked vehicle can overlap a new bench on the first visit.
# Give it time to leave before enabling this station's collision.
func solid(parent,p,s):
	var obstacle=StaticBody3D.new()
	obstacle.collision_layer=0
	parent.add_child(obstacle)
	obstacle.add_to_group("cover")
	obstacle.position=p
	var col=CollisionShape3D.new()
	col.shape=BoxShape3D.new()
	col.shape.size=s
	obstacle.add_child(col)
	waiting.append(obstacle)

func _physics_process(_d):
	for j in range(waiting.size()-1,-1,-1):
		var body=waiting[j]
		if is_instance_valid(body):
			var p=body.global_position
			if g.car.position.distance_squared_to(p)<25. or g.hero.position.distance_squared_to(p)<10.: continue
			body.collision_layer=1
		waiting.remove_at(j)
	if search==null:
		set_physics_process(not waiting.is_empty())
		return
	if g.state!="play": return
	signal_light.visible=fmod(g.clock,2.)<1.47
	search.rotation.y=.73*sin(g.clock*.44)
	beam.visible=g.quality>0 and g.hero.position.distance_squared_to(global_position)<1024. and cos(g.clock*.024)<.37

func post(i):
	var root=Kit.node(self,Vector3((i-1)*5.36,0,12.28))
	posts[i]=root
	var k=Kit.new()
	var c=CANVAS[i]
	# Two pitched fabric panels, aluminium roof trusses and contrasting hem.
	for side in [-1,1]:
		var tilt=Vector3(0,0,-side*.264)
		k.box(Vector3(side*1.12,2.94,0),Vector3(2.34,.077,3.26),c,0,tilt)
		k.box(Vector3(side*1.95,2.76,0),Vector3(.133,.09,3.27),WHITE,0,tilt)
		for end in [-1,1]:
			k.bar(Vector3(side*2.08,0,end*1.34),Vector3(side*2.08,2.68,end*1.34),.048,STEEL)
			k.bar(Vector3(side*2.08,2.69,end*1.34),Vector3(0,3.21,end*1.34),.049,IRON)
			k.bar(Vector3(side*2.08,2.1,end*1.34),Vector3(side*1.56,2.72,end*1.34),.031,IRON)
			k.box(Vector3(side*2.08,.093,end*1.34),Vector3(.17,.19,.17),DARK,.015)
		k.bar(Vector3(side*2.08,2.63,-1.45),Vector3(side*2.08,2.63,1.45),.052,IRON)
	k.box(Vector3(0,2.46,-1.38),Vector3(4.28,.45,.125),DARK,.034)
	k.box(Vector3(0,2.22,-1.412),Vector3(4.22,.045,.081),c)
	for side in [-1,1]:
		for j in 3: k.box(Vector3((1.53+j*.159)*side,2.46,-1.45),Vector3(.074,.248,.03),SIGNAL[i],0,Vector3(0,0,-.41))
	g.sign_text(root,Vector3(0,2.47,-1.461),TITLE[i],.308,"fff3cd",true)
	g.neon(root,"post_led_"+str(i),Vector3(0,2.56,-.26),Vector3(1.41,.067,.093),SIGNAL[i])
	g.lamp(root,Vector3(0,2.09,-.51),["ffd1b2","ffbc72","c4eeff"][i],1.42,4.25)
	g.shadow(root,Vector3(0,0,.25),3.61,2.55)
	# Keep the front of each bay open. All solid furnishings are against its back.
	k.box(Vector3(0,1.06,1.32),Vector3(4.09,2.1,.122),"344047")
	k.box(Vector3(0,1.3,1.246),Vector3(3.92,1.44,.054),["48696a","614631","304857"][i])
	k.box(Vector3(0,.46,.862),Vector3(3.93,.92,.82),DARK,.022)
	k.box(Vector3(0,.965,.84),Vector3(4.03,.087,.93),DECK,.018)
	for j in 5:
		var x=-1.56+j*.78
		k.box(Vector3(x,.48,.43),Vector3(.748,.768,.063),c,.02)
		k.box(Vector3(x,.708,.372),Vector3(.23,.043,.083),STEEL,.01)
	solid(root,Vector3(0,.55,.865),Vector3(3.93,1.1,.97))
	solid(root,Vector3(0,1.56,1.32),Vector3(4.08,1.01,.137))
	match i:
		0: clinic(root,k)
		1: garage(k)
		2: lookout(root,k)
	k.attach(root)

func clinic(root,k):
	k.box(Vector3(-1.04,1.63,1.07),Vector3(1.38,.995,.343),WHITE,.036)
	k.box(Vector3(-1.04,1.63,.885),Vector3(.18,.69,.041),CANVAS[0])
	k.box(Vector3(-1.04,1.63,.875),Vector3(.69,.18,.041),CANVAS[0])
	for shelf in 2:
		var y=1.01+.494*shelf
		k.box(Vector3(.861,y,1.034),Vector3(1.78,.062,.447),STEEL)
		for j in 7:
			var x=.166+.221*j
			var h=.21+.049*((j+shelf)%3)
			k.bar(Vector3(x,y+.03,.955),Vector3(x,y+h,.955),.078,"774134" if j%3 else WHITE,10)
			k.bar(Vector3(x,y+.084,.955),Vector3(x,y+.158,.955),.08,"f4dc9e",10)
			k.bar(Vector3(x,y+h,.955),Vector3(x,y+h+.054,.955),.058,CANVAS[0],10)
	# Stretcher and a suspended saline bag.
	for end in [-1,1]:
		var x=-.75+end*.965
		k.bar(Vector3(x,.65,-1.05),Vector3(x,.65,-.19),.039,STEEL)
		for side in [-1,1]:
			var z=-.625+side*.339
			k.bar(Vector3(x,.66,z),Vector3(x,.085,z),.031,IRON)
			k.bar(Vector3(x,.11,z),Vector3(-.75-end*.965,.62,z),.023,STEEL)
	k.box(Vector3(-.75,.68,-.625),Vector3(2.07,.167,.81),"d2d9c2",.063)
	k.box(Vector3(-1.51,.78,-.625),Vector3(.437,.12,.647),WHITE,.047)
	k.box(Vector3(-.346,.77,-.625),Vector3(1.23,.12,.847),"426865",.047)
	k.bar(Vector3(-1.838,0,-.21),Vector3(-1.838,2.04,-.21),.023,STEEL)
	k.bar(Vector3(-1.838,2.04,-.21),Vector3(-1.62,2.04,-.21),.021,STEEL)
	k.box(Vector3(-1.62,1.898,-.21),Vector3(.185,.294,.087),"a7cece",.04)
	k.bar(Vector3(-1.62,1.798,-.21),Vector3(-1.29,.79,-.38),.009,WHITE)
	solid(root,Vector3(-.75,.386,-.625),Vector3(2.12,.78,.84))

func garage(k):
	for j in 6:
		var x=-1.61+j*.265
		var y=1.73+.07*sin(j)
		k.bar(Vector3(x,1.24,1.147),Vector3(x,y,1.147),.027,STEEL,6)
		for s in [-1,1]: k.bar(Vector3(x,y-.02,1.147),Vector3(x+s*.071,y+.088,1.147),.025,STEEL,6)
	for j in 3:
		k.box(Vector3(-1.24,1.112+.168*j,.672),Vector3(1.05,.164,.43),"a44a2c",.018)
		k.box(Vector3(-1.24,1.142+.168*j,.451),Vector3(.48,.045,.036),STEEL)
	for j in 2:
		var x=.462+.927*j
		var y=1.514
		k.bar(Vector3(x,y,.69),Vector3(x,y,1.134),.453,RUBBER,22)
		k.bar(Vector3(x,y,.668),Vector3(x,y,.704),.266,STEEL,18)
		k.bar(Vector3(x,y,.647),Vector3(x,y,.67),.209,IRON,18)
		for tooth in 18:
			var a=TAU*tooth/18.
			k.box(Vector3(x+.454*sin(a),y+.454*cos(a),.912),Vector3(.129,.063,.464),"313435",0,Vector3(0,0,-a))
			if tooth%3==0: k.bar(Vector3(x,y,.621),Vector3(x+.21*sin(a),y+.21*cos(a),.621),.029,STEEL)
		k.bar(Vector3(x,y,.555),Vector3(x,y,.664),.071,CANVAS[1],12)
	for j in 8:
		k.box(Vector3(-1.68+j*.48,.14,-.82),Vector3(.204,.052,1.01),"d7963c" if j%2 else RUBBER,0,Vector3(0,.393,0))
	k.box(Vector3(0,.091,-.82),Vector3(3.96,.081,1.12),IRON,.012)

func lookout(root,k):
	for i in 2:
		var x=-.62+i*1.24
		k.box(Vector3(x,1.576,.963),Vector3(1.133,.806,.14),DARK,.047)
		k.box(Vector3(x,1.576,.886),Vector3(1.049,.706,.038),"205460")
		k.bar(Vector3(x,1.008,1.),Vector3(x,1.389,1.),.078,STEEL)
		k.box(Vector3(x,1.048,.676),Vector3(.81,.078,.262),DARK,.014)
		for j in 3: k.box(Vector3(x,1.089,.588+.071*j),Vector3(.664,.033,.032),IRON)
		var y=1.56
		var grid=Kit.new()
		for j in 13:
			var yy=1.56+sin(j*3.74)*.118+sin(j*.76+i*2.)*.078
			grid.bar(Vector3(x-.46+j*.069,y,.856),Vector3(x-.391+j*.069,yy,.856),.012,WHITE,5)
			y=yy
		grid.attach(root,Vector3.ZERO,"",Kit.glow(SIGNAL[2]))
	for s in [-1,1]:
		var x=s*1.608
		k.box(Vector3(x,1.404,.877),Vector3(.441,.781,.424),DARK,.027)
		for j in 6: k.box(Vector3(x,1.205+.067*j,.658),Vector3(.32,.034,.03),STEEL)
		k.bar(Vector3(x,1.73,.879),Vector3(x,2.394,.87),.016,STEEL)
	# Observation unit over the tent.
	k.bar(Vector3(0,3.15,.52),Vector3(0,4.162,.52),.074,STEEL)
	k.box(Vector3(0,4.18,.52),Vector3(.85,.37,.64),IRON,.032)
	for s in [-1,1]:
		k.bar(Vector3(s*.205,4.17,.21),Vector3(s*.205,4.17,-.04),.16,DARK,16)
		k.bar(Vector3(s*.205,4.17,-.04),Vector3(s*.205,4.17,-.056),.112,"4e8996b8",16)

func radio():
	var roof=Kit.node(self,Vector3(0,4.21,0))
	posts[3]=roof
	var k=Kit.new()
	var mast=Vector3(1.56,0,.23)
	k.box(mast,Vector3(1.3,.246,1.41),IRON,.042)
	k.bar(mast,mast+Vector3.UP*4.1,.068,STEEL)
	for s in [-1,1]:
		k.bar(mast+Vector3.UP*2.4,mast+Vector3(.97*s,.02,1.264),.021,IRON)
		k.bar(mast+Vector3.UP*2.4,mast+Vector3(.97*s,.02,-1.264),.021,IRON)
	k.bar(mast+Vector3(0,3.41,-.973),mast+Vector3(0,3.41,.96),.047,IRON)
	for i in 6:
		var tip=mast+Vector3(0,3.41,.9-i*.345)
		k.bar(tip-Vector3.RIGHT*(1.-.092*i),tip+Vector3.RIGHT*(1.-.092*i),.026,STEEL)
	k.tube(mast+Vector3.UP*1.6,mast+Vector3(0,1.93,-.545),.14,.793,WHITE,20)
	k.bar(mast+Vector3(0,1.92,-.34),mast+Vector3(0,2.167,-1.04),.041,IRON)
	k.bar(Vector3(-1.94,0,-.81),Vector3(-1.94,.64,-.81),.148,IRON)
	k.attach(roof)
	signal_light=g.neon(roof,"camp_relay",mast+Vector3.UP*4.16,Vector3(.203,.303,.203),"ff6440")
	search=Kit.node(roof,Vector3(-1.94,.68,-.81))
	var fixture=Kit.new()
	fixture.bar(Vector3(0,0,.19),Vector3(0,0,-.254),.288,IRON,16)
	fixture.attach(search)
	beam=SpotLight3D.new()
	search.add_child(beam)
	beam.light_color=Color("f5e1a1")
	beam.spot_angle=19.
	beam.spot_range=21.
	beam.light_energy=2.2
	beam.shadow_enabled=false
	beam.position.z=-.317
	g.neon(search,"camp_flood",Vector3(0,0,-.285),Vector3(.342,.342,.051),"ffeac0")
	search.rotation.x=-.43

extends Node3D
const Kit=preload("res://art/mesh.gd")
const INK="14222b"
const STEEL="3c5160"
const RUBBER="222930"
const COPPER="ec7c36"
const GLOW="50ffd9"
var limbs=[]
var cords=[]
var bolt
var sight
var wraps=[]
var reel

static func arrow():
	var k=Kit.new()
	k.bar(Vector3.ZERO,Vector3.FORWARD*.49,.009,"c1c9b6")
	k.tube(Vector3.FORWARD*.48,Vector3.FORWARD*.55,.021,0.,STEEL,5)
	for j in 3:
		k.pivot=Transform3D(Basis(Vector3.FORWARD,j*TAU/3.),Vector3.ZERO)
		k.box(Vector3(0,.014,-.049),Vector3(.006,.027,.074),COPPER,0.,Vector3(.15,0,0))
	k.pivot=Transform3D.IDENTITY
	k.bar(Vector3.FORWARD*.009,Vector3.BACK*.008,.011,GLOW)
	return k

func assemble(mat):
	var k=Kit.new()
	k.box(Vector3(0,-.012,-.238),Vector3(.08,.073,.624),STEEL,.013)
	k.box(Vector3(0,-.103,.031),Vector3(.061,.15,.082),RUBBER,.011,Vector3(-.23,0,0))
	k.box(Vector3(0,-.049,-.28),Vector3(.092,.08,.31),"835336",.012)
	k.box(Vector3(0,-.057,.134),Vector3(.079,.095,.197),INK,.01)
	k.box(Vector3(0,-.069,-.035),Vector3(.03,.065,.018),COPPER,.005,Vector3(.22,0,0))
	for j in 7:
		k.box(Vector3(0,-.05,-.21-j*.03),Vector3(.095,.078,.012),RUBBER,.003)
	k.box(Vector3(0,.034,-.046),Vector3(.072,.053,.05),INK,.01)
	k.box(Vector3(0,.022,-.548),Vector3(.232,.066,.058),STEEL,.009)
	k.bar(Vector3(-.074,0,-.645),Vector3(.074,0,-.645),.012,RUBBER)
	for s in [-1,1]:
		k.box(Vector3(.026*s,.024,-.33),Vector3(.023,.018,.455),INK)
		k.box(Vector3(.032*s,.063,-.051),Vector3(.012,.027,.022),GLOW,.002)
		k.bar(Vector3(.074*s,0,-.645),Vector3(.098*s,0,-.551),.009,STEEL)
		k.box(Vector3(.041*s,.009,-.193),Vector3(.006,.014,.143),COPPER)
		var pivot=Kit.node(self,Vector3(.075*s,.025,-.545))
		var limb=Kit.new()
		limb.bar(Vector3.ZERO,Vector3.UP*.044,.025,COPPER,10)
		for h in [-.013,.019]:
			limb.box(Vector3(.081*s,h,.036),Vector3(.185,.022,.044),INK,.007,Vector3(0,-s*.4,0))
			limb.box(Vector3(.21*s,h,.131),Vector3(.181,.017,.034),STEEL,.005,Vector3(0,-s*.78,0))
		var tip=Vector3(.271*s,.004,.193)
		limb.bar(tip-Vector3.UP*.026,tip+Vector3.UP*.026,.038,RUBBER,12)
		limb.bar(tip+Vector3.UP*.025,tip+Vector3.UP*.031,.028,COPPER,12)
		limb.bar(tip+Vector3.UP*.03,tip+Vector3.UP*.036,.011,INK)
		limb.attach(pivot,Vector3.ZERO,"",mat)
		limbs.append(pivot)
		var wrap=Kit.new()
		for j in 3: wrap.box(Vector3((.065+.022*j)*s,.0,.029+j*.009),Vector3(.014,.067,.052),COPPER,.004,Vector3(0,-s*.40,0))
		wraps.append(wrap.attach(pivot,Vector3.ZERO,"",mat))
		var cord=Kit.new()
		cord.bar(Vector3.ZERO,Vector3.FORWARD,.0036,"d5c7a5",5)
		cords.append(cord.attach(self,Vector3.ZERO,"",mat))
	k.attach(self,Vector3.ZERO,"",mat)
	var scope=Kit.new()
	for s in [-1,1]:
		scope.box(Vector3(.048*s,.092,-.089),Vector3(.011,.114,.054),INK,.003)
	scope.box(Vector3(0,.153,-.089),Vector3(.102,.012,.054),STEEL,.003)
	scope.box(Vector3(-.062,.069,-.089),Vector3(.032,.037,.055),COPPER,.005)
	scope.box(Vector3(-.062,.069,-.060),Vector3(.021,.014,.005),GLOW)
	sight=scope.attach(self,Vector3.ZERO,"",mat)
	var crank=Kit.new()
	crank.bar(Vector3(.042,-.033,-.152),Vector3(.085,-.033,-.152),.039,RUBBER,12)
	crank.bar(Vector3(.085,-.033,-.152),Vector3(.09,-.033,-.152),.026,COPPER,10)
	reel=crank.attach(self,Vector3.ZERO,"",mat)
	bolt=arrow().attach(self,Vector3.ZERO,"",mat)

func pose(g,u,t):
	var rank=g.supplies.rank()
	sight.visible=rank>=1
	reel.visible=rank>=3
	var draw=smoothstep(.16,.55,u) if g.mag>0 else 1.-smoothstep(0.,.065,t)
	var knot=Vector3(0,.043,lerpf(-.455,-.094,draw))
	for i in 2:
		wraps[i].visible=rank>=2
		var s=-1. if i==0 else 1.
		limbs[i].rotation.y=-s*(draw*.23-.13)
		var tip=limbs[i].transform*Vector3(.271*s,.004,.193)
		var line=cords[i]
		line.transform=Transform3D(Basis.looking_at(tip-knot),knot)
		line.scale.z=tip.distance_to(knot)
	var insert=1.-smoothstep(.59,.83,u)
	bolt.visible=g.mag>0 and u>.56
	bolt.position=knot+Vector3(-.122,.139,-.025)*insert
	bolt.rotation.z=insert*.57
	var grip=Vector3(-.044,-.062,-.326)
	var pull=knot+Vector3(-.037,.011,.006)
	var place=bolt.position+Vector3(-.031,.025,-.174)
	var palm=pull.lerp(place,smoothstep(.49,.63,u))
	return grip.lerp(palm,smoothstep(.02,.16,u)*(1.-smoothstep(.8,.99,u)))

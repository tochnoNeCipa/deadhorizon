extends Node3D
const Kit=preload("res://art/mesh.gd")
const COST=[2,3,6]
const LIFE=[8,6,5]
const SIZE=[Vector3(4,1.6,.32),Vector3(3,.39,1.3),Vector3(1.1,1.36,1.1)]
const TITLE=["Баррикада","Шипы","Турель"]
const IRON="293743"
const ORANGE="e48635"
const STEEL="92a6ad"
var g
var models=[]
var head
var preview
var kind=-1
var angle=0.
var reach=3.
var message=""
var focus
var parts=[]
var pending=false

func _ready():
	g=get_parent()
	var wall=Kit.new()
	for x in [-1.86,0,1.86]:
		wall.box(Vector3(x,.8,0),Vector3(.21,1.6,.32),IRON,.025)
	for j in 6:
		wall.box(Vector3(0,.14+j*.26,0),Vector3(4,.244,.21),["874b33","a26b43"][j%2],.015)
	for s in [-1,1]:
		wall.box(Vector3(.93*s,.79,.126),Vector3(2.2,.12,.054),ORANGE,.012,Vector3(0,0,s*.61))
		for x in [-1.86,0,1.86]:
			for y in [.2,1.36]:
				wall.box(Vector3(x,y,s*.16),Vector3(.103,.1,.023),STEEL,.009)
	wall.box(Vector3.UP*1.54,Vector3(4,.1,.32),ORANGE,.015)
	models.append(wall.bake())
	var spikes=Kit.new()
	for j in 3:
		var z=(j-1)*.41
		spikes.box(Vector3(0,.046,z),Vector3(3,.092,.38),IRON,.02)
		for i in 10:
			var p=Vector3(-1.34+i*.296,.08,z)
			spikes.tube(p,p+Vector3.UP*.33,.109,0.,STEEL,5)
	for s in [-1,1]:
		spikes.box(Vector3(s*1.44,.1,0),Vector3(.1,.1,1.29),ORANGE)
	models.append(spikes.bake())
	var base=Kit.new()
	for j in 4:
		var p=Vector3(.42,0,.42).rotated(Vector3.UP,j*PI*.5)
		base.bar(p,Vector3.UP*.7,.074,IRON)
		base.box(p+Vector3.UP*.068,Vector3(.23,.135,.23),ORANGE,.023)
	base.bar(Vector3.UP*.43,Vector3.UP*.95,.17,STEEL,12)
	base.bar(Vector3.UP*.8,Vector3.UP*1.04,.31,IRON,12)
	models.append(base.bake())
	var gun=Kit.new()
	gun.box(Vector3.ZERO,Vector3(.65,.38,.69),IRON,.06)
	gun.box(Vector3.UP*.17,Vector3(.52,.093,.5),ORANGE,.033)
	for s in [-1,1]:
		gun.bar(Vector3(s*.16,0,-.28),Vector3(s*.16,0,-.86),.066,STEEL,10)
		gun.bar(Vector3(s*.16,0,-.73),Vector3(s*.16,0,-.93),.093,IRON,10)
		gun.box(Vector3(s*.34,0,0),Vector3(.084,.27,.43),ORANGE,.025)
	gun.box(Vector3(0,.09,-.35),Vector3(.13,.08,.03),"65facc")
	head=gun.bake()
	preview=Kit.show_mesh(self,models[0])
	Kit.show_mesh(preview,head,Vector3.UP*1.2)
	var mat=StandardMaterial3D.new()
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	for obj in [preview,preview.get_child(0)]:
		obj.material_override=mat
		obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cancel()

func cancel():
	kind=-1
	pending=false
	preview.hide()

func choose(i):
	kind=i
	preview.mesh=models[i]
	preview.get_child(0).visible=i==2
	preview.show()
	preview.reset_physics_interpolation()

func command(key):
	if kind<0:
		if key==KEY_B:
			reach=3.
			angle=0.
			choose(0)
			return true
		if focus!=null and key in [KEY_Y,KEY_U,KEY_L]:
			service(key)
			return true
		return false
	match key:
		KEY_ESCAPE,KEY_B: cancel()
		KEY_1,KEY_2,KEY_3: choose(key-KEY_1)
		KEY_R: angle+=PI*.25
		KEY_E: pending=true
		KEY_F: return false
	return true

func check():
	var p=g.hero.position-g.hero.basis.z*reach
	p=g.land.snap(p)
	preview.position=p
	preview.rotation.y=g.hero.rotation.y+angle
	if maxf(absf(p.x),absf(p.z))>496.: return "Край карты"
	if p.y<0. or not g.level_site(p,1.9,.24): return "Нужна ровная земля"
	if parts.size()>=48: return "Предел построек"
	for site in g.supplies.SITES+g.raid.sites+[g.home,g.CAMP,g.RADIO,g.WRECK]+g.towers:
		if p.distance_to(site)<2.9: return "Место задания"
	if not g.hunt.clear_line(g.cam.global_position,p+Vector3.UP*.38): return "За препятствием"
	if not g.clear_space(p,SIZE[kind],preview.rotation.y): return "Место занято"
	if g.scrap<COST[kind]: return "Мало деталей"
	return ""

func place(p,yaw,i,hp=-1,ammo=12):
	var body=StaticBody3D.new()
	p=g.land.snap(p)
	body.position=p
	body.rotation.y=yaw
	var box=CollisionShape3D.new()
	box.shape=BoxShape3D.new()
	box.shape.size=SIZE[i]
	box.position.y=SIZE[i].y*.5
	body.add_child(box)
	if i==1:
		body.collision_layer=4
		body.collision_mask=0
	else: body.add_to_group("cover")
	add_child(body)
	Kit.show_mesh(body,models[i])
	var top=Kit.show_mesh(body,head,Vector3.UP*1.2) if i==2 else null
	var part={"body":body,"type":i,"hp":LIFE[i] if hp<0 else hp,"ammo":ammo,"timer":0.,"shot":0.,"top":top}
	parts.append(part)
	body.set_meta("fort",true)
	if i==0: g.walls.append([p,yaw,body])
	body.reset_physics_interpolation()
	return part

func service(key):
	var i=focus.type
	if key==KEY_U:
		g.scrap+=int(COST[i]/2)
		remove_part(focus)
		g.say("Разобрано")
	elif key==KEY_L and i==2:
		var n=mini(12-focus.ammo,g.rounds)
		focus.ammo+=n
		g.rounds-=n
		g.say("Загружено патронов   +%d"%n)
	elif key==KEY_Y and focus.hp<LIFE[i] and g.spend(1):
		focus.hp=mini(LIFE[i],focus.hp+4)
		g.say("Отремонтировано")

func remove_part(item):
	if focus==item: focus=null
	for w in g.walls:
		if w[2]==item.body:
			g.walls.erase(w)
			break
	item.body.queue_free()
	parts.erase(item)

func damage(item):
	item.hp-=1
	if item.hp<=0:
		g.sparks.impact(item.body.position+Vector3.UP*.4,Vector3.UP,false)
		g.say(TITLE[item.type]+"    /    Разрушено")
		remove_part(item)

func guard(item,d):
	var top=item.top
	var eye=top.global_position+Vector3.UP*.26
	var closest=18.
	var target
	for b in g.foes:
		var dist=b.position.distance_to(eye)
		if dist>=closest: continue
		var aim=b.position+Vector3.UP*(2. if b==g.boss else 1.)
		var ray=PhysicsRayQueryParameters3D.create(eye,aim,11,[item.body.get_rid()])
		var hit=get_world_3d().direct_space_state.intersect_ray(ray)
		if hit and hit.collider==b:
			closest=dist
			target=hit
	if target==null:
		top.rotation.y+=d*.8
		return
	var dir=target.position-eye
	var yaw=atan2(-dir.x,-dir.z)
	top.global_rotation=Vector3(atan2(dir.y,Vector2(dir.x,dir.z).length()),rotate_toward(top.global_rotation.y,yaw,d*6.),0.)
	if item.shot>0 or absf(angle_difference(top.global_rotation.y,yaw))>.11: return
	item.shot=.55
	item.ammo-=1
	g.sparks.impact(top.global_position-top.global_basis.z*.96,-top.global_basis.z,false)
	g.sparks.impact(target.position,target.normal,true)
	g.hunt.sound(item.body.position,24.)
	target.emitter=item.body.position
	g.impact(target,5,false)

func tick(d):
	focus=null
	if kind>=0:
		message=check()
		preview.material_override.albedo_color=Color("ff625d99") if message!="" else Color("63ffc299")
		if pending:
			pending=false
			if message=="" and g.spend(COST[kind]):
				place(preview.position,preview.rotation.y,kind)
				g.say(TITLE[kind]+"    /    Готово")
				cancel()
	if parts.is_empty(): return
	var start=g.cam.global_position
	var ray=PhysicsRayQueryParameters3D.create(start,start-g.cam.global_basis.z*4.5,13,[g.hero.get_rid()])
	var hit=get_world_3d().direct_space_state.intersect_ray(ray)
	for item in parts.duplicate():
		var body=item.body
		if hit and hit.collider==body and not g.driving: focus=item
		item.timer-=d
		item.shot-=d
		if item.type==2 and item.ammo>0 and body.position.distance_to(start)<80.: guard(item,d)
		if item.timer>0: continue
		for b in g.foes:
			var diff=body.to_local(b.position)
			if absf(diff.x)>SIZE[item.type].x*.5+.23 or absf(diff.y)>1.: continue
			if item.type==1:
				if absf(diff.z)>.72: continue
				item.timer=.65
				g.impact({"collider":b,"position":b.position},6,false)
				damage(item)
				break
			if absf(diff.z)>SIZE[item.type].z*.5+.88: continue
			if b.get_meta("mind").mode==g.hunt.ROAM: continue
			b.get_node("Model").attack()
			item.timer=.95
			damage(item)
			break

func store():
	var data=[]
	for a in parts: data.append([a.body.position,a.body.rotation.y,a.type,a.hp,a.ammo])
	return data

func hint():
	if kind>=0:
		var msg="E   Поставить" if message=="" else message
		return "%s   /   %d дет.     •     %s"%[TITLE[kind],COST[kind],msg]
	if focus==null: return ""
	var i=focus.type
	var msg="%s   %d/%d     U   Разобрать"%[TITLE[i],focus.hp,LIFE[i]]
	if focus.hp<LIFE[i]: msg+="     Y   Ремонт"
	if i==2: msg+="     L   Патроны %d/12"%focus.ammo
	return msg

extends Control
var g
const dark=Color("0b1824e8")
const line=Color("374b56")
const white=Color("fff3db")
const dim=Color("b5c5dd")
const gold=Color("ffc369")
const aqua=Color("64e1c2")
var face=ThemeDB.fallback_font
var strong=FontVariation.new()
var objective=""
var weather=""
func _ready():
	strong.base_font=face
	strong.variation_embolden=.64
	mouse_filter=MOUSE_FILTER_IGNORE

func box(x,y,w,h,c=dark):
	draw_rect(Rect2(x,y,w,h),c)

func txt(x,y,s,n=16,c=white,b=false):
	draw_string(strong if b else face,Vector2(x,y),str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,n,c)

func center(x,y,s,n,c):
	txt(x-face.get_string_size(s,0,-1,n).x/2,y,s,n,c)

func fit(x,y,s,n,c,width,b=false):
	var font=strong if b else face
	while n>11 and font.get_string_size(s,0,-1,n).x>width: n-=1
	draw_string(font,Vector2(x,y),s,0,width,n,c)

func briefing():
	var r=g.relay
	if g.profiles.saved>0.:
		strip(836,24,205,36)
		txt(850,47,"Сохранено    /    %d"% (g.profiles.slot+1),14,aqua,true)
	if r.radio_time>0. and g.sos.banner<=0. and g.supplies.banner_time<=0. and g.cam.fov>30.:
		strip(442,86,531,92)
		box(442,86,3,92,aqua)
		fit(460,110,r.notice[0],14,aqua,378,true)
		for i in 14:
			var h=3+absf(sin(g.clock*5.+i*1.07))*10.
			box(883+i*5,105-h*.5,3,h,aqua)
		var first=""
		var second=""
		for word in r.notice[1].split(" "):
			if second!="" or face.get_string_size(first+word+" ",0,-1,15).x>487: second+=word+" "
			else: first+=word+" "
		fit(460,139,first,15,white,494)
		fit(460,163,second,15,white,494)
		box(444,176,501*r.radio_time/6.3,2,aqua)
	if r.phase<2 and g.fixed.size()>=2 and not g.driving:
		var point=r.point()
		var distance=g.hero.position.distance_to(point)
		if distance>2.65 and distance<58. and not g.cam.is_position_behind(point+Vector3.UP):
			var pos=g.cam.unproject_position(point+Vector3.UP*1.7)
			if Rect2(95,195,1090,320).has_point(pos):
				box(pos.x-72,pos.y-19,144,27)
				center(pos.x,pos.y,"%s   %d м"%[r.name_for_phase(),distance],14,aqua)
	if g.tips and r.intro>0. and not g.hunt.chasing and g.raid.near<0 and g.raid.active<0 and g.raid.cargo<0 and g.fixed.is_empty():
		var msg="E    Собери припасы у дороги"
		if g.driving: msg="Z    Камера     E    Форсаж     F    Фары"
		elif not g.taken.is_empty(): msg="P    Мастерская     L    Журнал"
		if g.map_view.pin!=null and not g.driving: msg="Z    Рывок     6    Дрон     V    За руль"
		strip(24,179,350,32)
		fit(40,201,msg,14,aqua,314)
	if r.injection:
		strip(24,444,201,30)
		txt(39,464,"+    Шприц заряжен",14,aqua,true)

func _draw():
	if not g: return
	if g.cam.fov<30:
		var mid=Vector2(640,360)
		draw_arc(mid,547,0,TAU,128,Color("03090dec"),480)
		draw_arc(mid,307,0,TAU,128,dark,5)
		for axis in [Vector2.UP,Vector2.DOWN,Vector2.RIGHT,Vector2.LEFT]:
			draw_line(mid+axis*15,mid+axis*307,dark,1.5)
			for i in range(1,9):
				var t=mid+axis*30*i
				draw_line(t-axis.orthogonal()*5,t+axis.orthogonal()*5,dark,2)
	feedback()
	tracking()
	raid_panel()
	signal_panel()
	briefing()
	if not g.foes.has(g.boss) and g.cam.fov>30: bearings()
	strip(24,24,410,105,dark)
	box(24,24,4,105,gold)
	txt(44,49,"РАДИОСЕТЬ",14,gold,true)
	for i in 4:
		slash(164+22*i,43-i*2,16,6+i*2,aqua if i in g.fixed else line)
	txt(265,49,"%d / 4"%g.fixed.size(),14,dim)
	fit(44,77,objective,20,white,370,true)
	fit(332,49,"F1   Журнал",13,aqua,89,true)
	box(44,87,366,1,line)
	txt(44,113,"M",15,aqua,true)
	var task=g.marker.text
	if g.map_view.pin!=null and g.upload<0.:
		task=g.map_view.name_pin+"   •   %d м"%g.map_view.distance(g.map_view.pin)
	elif g.relay.phase==2:
		task="Передай кассету Мире   •   %d м"%g.map_view.distance(g.CAMP)
	fit(70,113,task,15,white,345)
	if not g.hunt.chasing or g.ttl>0. or g.fort.kind>=0:
		strip(24,136,350,34,dark)
		fit(40,158,"Детали  %d     Аптечки  %d     Еда  %d     Жет.  %d"%[g.scrap,g.meds,g.meals,g.tokens],14,white,314)
	strip(24,587,290,109,dark)
	for i in 3:
		var y=611+i*30
		var value=clampf([g.hp,g.food,g.energy][i],0,100)
		var color=[Color("ff6654"),gold,aqua][i]
		txt(40,y,["ЖИЗНЬ","ЕДА","СИЛЫ"][i],13,color,true)
		for j in 10:
			var amount=clampf(value*.1-j,0.,1.)
			slash(108+j*14.5,y-10,12.5,10,line)
			if amount>0: slash(108+j*14.5,y-10,12.5*amount,10,color)
		txt(264,y,str(ceili(value)),14,white,true)
	strip(990,607,266,89,dark)
	box(990,607,266,3,aqua)
	var gear="РУЧНИК" if g.handbrake else ("ЗАДНИЙ ХОД" if g.speed<0 else "ТРАНСПОРТ")
	txt(1008,635,gear if g.driving else g.guns[g.weapon],16,gold if g.handbrake else aqua,true)
	txt(1160,635,"СБИТО  %d"%g.rammed if g.driving else "УБИТО  %d"%g.kills,13,dim)
	if g.driving:
		strip(990,565,266,37)
		txt(1008,589,"E  ФОРСАЖ",13,gold if g.garage.boosting else aqua,true)
		box(1104,577,133,9,line)
		box(1104,577,133*g.garage.charge,9,gold if g.garage.boosting else aqua)
		if absf(g.speed)<1.2 and g.tips:
			strip(990,493,266,66)
			txt(1008,517,"Z  Камера     V  Выйти",14,white)
			txt(1008,543,"Shift  Ручник    X  На дорогу",14,dim)
		txt(1008,677,"%d км/ч"%(absf(g.speed)*3.6),23,white,true)
		txt(1144,676,"Бак %d%%"%g.fuel,18,gold if g.fuel<15 else white,true)
	else:
		txt(1007,681,"%02d"%g.mag,37,gold if g.mag<3 else white,true)
		txt(1064,679,"/ %d"%(g.bolts if g.weapon==4 else g.rounds),18,dim)
		for i in 5:
			box(1130+i*23,654,20,25,aqua if g.weapon==i else line)
			txt(1136+i*23,672,str(i+1),14,dark if g.weapon==i else white,true)
	strip(1062,24,194,224,dark)
	txt(1076,230,weather,14,aqua,true)
	txt(1165,230,"СТО  %d / 3"%g.garage.found.size() if g.driving else "Авто %d м"%g.hero.position.distance_to(g.car.position),13,dim)
	if g.map_view.pin!=null or g.driving:
		var chart=g.map_view
		var color=chart.PIN if chart.pin!=null else gold
		strip(1062,253,194,72)
		fit(1075,275,chart.nav.instruction,14,color,170,true)
		var label=chart.name_pin if chart.pin!=null else "Задание"
		fit(1075,297,label,14,white,170)
		txt(1075,315,"%d м   /   %s"%[roundi(chart.nav.length),"дороги" if chart.nav.roads else "напрямую"],13,dim)
	if not g.driving:
		for v in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
			var p=Vector2(640,360)+v*(5+g.kick*7)
			draw_line(p,p+v*6,dark,4)
			draw_line(p,p+v*6,white,2)
		draw_circle(Vector2(640,360),1.5,gold)
	if g.fort.kind>=0:
		strip(335,554,610,71)
		center(640,581,"1   Баррикада    /    2   Шипы    /    3   Турель",18,aqua)
		center(640,607,"R   Поворот      Колесо   Дальность      ЛКМ   Поставить      Esc   Отмена",15,white)
	var text=g.hint.text
	if g.loading>0: text="ВЗВЕДЕНИЕ" if g.weapon==4 else "ПЕРЕЗАРЯДКА"
	elif g.weapon==4 and g.mag==0 and not g.driving and text=="": text="R    Взвести" if g.bolts else "C    Собрать 4 болта"
	elif g.mag==0 and not g.driving and text=="": text="R    Сменить магазин" if g.rounds else "C    Собрать патроны"
	if text!="":
		var size_=18
		while size_>11 and face.get_string_size(text,0,-1,size_).x>575: size_-=1
		var w=minf(610.,face.get_string_size(text,0,-1,size_).x+36)
		var y=645 if g.driving else 495
		box(640-w/2,y,w,42)
		fit(640-w/2+18,y+28,text,size_,gold,w-36)
		var progress=maxf(g.garage.progress/3.,g.garage.tow/2.)
		if g.loading>0: progress=1.-g.loading
		if progress>0: box(640-w/2,y+40,w*progress,3,aqua)
	if g.foes.has(g.boss):
		strip(442,18,396,60)
		var status=g.boss.get_meta("mind")
		var tint=aqua if status.stun>0. else Color("ff7160")
		fit(460,46,g.boss_bar.text,17,white,360,true)
		box(460,57,354,7,line)
		box(460,57,354*g.foes[g.boss]/38.,7,tint)
		for cut in [12,25]: box(460+354*cut/38.,56,2,10,dark)

func slash(x,y,w,h,c):
	draw_colored_polygon(PackedVector2Array([Vector2(x+3,y),Vector2(x+w+3,y),Vector2(x+w,y+h),Vector2(x,y+h)]),c)

func strip(x,y,w,h,ink=dark):
	draw_line(Vector2(x+4,y+h+1),Vector2(x+w-12,y+h+1),Color("05071b75"),3)
	draw_colored_polygon(PackedVector2Array([Vector2(x,y),Vector2(x+w,y),Vector2(x+w,y+h-11),Vector2(x+w-11,y+h),Vector2(x,y+h)]),ink)
	draw_line(Vector2(x+w-11,y+h-1),Vector2(x+w-1,y+h-11),Color("ff704fe0"),2,true)

func bearings():
	var dir=fposmod(-g.hero.rotation.y,TAU)
	var middle=Vector2(640,23)
	var ink=Color("0d1921bd")
	strip(490,13,300,42,ink)
	for i in 32:
		var a=angle_difference(dir,i*TAU/32)
		if abs(a)>.915: continue
		var x=round(640+a*140)
		if i%4==0:
			center(x,40,["С","СВ","В","ЮВ","Ю","ЮЗ","З","СЗ"][i/4],14,aqua if i==0 else white)
		else:
			box(x,32,1,7 if i%2==0 else 4,dim)
	draw_colored_polygon(PackedVector2Array([middle+Vector2(-5,-9),middle+Vector2(5,-9),middle+Vector2(0,-2)]),gold)
	var t=g.map_view.nav.towards
	var diff=Vector3(t.x,0,t.y)-g.hero.position
	var dx=angle_difference(dir,atan2(diff.x,-diff.z))
	var x=640+clampf(dx*140.,-138.,138.)
	var p=Vector2(x,50)
	draw_colored_polygon(PackedVector2Array([p+Vector2(0,-5),p+Vector2(5,0),p+Vector2(0,5),p+Vector2(-5,0)]),g.map_view.PIN if g.map_view.pin!=null else gold)

func feedback():
	if g.confirm>0:
		var fade=clampf(g.confirm*12.,0.,1.)
		for i in 4:
			var v=Vector2.RIGHT.rotated(i*PI/2+PI/4)
			var p=Vector2(640,360)+v*(11+14*g.confirm)
			var c=Color("ff7957") if g.fatal else Color.WHITE
			c.a=fade
			draw_line(p,p+v*9,Color(.03,.04,.06,.7*fade),5,true)
			draw_line(p,p+v*9,c,2.5,true)
	if g.hurt>.3 or g.hp<27:
		for i in 16:
			var c=Color(.94,.08,.012,clampf((g.hurt-.3)*.126+(.012 if g.hp<27 else 0.),.0,.075))
			box(0,0,6*i,720,c)
			box(1280-6*i,0,6*i,720,c)
			box(0,0,1280,4*i,c)
			box(0,720-4*i,1280,4*i,c)

func tracking():
	var ai=g.hunt
	var color=Color("ff816a") if ai.chasing else (gold if ai.checking else aqua)
	var status="ТИХО" if g.crouching else "СКРЫТ"
	if ai.chasing: status="ПОГОНЯ   %d"%ai.chasing
	elif ai.checking: status="ПОИСК   %d"%ai.checking
	elif g.driving: status="В ПУТИ"
	strip(24,542,290,38)
	txt(41,566,status,14,color,true)
	if not g.driving:
		box(42,574,118,2,line)
		box(42,574,118*(1.-g.step_lock/1.15),2,aqua if g.energy>=22. else line)
	txt(182,566,"ШУМ",12,dim)
	for i in 8:
		var size_=5+i*2
		box(221+9*i,568-size_,6,size_,gold if ai.noise>i/8. else line)
	if ai.identification!="":
		strip(486,225,308,31)
		center(640,246,ai.identification,14,white)
	var imminent=ai.warning!=""
	if imminent:
		strip(24,480,290,55)
		fit(40,503,ai.warning,14,Color("ffad7d"),252,true)
		box(40,516,254,6,line)
		box(40,516,254*(1.-ai.warning_time/ai.warning_total),6,Color("ff805c"))
		color=Color("ff805c")
	if (ai.threat>.0 or imminent) and g.cam.fov>=30:
		var a=(ai.warning_direction if imminent else ai.bearing)-PI*.5
		var point=Vector2(640,360)
		var r=81. if g.bow_aim else 62.
		var width=.13+ai.threat*.32
		draw_arc(point,r,a-width,a+width,24,dark,7,true)
		draw_arc(point,r,a-width,a+width,24,color,3,true)
		var dir=Vector2.RIGHT.rotated(a)
		var t=point+dir*(r+7.)
		draw_colored_polygon(PackedVector2Array([t+dir*5,t+dir.orthogonal()*4,t-dir.orthogonal()*4]),color)
	if g.supplies.banner_time>0.:
		strip(454,82,372,64)
		center(640,106,"АРБАЛЕТ     /     МОДУЛЬ  %d  ИЗ  3"%g.supplies.rank(),13,aqua)
		center(640,133,g.supplies.banner,19,white)
	if g.field.primed:
		for pt in g.field.arc:
			draw_circle(pt,4,dark)
			draw_circle(pt,2.3,aqua)
		if g.field.arc.size()>0: draw_arc(g.field.arc.back(),8,0.,TAU,18,aqua,2,true)
	elif g.bow_aim:
		for side in [-1,1]:
			var x=640+side*23
			draw_line(Vector2(x,353),Vector2(x,367),aqua,1.5)
		if g.supplies.rank()>0:
			var metres=g.field.range_m
			var text=("%d м"%roundi(metres)) if metres else "130+ м"
			box(678,346,76,26)
			center(716,364,text,14,aqua)
			if metres>13.:
				var p=g.field.correction
				draw_line(p+Vector2(-6,0),p+Vector2(6,0),dark,4)
				draw_line(p+Vector2(-5,0),p+Vector2(5,0),gold,2)
	# A nearby shaft can be recovered by walking up to it.
	if not g.driving and g.cam.fov>30.:
		for e in g.field.embedded:
			var point=e[1]-e[2]*.27
			if g.hero.position.distance_squared_to(point)>144. or g.cam.is_position_behind(point): continue
			var p=g.cam.unproject_position(point)
			if p.x<15 or p.x>1265 or p.y<20 or p.y>710: continue
			draw_arc(p,5,0.,TAU,12,dark,4,true)
			draw_arc(p,5,0.,TAU,12,aqua,1.6,true)

func raid_panel():
	var r=g.raid
	var i=r.near
	var x=24
	var y=180
	var tone=Color("76e4ff")
	if r.active>=0:
		var dist=roundi(g.hero.position.distance_to(r.sites[r.active]))
		var away=r.grace<r.GRACE
		var info="Волна %d / 3     •     %d м из 16"%[r.waves,dist]
		var title="ВСКРЫТИЕ     /     %d с"%ceili(r.remaining)
		var bar=1.-r.remaining/r.HOLD
		if r.remaining<=0.:
			title="СЕЙФ ОТКРЫТ"
			info="E   Забрать кейс" if i==r.active else "Вернись к сейфу   •   %d м"%dist
		elif away:
			tone=Color("ff8369")
			title="ВЕРНИСЬ    /    %d с"%ceili(r.grace)
			info="До склада %d м    •    Радиус 16 м"%dist
			bar=r.grace/r.GRACE
		progress_card(y,title,info,bar,tone)
		y+=79
	elif r.cargo>=0:
		var dist=roundi(g.hero.position.distance_to(g.CAMP))
		var color=gold if r.deadline<25. else tone
		progress_card(y,"КЕЙС ДЛЯ МИРЫ     /     %d с"%ceili(r.deadline),"O   К лагерю    •    %d м    /    +8 жет."%dist,r.deadline/r.TRIP,color)
		y+=79
	if i<0 or i==r.active: return
	var can_open=i not in r.failed and r.active<0 and r.cargo<0
	strip(x,y,365,110 if can_open else 66)
	txt(40,y+23,r.NAMES[i].to_upper()+"    /    "+r.GOODS[i].to_upper(),15,tone,true)
	txt(40,y+48,"E   Тихо забрать    +%d"%r.AMOUNTS[i],16,white)
	if can_open:
		txt(40,y+73,"K   Вскрыть    ×3     •     18 с обороны",16,gold,true)
		txt(40,y+95,"Доставка в лагерь    /    +8 жетонов",14,dim)

func progress_card(y,title,info,bar,tone):
	strip(24,y,350,71)
	txt(40,y+23,title,16,tone,true)
	txt(40,y+46,info,15,white)
	box(40,y+55,311,5,line)
	box(40,y+55,311*bar,5,tone)

func signal_panel():
	var s=g.sos
	var tone=aqua if s.timer<=0. or s.scan>0. else dim
	var msg="6    ДРОН"
	if s.scan>0.: msg="СКАН    %d с"%ceili(s.scan)
	elif s.timer>0.: msg="6    %d с"%ceili(s.timer)
	var y=441 if g.driving else 557
	if s.timer>0. or g.tips or s.scan>0.:
		strip(990,y,266,43)
		txt(1005,y+23,msg,14,tone,true)
		txt(1144,y+23,"I   SOS    %d/3"%s.crew.size(),14,gold,true)
		box(1006,y+31,228,3,line)
		box(1006,y+31,228*(s.scan/7. if s.scan>0. else 1.-s.timer/s.cooldown()),3,tone)
	if s.banner>0. and g.supplies.banner_time<=0.:
		strip(439,82,402,66)
		center(640,106,"В ЛАГЕРЕ   /   "+s.NAMES[s.last],15,aqua)
		center(640,133,s.PERKS[s.last],18,white)
	var cam=g.get_viewport().get_camera_3d()
	if not cam or g.fort.kind>=0: return
	var me=g.hero.position
	for i in 3:
		if i in s.crew: continue
		var dist=me.distance_to(s.sites[i])
		var pos=s.sites[i]+Vector3.UP*3.
		if dist<55. and dist>4. and not cam.is_position_behind(pos):
			var pt=cam.unproject_position(pos)
			if Rect2(100,145,1080,395).has_point(pt):
				box(pt.x-58,pt.y-18,116,26)
				center(pt.x,pt.y,"SOS  •  %d м"%roundi(dist),14,Color(s.TINT[i]))
		if dist>23.: continue
		var info=s.info(i)
		if g.driving: info="V   Выйди из машины"
		elif s.near!=i and not (i==1 and s.boot>0.) and not (i==2 and s.broken.size()<3): info="К навесу   /   %d м"%ceili(dist) if dist>=3.2 else "Обойди навес"
		if i==1 and s.boot>0. and dist>15.: info="Вернись к генератору   /   15 м"
		strip(974,335,282,96)
		txt(990,359,s.NAMES[i],16,Color(s.TINT[i]),true)
		fit(990,385,info,14,white,250)
		txt(990,408,s.PERKS[i],13,dim)
		var amount=[s.medic/4.,0. if s.boot<0 else 1.-s.boot/12.,s.broken.size()/3.][i]
		box(990,418,245,4,line)
		box(990,418,245*amount,4,aqua)
		if i==2:
			for j in 3:
				var t=s.relays[j].position+Vector3.UP*1.35
				if j in s.broken or cam.is_position_behind(t): continue
				var pt=cam.unproject_position(t)
				if Rect2(100,100,1080,475).has_point(pt): draw_arc(pt,14.,0,TAU,24,gold,2,true)
	if s.scan<=0. or g.driving: return
	for b in g.foes:
		var p=b.position+Vector3.UP*(4.13 if b==g.boss else 2.21)
		if b.position.distance_to(s.origin)>s.radius*minf(1.,(7.-s.scan)*1.25) or cam.is_position_behind(p): continue
		var pt=cam.unproject_position(p)
		if not Rect2(64,96,1152,490).has_point(pt): continue
		var stunned=b.get_meta("mind").stun>0.
		var tint=aqua if stunned else Color("ff715c")
		draw_polyline(PackedVector2Array([pt+Vector2(-6,-5),pt,pt+Vector2(6,-5)]),tint,2.5,true)
		if me.distance_to(b.position)<20.: center(pt.x,pt.y-10,str(g.foes[b]),14,white)

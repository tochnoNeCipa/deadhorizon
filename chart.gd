extends Control
const INK=Color("101229")
const PAPER=Color("fff2d9")
const MINT=Color("61e7df")
const GOLD=Color("ffb744")
const PIN=Color("ff768a")
const COLORS=[Color("ffa15e"),MINT,Color("76e6d9"),Color("a9ef87"),Color("70c4ff"),Color("c6b1ff"),GOLD,Color("ffdfa8"),MINT,PIN,PAPER,Color("ffd078"),Color("68edff"),Color("ff987d")]
const LEGEND=["Вышка","В эфире","Мира","Ворота","Машина","Груз","Задание","Дом","Оборона","Метка","Вы","Сервис","Склад","SOS"]
var g
const PATHS=[
		[[-4,5],[0,-4],[4,5],[-4,5]], [[-5,0],[-1,4],[5,-4]],
		[[-5,0],[5,0],[0,0],[0,-5],[0,5]], [[-5,5],[-5,-4],[5,-4],[5,5]],
		[[-5,3],[-5,-1],[-3,-4],[3,-4],[5,-1],[5,3],[-5,3]],
		[[-4,-4],[4,-4],[4,4],[-4,4],[-4,-4],[4,4]],
		[[0,-5],[5,0],[0,5],[-5,0],[0,-5]],
		[[-5,0],[0,-5],[5,0],[4,0],[4,4],[-4,4],[-4,0]],
		[[-4,-4],[4,-4],[4,1],[0,5],[-4,1],[-4,-4]],
		[[0,5],[0,-5],[5,-2],[0,0]], [[-4,4],[0,-5],[4,4],[0,2],[-4,4]],
		[[-5,4],[1,-2],[1,-5],[5,-5],[5,-1],[2,-1],[-4,5]],
		[[-5,5],[-5,-2],[0,-5],[5,-2],[5,5],[-5,5],[-5,0],[5,0]],
		[[-5,4],[0,-5],[5,4],[-5,4],[0,4],[0,0]]]
var center=Vector2.ZERO
var zoom=1.05
var layer=0
const Roads=preload("res://roads.gd")
const Navigator=preload("res://navigator.gd")
var nav=Navigator.new()
var stops=[]
var append_stop=false
var route_info
var pin=null
var name_pin="Моя метка"
var drag=false
var start=Vector2.ZERO
var origin=Vector2.ZERO
var cursor=Vector2(-999,-999)
var hits=[]
var used=[]
var font=ThemeDB.fallback_font
var status

func flat(p):
	return Vector2(p.x,p.z)

func point(p):
	return size*.5+(flat(p)-center)*zoom

func world(pt):
	return center+(pt-size*.5)/zoom

func target():
	return pin if pin!=null else g.destination()

func distance(p):
	return roundi(flat(g.hero.position).distance_to(flat(p)))

func reset(overall=false):
	drag=false
	center=Vector2.ZERO if overall else flat(g.hero.position)
	zoom=.51 if overall else 1.05
	limit()
	queue_redraw()

func limit():
	var bounds=(Vector2.ONE*520.-size*.5/zoom).max(Vector2.ZERO)
	center=center.clamp(-bounds,bounds)

func navigate():
	nav.update(flat(g.hero.position),flat(target()),g.hero.rotation.y)

func advance():
	if stops.is_empty(): return
	var next=stops.pop_front()
	pin=next[0]
	name_pin=next[1]
	queue_redraw()

func tick():
	if pin!=null and not stops.is_empty() and distance(pin)<=6:
		advance()
		g.say("Следующая точка   /   "+name_pin)
	navigate()

func tower():
	var nearest=-1
	for i in 4:
		if i in g.fixed: continue
		if nearest==-1 or distance(g.towers[i])<distance(g.towers[nearest]): nearest=i
	stops.clear()
	pin=g.home if nearest==-1 else g.towers[nearest]
	name_pin="Ворота" if nearest==-1 else g.names[nearest]
	reset()

func clear_pin():
	stops.clear()
	pin=null
	name_pin="Моя метка"
	queue_redraw()

func _ready():
	clip_contents=true
	mouse_default_cursor_shape=Control.CURSOR_CROSS
	mouse_exited.connect(func(): cursor=Vector2(-999,-999); queue_redraw())

func _gui_input(e):
	if e is InputEventMouseMotion:
		cursor=e.position
		if drag:
			center=origin-(cursor-start)/zoom
			limit()
		queue_redraw()
	elif e is InputEventMouseButton:
		cursor=e.position
		if e.button_index==MOUSE_BUTTON_LEFT:
			if e.pressed:
				append_stop=e.shift_pressed
				start=cursor
				origin=center
				drag=true
			elif drag:
				drag=false
				if cursor.distance_to(start)<5.: mark(cursor,append_stop)
		elif e.pressed and e.button_index==MOUSE_BUTTON_RIGHT:
			clear_pin()
		elif e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			var anchor=world(cursor)
			zoom=clampf(zoom*(1.32 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1./1.32),.51,6.)
			center+=anchor-world(cursor)
			limit()
			drag=false
		queue_redraw()
		accept_event()

func pick(pt) -> Variant:
	for i in range(hits.size()-1,-1,-1):
		if hits[i][0].has_point(pt): return hits[i][1]
	return null

func mark(pt,append=false):
	var loc=world(pt)
	var item=pick(pt)
	if item==null and maxf(absf(loc.x),absf(loc.y))>500: return
	var pos=item[0] if item!=null else g.land.snap(Vector3(loc.x,0,loc.y))
	var title=item[2] if item!=null else "Моя метка"
	if append and pin!=null:
		if stops.size()>=4:
			status.text="В маршруте уже 5 точек. Backspace убирает последнюю."
			return
		stops.append([pos,title])
	else:
		stops.clear()
		pin=pos
		name_pin=title
	queue_redraw()

func paint_trip():
	navigate()
	var offset=size*.5-center*zoom
	var previous=flat(target())
	var total=nav.length
	var leg=Navigator.new()
	leg.roads=nav.roads
	for stop in stops:
		leg.plan(previous,flat(stop[0]))
		leg.paint(self,offset,zoom,Color("bb9bcf"))
		total+=leg.length
		previous=flat(stop[0])
	nav.paint(self,offset,zoom,PIN if pin!=null else GOLD)
	var mode="По дорогам" if nav.roads else "Напрямую"
	route_info.text="%s    /    %d м\nТочек   %d из 5"%[mode,roundi(total),stops.size()+1]

func entries():
	var a=[]
	if g.relay.phase<2:
		a.append([g.relay.point(),6,g.relay.name_for_phase(),"Нулевой канал   /   "+("Запусти две вышки" if g.fixed.size()<2 else "Доступ разрешён")])
	for i in 4:
		a.append([g.towers[i],1 if i in g.fixed else 0,g.names[i],"В эфире" if i in g.fixed else "Для запуска нужны 3 детали"])
	a.append([g.CAMP,2,"Лагерь Миры","Обмен и задание"])
	a.append([g.home,3,"Ворота","Эвакуация после запуска четырёх вышек"])
	if not g.driving: a.append([g.car.position,4,"Авто","Топливо  %d%%"%g.fuel])
	for i in 3:
		if i not in g.supplies.looted:
			a.append([g.supplies.SITES[i],5,"Груз "+str(i+1),g.supplies.NAMES[i]+"   /   "+g.supplies.PARTS[g.supplies.rank()]])
	if g.stage in [1,2]:
		a.append([g.RADIO if g.stage==1 else g.WRECK,6,"Рация" if g.stage==1 else "Конвой",g.STORY[g.stage]])
	for i in g.garage.locations.size():
		if i not in g.garage.found:
			a.append([g.garage.locations[i],11,"Сервис "+str(i+1),g.garage.PARTS[g.garage.found.size()]+"   /   Удерживай E пешком"])
	for i in g.raid.sites.size():
		if i in g.raid.cleared: continue
		var note="E   Обыск     K   Вскрыть сейф" if i not in g.raid.failed else "Только обыск"
		if i==g.raid.active: note="Оборона" if g.raid.remaining>0. else "Сейф открыт"
		a.append([g.raid.sites[i],12,"Склад "+str(i+1),g.raid.NAMES[i]+"    /    "+g.raid.GOODS[i]+"    /    "+note])
	for i in 3:
		if i not in g.sos.crew:
			a.append([g.sos.sites[i],13,g.sos.NAMES[i],g.sos.info(i)+"   /   "+g.sos.PERKS[i]])
	for h in g.cabins: a.append([h[0],7,"Дом","Ваш дом"])
	for f in g.fort.parts: a.append([f.body.position,8,g.fort.TITLE[f.type],"Прочность  %d / %d"%[f.hp,g.fort.LIFE[f.type]]])
	return a

func terrain(c,mid,where,k):
	var offset=mid-where*k
	var half=mid/k
	var view=Rect2(where-half,half*2.).grow(12.)
	c.draw_texture_rect(g.land.paper,Rect2(offset-Vector2.ONE*514*k,Vector2.ONE*1028*k),false)
	var river=PackedVector2Array()
	for v in g.land.river_line:
		if v.y>=view.position.y and v.y<=view.end.y: river.append(offset+v*k)
	if river.size()>1:
		c.draw_polyline(river,Color("69dcd0"),21.*k,true)
		c.draw_polyline(river,Color("185780"),17.*k,true)
	var low=Vector2i((view.position/64.).round())
	var high=Vector2i((view.end/64.).round())
	for x in range(maxi(-8,low.x),mini(8,high.x)+1):
		for z in range(maxi(-8,low.y),mini(8,high.y)+1):
			for r in g.sites.get(Vector2i(x,z),[]):
				if r[1]<5: continue
				var v=flat(r[0])
				if not view.has_point(v): continue
				var pt=offset+v*k
				var rad=maxf(1.,r[2]*k*.36)
				if z<=0:
					c.draw_circle(pt,rad,Color("123d35"))
					if k>2.: c.draw_circle(pt-Vector2.ONE*rad*.21,rad*.63,Color("29634c"))
				else:
					c.draw_rect(Rect2(pt-Vector2.ONE*rad,Vector2.ONE*rad*2.),Color("674337"))
	for stroke in [true,false]:
		var width=maxf(2.,6.*k)+(2. if stroke else 0.)
		for e in Roads.segments:
			if not view.intersects(Rect2(e[0],e[1]-e[0]).abs().grow(1.)): continue
			var a=offset+e[0]*k
			var b=offset+e[1]*k
			var col=Color("23213b") if stroke else Color("e3b97e")
			c.draw_line(a,b,col,width,true)
			c.draw_circle(b,width*.5,col)
	for z in g.land.CROSSES:
		var pt=offset+Vector2(g.land.river(z),z)*k
		for side in [-1,1]:
			var v=pt+Vector2(0,side*4.*k)
			c.draw_line(v-Vector2.RIGHT*15*k,v+Vector2.RIGHT*15*k,PAPER,1.6)
	for x in [-80,-48,-16,16,48,80]:
		for y in [-208,-176,-144,-112]:
			var p=offset+Vector2(x,y)*k
			c.draw_rect(Rect2(p-Vector2.ONE*4*k,Vector2.ONE*8*k),Color("acbbc5"))
			if k>2.: c.draw_rect(Rect2(p+Vector2(-1,4 if y in [-208,-144] else -5)*k,Vector2(2,1)*k),MINT)
	for p in g.land.huts+g.footprints+[Vector3(51,0,17),Vector3(77,0,17)]:
		if view.has_point(flat(p)):
			c.draw_rect(Rect2(offset+(flat(p)-Vector2.ONE*4)*k,Vector2.ONE*8*k),Color("d4bc94"))
	for h in g.cabins:
		c.draw_set_transform(offset+flat(h[0])*k,-h[1])
		c.draw_rect(Rect2(-4*k,-4*k,8*k,8*k),Color("907655"))
		c.draw_set_transform(Vector2.ZERO)

	var r=g.raid
	var delivery=r.cargo>=0
	if delivery or (r.active>=0 and r.remaining>0.):
		var zone=offset+flat(g.CAMP if delivery else r.sites[r.active])*k
		var radius=k*(r.DROP if delivery else r.RADIUS)
		c.draw_circle(zone,radius,Color("65f8c743") if delivery else Color("ff684536"))
		c.draw_arc(zone,radius,0,TAU,48,MINT if delivery else Color("ff9772"),2.,true)

func icon(c,pt,id,r):
	var col=COLORS[id]
	c.draw_circle(pt,r+1,INK,true,-1,true)
	var line=PackedVector2Array()
	for pair in PATHS[id]: line.append(pt+Vector2(pair[0],pair[1])*r*.111)
	c.draw_polyline(line,col,maxf(1.5,r*.21),true)

func player(c,p,r):
	var dir=Vector2.UP.rotated(-g.hero.rotation.y)
	for j in [r+3,r]:
		c.draw_colored_polygon(PackedVector2Array([p+dir*j,p+dir.rotated(2.36)*j,p-dir*.3*j,p+dir.rotated(-2.36)*j]),INK if j>r else PAPER)

func radar(c):
	var mid=Vector2(106,106)
	var loc=flat(g.hero.position)
	var k=1.55 if not g.driving else .95
	terrain(c,mid,loc,k)
	var dir=Vector2.UP.rotated(-g.hero.rotation.y)
	c.draw_colored_polygon(PackedVector2Array([mid,mid+dir.rotated(-.54)*58,mid+dir.rotated(.54)*58]),Color("b6fff52c"))
	for item in entries():
		var pt=mid+(flat(item[0])-loc)*k
		if pt.distance_to(mid)<132.: icon(c,pt,item[1],7.)
	navigate()
	var offset=(nav.towards-loc)*k
	var end=mid+offset*(91./maxf(91.,maxf(absf(offset.x),absf(offset.y))))
	var col=PIN if pin!=null else GOLD
	nav.paint(c,mid-loc*k,k,col,true)
	c.draw_arc(end,9,0,TAU,24,col,2.,true)
	var scan_data=g.sos
	if scan_data.scan>0:
		var pulse=mid+(flat(scan_data.origin)-loc)*k
		var reach=scan_data.radius*k*minf(1.,(7.-scan_data.scan)*1.25)
		c.draw_arc(pulse,reach,.0,TAU,64,MINT,1.6,true)
		for b in g.foes:
			var q=mid+(flat(b.position)-loc)*k
			if q.distance_to(pulse)>reach: continue
			c.draw_circle(q,5.,INK)
			c.draw_circle(q,3.6,Color("ff674d") if b!=g.boss else GOLD)
		for pos in g.items:
			var q=mid+(flat(pos)-loc)*k
			if q.distance_to(pulse)<reach: c.draw_rect(Rect2(q-Vector2.ONE*3,Vector2.ONE*6),MINT)
	if loc.distance_to(flat(scan_data.sites[2]))<42.:
		for j in 3:
			if j not in scan_data.broken: c.draw_circle(mid+(flat(scan_data.relays[j].position)-loc)*k,4.,GOLD)
	player(c,mid,10.)
	c.draw_rect(Rect2(4,4,22,22),INK)
	c.draw_string(font,Vector2(10,20),"С",0,-1,15,PAPER)

func free_box(rect):
	if not Rect2(Vector2(4,4),size-Vector2(8,8)).encloses(rect): return false
	for b in used:
		if rect.intersects(b): return false
	return true

func caption(item,pt):
	var title=item[2]+("  "+str(distance(item[0]))+" м" if zoom>.8 else "")
	var width=font.get_string_size(title,0,-1,14).x+19
	for y in [0,-26,26,-52,52,-78,78]:
		for dx in [14,-14-width]:
			var box=Rect2(pt+Vector2(dx,y-11),Vector2(width,22))
			if not free_box(box): continue
			draw_line(pt,box.get_center(),COLORS[item[1]],1.,true)
			draw_rect(box,INK)
			draw_rect(Rect2(box.position,Vector2(3,22)),COLORS[item[1]])
			draw_string(font,box.position+Vector2(10,16),title,0,-1,14,PAPER)
			used.append(box.grow(2))
			hits.append([box,item])
			return

func _draw():
	if not g: return
	hits.clear()
	used.clear()
	draw_rect(Rect2(Vector2.ZERO,size),Color("171c36"))
	terrain(self,size*.5,center,zoom)
	var me=point(g.hero.position)
	var goal=point(g.destination())
	var end=point(target())
	var col=PIN if pin!=null else GOLD
	paint_trip()
	var visible_items=[]
	used.append(Rect2(me-Vector2.ONE*15,Vector2.ONE*30))
	used.append(Rect2(0,0,110,40))
	used.append(Rect2(0,size.y-42,164,42))
	used.append(Rect2(size.x-202,0,202,43))
	for item in entries():
		if layer==2 and item[0]!=target() and item[0]!=g.destination(): continue

		var anchor=point(item[0])
		if not Rect2(Vector2.ZERO,size).has_point(anchor): continue
		var pt=anchor
		var rect=Rect2(pt-Vector2.ONE*11,Vector2.ONE*22)
		for j in 25:
			if free_box(rect): break
			pt=anchor+Vector2.UP.rotated(j*TAU/8.)*(30.+floorf(j/8.)*22.)
			rect=Rect2(pt-Vector2.ONE*11,Vector2.ONE*22)
		if not free_box(rect): continue
		if pt!=anchor:
			draw_line(anchor,pt,COLORS[item[1]],1.5,true)
			draw_circle(anchor,2.5,COLORS[item[1]])
		visible_items.append([item,pt])
		used.append(rect)
		hits.append([rect,item])
	for pair in visible_items:
		var item=pair[0]
		if layer!=1 and (item[1]!=8 or zoom>=3.): caption(item,pair[1])
	for pair in visible_items: icon(self,pair[1],pair[0][1],10.)
	if layer==0:
		for row in [[0,-241,"СЕВЕРНЫЙ КВАРТАЛ"],[-325,-332,"СОСНОВЫЙ КРЯЖ"],[365,306,"РЫЖИЕ СКАЛЫ"],[148,86,"РЕКА СЕРАЯ"],[-236,-124,"ЕЛЬНИК"],[284,237,"ПОСЁЛОК ЮЖНЫЙ"],[-321,312,"СТАНЦИЯ"],[346,-176,"ВЫСЕЛКИ"]]:
			var p0=point(Vector3(row[0],0,row[1]))
			var w=font.get_string_size(row[2],0,-1,13).x+18
			var box=Rect2(p0-Vector2(w*.5,10),Vector2(w,21))
			if free_box(box):
				used.append(box)
				draw_rect(box,Color("102532d9"))
				draw_string(font,box.position+Vector2(9,15),row[2],0,-1,13,Color("bfdce6"))
	draw_rect(Rect2(size.x-191,8,182,26),INK)
	draw_string(font,Vector2(size.x-180,27),"L    /    "+["Все объекты","Без подписей","Только цель"][layer],0,-1,14,MINT)
	draw_arc(goal,13,0,TAU,40,GOLD,2.,true)
	if pin!=null:
		draw_arc(end,15,0,TAU,36,PIN,3.,true)
		draw_line(end+Vector2.UP*15,end+Vector2.UP*28,PIN,3.)
	if not stops.is_empty():
		for i in range(stops.size()+1):
			var pt=point(pin if i==0 else stops[i-1][0])+Vector2(0,-20)
			draw_circle(pt,11,INK)
			draw_string(font,pt+Vector2(-5,5),str(i+1),0,-1,14,PIN if i==0 else PAPER)
	player(self,me,12.)
	draw_rect(Rect2(8,8,97,26),INK)
	draw_string(font,Vector2(18,27),"↑  СЕВЕР",0,-1,15,PAPER)
	var metres=100 if zoom<1.3 else (50 if zoom<2.5 else 20)
	var p=Vector2(17,size.y-13)
	draw_rect(Rect2(p-Vector2(9,26),Vector2(metres*zoom+20,32)),INK)
	draw_line(p,p+Vector2.RIGHT*metres*zoom,PAPER,3.)
	draw_string(font,p-Vector2(0,6),str(metres)+" м",0,-1,13,PAPER)
	if not Rect2(Vector2.ZERO,size).has_point(end):
		var delta=end-size*.5
		var edge=size*.5+delta/maxf(absf(delta.x)/(size.x*.5-18),absf(delta.y)/(size.y*.5-18))
		icon(self,edge,9 if pin!=null else 6,12.)
	var hover=pick(cursor)
	if drag: hover=null
	if hover!=null:
		status.text=hover[2]+"    /    %d м     •     "%distance(hover[0])+hover[3]
	elif pin!=null: status.text="Цель    /    "+name_pin+"     •     %d м до точки"%roundi(nav.length)
	else: status.text="Наведите на значок для подробностей. Жёлтое кольцо отмечает цель задания."

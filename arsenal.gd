extends Control

# One bit per attachment. Existing saves have no upgrades and keep the standard weapons.
const PARTS=[
	[["Глушитель","Шум выстрела с 42 до 12 м",3,0],
	 ["Длинный магазин","Вместимость с 12 до 18 патронов",4,1],
	 ["Тяжёлый затвор","Урон вне головы с 1 до 2",7,4]],
	[["Дульное сужение","Разброс −40%   •   дальность 36 м",5,2],
	 ["Короткая помпа","Между выстрелами 0,56 вместо 0,81 с",5,3],
	 ["Удлинитель трубки","Вместимость с 6 до 9 патронов",4,2]],
	[["Штурмовой магазин","Вместимость с 30 до 45 патронов",5,2],
	 ["Газовый регулятор","Интервал с 87 до 67 мс",6,4],
	 ["Глушитель","Шум выстрела с 56 до 24 м",6,3]],
	[["Точная оптика","Урон в голову с 9 до 13",7,4],
	 ["Рукоять затвора","Между выстрелами 0,77 вместо 1,05 с",5,2],
	 ["Петля магазина","Перезарядка с 1 до 0,59 с",4,2]]
]
const OIL=Color("0c1420")
const SLATE=Color("172633")
const EDGE=Color("344655")
const PAPER=Color("fff6df")
const ASH=Color("b7c9cd")
const GOLD=Color("ffb458")
const MINT=Color("66e6d1")
const RED=Color("ff8770")
const PREVIEW=Rect2(48,186,665,291)
const APPLY=Rect2(743,523,489,62)
const BACK=Rect2(1095,36,137,49)
var g
var fitted=[0,0,0,0]
var chosen=0
var slot=0
var previous="play"
var preview_bounds=AABB()
var hovered=-1
var font=ThemeDB.fallback_font
var bold=FontVariation.new()
var viewport=SubViewport.new()
var mount=Node3D.new()
var lens=Camera3D.new()
var finish=StandardMaterial3D.new()
var dragging=false
var spin=Vector2.ZERO

func installed(i,j):
	return i>=0 and i<4 and (fitted[i] & (1<<j))!=0

func capacity(i):
	if i==0 and installed(i,1): return 18
	if i==1 and installed(i,2): return 9
	if i==2 and installed(i,0): return 45
	return [12,6,30,5,1][i]

func silent(i):
	return (i==0 and installed(i,0)) or (i==2 and installed(i,2))

func noise(i):
	if silent(i): return 12. if i==0 else 24.
	return [42.,64.,56.,74.,5.][i]

func reach(i):
	if i==1 and installed(i,0): return 36
	return [100,23,110,180,130][i]

func spread():
	return .045 if installed(1,0) else .075

func delay(i):
	if i==1 and installed(i,1): return .56
	if i==2 and installed(i,1): return .067
	if i==3 and installed(i,1): return .77
	return [.19,.81,.087,1.05,.21][i]

func bonus(i,head):
	if i==0 and not head and installed(0,2): return 1
	if i==3 and head and installed(3,0): return 4
	return 0

func reload_time(i):
	return .59 if i==3 and installed(3,2) else 1.

func store():
	return fitted.duplicate()

func restore(data):
	if data is Array and data.size()==4:
		for i in 4: fitted[i]=int(data[i]) & 7
	if fitted!=[0,0,0,0] or not g.gun.hardware.is_empty(): g.gun.attachments(fitted)

func _ready():
	hide()
	size=Vector2(1280,720)
	mouse_filter=MOUSE_FILTER_STOP
	bold.base_font=font
	bold.variation_embolden=.64
	visibility_changed.connect(_visibility)
	mouse_exited.connect(func(): hovered=-1; queue_redraw())
	# Reuse the exact game meshes. No active second camera while playing.
	viewport.own_world_3d=true
	viewport.transparent_bg=true
	viewport.size=Vector2i(PREVIEW.size)
	viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(viewport)
	viewport.add_child(mount)
	viewport.add_child(lens)
	lens.projection=Camera3D.PROJECTION_ORTHOGONAL
	lens.keep_aspect=Camera3D.KEEP_WIDTH
	lens.position.z=2.
	lens.current=true
	finish.vertex_color_use_as_albedo=true
	finish.vertex_color_is_srgb=true
	finish.roughness=.55
	finish.metallic=.25
	for i in 3:
		var light=DirectionalLight3D.new()
		viewport.add_child(light)
		light.light_color=[Color("ffe4bf"),Color("85bdff"),Color("faffff")][i]
		light.light_energy=[1.62,1.6,.65][i]
		light.rotation_degrees=[Vector3(-49,28,0),Vector3(-24,-142,0),Vector3(18,-30,0)][i]
	var stage=TextureRect.new()
	stage.position=PREVIEW.position
	stage.size=PREVIEW.size
	stage.texture=viewport.get_texture()
	stage.mouse_filter=MOUSE_FILTER_IGNORE
	add_child(stage)

func _visibility():
	if not visible:
		dragging=false
		viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED

func enter(from_mode="play"):
	previous=from_mode
	select_weapon(g.weapon if g.weapon<4 else 0)

func select_weapon(i):
	chosen=posmod(i,4)
	slot=0
	for j in 3:
		if not installed(chosen,j):
			slot=j
			break
	spin=Vector2(-.20,.1)
	dragging=false
	rebuild()

func rebuild():
	for child in mount.get_children(): child.free()
	var group=Node3D.new()
	mount.add_child(group)
	var first=true
	var bounds=AABB()
	for source in g.gun.models[chosen].find_children("*","MeshInstance3D",true,false):
		if not source.visible: continue
		var copy=MeshInstance3D.new()
		copy.mesh=source.mesh
		copy.material_override=finish
		group.add_child(copy)
		# All component vertices are in weapon space, excluding animated slide/clip poses.
		var box=copy.mesh.get_aabb()
		bounds=box if first else bounds.merge(box)
		first=false
	group.position=-bounds.get_center()
	preview_bounds=AABB(-bounds.size*.5,bounds.size)
	redraw_gun()

func redraw_gun():
	mount.rotation=Vector3(spin.y,-PI*.5+spin.x,0.)
	var extent=(mount.transform*preview_bounds).size
	lens.size=maxf(preview_bounds.size.z*1.14,maxf(extent.x*1.1,extent.y*2.98))
	viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
	queue_redraw()

func count(i):
	var n=0
	for j in 3:
		if installed(i,j): n+=1
	return n

func buy():
	if g.state!="arsenal" or installed(chosen,slot): return
	var part=PARTS[chosen][slot]
	if g.scrap<part[2] or g.tokens<part[3]:
		return
	g.scrap-=part[2]
	g.tokens-=part[3]
	fitted[chosen]|=1<<slot
	g.gun.attachments(fitted)
	g.save_run(false)
	rebuild()

func command(key):
	match key:
		KEY_ESCAPE,KEY_TAB,KEY_P: g.set_mode(previous)
		KEY_LEFT,KEY_A: select_weapon(chosen-1)
		KEY_RIGHT,KEY_D: select_weapon(chosen+1)
		KEY_1,KEY_2,KEY_3,KEY_4: select_weapon(key-KEY_1)
		KEY_UP,KEY_W: select_slot(slot-1)
		KEY_DOWN,KEY_S: select_slot(slot+1)
		KEY_ENTER,KEY_KP_ENTER: buy()
		KEY_R:
			spin=Vector2(-.20,.1)
			redraw_gun()

func select_slot(i):
	slot=posmod(i,3)
	queue_redraw()

func tab_rect(i):
	return Rect2(48+i*299,112,287,52)

func part_rect(i):
	return Rect2(743,186+i*112,489,101)

func hit(p):
	for i in 4:
		if tab_rect(i).has_point(p): return i
	for i in 3:
		if part_rect(i).has_point(p): return 4+i
	if APPLY.has_point(p): return 7
	if BACK.has_point(p): return 8
	if PREVIEW.has_point(p): return 9
	return -1

func _gui_input(e):
	if g.state!="arsenal": return
	if e is InputEventMouseMotion:
		var index=hit(e.position)
		if hovered!=index:
			hovered=index
			mouse_default_cursor_shape=CURSOR_POINTING_HAND if index>=0 else CURSOR_ARROW
			queue_redraw()
		if dragging:
			spin.x+=e.relative.x*.012
			spin.y=clampf(spin.y+e.relative.y*.01,-.8,.8)
			redraw_gun()
	if not e is InputEventMouseButton: return
	if e.button_index==MOUSE_BUTTON_LEFT:
		var h=hit(e.position)
		dragging=e.pressed and h==9
		if e.pressed:
			if h in [0,1,2,3]: select_weapon(h)
			elif h in [4,5,6]: select_slot(h-4)
			elif h==7: buy()
			elif h==8: g.set_mode(previous)
		accept_event()

func rect(r,tint):
	draw_rect(r,tint)

func label(x,y,s,px,col=ASH,strong=false,width=1100):
	var f=bold if strong else font
	while px>11 and f.get_string_size(s,0,-1,px).x>width: px-=1
	draw_string(f,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,width,px,col)

func _draw():
	rect(Rect2(Vector2.ZERO,size),OIL)
	rect(Rect2(48,35,6,52),GOLD)
	label(73,56,"КОРДОН 07    /    СНАРЯЖЕНИЕ",13,GOLD,true)
	label(72,88,"Полевая мастерская",30,PAPER,true)
	label(681,68,"ДЕТАЛИ    %d"%g.scrap,18,PAPER,true,182)
	label(887,68,"ЖЕТОНЫ    %d"%g.tokens,18,MINT,true,182)
	rect(BACK,EDGE if hovered==8 else SLATE)
	label(1114,66,"Esc   Назад",16,PAPER,true,102)
	for i in 4:
		var r=tab_rect(i)
		rect(r,EDGE if i==chosen or i==hovered else SLATE)
		if i==chosen: rect(Rect2(r.position.x,r.end.y-3,r.size.x,3),GOLD)
		label(r.position.x+18,145,str(i+1),17,GOLD,true)
		label(r.position.x+48,145,g.guns[i],16,PAPER,true,161)
		label(r.position.x+226,145,"%d / 3"%count(i),14,MINT)
	rect(PREVIEW,SLATE)
	for x in range(60,710,32):
		draw_line(Vector2(x,186),Vector2(x,477),Color("b2c3ec0c"))
	for y in range(193,477,32):
		draw_line(Vector2(48,y),Vector2(713,y),Color("b2c3ec0c"))
	label(67,215,"МОДЕЛЬ    /    "+g.guns[chosen],13,MINT,true)
	label(68,458,"ЛКМ   Вращать       R   Сбросить вид",14)
	var values=[str(capacity(chosen)),str(roundi(noise(chosen)))+" м",str(reach(chosen))+" м",("%.2f с"%reload_time(chosen)).replace(".",",")]
	for j in 4:
		var x=48+j*167
		rect(Rect2(x,483,164,102),SLATE)
		label(x+15,516,["МАГАЗИН","ШУМ","ДАЛЬНОСТЬ","ПЕРЕЗАРЯДКА"][j],13,ASH,true,134)
		label(x+15,562,values[j],25,PAPER,true)
	for j in 3:
		var r=part_rect(j)
		var part=PARTS[chosen][j]
		var done=installed(chosen,j)
		var tint=MINT if done else GOLD
		var y=r.position.y
		rect(r,EDGE if hovered==4+j or slot==j else SLATE)
		if slot==j: rect(Rect2(r.position.x,y,5,101),tint)
		label(764,y+30,part[0],19,PAPER,true,303)
		label(764,y+57,part[1],16,PAPER,false,445)
		label(764,y+83,"УСТАНОВЛЕНО" if done else "Детали   %d     /     Жетоны   %d"%[part[2],part[3]],14,tint,true,413)
		draw_arc(Vector2(1201,y+25),8,0,TAU,24,tint if j==slot or done else ASH,1.7,true)
		if done: draw_circle(Vector2(1201,y+25),4,tint)
	var part=PARTS[chosen][slot]
	var done=installed(chosen,slot)
	var affordable=g.scrap>=part[2] and g.tokens>=part[3]
	var bg=(MINT if done else GOLD) if affordable or done else EDGE
	if hovered==7 and not done: bg=bg.lightened(.10)
	rect(APPLY,bg)
	var caption="Enter    Установить"
	if done:
		caption="Установлено"
	elif not affordable:
		var needed=[]
		if g.scrap<part[2]: needed.append("детали  +%d"%(part[2]-g.scrap))
		if g.tokens<part[3]: needed.append("жетоны  +%d"%(part[3]-g.tokens))
		caption="Нужно ещё    /    "+"   •   ".join(needed)
	label(766,561,caption,20,OIL if affordable or done else RED,true,438)
	rect(Rect2(48,608,1184,1),EDGE)
	label(48,639,"1–4    Оружие       ↑ ↓    Модуль       Enter    Установить       P / Esc    Назад",16,PAPER,true,1175)
	label(48,677,"Модули совместимы. Установка постоянная. Улучшения арбалета ищи в грузах на карте.",16,ASH,false,1175)

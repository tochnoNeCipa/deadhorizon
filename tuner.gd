extends "res://panel.gd"
var frequency=2
var offset=1
var target_frequency=6
var target_offset=3
var ask=false
var error=false

func open():
	reset_buttons()
	target_frequency=5+g.fixed[0]%3
	target_offset=2+g.fixed[1]%4
	ask=false
	error=false
	selection=0
	queue_redraw()

func aligned():
	return frequency==target_frequency and offset==target_offset

func command(key):
	if key in [KEY_ESCAPE,KEY_E]:
		if ask: ask=false
		else: g.set_mode("play")
	elif ask:
		if key==KEY_ENTER: activate(6)
		elif key==KEY_K: activate(7)
	elif key in [KEY_LEFT,KEY_A]: activate(0)
	elif key in [KEY_RIGHT,KEY_D]: activate(1)
	elif key in [KEY_UP,KEY_W]: activate(2)
	elif key in [KEY_DOWN,KEY_S]: activate(3)
	elif key==KEY_ENTER: activate(4)
	elif key==KEY_K: activate(5)
	queue_redraw()

func activate(id):
	error=false
	match id:
		0,1: frequency=1+posmod(frequency-1+(-1 if id==0 else 1),8)
		2,3: offset=posmod(offset+(-1 if id==2 else 1),8)
		4:
			if aligned(): g.relay.unlock(false)
			else: error=true
		5: ask=true
		6: g.relay.unlock(true)
		7: ask=false
		8: g.set_mode("play")
	queue_redraw()

func trace(hz,phi,tint,width):
	var points=PackedVector2Array()
	for j in 501:
		var a=(j*.002*hz+phi*.125)*TAU
		points.append(Vector2(184+j*1.82,306+64*sin(a)+13*sin(2.*a)))
	draw_polyline(points,tint,width,true)

func _draw():
	reset_buttons()
	tile(0,0,1280,720,Color("041018dd"))
	tile(130,74,1020,570,INK)
	tile(130,74,7,570,LIVE)
	words(180,120,"МАЯК     /     УЗЕЛ 00     •     ПРИЁМНИК",16,LIVE,600,true)
	words(180,166,"Совмести волны",33,PAPER,620,true)
	button(8,950,101,145,45,"Назад","Esc")
	tile(180,195,920,219,BASE)
	for i in 23: tile(180+40*i,195,1,219,LINE)
	for i in 6: tile(180,205+40*i,920,1,LINE)
	trace(target_frequency,target_offset,LIVE,5.)
	trace(frequency,offset,FOCUS,2.)
	words(181,446,"Цель",16,LIVE,90,true)
	words(274,446,"Твой сигнал",16,FOCUS,130,true)
	var hint="Волны совпали. Нажми Enter."
	if frequency!=target_frequency: hint="Частота слишком "+("низкая" if frequency<target_frequency else "высокая")
	elif offset!=target_offset: hint="Частота совпала. Измени сдвиг."
	words(437,446,hint,18,HOT if error else PAPER,650,true,HORIZONTAL_ALIGNMENT_RIGHT)
	if ask:
		words(180,507,"Сирена привлечёт стаю. Открыть силой?",20,HOT,850,true)
		button(6,180,550,436,50,"Открыть с тревогой","Enter")
		button(7,632,550,460,50,"Вернуться к настройке","Esc")
	else:
		button(0,180,473,208,45,"Частота −","←")
		button(1,396,473,208,45,"Частота +","→")
		button(2,647,473,216,45,"Сдвиг −","↑")
		button(3,871,473,221,45,"Сдвиг +","↓")
		button(4,180,545,424,52,"Тихий вход    /    +4 жетона","Enter")
		button(5,647,545,445,52,"Аварийный вход    /    Тревога","K")

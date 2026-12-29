extends "res://panel.gd"
var section="home"
var chosen=0
var slots=[]
var badge=preload("res://art/badge.gd").new()
var note=""
var config_items=["Графика","Обводка","Покачивание","Звук","Громкость","Чувствительность","Полный экран","Подсказки","Ограничение FPS","Сюжетные сцены","Субтитры","Размытие при езде"]

func _ready():
	super()
	var background=ColorRect.new()
	background.size=size
	background.mouse_filter=MOUSE_FILTER_IGNORE
	background.material=ShaderMaterial.new()
	background.material.shader=preload("res://art/menu.gdshader")
	background.show_behind_parent=true
	add_child(background)
	add_child(badge)
	badge.position=Vector2(50,37)

func open(which="home",index=0):
	reset_buttons()
	section=which
	selection=index
	badge.visible=which=="home"
	note=""
	slots.clear()
	for j in 3: slots.append(g.profiles.summary(j))
	if which=="home":
		selection=0
		if g.state!="pause" and slots[g.profiles.slot]=="": selection=1
	queue_redraw()

func _draw():
	if not g or slots.is_empty(): return
	reset_buttons()
	var i=g.profiles.slot
	var paused=g.state=="pause"
	var end=g.state=="win"
	var dead=g.state=="dead"
	words(50,696,"DEAD HORIZON    /    1.3     •     КОРДОН 07",13,MUTED,415,true)
	match section:
		"home":
			var subtitle="Четыре вышки. Один коридор эвакуации."
			if paused: subtitle="Пауза    /    "+g.profiles.LEVEL[g.profiles.level]
			if dead: subtitle="Сигнал потерян    /    Убито %d"%g.kills
			if end: subtitle=g.relay.ending()
			words(55,271,subtitle,18,HOT if dead else LIVE,438,true)
			var ready=slots[i]!=""
			var primary="Продолжить" if not dead else "К сохранению"
			if end: primary="Вернуться в долину"
			if not ready and not paused and not end: primary="Нет сохранения"
			button(0,53,298,415,49,primary,"Esc" if paused else "Enter",paused or ready or end)
			button(1,53,356,415,49,"Сохранить" if paused else "Новая игра","F5" if paused else "Выбор сложности")
			button(2,53,414,415,49,"Загрузить игру","Слот %d / 3"%(i+1))
			button(3,53,472,415,49,"Настройки","")
			button(4,53,530,415,49,"Выйти из игры","Q")
			if note!="": words(55,618,note,16,FOCUS,430)
			elif end:
				words(55,614,"Время %d мин    /    Заражённые %d    /    SOS %d из 3"%[g.relay.finish_minutes,g.kills,g.sos.crew.size()],16,FOCUS,437)
				words(55,642,"В долине останутся все улучшения и задания.",15,MUTED,437)
			else:
				words(55,615,slots[i] if ready else "Выбери новую игру, чтобы начать.",16,PAPER,415)
				words(55,646,"↑ ↓   Выбор      Enter   Принять      F9   Загрузить",14,MUTED,415)
		"load","new":
			header("Сохранения" if section=="load" else "Новая игра")
			for j in 3:
				button(j,53,170+j*93,433,49,"Слот 0%d"%(j+1),"Выбрать" if section=="new" else "Загрузить",section=="new" or slots[j]!="")
				words(67,245+j*93,slots[j] if slots[j]!="" else "Свободно",15,MUTED,405)
			button(9,53,475,433,45,"Назад","Esc")
			paragraph(55,565,"Сохраняйся вручную по F5. Игра также запоминает важные события. У каждого слота есть резервная копия.",423)
		"level":
			header("Сложность")
			var tips=["Меньше урона и голода, больше припасов.","Стандартные урон и темп выживания.","Сильнее враги, меньше еды, чаще погони."]
			for j in 3:
				button(j,53,152+j*93,433,48,g.profiles.LEVEL[j],["−35% урона","Обычный","+30% урона"][j])
				words(58,227+j*93,tips[j],16,MUTED,430)
			button(9,53,459,433,46,"Назад","Esc")
			paragraph(55,564,("Слот %d. "%(chosen+1))+("Начало новой игры заменит сохранение в этом слоте." if slots[chosen]!="" else "Сложность сохраняется на всё прохождение."),420)
		"replace","quit":
			header("Заменить слот?" if section=="replace" else "Выйти из игры?")
			paragraph(53,183,("Начать заново в слоте %d? Старая запись будет заменена."%(chosen+1)) if section=="replace" else "Несохранённый прогресс будет потерян.",423)
			button(0,53,300,423,49,"Начать заново" if section=="replace" else "Выйти")
			button(9,53,360,423,49,"Отмена","Esc")
		"settings":
			header("Настройки")
			var vals=[["Экономная","Обычная","Высокая"][g.quality],"Недоступно" if not g.quality else yes(g.ink_enabled),"Минимум" if g.gun.reduced else "Обычное",yes(g.sound_on),str(g.volume)+"%",str(g.sensitivity)+"%",yes(g.fullscreen),yes(g.tips),["Без лимита","30","60","90","120"][g.limit_fps],yes(g.auto_films),["Мелкие","Обычные","Крупные"][g.film.captions],"Недоступно" if not g.quality or g.gun.reduced else yes(g.speed_blur)]
			for j in config_items.size():
				button(j,53,130+j*38,435,34,config_items[j],str(vals[j]))
			button(99,53,593,435,45,"Назад","Esc")
			words(53,657,"← →   Изменить      Настройки сохраняются сразу",14,MUTED,439)

func yes(flag):
	return "Вкл" if flag else "Выкл"

func header(text):
	words(52,57,"КОРДОН 07    /    98.4 МГц",15,LIVE,430,true)
	words(50,112,text,40,PAPER,440,true)

func adjust(delta):
	match selection:
		0: g.quality=posmod(g.quality+delta,3)
		1:
			if g.quality: g.ink_enabled=not g.ink_enabled
		2: g.gun.reduced=not g.gun.reduced
		3: g.sound_on=not g.sound_on
		4: g.volume=10*posmod(g.volume/10+delta,11)
		5: g.sensitivity=25+25*posmod(g.sensitivity/25-1+delta,10)
		6: g.fullscreen=not g.fullscreen
		7: g.tips=not g.tips
		8: g.limit_fps=posmod(g.limit_fps+delta,5)
		9: g.auto_films=not g.auto_films
		10: g.film.captions=posmod(g.film.captions+delta,3)
		11:
			if g.quality and not g.gun.reduced: g.speed_blur=not g.speed_blur
	g.apply_options()

func command(key):
	if key==KEY_ESCAPE:
		if section=="home" and g.state=="pause": g.set_mode("play")
		elif section=="level": open("new",chosen)
		elif section=="replace": open("level",next_level)
		else: open()
	elif key in [KEY_UP,KEY_W]: move_selection(-1)
	elif key in [KEY_DOWN,KEY_S]: move_selection(1)
	elif section=="settings" and selection!=99 and key in [KEY_LEFT,KEY_RIGHT]: adjust(-1 if key==KEY_LEFT else 1)
	elif key in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]: activate(selection)
	elif key==KEY_Q and section=="home": activate(4)

var next_level=1
func start_run():
	g.get_tree().set_meta("next_slot",chosen)
	g.get_tree().set_meta("next_level",next_level)
	if g.state=="start": g.begin_run()
	else: g.leave_scene("new_run")

func activate(id):
	if g.state=="closing": return
	if id==99 or (id==9 and section!="settings"):
		command(KEY_ESCAPE)
		return
	match section:
		"home":
			match id:
				0:
					if g.state=="pause": g.set_mode("play")
					elif g.state=="win": g.free_roam()
					elif slots[g.profiles.slot]!="": g.load_slot(g.profiles.slot)
				1:
					if g.state=="pause": g.save_run()
					else:
						var free=slots.find("")
						open("new",maxi(free,0))
				2:
					var selected=g.profiles.slot
					if slots[selected]=="":
						selected=9
						for j in 3:
							if slots[j]!="":
								selected=j
								break
					open("load",selected)
				3: open("settings")
				4:
					if g.state=="pause": open("quit",9)
					else: g.quit_game()
		"load":
			if slots[id]!="": g.load_slot(id)
		"new":
			chosen=id
			open("level",1)
		"level":
			next_level=id
			if slots[chosen]!="": open("replace",9)
			else: start_run()
		"replace": start_run()
		"quit": g.quit_game()
		"settings": adjust(1)

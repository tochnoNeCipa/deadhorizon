extends "res://panel.gd"

var tab=0
var row=0
var note=""
var confirm=false
var jobs=[]
var tabs=["Задания","Лагерь","Эфир","Памятка","Сцены"]
const UNLOCK=["Начни игру.","Познакомься с Мирой в лагере.","Скачай данные у южного конвоя.","Запусти любые две вышки.","Забери кассету из архива.","Передай кассету Мире.","Вызови вертолёт у ворот.","Заверши эвакуацию."]
const BLURBS=[
	"На пустой дороге оживает приёмник. Кто-то на частоте 98,4 всё ещё ждёт ответа.",
	"У Миры есть одна зацепка. На первом этаже в Северном квартале осталась рация водителей.",
	"Самописец сохранил последние секунды перед исчезновением южного конвоя.",
	"Под землёй тоже слышат, как оживают вышки. На обратный вызов остаётся совсем мало времени.",
	"Два голоса, затёртая магнитная дорожка и схема выхода из штольни. Сохрани запись до встречи с Мирой.",
	"Мира вызывает спасателей. Теперь они знают, где искать вход.",
	"Поперёк дороги встала последняя преграда. За ней что-то движется.",
	"Этот рейс помнит тех, кому ты успел помочь до вылета."
]
const GUIDE=[
	["Первые шаги","Подойди к ящику у дороги и нажми E. Для первой вышки нужно 3 детали. T на карте выберет ближайшую вышку. Выйди из машины в нескольких метрах от мачты.","L или F1 открывает журнал. Выбери задание и нажми Enter. Маршрут появится на мини-карте. На карте M можно добавить точки через Shift + ЛКМ."],
	["Схватки","ЛКМ — выстрел. ПКМ — удар, а с винтовкой или арбалетом — прицел. Зажми Ctrl, чтобы двигаться тише. Заманивай стаю броском Q. Нажми 6 для сканирования и оглушения.","Z — рывок. Выйди за край оранжевой зоны перед ударом, прыгни в момент волны. Таран открывает уязвимый отсек после промаха."],
	["Снаряжение","Tab — рюкзак. H — аптечка, G — паёк, R — перезарядка. C собирает патроны или болты в зависимости от оружия. Клавиши 1–5 меняют оружие.","P — оружейная мастерская. X — осмотр оружия. Жетоны дают за заражённых и задания. На карте 1–3 улучшают навыки."],
	["За рулём","V — сесть или выйти. WASD — движение, пробел — тормоз, Shift — ручник. E — форсаж. Разгоняйся, чтобы сбивать заражённых. Z — сменить камеру. F — дальний свет.","T — заправка за 2 детали. Если застрял, остановись и удерживай X. Чтобы установить комплект СТО, выйди и удерживай E возле стойки."],
	["Укрепления","B открывает строительство. Клавиши 1–3 выбирают стену, шипы или турель. Колесо — расстояние, R — поворот, ЛКМ — установить. N — построить дом на ровном месте.","Наведи прицел на постройку. Y — ремонт, U — разбор, L — загрузка патронов турели. Чтобы открыть журнал рядом с турелью, нажми F1."],
	["Радиосеть","На M можно выбрать вышку, груз, СТО или точку SOS. I меняет сигнал SOS. O ведёт на склад. J меняет груз. Запусти две вышки и отвези запись с «Маяка» Мире.","Все четыре вышки нужны для эвакуации. У ворот нажми E, удерживай позицию и уничтожь Тарана. Если хочешь вывести всех, сначала закончи обе истории и спаси трёх специалистов."],
	["Управление","Esc — пауза и настройки. F5 — записать игру в текущий слот, F9 — загрузить. F11 — полный экран, F4 — переключить обводку, F10 — скрыть интерфейс и оружие.","При новом прохождении выбери свободный слот. Режим сложности закреплён за слотом до следующей новой игры."]
]

func nearest(points,done):
	var best=null
	for i in points.size():
		if i in done: continue
		if best==null or g.map_view.distance(points[i])<g.map_view.distance(best): best=points[i]
	return best

func fill():
	var r=g.relay
	var num=g.fixed.size()
	var tower=nearest(g.towers,g.fixed)
	var stage=mini(4,g.stage)
	var rv=nearest(g.sos.sites,g.sos.crew)
	var raid=g.raid
	var depot=g.CAMP if raid.cargo>=0 else (raid.sites[raid.active] if raid.active>=0 else nearest(raid.sites,raid.cleared))
	var secret=["Для входа в архив запусти две вышки. После второй ищи радиотелескоп севернее города.","Найди наружный пульт южнее антенны. Совмести сигналы, чтобы открыть дверь тихо, или сорви замки и готовься к атаке.","Дверь разблокирована. Забери кассету с пульта внутри архива.","Отнеси кассету Мире в лагерь и нажми E. Она передаст пилотам координаты тоннеля.","Второй борт заберёт двенадцать человек у тоннеля. На крыше рынка работает новая антенна."]
	var task=secret[0 if num<2 else r.phase+1]
	var tower_text="Запусти четыре вышки в любом порядке. Для каждой понадобится 3 детали. После включения будь готов встретить заражённых."
	if num==4: tower_text="Нажми E у ворот, чтобы вызвать вертолёт. Заверши побочные истории до вызова, если хочешь спасти всех."
	if g.defense>=0: tower_text="Вернись в радиус 18 м от ворот. Дождись вертолёта и одолей Тарана."
	if g.profiles.completed: tower_text=r.ending()+". Продолжай исследовать долину в свободном режиме."
	jobs=[
		["Кордон 07",num,4,tower if num<4 else g.home,tower_text,"Эвакуация из долины",g.profiles.completed],
		["Нулевой канал",r.phase,3,r.point() if num>=2 else tower,task,"Второй рейс и аварийный комплект к финалу",r.phase==3],
		["Эхо колонны",stage,4,[g.CAMP,g.RADIO,g.WRECK,g.CAMP,g.CAMP][stage],g.NOTES[stage].replace("\n"," "),"12 жетонов и оборона короче на 15 секунд",stage==4],
		["Сигналы бедствия",g.sos.crew.size(),3,rv,"Три выживших ждут у навесов. Помоги каждому и возвращайся в лагерь. Переключай маяки клавишей I.","Модули дрона и три проекта лагеря",rv==null],
		["Склады",raid.cleared.size(),4,depot,"Обыщи склад через E или вскрой сейф клавишей K. Переживи три волны и доставь кейс Мире. Следи за таймером.","Усиленные припасы, топливо и жетоны",depot==null],
		["Дорожная служба",g.garage.found.size(),3,nearest(g.garage.locations,g.garage.found),"Выйди из машины у стойки СТО и удерживай E три секунды. Шум инструментов привлечёт стаю.","Экономия топлива, бампер и форсаж",g.garage.found.size()==3],
		["Небесный груз",g.supplies.rank(),3,nearest(g.supplies.SITES,g.supplies.looted),"Приблизься к месту сброса и проследи за парашютом. Выйди из машины, найди контейнер и нажми E.","Три улучшения арбалета",g.supplies.rank()==3]
	]

func open():
	reset_buttons()
	fill()
	note=""
	confirm=false
	tab=1 if g.hero.position.distance_to(g.CAMP)<=9. else 0
	row=0 if tab else g.relay.selected
	selection=10+row
	queue_redraw()

func length_():
	return [jobs.size(),3,5,GUIDE.size(),8][tab]

func change(t,i):
	tab=posmod(t,tabs.size())
	row=posmod(i,length_())
	selection=row+10
	if tab==0: g.relay.selected=row
	note=""
	confirm=false
	queue_redraw()

func command(key):
	match key:
		KEY_ESCAPE,KEY_L,KEY_F1: g.set_mode("play")
		KEY_A,KEY_LEFT: change(tab-1,0)
		KEY_D,KEY_RIGHT,KEY_TAB: change(tab+1,0)
		KEY_UP,KEY_W: change(tab,row-1)
		KEY_DOWN,KEY_S: change(tab,row+1)
		KEY_ENTER,KEY_KP_ENTER: activate(50)
		KEY_M: g.show_page()
	queue_redraw()

func route(p,name_):
	if p==null: return
	var m=g.map_view
	if not m.stops.is_empty() and not confirm:
		confirm=true
		note="Заменить маршрут? Нажми ещё раз."
		return
	m.stops.clear()
	m.pin=p
	m.name_pin=name_
	m.navigate()
	g.set_mode("play")
	g.say("Маршрут    /    "+name_)

func activate(id):
	if id<tabs.size(): change(id,0)
	elif id==99: g.set_mode("play")
	elif id==50:
		if tab==0 and not jobs[row][6]:
			var job=jobs[row]
			var title=job[0]
			if job[3] in g.towers: title=g.names[g.towers.find(job[3])]
			elif job[3] in g.sos.sites: title=g.sos.NAMES[g.sos.sites.find(job[3])]
			elif job[3]==g.CAMP: title="Лагерь Миры" if g.raid.cargo<0 else "Доставка Мире"
			elif job[3]==g.home: title="Ворота"
			route(job[3],title)
		elif tab==1:
			if row in g.relay.built: return
			if row not in g.sos.crew: route(g.sos.sites[row],g.sos.NAMES[row])
			elif g.hero.position.distance_to(g.CAMP)>9.: route(g.CAMP,"Лагерь Миры")
			else: note=g.relay.improve(row)
		elif tab==4:
			var film_id=g.film.library()[row]
			if g.film.unlocked(film_id): g.film.play(film_id,"journal")
	elif id>=10: change(tab,id-10)
	queue_redraw()

func _draw():
	reset_buttons()
	if jobs.is_empty(): return
	tile(0,0,1280,720,Color("08121bf8"))
	words(53,62,"Полевой журнал",32,PAPER,410,true)
	words(458,57,"СЛОТ 0%d    /    %s"%[g.profiles.slot+1,g.profiles.LEVEL[g.profiles.level].to_upper()],15,LIVE,320,true)
	words(795,57,"Детали %d     •     Жетоны %d"%[g.scrap,g.tokens],16,FOCUS,266,true)
	button(99,1080,26,150,49,"Назад","Esc")
	for i in tabs.size():
		button(i,52+i*237,100,228,48,tabs[i],"0%d"%(i+1))
		if i==tab: tile(52+i*237,146,228,3,LIVE)
	var r=g.relay
	for i in length_():
		var title=""
		var stat=""
		match tab:
			0:
				title=jobs[i][0]
				stat="Готово" if jobs[i][6] else "%d / %d"%[jobs[i][1],jobs[i][2]]
			1:
				title=r.PROJECTS[i]
				stat="Работает" if i in r.built else ("Доступно" if i in g.sos.crew else "SOS")
			2:
				title=r.REPORTS[i][0] if i<4 else "БЕЛАЯ ЧАЙКА"
				stat="В эфире" if i in g.fixed or (i==4 and r.phase>=2) else "Помехи"
			3: title=GUIDE[i][0]
			4:
				var film_id=g.film.library()[i]
				var opened=g.film.unlocked(film_id)
				title=g.film.TITLES[film_id] if opened else "Эпизод 0%d"%(i+1)
				stat="Открыто" if opened else "Закрыто"
		var step_y=55 if tab==4 else 63
		button(10+i,52,179+i*step_y,374,step_y-8,title,stat)
		if row==i: tile(52,179+i*step_y,5,step_y-8,LIVE)
	tile(450,179,778,434,BASE)
	var name_=""
	var tag=""
	var description=""
	var benefit=""
	var action=""
	var target=null
	match tab:
		0:
			var a=jobs[row]
			name_=a[0]
			target=a[3]
			tag="ОСНОВНАЯ ЗАДАЧА" if row==0 else "ПОБОЧНАЯ ЗАДАЧА"
			description=a[4]
			benefit=a[5]
			if a[6]: tag="ЗАВЕРШЕНО"
			else: action="Проложить маршрут"
			for i in a[2]:
				var dx=650./a[2]
				tile(494+i*dx,307,dx-5,4,LIVE if i<a[1] else LINE)
		1:
			name_=r.PROJECTS[row]
			tag=g.sos.NAMES[row].to_upper()
			description=r.BENEFITS[row]
			benefit="Стоимость    /    %d деталей"%r.COSTS[row]
			if row in r.built:
				benefit="Построено"
				if row==0: benefit+="    /    "+("Шприц готов" if r.injection else "Нужна новая вышка")
			elif row not in g.sos.crew:
				action="Найти специалиста"
				target=g.sos.sites[row]
			elif g.hero.position.distance_to(g.CAMP)>9.:
				action="К лагерю Миры"
				target=g.CAMP
			else: action="Построить"
		2:
			name_=r.REPORTS[row][0] if row<4 else "Белая чайка"
			tag="ЗАПИСЬ    /    0%d"%(row+1)
			var known=row in g.fixed if row<4 else r.phase>=2
			if known:
				description=r.REPORTS[row][1] if row<4 else "Кто меня слышит, ответьте. Мы в старой штольне. С нами фельдшер и одиннадцать горняков. Воды осталось на сутки. Каждые три минуты даём два коротких сигнала."
			else: description="Включи соответствующую вышку, чтобы расшифровать запись." if row<4 else "Запись лежит в архиве станции «Маяк»."
			benefit="Принято" if known else "Нет сигнала"
		3:
			name_=GUIDE[row][0]
			tag="ПАМЯТКА    /    0%d"%(row+1)
			description=GUIDE[row][1]
			benefit=GUIDE[row][2]
		4:
			var film_id=g.film.library()[row]
			var opened=g.film.unlocked(film_id)
			name_=g.film.TITLES[film_id] if opened else "Эпизод 0%d"%(row+1)
			tag=g.film.PLACES[film_id] if opened else "ЗАПИСЬ НЕДОСТУПНА"
			description=BLURBS[row] if opened else UNLOCK[row]
			benefit="Пробел   Пауза      C   Субтитры      Esc   Пропуск" if opened else "Сцена появится здесь по ходу игры."
			if opened: action="Смотреть"
	words(494,222,tag,15,LIVE,515,true)
	words(492,281,name_,32,PAPER,650,true)
	paragraph(494,349,description,656,19,PAPER,29)
	paragraph(494,466,benefit,657,17,FOCUS,25)
	if action!="":
		button(50,492,526,370,53,action,"Enter")
		if target!=null: words(899,560,"%d м"%g.map_view.distance(target),20,LIVE,238,true)
	line(52,636,1176)
	words(53,678,"← →   Раздел     ↑ ↓   Выбор     Enter   Действие     M   Карта     Esc   Назад",16,MUTED,748)
	words(795,678,note,15,FOCUS,425,true,HORIZONTAL_ALIGNMENT_RIGHT)

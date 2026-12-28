extends RefCounted

const BASE=Vector3(23,0,-293)
const PROJECTS=["Лазарет","Автосервис","Дозор"]
const COSTS=[6,7,8]
const BENEFITS=[
	"При смертельном ударе Лада вернёт 45 здоровья. Один раз. Каждая следующая запущенная вышка вновь заряжает шприц.",
	"Ян заправляет машину в радиусе 18 м от лагеря. В дороге форсаж заряжается вдвое быстрее.",
	"Лев прикроет ворота двумя заряженными турелями при вызове эвакуации. Пополняй их боезапас клавишей L."
]
const REPORTS=[
	["ЛЕСОПИЛКА","Здесь распилили последний мост. На полотне кто-то выжег «Не выключайте северный приёмник»."],
	["СЕВЕРНАЯ ТЭЦ","Энергоблок заглох, но от него тянется отдельный кабель. Его проложили к антенне ещё до блокады."],
	["СУХОЙ ПОРТ","На складе нашли двенадцать спасательных жилетов. Все с одной и той же нашивкой — белая чайка."],
	["КАРЬЕР","В журнале смены последняя запись сделана вчера. Двенадцать человек живы. Они слушают эфир из тоннеля."]
]
var station=preload("res://art/station.gd").new()
var camp=preload("res://art/settlement.gd").new()
var g
var phase=0
var built=[]
var injection=false
var loud=false
var finish_minutes=0
var finish_name=""
var notice=[]
var radio_time=0.
var scheduled=[]
var selected=0
var intro=0.

func setup(game):
	g=game
	g.add_child(station)
	station.position=BASE
	station.setup(g)
	g.add_child(camp)
	camp.position=g.CAMP
	camp.setup(g)
	camp.sync(built,false)

func welcome():
	intro=42.
	announce("МИРА    /    98.4 МГц","Слышишь? Подбери припасы у машины. Если доберёшься до четырёх вышек, я смогу вызвать борт.")

func announce(who,line):
	scheduled.append([who,line])

func tower(i):
	if 0 in built: injection=true
	finish_pin(g.towers[i])
	if g.fixed.size()==2:
		if not g.auto_films: announce("СЕВЕРНЫЙ СИГНАЛ","…Чайка вызывает Кордон. Мы под землёй. На «Маяке» есть запись с нашими координатами. Найдите нас.")
		selected=1
	elif g.fixed.size()==4:
		announce("ПИЛОТ    /    БОРТ 07","Вижу все четыре огня. Готовь оборону у ворот. Перед вызовом проверь, остался ли кто-то на нулевом канале.")
	else: announce(REPORTS[i][0],REPORTS[i][1])

func ending():
	if finish_name!="": return finish_name
	if phase==3 and g.stage==4 and g.sos.crew.size()==3: return "Рассвет    /    Домой вернулись все"
	if phase==3: return "Белая чайка    /    Второй рейс"
	return "Отбой    /    Кордон эвакуирован"

func finish():
	finish_name=ending()
	finish_minutes=int(g.clock/60.)

func finish_pin(p):
	var map=g.map_view
	if map.pin!=p: return
	if map.stops.is_empty(): map.clear_pin()
	else: map.advance()

func point():
	if phase==0: return BASE+station.CONSOLE
	if phase==1: return BASE+station.CORE
	return g.CAMP

func name_for_phase():
	return ["Маяк","Архив","Запись для Миры","Чайка в эфире"][phase]

func prompt():
	var p=g.hero.position
	if phase<2 and p.distance_to(point())<=2.65:
		if phase==1: return "E    Забрать запись «Чайка»"
		if g.fixed.size()<2: return "Нет питания    /    Нужно две вышки"
		return "E    Настроить северный приёмник"
	if p.distance_to(g.CAMP)<4. and phase==2: return "E    Передать координаты Мире"
	if p.distance_to(g.CAMP)<=9. and p.distance_to(g.CAMP)>=4.: return "L    Журнал    /    Развитие лагеря"
	return ""

func use():
	var p=g.hero.position
	if phase==2 and p.distance_to(g.CAMP)<4.:
		deliver()
		return true
	if phase>=2 or p.distance_to(point())>2.65: return false
	if phase==0:
		if g.fixed.size()<2:
			g.say("Нужно запустить любые две вышки")
		else:
			g.set_mode("tuner")
			g.tuner.open()
	else:
		phase=2
		station.collect()
		g.tokens+=6
		g.rounds+=24
		advance(BASE+station.CORE)
		if not g.auto_films: announce("ПЛЁНКА 12    /    ТОННЕЛЬ","Мира, здесь ещё двенадцать. Передайте пилоту наши координаты из архива. Заряда хватит до рассвета.")
		g.save_run(false)
		g.film.play("record")
	return true

func advance(old):
	var m=g.map_view
	if m.pin==old and m.stops.is_empty():
		m.pin=point()
		m.name_pin=name_for_phase()
	elif m.pin==old: m.advance()

func unlock(force_lock):
	if phase!=0 or g.fixed.size()<2: return
	loud=force_lock
	phase=1
	station.unlock()
	advance(BASE+station.CONSOLE)
	g.set_mode("play")
	if loud:
		g.hunt.sound(BASE,75.)
		for j in 6:
			for n in 8:
				var p=g.land.snap(BASE+Vector3(18,0,0).rotated(Vector3.UP,j*TAU/6.+n*.12))
				if not g.clear_space(p,Vector3(1,2,1),0.): continue
				var m=g.enemy(p,2 if j<2 else (5 if j==4 else 3),j<2,false,[],g.CALLER if j==3 else (g.GUARD if j==4 else 0))
				m.remember(g.hero.position,16.,true)
				break
		announce("АВАРИЙНЫЙ ВХОД","Сирена разнеслась по долине. Архив открыт. Хватай запись внутри, пока они не окружили станцию.")
	else:
		g.tokens+=4
		announce("ЧИСТЫЙ СИГНАЛ    /    +4 ЖЕТОНА","Замки сняты. Ищи кассету за раздвижной дверью. Копия координат осталась только у нас.")
	g.save_run(false)

func deliver():
	phase=3
	finish_pin(g.CAMP)
	camp.sync(built,true)
	g.tokens+=8
	g.meds+=2
	g.save_run(false)
	if not g.film.play("dispatch"):
		announce("МИРА    /    +8 ЖЕТОНОВ","Координаты приняты! Второй борт заберёт людей у тоннеля. На площадке ждёт аварийный комплект.")
	else: g.say("Координаты переданы    +8 жетонов    +2 аптечки")

func improve(i):
	if i in built: return "Проект уже работает."
	if g.hero.position.distance_to(g.CAMP)>9.: return "Постройка доступна в лагере Миры."
	if i not in g.sos.crew: return "Сначала спаси специалиста."
	if g.scrap<COSTS[i]: return "Нужно больше деталей."
	g.scrap-=COSTS[i]
	built.append(i)
	if i==0: injection=true
	camp.sync(built,phase==3)
	g.save_run(false)
	return PROJECTS[i]+" построен."

func support():
	if phase==3:
		g.rounds+=45
		g.meds+=2
		g.bolts+=5
	if 2 in built:
		for s in [-1,1]:
			for z in [-3.,-6.,3.,6.,-9.,9.]:
				var p=g.home+Vector3(5.*s,0,z)
				if g.clear_space(p,Vector3(1.6,1.8,1.6),0):
					g.fort.place(p,0.,2)
					break
	announce("ПИЛОТ    /    ЗАХОД НА ПОСАДКУ","Уводи Тарана в сторону. После разгона броня раскроется. Увидишь широкий круг — прыгай перед ударом.")

func tick(d):
	g.profiles.saved=maxf(0.,g.profiles.saved-d)
	intro=maxf(0.,intro-d)
	if g.hero.position.distance_squared_to(BASE)<260.*260.: station.tick(d)
	if injection and g.hp<=0.:
		injection=false
		g.hp=45.
		g.hurt=2.
		g.food=maxf(g.food,24.)
		g.say("Лазарет    /    Экстренная помощь   +45 ОЗ")
	if 1 in built:
		if g.car.position.distance_squared_to(g.CAMP)<=18.*18.: g.fuel=minf(100.,g.fuel+d*14.)
		if g.driving and g.down(KEY_E)==0 and absf(g.speed)>3.: g.garage.charge=minf(1.,g.garage.charge+d/14.)
	radio_time=maxf(0.,radio_time-d)
	if radio_time<=0. and not scheduled.is_empty():
		notice=scheduled.pop_front()
		radio_time=6.3
		g.click.pitch_scale=1.2
		g.click.play()

func store():
	return {"phase":phase,"built":built,"injection":injection,"loud":loud,"end":finish_name,"minutes":finish_minutes}

func restore(data):
	phase=data.get("phase",0)
	built=data.get("built",[])
	injection=data.get("injection",false)
	loud=data.get("loud",false)
	finish_minutes=data.get("minutes",0)
	finish_name=data.get("end","")
	if phase>=1: station.unlock()
	if phase>=2: station.collect()
	camp.sync(built,phase==3)

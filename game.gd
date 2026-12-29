extends "res://world.gd"

var evac=preload("res://art/lifeline.gd").new()
var sos=preload("res://rescue.gd").new()
var profiles=preload("res://profiles.gd").new()
var arsenal=preload("res://arsenal.gd").new()
var relay=preload("res://campaign.gd").new()
var film=preload("res://cinema/director.gd").new()
var auto_films=true
var journal=preload("res://journal.gd").new()
var tuner=preload("res://tuner.gd").new()
var volume=80
var fullscreen=false
var sensitivity=100
var limit_fps=0
var tips=true
const V20="user://run20.dat"
const V19="user://run19.dat"
const V18="user://run18.dat"
const V17="user://run17.dat"
const V16="user://run16.dat"
const V15="user://run15.dat"
var raid=preload("res://raid.gd").new()
const V14="user://run14.dat"
var garage=preload("res://garage.gd").new()
const V13="user://run13.dat"
const V12="user://run12.dat"
const V11="user://run11.dat"
const V10="user://run10.dat"
const V9="user://run09.dat"
var fort=preload("res://fort.gd").new()
const V8="user://run08.dat"
const V7="user://run06.dat"
const V5="user://run05.dat"
const PREVIOUS="user://run04.dat"
const LEGACY="user://run.dat"
var hunt=preload("res://hunt.gd").new()
var field=preload("res://field.gd").new()
var supplies=preload("res://supplies.gd").new()
var bow_aim=false
var bolts=8
var cock_delay=0.
var crouching=false
var stance=0.
var hero=CharacterBody3D.new()
var cam=Camera3D.new()
var env=Environment.new()
var atmosphere=preload("res://art/atmosphere.gd").new()
var traces=preload("res://art/traces.gd").new()
var saturation=0.
var speed_blur=true
var sun=DirectionalLight3D.new()
var gun
var air_life=preload("res://art/air.gd").new()
var light=SpotLight3D.new()
var exhausted=false
var shotgun=false
var spare_mag=6
var runners={}
var boss
var boss_bar
var pack
var bolt_button
var upgrades
var counts=[]
var hud=CanvasLayer.new()
var ui
var hint
var menu
var radar
var lamps=[]
var foes={}
var walls=[]
var state="start"
var photo=false
func damage_scale():
	return [.65,1.,1.3][profiles.level]

func current_save():
	return profiles.current(profiles.slot)

func old_save():
	for path in [V20,V19,V18,V17,V16,V15,V14,V13,V12,V11,V10,V9,V8,V7,V5,PREVIOUS,LEGACY]:
		if not profiles.load_data(path).is_empty(): return path
	return ""

var hp=100.0
var energy=100.0
var food=100.0
var scrap=6
var meds=2
var meals=3
var rounds=40
var mag=12
var kills=0
var fixed=[]
var clock=0.0
var cooldown=0.0
var hurt=0.0
var grace=0.0
var sidestep=0.
var step_lock=0.
var evade_dir=Vector3.ZERO
var thunder=AudioStreamPlayer.new()
var rumble_delay=-1.
var next_storm=0.
var storm_start=-1.

var wave=4.0
var toast=""
var ttl=0.0
var target
var defense=-1.0
var sfx=AudioStreamPlayer.new()
var click=AudioStreamPlayer.new()
const Sound=preload("res://art/foley.gd")
var bolt_delay=0.0

func label(parent,p,size_,color="f3f4df"):
	var l=Label.new()
	parent.add_child(l)
	l.position=p
	l.add_theme_font_size_override("font_size",size_)
	if parent==page or parent==pack or tiles.has(parent):
		var extra=l.get_line_height()-ceili(size_*1.4)
		if extra>0:
			var compact=FontVariation.new()
			compact.base_font=l.get_theme_font("font")
			compact.spacing_top=-floori(extra*.5)
			compact.spacing_bottom=-ceili(extra*.5)
			l.add_theme_font_override("font",compact)
			l.size=Vector2.ZERO
	l.add_theme_color_override("font_color",Color(color))
	l.add_theme_color_override("font_outline_color",Color("101d21"))
	l.add_theme_constant_override("outline_size",1)
	return l

func panel(parent,p,s,c):
	var r=ColorRect.new()
	parent.add_child(r)
	r.position=p
	r.size=s
	r.color=Color(c)
	return r

func _ready():
	get_tree().auto_accept_quit=false
	add_child(thunder)
	thunder.stream=Sound.weather_fx(false)
	thunder.volume_db=-8.
	add_child(sfx)
	add_child(click)
	click.stream=Sound.cue(5)
	click.volume_db=-13
	for i in 5: Sound.cue(i)
	sfx.max_polyphony=4
	hunt.g=self
	add_child(hero)
	hero.collision_mask=11
	hero.floor_snap_length=.45
	hero.floor_constant_speed=true
	hero.position=Vector3(0,.1,3)
	var body=CollisionShape3D.new()
	body.shape=CapsuleShape3D.new()
	body.shape.height=1.8
	body.shape.radius=.36
	body.position.y=.9
	hero.add_child(body)
	hero.add_child(cam)
	cam.position.y=1.58
	cam.environment=env
	env.sky=Sky.new()
	land.build(towers)
	setup_land()
	land.channel(self)
	populate()
	env.sky.sky_material=ShaderMaterial.new()
	env.sky.sky_material.shader=preload("res://art/horizon.gdshader")
	env.sky.sky_material.set_shader_parameter("weather",noise_map)
	Kit.palette.set_shader_parameter("grain_map",noise_map)
	env.background_mode=Environment.BG_SKY
	env.fog_sky_affect=.08
	env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("ffe4d4")
	env.fog_enabled=true
	env.fog_density=.016
	add_child(sun)
	sun.rotation_degrees=Vector3(-32,-42,0)
	sun.light_color=Color("ffddab")
	sun.shadow_enabled=true
	sun.directional_shadow_blend_splits=true
	sun.shadow_normal_bias=1.32
	sun.directional_shadow_max_distance=55
	cam.near=.055
	cam.add_child(light)
	light.spot_range=36
	light.spot_angle=27
	light.light_energy=3.4
	light.spot_angle_attenuation=1.6
	light.shadow_enabled=false
	light.light_cull_mask=1
	light.visible=false
	gun=preload("res://art/hands.gd").new()
	cam.add_child(gun)
	gun.mat.set_shader_parameter("grain_map",noise_map)
	equip(0)
	setup_car()
	garage.setup(self)
	raid.setup(self)
	setup_rain()
	add_child(air_life)
	air_life.follow(hero)
	for t in towers: lamps.append(mast(t))
	atmosphere.install_grid(self)
	relay_yards()
	checkpoint(home)
	add_child(sparks)
	add_child(supplies)
	add_child(field)
	add_child(fort)
	for p in [Vector3(2,0,-4),Vector3(-2,0,-10),Vector3(2,0,8)]: crate(self,p)
	stream(hero.position)
	add_child(print_layer)
	print_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	print_layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
	atmosphere.install(self)
	traces.setup(self)
	add_child(hud)
	ui=preload("res://interface.gd").new()
	ui.g=self
	hud.add_child(ui)
	hint=Label.new()
	ui.add_child(hint)
	hint.hide()
	boss_bar=label(ui,Vector2.ZERO,16)
	boss_bar.hide()
	radar=panel(hud,Vector2(1067,29),Vector2(212,212),"161c36")
	radar.scale=Vector2(.867,.867)
	radar.clip_contents=true
	radar.draw.connect(draw_map)
	profiles.setup(old_save())
	menu=preload("res://lobby.gd").new()
	menu.g=self
	hud.add_child(menu)
	pack=panel(hud,Vector2.ZERO,Vector2(1280,720),"101228f5")
	label(pack,Vector2(60,53),38).text="СНАРЯЖЕНИЕ"
	var work=Button.new()
	pack.add_child(work)
	work.position=Vector2(493,54)
	work.size=Vector2(328,52)
	work.focus_mode=Control.FOCUS_NONE
	work.text="P     Оружейная мастерская"
	work.pressed.connect(open_arsenal)
	label(pack,Vector2(981,72),16,"92b4be").text="Tab   /   Esc         Вернуться в игру"
	label(pack,Vector2(60,133),15,mint).text="ЗАПАСЫ     /     Нажми на карточку для использования"
	label(pack,Vector2(60,301),15,"ffb668").text="ОРУЖИЕ     /     X    Осмотр в игре"
	var slots=["H     АПТЕЧКИ","G     ПАЙКИ","C     БОЕЗАПАС","B     ДЕТАЛИ","1     ПИСТОЛЕТ","2     ДРОБОВИК","3     АВТОМАТ","4     ВИНТОВКА","5     АРБАЛЕТ"]
	for i in 9:
		var pos=Vector2(60+i*294,164) if i<4 else Vector2(60+(i-4)*234,332)
		var tile=panel(pack,pos,Vector2(276 if i<4 else 216,114),"172e34")
		panel(tile,Vector2.ZERO,Vector2(5,114),mint if i<3 else "ff995b")
		label(tile,Vector2(20,14),17).text=slots[i]
		counts.append(label(tile,Vector2(20,43),36))
		tiles.append(tile)
		tile.draw.connect(symbol.bind(tile,i))
		if i!=3:
			tile.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
			tile.gui_input.connect(tile_input.bind(i))
			tile.mouse_entered.connect(func(): tile.color=Color("28454b"))
			tile.mouse_exited.connect(func(): tile.color=Color("172e34"))
	panel(pack,Vector2(60,472),Vector2(1152,1),"39565c")
	label(pack,Vector2(60,495),16,mint).text="ТИХАЯ ОХОТА    /    Арбалет"
	upgrades=label(pack,Vector2(60,529),17)
	bolt_button=Button.new()
	pack.add_child(bolt_button)
	bolt_button.position=Vector2(789,496)
	bolt_button.size=Vector2(423,52)
	bolt_button.focus_mode=Control.FOCUS_NONE
	bolt_button.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	bolt_button.pressed.connect(make_bolts)
	label(pack,Vector2(60,608),17,"bbced1").text="Z   Рывок     6   Дрон     I   SOS     Ctrl   Тише     Q   Приманка     J   Грузы     B   Стройка     N   Дом"
	label(pack,Vector2(60,643),16,"9baeb9").text="Боезапас в рюкзаке даёт 20 патронов за 2 детали. С арбалетом в руках C создаёт 4 болта за 1 деталь."
	settlement()
	sos.setup(self)
	relay.setup(self)
	for screen in [arsenal,journal,tuner,film]:
		screen.g=self
		hud.add_child(screen)
	add_child(evac)
	presentation()
	menu_camera()
	set_mode("start")
	sky()
	hero.reset_physics_interpolation()

func draw_map():
	map_view.radar(radar)

func set_mode(mode):
	state=mode
	atmosphere.motion(self)
	fort.cancel()
	field.primed=false
	raid.alarm.stream_paused=mode!="play"
	field.ping.stream_paused=mode!="play"
	hud.visible=mode!="play" or not photo
	for b in foes:
		var voice=b.get_node("Model").voice
		if voice: voice.stream_paused=mode!="play"
	if mode=="win":
		evac.depart_time=0.
		launch_cam.position=home+Vector3(-7.,4.,-15.)
		launch_cam.look_at(home+Vector3(-5.,9.8,-30.5))
		launch_cam.make_current()
		launch_cam.reset_physics_interpolation()
	elif mode=="start": launch_cam.make_current()
	elif driving and rover.chase: rover.tail_view.make_current()
	else: cam.make_current()
	if mode=="play": wait_release=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	if mode=="pack": refresh_pack()
	for player in [motor,wind,boots,sfx,click,thunder,sos.whir,evac.engine]: player.stream_paused=mode!="play"
	if mode=="win": evac.engine.stream_paused=false
	for node in hud.get_children():
		node.visible=mode=="play" and (node==ui or node==radar)
	menu.visible=mode in ["start","pause","dead","win"]
	page.visible=mode in ["shop","atlas"]
	pack.visible=mode=="pack"
	arsenal.visible=mode=="arsenal"
	journal.visible=mode=="journal"
	tuner.visible=mode=="tuner"
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if mode=="play" else Input.MOUSE_MODE_VISIBLE
	if menu.visible: menu.open()
	gun.visible=mode=="play" and not driving and not photo
	rain.visible=mode=="play" and rain.emitting

func open_arsenal():
	if loading>0. or field.primed:
		if state=="pack": set_mode("play")
		say("Сначала закончи действие")
		return
	var before=state
	set_mode("arsenal")
	arsenal.enter(before)

func load_slot(i):
	if profiles.current(i)=="":
		if state=="play": say("В этом слоте нет сохранения")
		return
	get_tree().set_meta("next_slot",i)
	leave_scene("resume_run")

func begin_run():
	profiles.slot=get_tree().get_meta("next_slot",0)
	profiles.level=get_tree().get_meta("next_level",1)
	get_tree().remove_meta("next_slot")
	get_tree().remove_meta("next_level")
	if profiles.level==0:
		scrap+=5
		rounds+=25
		meds+=2
	elif profiles.level==2:
		meals=1
		meds=1
	set_mode("play")
	relay.welcome()
	save_run(false)
	film.play("road")

func free_roam():
	evac.hide()
	evac.engine.stop()
	evac.touchdown=0.
	defense=-1.
	wave=20.
	grace=3.
	set_mode("play")
	say("Свободная игра    /    Задания доступны в журнале")

func quit_game():
	leave_scene()

func leave_scene(next_run=""):
	if state=="closing": return
	if state=="film": film.release_stage()
	state="closing"
	set_process_input(false)
	menu.mouse_filter=Control.MOUSE_FILTER_STOP
	var players=[motor,wind,boots,sfx,click,raid.alarm,field.ping,thunder,sos.whir,evac.engine]+film.audio.voices()
	for b in foes:
		var voice=b.get_node("Model").voice
		if voice: players.append(voice)
	var active=false
	for player in players:
		if player.playing or player.stream_paused: active=true
		player.stream_paused=false
	# Mixer buffer size depends on the output device. Let queued play and stop
	# commands reach the audio thread before releasing the looping samples.
	var mix_period=clampf(AudioServer.get_time_since_last_mix()+AudioServer.get_time_to_next_mix(),.01,.12)
	if active: await get_tree().create_timer(mix_period*2.,true,false,true).timeout
	for player in players:
		if is_instance_valid(player): player.stop()
	if active: await get_tree().create_timer(mix_period*7.,true,false,true).timeout
	for player in players:
		if is_instance_valid(player): player.stream=null
	if next_run.is_empty():
		get_tree().quit()
	else:
		get_tree().set_meta(next_run,true)
		get_tree().reload_current_scene()

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		quit_game()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
		if state=="play": set_mode("pause")
		elif state=="film": film.pause_at(true)

func _input(e):
	if state=="closing": return
	if state=="film":
		film.command(e)
		return
	if state=="play" and fort.kind>=0 and e is InputEventMouseButton and e.pressed:
		match e.button_index:
			MOUSE_BUTTON_LEFT:
				fort.pending=true
				wait_release=true
			MOUSE_BUTTON_WHEEL_UP: fort.reach=minf(7.,fort.reach+.5)
			MOUSE_BUTTON_WHEEL_DOWN: fort.reach=maxf(2.,fort.reach-.5)
		return
	if state=="play" and not driving and e is InputEventMouseMotion:
		gun.look(e.relative)
		hero.rotate_y(-e.relative.x*.0024*sensitivity*.01)
		cam.rotation.x=clampf(cam.rotation.x-e.relative.y*.0024*sensitivity*.01,-1.45,1.45)
	if not e is InputEventKey or e.echo: return
	if not e.pressed:
		if e.physical_keycode==KEY_Q and field.primed:
			field.primed=false
			if state=="play" and not driving and spend(1): field.launch(true)
		return
	var key=e.physical_keycode
	if key==KEY_F4 and state!="closing":
		if quality>0: ink_enabled=not ink_enabled
		apply_options()
		if state=="play": say("Обводка    /    "+("Вкл" if quality>0 and ink_enabled else "Выкл"))
		return
	if menu.visible and key in [KEY_F6,KEY_F7,KEY_F8]:
		if key==KEY_F6: quality=(quality+1)%3
		elif key==KEY_F7: sound_on=not sound_on
		else: gun.reduced=not gun.reduced
		apply_options()
		return
	if key==KEY_F11:
		fullscreen=not fullscreen
		apply_options()
		return
	if state=="arsenal":
		arsenal.command(key)
		return
	if state=="journal":
		journal.command(key)
		return
	if state=="tuner":
		tuner.command(key)
		return
	if state=="play" and (key==KEY_F1 or (key==KEY_L and fort.focus==null)) and fort.kind<0 and not field.primed:
		set_mode("journal")
		journal.open()
		return
	if state in ["play","pack"] and key==KEY_P and not driving and fort.kind<0:
		open_arsenal()
		return
	if state in ["atlas","play"] and key==KEY_I:
		sos.route()
		return
	if state in ["atlas","play"] and key==KEY_O:
		raid.route()
		return
	if state in ["atlas","play"] and key==KEY_J:
		if upload>=0:
			if state=="atlas": show_page(false,"Сначала заверши передачу")
			else: say("Сначала заверши передачу")
			return
		supplies.cycle()
		if state=="atlas": show_page()
		elif supplies.tracked>=0: say("Груз    /    "+supplies.NAMES[supplies.tracked])
		else: say("Отслеживание задания Миры")
		return
	if state in ["atlas","shop"]:
		if key==KEY_L:
			map_view.layer=(map_view.layer+1)%3
			map_view.queue_redraw()
		elif key==KEY_SPACE: map_view.reset(true)
		elif key==KEY_F: map_view.reset()
		elif key==KEY_DELETE: map_view.clear_pin()
		elif key==KEY_T: map_view.tower()
		elif key==KEY_R:
			map_view.nav.roads=not map_view.nav.roads
			map_view.queue_redraw()
		elif key==KEY_BACKSPACE:
			if map_view.stops.is_empty(): map_view.clear_pin()
			else:
				map_view.stops.pop_back()
				map_view.queue_redraw()
		elif key==KEY_P:
			map_view.center=map_view.flat(map_view.target())
			map_view.zoom=maxf(map_view.zoom,1.5)
			map_view.limit()
			map_view.queue_redraw()
		if key in [KEY_M,KEY_ESCAPE]: set_mode("play")
		elif key in [KEY_1,KEY_2,KEY_3,KEY_4]: purchase(key-KEY_1)
		return
	if state=="play" and key==KEY_F10:
		photo=not photo
		hud.visible=not photo
		gun.visible=not photo and not driving
		return
	if state=="play" and key==KEY_M:
		show_page()
		return
	if state=="play" and key==KEY_TAB and not driving:
		set_mode("pack")
		refresh_pack()
		return
	if state=="pack":
		if key==KEY_K:
			make_bolts()
			return
		if key in [KEY_TAB,KEY_ESCAPE]:
			set_mode("play")
		elif key in [KEY_H,KEY_G,KEY_C,KEY_1,KEY_2,KEY_3,KEY_4,KEY_5]:
			state="play"
			_input(e)
			state="pack"
			refresh_pack()
		return
	if key==KEY_F9 and (state=="play" or menu.section=="home"):
		load_slot(profiles.slot)
		return
	if key==KEY_F5 and state in ["play","pause"]:
		save_run()
		return
	if state!="play":
		menu.command(key)
		return
	if not driving and not field.primed and fort.command(key): return
	if key==KEY_Q and not driving:
		if scrap<=0: say("Для приманки нужна 1 деталь")
		elif loading<=0 and cooldown<=0:
			field.primed=true
			gun.inspect_time=0.
		return
	if field.primed:
		if key==KEY_ESCAPE: field.primed=false
		return
	if key==KEY_6:
		sos.launch()
		return
	if key==KEY_E and not driving and relay.use(): return
	if key==KEY_E and sos.use(): return
	if raid.command(key): return
	if key==KEY_Z and not driving:
		evade(Vector3(down(KEY_D)-down(KEY_A),0,down(KEY_S)-down(KEY_W)))
		return
	if key==KEY_Z and driving:
		rover.camera_toggle(not rover.chase,self)
		return
	if key==KEY_X and not driving and loading==0 and cooldown<=0:
		gun.inspect_time=2.05 if gun.inspect_time<=0 else minf(.35,gun.inspect_time)
		return
	if key==KEY_V:
		if driving:
			if abs(speed)<2: ride(false)
			else: say("Сначала остановись")
		elif hero.position.distance_to(car.position)<4: ride(true)
		else: say("Подойди к машине")
		return
	if key==KEY_T and hero.position.distance_to(car.position)<4 and fuel<100:
		if spend(2): fuel=minf(100,fuel+35)
		return
	if driving and key not in [KEY_ESCAPE,KEY_F,KEY_G,KEY_H]: return
	match key:
		KEY_ESCAPE: set_mode("pause")
		KEY_F: light.visible=not light.visible
		KEY_H:
			if meds>0 and hp<100:
				hp=minf(100,hp+45+15*perks[2])
				meds-=1
		KEY_G:
			if meals>0 and food<100:
				food=minf(100,food+50)
				meals-=1
		KEY_1,KEY_2,KEY_3,KEY_4,KEY_5: equip(key-KEY_1)
		KEY_N: construct()
		KEY_R: reload_weapon()
		KEY_C:
			if weapon==4 and not pack.visible: make_bolts()
			elif spend(2): rounds+=20
		KEY_E:
			if garage.near<0: interact()
		KEY_SPACE:
			if hero.is_on_floor() and not crouching:
				hero.velocity.y=6
				hunt.sound(hero.position,10.)

func evade(local_dir):
	if step_lock>0. or not hero.is_on_floor() or driving or crouching: return
	if energy<22.:
		say("Для рывка нужно 22 силы")
		return
	evade_dir=hero.basis*(Vector3.BACK if local_dir.is_zero_approx() else local_dir.normalized())
	energy-=22.
	sidestep=.245
	step_lock=1.15
	gun.inspect_time=0.
	hunt.sound(hero.position,10.)
	boots.volume_db=-10
	boots.pitch_scale=.75
	boots.play()

func make_bolts():
	if spend(1):
		bolts+=4
		say("Собрано 4 болта")
	if pack.visible: refresh_pack()

func reload_weapon():
	if loading>0: return
	if weapon==4:
		if mag>0 or bolts==0: return
		bolts-=1
		mag=1
		cock_delay=0.
	else:
		var amount=mini(arsenal.capacity(weapon)-mag,rounds)
		if amount<=0: return
		mag+=amount
		rounds-=amount
	loading=1.
	cooldown=reload_seconds()

func reload_seconds():
	if weapon==4: return .79 if supplies.rank()==3 else 1.26
	return arsenal.reload_time(weapon)

func say(msg):
	toast=msg
	ttl=2

func spend(cost):
	if scrap<cost:
		say("Не хватает деталей")
		return false
	scrap-=cost
	return true

func wall(p,yaw):
	fort.place(Vector3(p.x,0,p.z),yaw,0)

func interact():
	if supplies.claim(): return
	if mission_action(): return
	if target==null: return
	if target==home:
		if defense<0 and not profiles.completed:
			save_run(false)
			defense=25 if stage==4 else 40
			relay.support()
			enemy(home+Vector3(0,0,-27),38,false,true)
			wave=0
			film.play("breach")
	elif target in towers:
		if towers.find(target) in fixed: return
		if spend(3):
			var i=towers.find(target)
			fixed.append(i)
			lamps[i].material_override=Kit.glow(mint)
			say("Северная ТЭЦ    /    Фонари квартала запитаны" if i==1 else "В эфире • "+names[i])
			for j in 4:
				for trial in 9:
					var spot=target+Vector3(19,0,0).rotated(Vector3.UP,j*PI*.5+trial*.17)
					if clear_space(land.snap(spot),Vector3(1,2,1),0):
						var kind=CALLER if j==1 else (GUARD if j==2 and fixed.size()>1 else 0)
						enemy(spot,2 if j==0 else (5 if kind==GUARD else 3),j==0,false,[],kind).remember(target,14.)
						break
			relay.tower(i)
			save_run(false)
			if fixed.size()==2: film.play("tunnel")
	elif items.has(target):
		taken[target]=true
		items[target].queue_free()
		items.erase(target)
		scrap+=4
		rounds+=9
		meals+=1
		if taken.size()%2==0: meds+=1
		say("+4 детали    +9 патронов    +1 паёк")

const CALLER=5
const GUARD=6

func enemy(p,life=3,runner=false,giant=false,record=[],variant=0,clothes=-1):
	var b=CharacterBody3D.new()
	add_child(b)
	b.collision_layer=2
	b.collision_mask=11
	b.floor_snap_length=.4
	b.position=land.snap(p)
	var col=CollisionShape3D.new()
	col.shape=BoxShape3D.new()
	col.shape.size=Vector3(.75,1.9,.7)
	col.position.y=.95
	b.add_child(col)
	var model=Actor.new().make(b,2 if giant else (1 if runner else variant),clothes)
	model.name="Model"
	shadow(b,Vector3.ZERO,.84,.71)
	foes[b]=life
	if giant:
		boss=b
		model.scale=Vector3.ONE*2
		col.shape.size=Vector3(1.59,3.84,1.38)
		col.position.y=1.92
	if runner: runners[b]=true
	var mind=hunt.spawn(b,record)
	b.reset_physics_interpolation()
	return mind

func shoot(melee):
	if not melee and mag==0:
		if weapon==4:
			if bolts: reload_weapon()
			else: say("C    Собрать 4 болта за 1 деталь")
			return
		say("R   перезарядить    /    C   собрать патроны")
		return
	if not melee:
		mag-=1
		kick=1.0
	cooldown=.46 if melee else arsenal.delay(weapon)
	gun.shoot(melee)
	if weapon==4 and not melee:
		field.launch(false)
		hunt.sound(hero.position,5.)
		cock_delay=.21
		wait_release=true
		click.pitch_scale=.68
		click.play()
		return
	if not melee: sparks.eject(cam)
	hunt.sound(hero.position,4. if melee else arsenal.noise(weapon))
	var sound=Sound.cue(4 if melee else weapon)
	if sfx.stream!=sound: sfx.stream=sound
	sfx.pitch_scale=randf_range(.95,1.05)
	sfx.volume_db=-10 if melee else (-15 if arsenal.silent(weapon) else -6)
	if shotgun and not melee: bolt_delay=.28
	sfx.play()
	var start=cam.global_position
	var spread=shotgun and not melee
	for i in (8 if spread else 1):
		var direction=-cam.global_basis.z
		if i>0:
			var angle=i*TAU/7
			direction+=cam.global_basis*Vector3(cos(angle),sin(angle),0)*arsenal.spread()
		var reach=3 if melee else arsenal.reach(weapon)
		var ray=PhysicsRayQueryParameters3D.create(start,start+direction*reach,27,[hero.get_rid()])
		var hit=get_world_3d().direct_space_state.intersect_ray(ray)
		if hit and i<3 and quality>0: sparks.impact(hit.position,hit.normal,foes.has(hit.collider))
		if hit: impact(hit,weapon,melee)

const RAM=7
func impact(hit,source,melee):
	if hit and hit.collider.has_meta("jammer"):
		sos.disable(hit.collider.get_meta("jammer"))
		return
	if hit and hit.collider.has_meta("supply"):
		if shatter(hit.collider):
			scrap+=2
			rounds+=6
			say("Тайник   +2 детали   +6 патронов")
	elif hit and foes.has(hit.collider):
		var b=hit.collider
		if source<5: hunt.on_hit(b)
		elif source==5 and b!=boss: b.get_meta("mind").remember(hit.emitter,8.)
		var actor=b.get_node("Model")
		var mind=b.get_meta("mind")
		var feedback="Попадание"
		actor.flinch=1.0
		if source==RAM:
			foes[b]-=hit.damage
		else:
			var height=hit.position.y-b.position.y
			var head=height>(3.1 if b==boss else 1.55)
			var damage=3 if head else (2 if melee else 1)
			if source==3 and not melee: damage+=6
			if source==6: damage+=1
			if source==4 and not melee: damage+=2
			if source<4 and not melee: damage+=arsenal.bonus(source,head)
			if b==boss: damage=hunt.boss_damage(b,damage,head)
			if source<5 and b!=boss:
				var front=(-b.basis.z).dot((hero.position-b.position).normalized())>.32
				if mind.plates>0 and front and height>.91 and not head:
					var absorbed=mini(mind.plates,damage)
					damage-=absorbed
					mind.plates-=absorbed
					actor.sync_plates(mind.plates)
					feedback="Броня   %d / 3"%mind.plates if mind.plates else "Броня разбита"
					if quality>0: sparks.impact(hit.position,-b.basis.z,false)
				elif height<.81:
					mind.limp=3.
					feedback="Ранение ноги"
				elif head: feedback="В голову"
			if damage>0 and b!=boss and source!=5:
				if mind.action==hunt.HOWL:
					hunt.stagger(b,.85)
					feedback="Крик прерван"
				elif melee or height<.81 or mind.action==hunt.DASH:
					hunt.stagger(b,.48)
				elif mind.action==hunt.CLAW: hunt.stagger(b,.25)
			foes[b]-=damage
		if source<5:
			confirm=.19
			fatal=foes[b]<=0
		if foes[b]<=0:
			kills+=1
			tokens+=1
			scrap+=1
			runners.erase(b)
			foes.erase(b)
			if b==boss: boss=null
			b.collision_layer=0
			b.collision_mask=0
			if source==RAM:
				rammed+=1
				b.add_collision_exception_with(car)
				b.collision_mask=1
				b.get_node("Model").collapse(hit.launch)
				say("Таран    +1 деталь    +1 жетон")
			else:
				b.get_node("Model").collapse()
				say("Заражённый уничтожен    +1 деталь")
		elif source<5: say(feedback)

func sky():
	var phase=clock*.024
	var day=smoothstep(-.45,.36,cos(phase))
	var dusk=maxf(1.-smoothstep(.12,.92,absf(cos(phase))),.43*(1.-smoothstep(0.,.8,absf(sin(phase)))))
	var mist=smoothstep(.12,.88,sin(clock*.055-1.6))
	var solar=Vector3(-.36+1.22*sin(phase),.31+.45*maxf(0.,cos(phase)),-1.).normalized()
	var air=env.sky.sky_material
	air.set_shader_parameter("solar",solar)
	air.set_shader_parameter("hours",clock)
	air.set_shader_parameter("day",day)
	air.set_shader_parameter("dusk",dusk)
	air.set_shader_parameter("storm",mist)
	wetness=mist
	# Derive both wetting and drying from the saved clock. A shower ends
	# before the water in depressions evaporates.
	var cycle=fposmod(clock*.055-1.6,TAU)
	saturation=smoothstep(.53,.98,mist) if cycle<PI*.5 else 1.-smoothstep(2.14,4.24,cycle)
	Kit.palette.set_shader_parameter("rain",maxf(.78*saturation,mist))
	Actor.Cast.weather(maxf(.78*saturation,mist),quality)
	Kit.palette.set_shader_parameter("evening",clampf(1.-day+.28*dusk+.18*mist,0.,1.))
	atmosphere.lighting(self,solar,day,dusk,mist)
	rain.mesh.material.set_shader_parameter("strength",smoothstep(.52,.89,mist))
	rain.mesh.material.set_shader_parameter("daylight",day)
	if state=="play" and mist>.72 and clock>=next_storm:
		storm_start=clock
		next_storm=clock+16.+3.*sin(clock)
		rumble_delay=1.4+.6*cos(clock)
	var glow=0.
	if storm_start>=0.: glow=exp(-4.6*maxf(0.,clock-storm_start))
	if gun.reduced or quality==0: glow=0.
	env.ambient_light_energy+=glow*.35
	air.set_shader_parameter("lightning",glow)

func down(key):
	return float(Input.is_physical_key_pressed(key))

var intro_time=0.0
func _physics_process(d):
	if state=="win":
		if auto_films:
			evac.depart(self,d)
		else:
			clock+=d
			evac.fly(self,d,true)
			launch_cam.look_at(evac.position+Vector3(-5.,0,-1.5))
		return
	if state=="start":
		intro_time+=d
		air_life.tick(launch_cam.position,intro_time,false,false,false)
		launch_cam.position=Vector3(-8+.42*sin(intro_time*.18),1.48+.09*sin(intro_time*.28),1.56+.41*sin(intro_time*.19))
		launch_cam.look_at(Vector3(-4.53,2.023,-7.66))
		env.sky.sky_material.set_shader_parameter("hours",intro_time)
	if get_tree().has_meta("resume_run"):
		get_tree().remove_meta("resume_run")
		profiles.slot=get_tree().get_meta("next_slot",profiles.slot)
		get_tree().remove_meta("next_slot")
		restore()
		# Let the physics server sync restored transforms before moving projectiles.
		return
	if get_tree().has_meta("new_run"):
		get_tree().remove_meta("new_run")
		begin_run()
	if state!="play": return
	clock+=d
	step_lock=maxf(0.,step_lock-d)
	if rumble_delay>=0.:
		rumble_delay-=d
		if rumble_delay<0.: thunder.play()
	confirm=maxf(0.,confirm-d)
	sparks.tick(d)
	ttl-=d
	cooldown-=d
	hurt-=d
	grace=maxf(0.,grace-d)
	wave-=d
	sky()
	food=maxf(0,food-d*[.26,.42,.53][profiles.level])
	if food==0: hp-=d*2
	var move=hero.basis*Vector3(down(KEY_D)-down(KEY_A),0,down(KEY_S)-down(KEY_W)).normalized()
	if energy<=1: exhausted=true
	if energy>=30: exhausted=false
	crouching=not driving and down(KEY_CTRL)>0
	stance=move_toward(stance,1.0 if crouching else 0.0,d*5.5)
	cam.position.y=1.58-.57*smoothstep(0.,1.,stance)
	var capsule=hero.get_child(0)
	var height=1.8-stance*.57
	if capsule.shape.height!=height:
		capsule.shape.height=height
		capsule.position.y=height*.5
	var secondary=fort.kind<0 and not driving and not field.primed and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	bow_aim=weapon==4 and secondary and loading<=0. and gun.toss==0.
	var run=not driving and not crouching and not bow_aim and not field.primed and down(KEY_SHIFT)>0 and not exhausted and move.length()>0
	energy=clampf(energy+d*(-12*(1-.15*perks[1]) if run else 7),0,100)
	if hero.position.y<-.48: move*=.61
	hero.velocity=move*(10 if run else lerpf(5.5,2.22,stance))*(.72 if bow_aim else 1.)+Vector3.UP*(hero.velocity.y-d*18)
	if sidestep>0. and not driving:
		var stride=8.+7.*sin(PI*sidestep/.245)
		hero.velocity=evade_dir*stride+Vector3.UP*hero.velocity.y
	sidestep=maxf(0.,sidestep-d)
	if driving: drive(d)
	else: hero.move_and_slide()
	rover.update(self,d)
	traces.tick(self,d)
	atmosphere.motion(self)
	for person in locals:
		var distance=hero.position.distance_to(person.global_position)
		person.rig.distance_lod(distance,quality,cam.fov)
		if distance<36:
			person.animate(d,0,9)
			var dir=hero.position-person.global_position
			if dir.length()<6: person.rotation.y=lerp_angle(person.rotation.y,atan2(-dir.x,-dir.z),d*4)
	var zoom=weapon==3 and secondary
	var target_fov=24. if zoom else (81. if driving else (49. if bow_aim else 75.))
	cam.fov=move_toward(cam.fov,target_fov,d*310.)
	if absf(cam.fov-target_fov)<.1: cam.fov=target_fov
	gun.visible=fort.kind<0 and cam.fov>=44 and not driving and not photo
	hero.position.x=clampf(hero.position.x,-500,500)
	hero.position.z=clampf(hero.position.z,-500,500)
	var p=hero.position
	stream(p)
	atmosphere.surfaces(self)
	supplies.tick(d)
	field.tick(d)
	if cock_delay>0.:
		cock_delay=maxf(0.,cock_delay-d)
		if cock_delay==0. and weapon==4 and not driving: reload_weapon()
	air_life.tick(p,clock,cos(clock*.024)<-.24,wetness>.4,quality>0 and not driving)
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): wait_release=false
	if fort.kind<0 and sidestep<=0. and cooldown<=0 and loading<=0. and not driving and not field.primed and not wait_release:
		if weapon<3 and secondary: shoot(true)
		elif Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): shoot(false)
	if wave<=0 and foes.size()<[19,25,30][profiles.level] and (defense>=0 or p.distance_to(CAMP)>15.):
		wave=(1.7 if defense>=0 else 8-fixed.size())*[1.35,1.,.82][profiles.level]
		var roll=randf()
		var fast=roll<.23
		var variant=0
		if not fast and (clock>30. or not fixed.is_empty()):
			if roll<.36: variant=CALLER
			elif roll<.51: variant=GUARD
		for attempt in 7:
			var spot=Vector3(p.x,0,p.z)+Vector3(25,0,0).rotated(Vector3.UP,randf()*TAU)
			spot=land.snap(spot)
			if maxf(absf(spot.x),absf(spot.z))>498 or not clear_space(spot,Vector3(1,2,1),0): continue
			var mind=enemy(spot,2 if fast else (5 if variant==GUARD else 3),fast,false,[],variant)
			mind.remember(p+Vector3(randf_range(-6.,6.),0,randf_range(-6.,6.)),12.)
			break
	fort.tick(d)
	sos.tick(d)
	hunt.tick(d,run,move.length()>0)
	hunt.identify(zoom or bow_aim)
	relay.tick(d)
	if hp<=0:
		set_mode("dead")
		return
	target=null
	var prompt=""
	var goal="Ворота"
	var nearest=9999.
	for i in towers.size():
		if i in fixed: continue
		var dist=p.distance_to(towers[i])
		if dist<nearest:
			nearest=dist
			goal=names[i]
		if dist<4:
			target=towers[i]
			prompt="E    Запустить вышку    /    3 детали"
	if fixed.size()==4:
		nearest=p.distance_to(home)
		if defense>=0:
			if nearest<18: defense=maxf(0,defense-d)
			goal="Оборона  %d с"%ceili(defense) if nearest<18 else "Вернись к воротам"
			evac.fly(self,d)
			if defense==0 and nearest<18 and not foes.has(boss):
				profiles.completed=true
				relay.finish_pin(home)
				relay.finish()
				defense=-1.
				save_run(false)
				sos.flyer.hide()
				if not film.play(film.ending_id(),"win"): set_mode("win")
				return
		elif profiles.completed:
			goal="Свободная игра"
		elif nearest<5:
			target=home
			prompt="E    Вызвать спасателей"
	if target==null:
		for pos in items:
			if pos.distance_to(p)<3:
				target=pos
				prompt="E    Забрать припасы"
				break
	boss_bar.text=hunt.boss_caption()
	if defense==0 and nearest<18 and foes.has(boss): goal="Убей Тарана"
	var distance=p.distance_to(car.position)
	rain.emitting=wetness>.52 and (driving or get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*2,p+Vector3.UP*7,1,[hero.get_rid()])).is_empty())
	rain.visible=rain.emitting
	# Lead the emitter on fast drives so droplets reach the road around the camera.
	var advance=car.velocity*.29 if driving else Vector3.ZERO
	rain.position=Vector3.UP*6.+hero.basis.inverse()*advance
	ui.weather="ДОЖДЬ" if wetness>.52 else "ТУМАН" if wetness>.22 else "ЯСНО"
	if driving:
		prompt="T    Заправить за 2 детали" if fuel<10 else ""
		if garage.tow<0.: prompt=""
	elif distance<4: prompt="V   За руль     T   Заправить за 2 детали"
	
	hint.text=toast if ttl>0 else prompt
	mission_tick(d,p)
	if state!="play": return
	map_view.tick()
	garage.tick(d)
	raid.tick(d)
	if raid.near>=0 and ttl<=0.: hint.text=""
	if garage.near>=0 and (ttl<=0. or garage.progress>0.):
		hint.text="Удерживай E    /    "+garage.PARTS[garage.found.size()]+"    •    Шумно"
	if driving and garage.tow>0.: hint.text="Возврат на дорогу"
	if supplies.near>=0 and not driving: hint.text="E    Открыть груз    /    "+supplies.PARTS[supplies.rank()]
	if fort.kind>=0 or (fort.focus!=null and ttl<=0.): hint.text=fort.hint()
	if field.primed: hint.text="Отпусти Q    Бросить за 1 деталь       Esc    Отмена"
	if not driving and fort.kind<0 and not field.primed and ttl<=0.:
		var local=relay.prompt()
		if local!="": hint.text=local
	effects(d,move.length()>0,run)
	ui.objective=goal if profiles.completed else "%s    /    %d м"%[goal,nearest]
	ui.queue_redraw()
	radar.queue_redraw()

func save_run(notify=true):
	if hp<=0.: return
	var structures=fort.store()
	var zombies=[]
	for b in foes: zombies.append([b.position,foes[b],runners.has(b),b==boss,b.get_meta("mind").store(b),b.get_node("Model").mode,b.get_node("Model").outfit])
	clips[weapon]=mag
	var gear={"dirt":rover.dirt_load,"level":profiles.level,"completed":profiles.completed,"relay":relay.store(),"arsenal":arsenal.store(),"step_lock":step_lock,"rescue":sos.store(),"raid":raid.store(),"garage":[garage.found,garage.charge,garage.depleted],"rammed":rammed,"stops":map_view.stops,"roads":map_view.nav.roads,"pin":map_view.pin,"pin_name":map_view.name_pin,"bolts":bolts,"cargo":supplies.store(),"field":field.store(),"chase":rover.chase,"loading":loading,"cock":cock_delay,"cooldown":cooldown}
	var extra=[weapon,clips,car.transform,fuel,driving,cabins,stage,upload,tokens,perks,pulse,broken,gear]
	var ok=profiles.write([hero.position,hero.rotation.y,cam.rotation.x,hp,energy,food,scrap,meds,meals,rounds,mag,kills,fixed,clock,taken,defense,structures,zombies,shotgun,spare_mag,light.visible,extra])
	var info="Сохранено    /    Слот %d"%(profiles.slot+1) if ok else "Ошибка записи"
	if notify or not ok: say(info)
	if state=="pause":
		menu.open()
		menu.note=info

# Old saves can now sit inside a tree or a newly placed building.
func safe_start(body,extent):
	var q=PhysicsShapeQueryParameters3D.new()
	q.shape=BoxShape3D.new()
	q.shape.size=extent
	q.exclude=[body.get_rid()]
	q.collision_mask=1
	for j in 129:
		var offset=Vector3.RIGHT.rotated(Vector3.UP,j*2.4)*sqrt(j)*1.7
		var p=land.snap(body.position+offset)
		if maxf(absf(p.x),absf(p.z))>499: continue
		q.transform=Transform3D(body.basis,p+Vector3.UP*(extent.y*.5+.04))
		if get_world_3d().direct_space_state.intersect_shape(q,1).is_empty():
			body.position=p
			body.reset_physics_interpolation()
			return

func restore():
	var path=current_save()
	if path.is_empty(): return
	var a=profiles.load_data(path)
	if a.is_empty(): return
	profiles.remember()
	var old=path==profiles.legacy
	hero.position=a[0]
	if old and path not in [V20,V19,V18,V17,V16,V15,V14]: hero.position=land.snap(hero.position)
	if a.size()<22 or a[21].size()==6:
		if absf(hero.position.x-64)<23 and absf(hero.position.z-14)<10:
			hero.position=Vector3(64,0,5)
		if hero.position.distance_to(WRECK+Vector3.BACK*3.5)<5: hero.position.x=-2
	if a.size()<22:
		if absf(hero.position.x)<96 and hero.position.z< -96 and hero.position.z> -224:
			hero.position.x=roundf(hero.position.x/64)*64
		if hero.position.distance_to(car.position)<3: hero.position.x=1
	hero.rotation.y=a[1]
	cam.rotation.x=a[2]
	hp=a[3]
	energy=a[4]
	food=a[5]
	scrap=a[6]
	meds=a[7]
	meals=a[8]
	rounds=a[9]
	mag=a[10]
	kills=a[11]
	rammed=0
	fixed=a[12]
	clock=a[13]
	taken=a[14]
	defense=a[15]
	for w in a[16]:
		if w.size()==2: wall(w[0],w[1])
		else: fort.place(w[0],w[1],w[2],w[3],w[4])
	for z in a[17]:
		var mind=enemy(z[0],z[1],z.size()>2 and z[2],z.size()>3 and z[3],z[4] if z.size()>4 else [],z[5] if z.size()>5 else 0,z[6] if z.size()>6 else -1)
		if z.size()<=4: mind.remember(hero.position,6.)
	if a.size()>=21:
		shotgun=a[18]
		spare_mag=a[19]
		light.visible=a[20]
		weapon=1 if shotgun else 0
		clips[1-weapon]=spare_mag
	if a.size()==22:
		var extra=a[21]
		weapon=extra[0]
		clips=extra[1]
		if clips.size()==4: clips.append(1)
		car.transform=extra[2]
		car.position=land.snap(car.position)
		align_car()
		if extra.size()==6:
			if absf(car.position.x-64)<23 and absf(car.position.z-14)<11:
				car.position=Vector3(64,0,0)
			if car.position.distance_to(WRECK+Vector3.BACK*3.5)<7: car.position.x=-3
		car.reset_physics_interpolation()
		fuel=extra[3]
		if extra[4]: ride(true)
		cabins=extra[5]
		if extra.size()>=11:
			stage=extra[6]
			upload=extra[7]
			tokens=extra[8]
			perks=extra[9]
			pulse=extra[10]
		if extra.size()>11:
			broken=extra[11]
			for pos in broken:
				if stock.has(pos): stock[pos].queue_free()
		for house in cabins:
			house[0]=land.snap(house[0])
			building(self,house[0],house[1],0)
	equip(weapon)
	if a.size()==22 and a[21].size()>=13:
		var gear=a[21][12]
		profiles.level=gear.get("level",1)
		profiles.completed=gear.get("completed",false)
		if profiles.completed: grace=2.
		arsenal.restore(gear.get("arsenal",[]))
		step_lock=gear.get("step_lock",0.)
		if gear.has("rescue"): sos.restore(gear.rescue)
		if gear.has("raid"): raid.restore(gear.raid)
		if gear.has("garage"): garage.restore(gear.garage)
		rammed=gear.get("rammed",0)
		rover.dirt_load=clampf(gear.get("dirt",.08),0.,1.)
		map_view.pin=gear.get("pin")
		map_view.stops=gear.get("stops",[])
		map_view.nav.roads=gear.get("roads",true)
		map_view.name_pin=gear.get("pin_name","Моя метка")
		bolts=gear.bolts
		supplies.restore(gear.cargo)
		field.restore(gear.field)
		if gear.chase and driving: rover.camera_toggle(true,self)
		loading=gear.loading
		cock_delay=gear.cock
		cooldown=gear.cooldown
		relay.restore(gear.get("relay",{}))
	# A previous run may be inside the archive, behind its new locked door.
	if old:
		for body in [car,hero]:
			var local=body.position-relay.BASE
			if absf(local.x)<6. and local.z>=-10.5 and local.z<=.5:
				body.position=land.snap(relay.BASE+Vector3(0,0,11 if body==car else 6))
	stream(hero.position)
	var new_obstacle=old and (hero.position.distance_to(relay.BASE)<23. or car.position.distance_to(relay.BASE)<23.)
	if old and path!=V20:
		for site in sos.sites:
			if site.distance_to(hero.position)<5. or site.distance_to(car.position)<6.: new_obstacle=true
	if path==V15:
		for site in raid.sites:
			if site.distance_to(hero.position)<2. or site.distance_to(car.position)<4.: new_obstacle=true
	if (old and path not in [V20,V19,V18,V17,V16,V15]) or new_obstacle:
		if not driving: safe_start(hero,Vector3(.96,1.8,.96))
		if hero.position.distance_to(car.position)>112: stream(car.position)
		safe_start(car,Vector3(2.1,1.65,4.1))
		align_car()
		if driving: hero.transform=car.transform
		stream(hero.position)
	hero.reset_physics_interpolation()
	for i in fixed: lamps[i].material_override=Kit.glow(mint)
	for pos in taken:
		if items.has(pos):
			items[pos].queue_free()
			items.erase(pos)
	set_mode("play")
	sky()
	atmosphere.surfaces(self)
	if old: say("Перенесено из старой версии    /    F5 для записи")
	elif path.ends_with(".bak"): say("Загружена резервная копия")

func refresh_pack():
	clips[weapon]=mag
	var values=[meds,meals,rounds,scrap]+clips
	bolt_button.disabled=scrap==0
	bolt_button.text="K     +4 болта за 1 деталь     /     Запас  %d"%bolts if scrap>0 else "Нужна 1 деталь     /     Запас  %d"%bolts
	upgrades.text="Грузы   %d / 3     •     "%supplies.rank()+supplies.brief()
	if supplies.rank()>0: upgrades.text+="\nУстановлено     "+"   /   ".join(supplies.PARTS.slice(0,supplies.rank()))
	for i in 9:
		counts[i].text=str(values[i])
		tiles[i].queue_redraw()

var car=CharacterBody3D.new()
var driving=false
var speed=0.0
var fuel=65.0
var cabins=[]
var weapon=0
var clips=[12,6,30,5,1]
var guns=["ПИСТОЛЕТ","ДРОБОВИК","АВТОМАТ","ВИНТОВКА","АРБАЛЕТ"]

func setup_car():
	car.position=Vector3(-2,0,-5)
	add_child(car)
	car.add_to_group("cover")
	car.collision_mask=3
	var hit=CollisionShape3D.new()
	hit.shape=BoxShape3D.new()
	hit.shape.size=Vector3(2,1.6,4)
	hit.position.y=.84
	car.add_child(hit)
	rover=preload("res://art/rover.gd").new()
	car.add_child(rover)
	rover.camera_setup(env)
	shadow(car,Vector3.ZERO,2.05,4.1)

var rover
func clear_space(p,size_,yaw):
	var q=PhysicsShapeQueryParameters3D.new()
	q.collision_mask=7
	q.shape=BoxShape3D.new()
	q.shape.size=size_
	q.transform=Transform3D(Basis(Vector3.UP,yaw),p+Vector3.UP*(size_.y*.5+.06))
	return get_world_3d().direct_space_state.intersect_shape(q,1).is_empty()

func ride(on):
	sidestep=0.
	if not on:
		for side in [2,-2]:
			var pos=land.snap(car.position+car.basis.x*side)
			if clear_space(pos,Vector3(1,2,1),0):
				hero.position=pos
				break
		if hero.position.distance_to(car.position)<1:
			say("Выход перекрыт")
			return
	driving=on
	garage.tow=0.
	garage.boosting=false
	slip=0.
	handbrake=false
	car.velocity=Vector3.ZERO
	rover.camera_toggle(false,self)
	speed=0
	gun.visible=not on and not photo
	hero.collision_layer=0 if on else 1
	hero.collision_mask=0 if on else 11
	if on:
		stance=0.
		crouching=false
		cam.position.y=1.58
		hero.get_child(0).shape.height=1.8
		hero.get_child(0).position.y=.9
	if on:
		hero.transform=car.transform
		cam.rotation.x=-.192
		align_car()
	else: cam.rotation.x=0
	hero.reset_physics_interpolation()

var rammed=0
var slip=0.
var handbrake=false
const RAM_SPEED=4.0

func ram(b,direction:Vector3,point:Vector3):
	var pace=absf(speed)
	var side=car.basis.x*(1. if car.to_local(b.position).x>=0 else -1.)
	if pace<RAM_SPEED:
		if b==boss:
			speed=0.
		else:
			b.move_and_collide((direction+side*.72)*minf(.17,pace*.08))
			b.get_node("Model").flinch=.82
		return
	var damage=roundi(4.+pace*.6) if b==boss else foes[b]
	var launch=direction*minf(10.,pace*.52)+side*5.+Vector3.UP*(3.+pace*.09)
	if quality>0: sparks.impact(point,-direction,true)
	impact({"collider":b,"damage":damage,"launch":launch},RAM,false)
	if foes.has(b):
		say("Таран    −%d ОЗ    /    Осталось %d"%[damage,foes[b]])
		speed=0.
	else:
		speed*=.99 if garage.found.size()>=2 else .97

func drive(d):
	handbrake=down(KEY_SHIFT)>0
	var brake=down(KEY_SPACE)>0 or handbrake
	var accel=down(KEY_W)-down(KEY_S) if not brake and fuel>0 else 0.
	var ford=car.position.y<-.48
	garage.throttle(d,not ford and accel>0. and speed>4.)
	# Smooth shoulder transition. Grip affects braking and lateral recovery,
	# never damage thresholds or the low-speed escape from a horde.
	var loose=smoothstep(2.65,4.65,Roads.contact_distance(car.position))
	var grip=1.-.13*saturation-loose*(.13+.14*saturation)
	var top_speed=8. if ford else (35. if garage.boosting else 26.)*(1.-loose*(.09+.09*saturation))
	var decel=35. if down(KEY_SPACE)>0 else (16. if handbrake else 12.)
	if garage.boosting: decel=21.
	if not ford:
		if brake or accel*speed<0.: decel*=grip
		elif accel==0.: decel*=1.+loose*.23
		else: decel*=lerpf(.5,1.,grip)
	speed=move_toward(speed,accel*(top_speed if accel>0 else (5. if ford else 9.)),d*decel)
	var turn=(down(KEY_A)-down(KEY_D))*clampf(speed/5.,-1.,1.)
	var yaw=turn*(2.55 if handbrake else 1.6)*d
	car.rotate_y(yaw)
	# The wheels change heading before the vehicle regains traction.
	if handbrake:
		slip=move_toward(clampf(slip-yaw,-.8,.8),0.,d*.7*grip)
	else:
		var drift=-turn*(.034+.36*(1.-grip))*smoothstep(6.,24.,absf(speed))
		slip=move_toward(slip,drift,d*3.8*grip)
	if absf(speed)<2.: slip=0.
	car.velocity=-car.basis.z.rotated(Vector3.UP,slip)*speed
	var start=car.position
	var motion=car.velocity*d
	var solid=false
	# Resolve contacts in travel order so scenery shields enemies behind it.
	for i in 12:
		if motion.is_zero_approx(): break
		var hit=car.move_and_collide(motion)
		if not hit: break
		motion=hit.get_remainder()
		var body=hit.get_collider()
		if foes.has(body):
			ram(body,car.velocity.normalized(),hit.get_position())
			if foes.has(body): break
			motion*=.99 if garage.found.size()>=2 else .97
		else:
			solid=true
			motion=motion.slide(hit.get_normal())
			motion.y=0.
	var limit=car.position.clamp(Vector3(-498,-100,-498),Vector3(498,100,498))
	if limit!=car.position: solid=true
	car.position=land.snap(limit)
	align_car()
	if solid and car.position.distance_to(start)<absf(speed)*d*.4: speed=0.
	var consumption=.055*(.75 if garage.found.size()>=1 else 1.)
	fuel=maxf(0,fuel-car.position.distance_to(start)*consumption*(1.6 if garage.boosting else 1.))
	garage.recover(d)
	hero.transform=car.transform
	hero.velocity=Vector3.ZERO

func align_car():
	var p=car.position
	var f=car.basis.z*1.5
	var r=car.basis.x
	rover.rotation.x=atan2(land.height(p-f)-land.height(p+f),3.)
	rover.rotation.z=atan2(land.height(p+r)-land.height(p-r),2.)
	car.get_child(0).rotation=rover.rotation
	car.get_child(2).rotation=rover.rotation
	if driving: cam.rotation.x=-.192+rover.rotation.x

func construct():
	var p=hero.position-hero.basis.z*7
	p=land.snap(p)
	if not level_site(p,6.,.16) or p.y<0.:
		say("Найди ровную сухую площадку")
		return
	if maxf(abs(p.x),abs(p.z))>492 or not clear_space(p,Vector3(9,6,9),hero.rotation.y):
		say("Нужна свободная площадка 9 × 9 м")
	elif spend(10):
		cabins.append([p,hero.rotation.y])
		building(self,p,hero.rotation.y,0)
		say("Дом построен")

func equip(index):
	cock_delay=0.
	bow_aim=false
	clips[weapon]=mag
	weapon=index
	mag=clips[index]
	shotgun=index==1
	gun.equip(index)
	loading=0
	cooldown=maxf(cooldown,.35)

var rain=CPUParticles3D.new()
func setup_rain():
	hero.add_child(rain)
	rain.position.y=6
	rain.amount=690
	rain.lifetime=.65
	rain.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents=Vector3(8,1,8)
	rain.direction=Vector3(.09,-1,0)
	rain.spread=1.5
	rain.initial_velocity_min=12
	rain.initial_velocity_max=15
	rain.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rain.mesh=QuadMesh.new()
	rain.mesh.size=Vector2(.012,.18)
	rain.mesh.material=ShaderMaterial.new()
	rain.mesh.material.shader=preload("res://rain.gdshader")
	rain.emitting=false

# Optional survivor campaign
const CAMP=Vector3(64,0,12)
const RADIO=Vector3(-16,0,-146)
const WRECK=Vector3(2,0,194)
const STORY=["Познакомься с Мирой","Найди рацию в Северном квартале","Скачай данные у южного конвоя","Верни записи Мире","Связь восстановлена"]
const NOTES=[
	"У дороги на восток горит жёлтый маяк.\nМира ищет кого-нибудь для вылазки.\nПодойди к прилавку и нажми E.",
	"«Последний раз водители вышли на связь\nс крыши. Рацию сбросили в подъезд».\nИщи жёлтый кейс на первом этаже.",
	"«Они свернули на юг! В грузовике есть\nсамописец». Запусти передачу клавишей E.\nОставайся в радиусе 15 м в течение 25 с.",
	"«Слышу тебя! Возвращайся с записями».\nПередай их Мире через E. Награда —\n12 жетонов и поддержка при эвакуации.",
	"Колонна найдена. Мира передаст координаты\nпилотам. При вызове эвакуации оборона\nзаймёт 25 секунд вместо 40."
]
var stage=0
var upload=-1.0
var tokens=5
var perks=[0,0,0]
var page
var map_view
var heading
var details
var footer
var radio_box
var marker
var beacon
var pulse=0.0

func destination():
	if supplies.tracked>=0 and upload<0: return supplies.SITES[supplies.tracked]
	return [CAMP,RADIO,WRECK,CAMP,CAMP][stage]

const Actor=preload("res://art/actor.gd")
var locals=[]
func survivor(p,role):
	var person=group(self,p)
	var model=Actor.new().make(person,3 if role=="mira" else 4,-1,role)
	locals.append(model)
	shadow(person,Vector3.ZERO,.88,.66)

func settlement():
	dressing(CAMP)
	for x in [-1,1]:
		building(self,CAMP+Vector3(x*13,0,5),PI,0)
		survivor(CAMP+Vector3(x*11,0,-1),"chief" if x<0 else "ilya")
		block(self,CAMP+Vector3(3*x,2,0),Vector3(.2,4,.2),"384449")
		part(self,CAMP+Vector3(3*x,3.5,0),Vector3(.36,.55,.36),"ffda77")
	block(self,CAMP+Vector3.UP*.54,Vector3(5,1.08,1),"73492e")
	part(self,CAMP+Vector3.UP*4,Vector3(7,.22,5),rust)
	survivor(CAMP+Vector3.BACK,"mira")
	radio_box=group(self,RADIO)
	part(radio_box,Vector3.UP*.6,Vector3(1.3,1.2,.86),"273339")
	part(radio_box,Vector3.UP*.92,Vector3(1.34,.22,.89),"ffda77")
	part(radio_box,Vector3(.46,1.78,0),Vector3(.06,1.2,.06),"212631")
	var truck=group(self,WRECK)
	block(truck,Vector3(0,1.45,2.6),Vector3(2.3,2.7,5),"485548")
	block(truck,Vector3(0,1,6.2),Vector3(2.3,1.95,2),"924734")
	for side in [-1,1]:
		for z in [1,4,6]:
			part(truck,Vector3(side*1.12,.48,z),Vector3(.4,.98,.97),"242a2d")
	part(truck,Vector3.UP*1.4,Vector3(1,.65,.32),"ffda77")
	beacon=group(self,CAMP+Vector3.UP*2.5)
	for side in [-1,1]:
		part(beacon,Vector3(side*.22,0,0),Vector3(.63,.13,.13),"ffda77").rotation.z=side*.65
	marker=label(ui,Vector2.ZERO,16)
	marker.hide()
	page=panel(hud,Vector2.ZERO,Vector2(1280,720),"101229f9")
	label(page,Vector2(24,12),23,"edf3ea").text="КАРТА   /   КОРДОН 07"
	label(page,Vector2(316,17),15,mint).text="Колесо  Масштаб     F  К себе     Пробел  Обзор     P  Цель     T  Вышка     R  Путь     L  Слои     O  Склад     I  SOS"
	map_view=preload("res://chart.gd").new()
	map_view.g=self
	map_view.size=Vector2(912,536)
	map_view.position=Vector2(24,54)
	page.add_child(map_view)
	map_view.status=label(page,Vector2(25,597),15,"ffd16d")
	label(page,Vector2(25,628),15).text="ЛКМ   Цель      Shift + ЛКМ   Добавить      ПКМ   Очистить      Backspace   Назад      M / Esc   Закрыть"
	var legend=panel(page,Vector2(24,663),Vector2(1232,39),"102731")
	legend.draw.connect(func():
		for i in map_view.LEGEND.size():
			var pt=Vector2(17+i*88,20)
			map_view.icon(legend,pt,i,10.)
			legend.draw_string(ThemeDB.fallback_font,pt+Vector2(14,5),map_view.LEGEND[i],0,-1,13,Color.WHITE))
	panel(page,Vector2(950,54),Vector2(306,596),"10252d")
	panel(page,Vector2(950,54),Vector2(306,3),"e7b45c")
	heading=label(page,Vector2(968,74),18,"ffda77")
	details=column(109,15,"f1f0de")
	panel(page,Vector2(968,366),Vector2(270,1),"34535b")
	label(page,Vector2(968,383),14,"97afbc").text="НАВИГАЦИЯ"
	map_view.route_info=column(410,16,"ffa4b1")
	panel(page,Vector2(968,470),Vector2(270,1),"34535b")
	footer=column(480,14,mint)

func column(y,px,col):
	var l=label(page,Vector2(968,y),px,col)
	l.size.x=270
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	return l

func show_page(shop=false,feedback=""):
	if state not in ["atlas","shop"]: map_view.reset()
	set_mode("shop" if shop else "atlas")
	map_view.queue_redraw()
	heading.text="МИРА    /    ОБМЕН" if shop else "ЭХО КОЛОННЫ    /    %d из 4"%stage
	if shop:
		details.text="1    Аптечка     /     2 жетона\n2    Паёк     /     1 жетон\n3    40 патронов     /     3 жетона\n4    3 детали     /     +1 жетон"
	else:
		details.text=STORY[stage]+"\n"+NOTES[stage].replace("\n"," ")+"\n\n"
		details.text+="J   Цель    /    "+("Передача" if upload>=0 else ("Мира" if supplies.tracked<0 else supplies.NAMES[supplies.tracked]))
		details.text+="\nГрузы   %d / 3     •     Вышки   %d / 4"%[supplies.rank(),fixed.size()]
	footer.text="Жетоны   %d     /     Детали   %d\n"%[tokens,scrap]
	if not shop:
		footer.text+="УЛУЧШЕНИЯ   /   УРОВЕНЬ\n"
		for i in 3:
			footer.text+="%d   %s   %d   •   %s\n"%[i+1,["Броня","Выносливость","Медицина"][i],perks[i],str(4+2*perks[i])+" жет." if perks[i]<3 else "макс."]
	if not shop and feedback=="":
		feedback="Склады  %d / 4     •     Доставки  %d"%[raid.cleared.size(),raid.delivered]
	footer.text+=feedback

func purchase(i):
	var shop=state=="shop"
	if shop and i==3:
		if scrap<3:
			show_page(true,"Мало деталей")
			return
		scrap-=3
		tokens+=1
	elif i<3:
		if not shop and perks[i]>=3: return
		var cost=[2,1,3][i] if shop else 4+2*perks[i]
		if tokens<cost:
			show_page(shop,"Не хватает жетонов")
			return
		tokens-=cost
		if not shop: perks[i]+=1
		elif i==0: meds+=1
		elif i==1: meals+=1
		else: rounds+=40
	else: return
	show_page(shop,"Готово")

func mission_action():
	var p=hero.position
	if p.distance_to(CAMP)<4:
		var prior=stage
		if stage==0: stage=1
		elif stage==3:
			stage=4
			tokens+=12
		if stage!=prior:
			relay.finish_pin(CAMP)
			save_run(false)
			if prior==0 and film.play("mira","shop"): return true
		show_page(true)
		return true
	if stage==1 and p.distance_to(RADIO)<2.2:
		stage=2
		relay.finish_pin(RADIO)
		tokens+=3
		save_run(false)
		say("Рация найдена   •   +3 жетона")
		return true
	if stage==2 and p.distance_to(WRECK)<3 and upload<0:
		supplies.tracked=-1
		upload=25
		pulse=0
		return true
	return false

func mission_tick(d,p):
	radio_box.visible=stage<=1
	var mark=destination()
	if supplies.tracked>=0 and upload<0 and supplies.progress[supplies.tracked]>=0.:
		mark=supplies.rigs[supplies.tracked].position
	beacon.position=mark+Vector3.UP*(2.52+sin(clock*3)*.14)
	beacon.rotation.y=hero.rotation.y
	marker.text="%s   •   %d м"%[STORY[stage] if stage<4 else "Лагерь",p.distance_to(destination())]
	if not driving:
		if p.distance_to(CAMP)<4: hint.text="E    Мира   /   Обмен"
		elif stage==1 and p.distance_to(RADIO)<2.2: hint.text="E    Забрать рацию"
		elif stage==2 and p.distance_to(WRECK)<3 and upload<0: hint.text="E    Включить самописец"
	if upload<0:
		if supplies.tracked>=0:
			marker.text="Груз   •   %s    /    %d м"%[supplies.NAMES[supplies.tracked],p.distance_to(destination())]
		return
	if p.distance_to(WRECK)>15:
		marker.text="Вернись к конвою   /   Передача приостановлена"
		return
	upload-=d
	pulse-=d
	if pulse<=0:
		pulse=4
		for side in [-1,1]: enemy(WRECK+Vector3(-2,0,side*21),2,true)
	marker.text="Передача    %d с"%ceili(upload)
	if upload<=0:
		upload=-1
		stage=3
		relay.finish_pin(WRECK)
		save_run(false)
		say("Записи получены. Вернись в лагерь")
		film.play("convoy")


var sparks=preload("res://art/sparks.gd").new()
var confirm=0.0
var fatal=false
var kick=0.0
var loading=0.0
var motor
var wind
var boots
var next_step=0.0
var quality=1
var print_layer=ColorRect.new()
var ink_enabled=false
var sound_on=true

func synth(kind):
	var player=AudioStreamPlayer.new()
	add_child(player)
	var clip=AudioStreamWAV.new()
	var data=PackedByteArray()
	var count=1800 if kind==0 else 32000
	var filtered=0.0
	for i in count:
		var t=i/16000.0
		var noise=randf_range(-1,1)
		filtered=lerpf(filtered,noise,.04)
		var value=filtered*(.55+.25*cos(TAU*t))
		if kind==0: value=(noise*.4+sin(400*t)*.6)*pow(1.0-i/float(count),3)
		if kind==1: value=.4*sin(TAU*43*t)+.25*sin(TAU*86*t)+.18*sin(TAU*129*t)+.09*noise
		data.append(int(120*value)&255)
	clip.data=data
	clip.mix_rate=16000
	if kind!=0:
		clip.loop_mode=AudioStreamWAV.LOOP_FORWARD
		clip.loop_end=count
	player.stream=clip
	player.volume_db=-15
	return player

func presentation():
	boots=synth(0)
	motor=synth(1)
	wind=synth(2)
	var cfg=ConfigFile.new()
	cfg.load("user://display.cfg")
	volume=clampi(cfg.get_value("audio","volume",80),0,100)
	sensitivity=clampi(cfg.get_value("input","mouse",100),25,250)
	fullscreen=cfg.get_value("video","fullscreen",false)
	limit_fps=clampi(cfg.get_value("video","cap",0),0,4)
	tips=cfg.get_value("hud","tips",true)
	auto_films=cfg.get_value("cinema","auto",true)
	film.captions=clampi(cfg.get_value("cinema","font",1),0,2)
	speed_blur=cfg.get_value("video","speed_blur",true)
	ink_enabled=cfg.get_value("video","outline19",false)
	gun.reduced=cfg.get_value("video","stable",false)
	quality=clampi(cfg.get_value("video","level",1),0,2)
	sound_on=cfg.get_value("audio","enabled",true)
	apply_options()

func apply_options():
	density=quality
	Kit.palette.set_shader_parameter("detail",quality>0)
	atmosphere.configure(self)
	for mi in get_tree().get_nodes_in_group("meadow"): set_detail(mi)
	sun.shadow_enabled=quality>0
	sun.directional_shadow_max_distance=85 if quality==2 else 45
	get_viewport().msaa_3d=Viewport.MSAA_2X if quality==2 else Viewport.MSAA_DISABLED
	AudioServer.set_bus_mute(0,not sound_on)
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(.00001,volume*.01)))
	Engine.max_fps=[0,30,60,90,120][limit_fps]
	if DisplayServer.get_name()!="headless" and not get_window().is_embedded():
		var mode=DisplayServer.window_get_mode()
		if fullscreen and mode!=DisplayServer.WINDOW_MODE_FULLSCREEN: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		elif not fullscreen and mode==DisplayServer.WINDOW_MODE_FULLSCREEN: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	menu.queue_redraw()
	var cfg=ConfigFile.new()
	cfg.set_value("audio","volume",volume)
	cfg.set_value("input","mouse",sensitivity)
	cfg.set_value("video","fullscreen",fullscreen)
	cfg.set_value("video","cap",limit_fps)
	cfg.set_value("hud","tips",tips)
	cfg.set_value("cinema","auto",auto_films)
	cfg.set_value("cinema","font",film.captions)
	cfg.set_value("video","speed_blur",speed_blur)
	cfg.set_value("video","outline19",ink_enabled)
	cfg.set_value("video","level",quality)
	cfg.set_value("video","stable",gun.reduced)
	cfg.set_value("audio","enabled",sound_on)
	cfg.save("user://display.cfg")

func effects(d,moving,run):
	kick=maxf(0,kick-d*9)
	var old=loading
	loading=maxf(0,loading-d/reload_seconds())
	if (old>.78 and loading<=.78) or (old>.31 and loading<=.31):
		click.pitch_scale=.74 if loading>.5 else 1.11
		click.play()
	if bolt_delay>0:
		bolt_delay-=d
		if bolt_delay<=0:
			click.pitch_scale=.69
			click.play()
	gun.animate(d,self,moving,run)
	next_step-=d
	if not driving and moving and hero.is_on_floor() and next_step<=0:
		boots.volume_db=-29 if crouching else (-12 if run else -15)
		boots.pitch_scale=randf_range(.88,1.12)
		boots.play()
		next_step=.27 if run else (.62 if crouching else .44)
	if not wind.playing: wind.play()
	wind.volume_db=-9 if rain.emitting else -17
	if driving and not motor.playing: motor.play()
	if not driving: motor.stop()
	motor.pitch_scale=.8+abs(speed)*.065
	

var tiles=[]
var launch_cam
var wait_release=false

func tile_input(e,i):
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed:
		var key=InputEventKey.new()
		key.physical_keycode=[KEY_H,KEY_G,KEY_C,KEY_B,KEY_1,KEY_2,KEY_3,KEY_4,KEY_5][i]
		key.pressed=true
		_input(key)

func symbol(t,i):
	var c=Color("76e3c4" if i<4 else "ffb668")
	var ink=Color("182c32")
	var origin=Vector2(204,66)
	if i>=4: t.draw_set_transform(Vector2(-43,8),0,Vector2(.91,.91))
	if i==0:
		t.draw_rect(Rect2(177,47,54,39),c)
		t.draw_rect(Rect2(199,53,10,27),ink)
		t.draw_rect(Rect2(190,62,28,9),ink)
	elif i==1:
		t.draw_rect(Rect2(187,44,34,44),c)
		for y in [49,81]: t.draw_line(Vector2(187,y),Vector2(221,y),ink,3)
		t.draw_circle(origin,8,ink)
	elif i==2:
		for x in [187,204,221]:
			t.draw_rect(Rect2(x-6,54,12,30),c)
			t.draw_colored_polygon(PackedVector2Array([Vector2(x-6,54),Vector2(x,42),Vector2(x+6,54)]),c)
			t.draw_line(Vector2(x-6,79),Vector2(x+6,79),ink,2)
	elif i==3:
		for a in 8:
			var v=Vector2.RIGHT.rotated(a*PI/4)
			t.draw_line(origin+v*15,origin+v*24,c,10)
		t.draw_circle(origin,19,c)
		t.draw_circle(origin,9,ink)
	elif i==8:
		t.draw_line(Vector2(150,79),Vector2(223,54),c,11,true)
		t.draw_line(Vector2(210,32),Vector2(229,77),c,7,true)
		for end in [Vector2(210,32),Vector2(229,77)]: t.draw_line(end,Vector2(170,72),c,2,true)
		t.draw_line(Vector2(214,56),Vector2(245,46),c,3,true)
		t.draw_colored_polygon(PackedVector2Array([Vector2(250,44),Vector2(235,43),Vector2(239,53)]),c)
	else:
		t.draw_rect(Rect2(174,54,55,15),c)
		t.draw_line(Vector2(187,63),Vector2(178,87),c,13)
		if i>4:
			t.draw_line(Vector2(149,72),Vector2(178,61),c,10)
			t.draw_rect(Rect2(228,56,30,6),c)
		if i==5: t.draw_rect(Rect2(214,65,31,8),c)
		if i==6: t.draw_line(Vector2(211,65),Vector2(217,85),c,12)
		if i==7:
			t.draw_rect(Rect2(184,41,43,9),c)
			t.draw_rect(Rect2(198,47,8,9),c)
			t.draw_rect(Rect2(225,38,6,15),c)
	if i>=4: t.draw_set_transform(Vector2.ZERO)
	if i==weapon+4: t.draw_rect(Rect2(1,1,214,112),c,false,2)

func menu_camera():
	launch_cam=Camera3D.new()
	add_child(launch_cam)
	launch_cam.environment=env
	launch_cam.position=Vector3(-8,1.48,1.56)
	launch_cam.look_at(Vector3(-4.53,2.023,-7.66))
	launch_cam.fov=54
	launch_cam.reset_physics_interpolation()

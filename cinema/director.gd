extends "res://panel.gd"

# Defer building sets and their resources until the actual chapter is requested.
const CAST={
	"road":"highway", "mira":"mira", "convoy":"highway", "tunnel":"tunnel",
	"record":"recorder", "dispatch":"mira", "breach":"highway",
	"flight":"flight", "second":"flight", "dawn":"flight"
}
const TITLES={"road":"На частоте 98,4","mira":"Позывной Миры","convoy":"Последняя машина","tunnel":"Два коротких","record":"Плёнка № 12","dispatch":"Координаты приняты","breach":"Таран","flight":"Отбой","second":"Белая чайка","dawn":"Рассвет"}
const PLACES={"road":"КОРДОН 07    /    СЕВЕРНАЯ ДОРОГА","mira":"ЛАГЕРЬ    /    РАДИОРУБКА","convoy":"ЮЖНЫЙ КОНВОЙ    /    САМОПИСЕЦ","tunnel":"СТАРАЯ ШТОЛЬНЯ    /    НУЛЕВОЙ КАНАЛ","record":"МАЯК    /    МАГНИТНЫЙ АРХИВ","dispatch":"ЛАГЕРЬ    /    КАНАЛ СПАСАТЕЛЕЙ","breach":"КОРДОН 07    /    ПОДСТУПЫ К ВОРОТАМ","flight":"ЭВАКУАЦИЯ    /    БОРТ 07","second":"ЭВАКУАЦИЯ    /    ВТОРОЙ РЕЙС","dawn":"ЭВАКУАЦИЯ    /    РАССВЕТ"}
const STORY=["road","mira","convoy","tunnel","record","dispatch","breach"]
var audio=preload("res://cinema/sound.gd").new()
var view
var screen
var stage
var lens
var focus
var sky_mat
var chapter=""
var plans=[]
var index=0
var total=0.
var time=0.
var shot_time=0.
var paused=false
var skip_time=-1.
var clean=false
var previous=""
var world_3d_disabled=false
var generation=0
var next_event=0
var first_frame=false
var pause_rect=Rect2(889,20,164,48)
var skip_rect=Rect2(1060,20,186,48)
var captions=1
var previous_size=1
var help_time=0.
var transition=ColorRect.new()

func _ready():
	super()
	add_child(audio)
	var cover=CanvasLayer.new()
	cover.layer=9
	add_child(cover)
	transition.size=size
	transition.mouse_filter=MOUSE_FILTER_IGNORE
	transition.color=Color.BLACK
	transition.hide()
	cover.add_child(transition)
	set_process(false)
	mouse_filter=MOUSE_FILTER_STOP
	hide()

# Use the recorded ending, not side missions finished during free play.
func ending_id():
	var who=g.relay.ending()
	if who.begins_with("Рассвет"): return "dawn"
	if who.begins_with("Белая чайка"): return "second"
	return "flight"

func library():
	var keys=STORY.duplicate()
	keys.append(ending_id() if g.profiles.completed else "flight")
	return keys

func unlocked(id):
	match id:
		"road": return true
		"mira": return g.stage>=1
		"convoy": return g.stage>=3
		"tunnel": return g.fixed.size()>=2
		"record": return g.relay.phase>=2
		"dispatch": return g.relay.phase>=3
		"breach": return g.defense>=0 or g.profiles.completed
		_: return g.profiles.completed and id==ending_id()

func play(id,after="play"):
	if (after!="journal" and not g.auto_films) or g.state=="closing": return false
	if g.state=="film" or not CAST.has(id): return false
	previous=after
	chapter=id
	g.set_mode("film")
	help_time=4.1
	previous_size=captions
	Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
	show()
	generation+=1
	var run=generation
	paused=false
	clean=false
	skip_time=-1.
	time=0.
	shot_time=0.
	index=0
	total=0.
	plans=[]
	world_3d_disabled=get_viewport().disable_3d
	get_viewport().disable_3d=true
	queue_redraw()
	# Scene changes can originate in a GUI callback or a physics tick.
	call_deferred("prepare",run)
	return true

func prepare(run):
	if run!=generation or g.state!="film": return
	view=SubViewport.new()
	view.own_world_3d=true
	var high=Vector2i(1920,1080) if get_window().size.x>1366 else Vector2i(1440,810)
	view.size=[Vector2i(960,540),Vector2i(1280,720),high][g.quality]
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	view.msaa_3d=Viewport.MSAA_2X if g.quality==2 else Viewport.MSAA_DISABLED
	view.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
	view.handle_input_locally=false
	add_child(view)
	lens=Camera3D.new()
	lens.near=.018
	lens.far=650.
	view.add_child(lens)
	lens.make_current()
	lighting()
	screen=TextureRect.new()
	screen.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	screen.size=size
	screen.texture=view.get_texture()
	screen.mouse_filter=MOUSE_FILTER_IGNORE
	screen.show_behind_parent=true
	screen.material=ShaderMaterial.new()
	screen.material.shader=preload("res://cinema/grade.gdshader")
	screen.material.set_shader_parameter("warmth",.2 if chapter=="tunnel" else 1.)
	screen.material.set_shader_parameter("grain",.014 if g.quality>0 else 0.)
	screen.material.set_shader_parameter("bloom",g.quality>0)
	add_child(screen)
	var set_script=load("res://cinema/"+CAST[chapter]+".gd")
	if not set_script or not set_script.can_instantiate():
		finish()
		return
	stage=set_script.new()
	view.add_child(stage)
	plans=stage.build(g,chapter)
	if plans.is_empty():
		finish()
		return
	for plan in plans: total+=plan.dur
	audio.start(g,chapter)
	first_frame=true
	begin_shot()
	compose()
	if paused: pause_at(true)
	set_process(true)

func lighting():
	var env=Environment.new()
	var mine=chapter=="tunnel"
	var morning=chapter in ["flight","second","dawn"]
	var night=chapter in ["convoy","breach"]
	var solar=Vector3(-.79,.37,.66).normalized()
	if chapter=="road": solar=Vector3(-.39,.32,-1.).normalized()
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	sky_mat=ShaderMaterial.new()
	sky_mat.shader=preload("res://art/horizon.gdshader")
	sky_mat.set_shader_parameter("weather",g.noise_map)
	sky_mat.set_shader_parameter("solar",solar)
	sky_mat.set_shader_parameter("day",.14 if night or mine else (.95 if morning else .74))
	sky_mat.set_shader_parameter("dusk",.83)
	sky_mat.set_shader_parameter("storm",.5 if night else .065)
	env.sky.sky_material=sky_mat
	env.sky.radiance_size=Sky.RADIANCE_SIZE_64
	env.sky.process_mode=Sky.PROCESS_MODE_QUALITY
	sky_mat.set_shader_parameter("layers",g.quality)
	env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY if g.quality>0 and not mine else Environment.REFLECTION_SOURCE_DISABLED
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("adc6e4" if not night else "99b1d8")
	env.ambient_light_energy=.21 if mine else (.48 if night else .69)
	env.fog_enabled=true
	env.fog_light_color=Color("323b51" if mine or night else ("e8b291" if morning else "c59986"))
	env.fog_density=.018 if mine or night else (.005 if morning else .009)
	env.fog_sky_affect=.045
	lens.environment=env
	if not mine:
		var sun=DirectionalLight3D.new()
		view.add_child(sun)
		sun.look_at(-solar,Vector3.UP)
		sun.light_color=Color("8eabf7" if night else "ffcd9c")
		sun.light_energy=.52 if night else 1.31
		sun.shadow_enabled=g.quality>0
		sun.directional_shadow_max_distance=84. if morning else 48.
		sun.directional_shadow_blend_splits=true
		sun.shadow_normal_bias=1.
		sun.shadow_opacity=.81
	if g.quality==2:
		var plane=MeshInstance3D.new()
		plane.mesh=QuadMesh.new()
		plane.mesh.size=Vector2(2.,2.)
		plane.extra_cull_margin=320.
		plane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		focus=ShaderMaterial.new()
		focus.shader=preload("res://cinema/focus.gdshader")
		focus.render_priority=-100
		plane.material_override=focus
		lens.add_child(plane)
		plane.position.z=-.2

func begin_shot():
	var shot=plans[index]
	next_event=0
	audio.play(shot.get("sfx",""))
	lens.reset_physics_interpolation()

func curve(a,b,c,u):
	if c==null: return a.lerp(b,u)
	return a.lerp(c,u).lerp(c.lerp(b,u),u)

func compose():
	var shot=plans[index]
	var u=clampf(shot_time/shot.dur,0.,1.)
	var k=lerpf(u,smoothstep(0.,1.,u),shot.get("ease",.34))
	stage.pose(time,index,u)
	var eye=curve(shot.a,shot.b,shot.get("mid"),k)
	var mark=curve(shot.at,shot.to,shot.get("aim"),k)
	var kick=shot.get("shake",0.) if not g.gun.reduced else 0.
	if kick>0.:
		eye+=Vector3(sin(89.*time),sin(63.*time+.4),cos(104.*time))*kick*(.22+.78*exp(-shot_time*4.))
	lens.near=clampf(eye.distance_to(mark)*.018,.017,.23)
	lens.position=eye
	lens.look_at(mark,Vector3.UP)
	lens.rotate_object_local(Vector3.BACK,deg_to_rad(shot.get("roll",0.)))
	lens.fov=lerpf(shot.fov,shot.get("end_fov",shot.fov),k)
	if focus:
		var dist=eye.distance_to(mark)
		focus.set_shader_parameter("focus_m",lerpf(shot.get("focus_from",dist),shot.get("focus_to",dist),smoothstep(.12,.88,u)))
		focus.set_shader_parameter("aperture",shot.get("aperture",clampf(1.9/maxf(.1,dist),.04,.93)))
	sky_mat.set_shader_parameter("hours",49.+time)
	screen.material.set_shader_parameter("frame_seed",floorf(time*24.) if not g.gun.reduced else 0.)
	var events=shot.get("events",[])
	while next_event<events.size() and shot_time>=events[next_event][0]:
		var e=events[next_event]
		audio.play(e[1],e[2] if e.size()>2 else 0.,e[3] if e.size()>3 else 1.)
		next_event+=1
	audio.mix_levels(time,black())
	queue_redraw()

func black():
	if skip_time>=0.: return smoothstep(0.,.22,skip_time)
	return maxf(1.-smoothstep(0.,.55,time),smoothstep(total-.68,total,time))

func _process(dt):
	if g.state!="film" or paused: return
	if first_frame:
		first_frame=false
		return
	var d=minf(.1,dt)
	help_time=maxf(0.,help_time-d)
	if help_time<.4 and Input.mouse_mode==Input.MOUSE_MODE_VISIBLE: Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
	if skip_time>=0.:
		skip_time+=d
		if skip_time>=.22:
			finish()
			return
	time+=d
	shot_time+=d
	while shot_time>=plans[index].dur:
		shot_time-=plans[index].dur
		index+=1
		if index>=plans.size():
			finish()
			return
		begin_shot()
	compose()

func pause_at(hold):
	if skip_time>=0.: return
	paused=hold
	help_time=2.5
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if hold else Input.MOUSE_MODE_HIDDEN
	audio.pause_all(hold)
	if view: view.render_target_update_mode=SubViewport.UPDATE_ONCE if hold else SubViewport.UPDATE_ALWAYS
	queue_redraw()

func skip():
	if skip_time>=0.: return
	if paused: pause_at(false)
	skip_time=0.

func command(e):
	if e is InputEventMouseMotion and not clean:
		help_time=2.5
		if Input.mouse_mode!=Input.MOUSE_MODE_VISIBLE: Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		queue_redraw()
		return
	if not e is InputEventKey or not e.pressed or e.echo: return
	match e.physical_keycode:
		KEY_ESCAPE: skip()
		KEY_SPACE: pause_at(not paused)
		KEY_F10:
			clean=not clean
			help_time=0. if clean else 2.5
			if clean: Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
		KEY_C:
			captions=(captions+1)%3
			help_time=2.5
	queue_redraw()

func _gui_input(e):
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT and (paused or (not clean and help_time>.25)):
		if skip_rect.has_point(e.position): skip()
		elif pause_rect.has_point(e.position): pause_at(not paused)

func release_stage():
	set_process(false)
	generation+=1
	audio.silence()
	get_viewport().disable_3d=world_3d_disabled
	if screen:
		screen.hide()
		screen.texture=null
		screen.queue_free()
	if view:
		view.render_target_update_mode=SubViewport.UPDATE_DISABLED
		view.queue_free()
	screen=null
	view=null
	stage=null
	focus=null
	lens=null
	sky_mat=null
	plans=[]
	hide()

func finish():
	release_stage()
	if previous_size!=captions: g.apply_options()
	transition.show()
	transition.modulate=Color.WHITE
	var fade=create_tween()
	fade.tween_property(transition,"modulate:a",0.,.31)
	fade.tween_callback(transition.hide)
	if previous=="play": g.grace=maxf(g.grace,.83)
	if previous=="shop": g.show_page(true)
	else:
		g.set_mode(previous)
		if previous=="journal": g.journal.queue_redraw()

func subtitles(shot):
	var speech=shot.get("text","")
	var local=shot_time-shot.get("delay",.22)
	if speech.is_empty() or local<0.: return
	var alpha=smoothstep(0.,.12,local)*(1.-smoothstep(shot.dur-.17,shot.dur,shot_time))
	var px=[18,22,25][captions]
	var rows=[]
	var buf=""
	for word in speech.split(" "):
		var candidate=word if buf=="" else buf+" "+word
		if regular.get_string_size(candidate,0,-1,px).x>1080. and buf!="":
			rows.append(buf)
			buf=word
		else: buf=candidate
	if buf!="": rows.append(buf)
	var y=688 if rows.size()==1 else 676
	var tint=FOCUS if shot.get("speaker","").contains("МИРА") else LIVE
	words(70,y-px-6,shot.get("speaker",""),14,Color(tint,alpha),1140,true,HORIZONTAL_ALIGNMENT_CENTER)
	for row in rows:
		words(70,y,row,px,Color(PAPER,alpha),1140,false,HORIZONTAL_ALIGNMENT_CENTER)
		y+=px+3

func _draw():
	if not visible: return
	if plans.is_empty():
		tile(0,0,1280,720,Color.BLACK)
		return
	tile(0,0,1280,88,Color("05080c"))
	tile(0,632,1280,88,Color("05080c"))
	if not clean or paused:
		var strength=1. if paused else smoothstep(.05,.64,help_time)
		title_card()
		words(45,50,PLACES[chapter],15,Color(FOCUS,strength),652,true)
		if paused: words(667,50,"C   Размер текста",14,MUTED,199)
		words(889,50,"Пробел   "+("Дальше" if paused else "Пауза"),15,Color(PAPER,strength),164,true,HORIZONTAL_ALIGNMENT_CENTER)
		words(1060,50,"Esc   Пропустить",15,Color(PAPER,strength),186,true,HORIZONTAL_ALIGNMENT_CENTER)
		subtitles(plans[index])
	if paused:
		tile(0,88,1280,544,Color("080e161e"))
		tile(0,629,1280*time/total,3,FOCUS)
		var elapsed=0.
		for shot in plans:
			elapsed+=shot.dur
			tile(1280.*elapsed/total-1.,626,2.,6.,PAPER)
	tile(0,0,1280,720,Color(0,0,0,black()))

# Opening and closing credits occupy negative space in the wide landscape shots.
func title_card():
	var first=chapter=="road" and index==0
	var end=chapter in ["flight","second","dawn"] and index==plans.size()-1
	if not first and not end: return
	var blend=smoothstep(.51,1.27,shot_time)*(1.-smoothstep(plans[index].dur-1.02,plans[index].dur-.19,shot_time))
	var x=71.+11.*(1.-smoothstep(.1,3.9,shot_time))
	var line1="D E A D    H O R I Z O N" if first else TITLES[chapter].to_upper()
	var line2="К О Р Д О Н    0 7" if first else "К О Н Е Ц    С В Я З И"
	var y=511.
	words(x+2,y+3,line1,38,Color(INK,blend*.78),588,true)
	words(x,y,line1,38,Color(PAPER,blend),588,true)
	tile(x,y+18,60.*blend,3.,Color(FOCUS,blend))
	words(x+74,y+27,line2,14,Color(INK,blend*.94),290,true)
	words(x+73,y+26,line2,14,Color(PAPER,blend),290,true)

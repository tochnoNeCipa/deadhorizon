# Per-enemy memory. Time passes only on gameplay ticks.
extends RefCounted
enum { ROAM, CHECK, PURSUE, SEARCH }
enum { IDLE, CLAW, HOWL, DASH, SLAM }
var warning=""
var identification=""
const TITLES=["ЗАРАЖЁННЫЙ","БЕГУН","ТАРАН","","","КРИКУН","БРОНЕВИК"]
var warning_time=INF
var warning_direction=0.
var warning_total=1.
class Mind:
	var mode=0
	var goal=Vector3.ZERO
	var remaining=0.
	var focus=0.
	var next_scan=0.
	var sees=false
	var lure_until=0.
	var look_yaw=0.
	var path=[]
	var replan=0.
	var swing=0.
	var rest=0.
	var action=0
	var duration=0.
	var aim=Vector3.ZERO
	var sprint=0.
	var special=0.
	var limp=0.
	var stun=0.
	var plates=0
	var spread=Vector3.ZERO
	var spacing=0.

	func remember(pos,seconds,chase=false):
		if goal.distance_squared_to(pos)>6.: path.clear()
		goal=pos
		remaining=seconds
		mode=2 if chase else 1
		if chase:
			focus=1.
			lure_until=0.

	func store(b):
		return [b.rotation.y,mode,goal,remaining,focus,lure_until,look_yaw,rest,action,duration,swing,aim,sprint,special,limp,stun,plates]

	func restore(b,a):
		b.rotation.y=a[0]
		mode=a[1]
		goal=a[2]
		remaining=a[3]
		focus=a[4]
		lure_until=a[5]
		look_yaw=a[6]
		rest=a[7]
		if a.size()>=17:
			action=a[8]
			duration=a[9]
			swing=a[10]
			aim=a[11]
			sprint=a[12]
			special=a[13]
			limp=a[14]
			stun=a[15]
			plates=a[16]

var g
var noise=0.
var threat=0.
var chasing=0
var checking=0
var bearing=0.
var next_route=0.
var routes=preload("res://routes.gd").new()

func spawn(b,record=[]):
	var m=Mind.new()
	b.set_meta("mind",m)
	m.next_scan=randf_range(0.,.10)
	b.rotation.y=randf()*TAU
	m.goal=b.position
	m.remaining=randf_range(.9,2.2)
	var actor=b.get_node("Model")
	if actor.mode==6: m.plates=3
	if not record.is_empty(): m.restore(b,record)
	actor.sync_plates(m.plates)
	return m

func clear_line(a,b):
	var exclude=[g.hero.get_rid()]
	if g.driving: exclude.append(g.car.get_rid())
	var ray=PhysicsRayQueryParameters3D.create(a,b,9,exclude)
	return g.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

func sound(pos,radius,lure=false):
	if not lure: noise=maxf(noise,minf(1.,radius/26.))
	var radius_sq=pow(radius*(1.-.22*g.wetness),2)
	for b in g.foes:
		if b==g.boss or b.position.distance_squared_to(pos)>radius_sq: continue
		var m=b.get_meta("mind")
		if m.mode==PURSUE and m.sees: continue
		if lure:
			m.lure_until=2.1
		elif m.lure_until>0 and radius<15.: continue
		m.remember(pos,6.5)

func sense(b,m,dist,delta):
	var diff=g.hero.position-b.position
	var gaze=-b.basis.z
	var in_cone=dist<1.65 or gaze.dot(diff.normalized())>(-.24 if m.mode==PURSUE else .38)
	var day=smoothstep(-.45,.36,cos(g.clock*.024))
	var sight=lerpf(14.,32.,day)*(1.-.42*g.wetness)
	if g.crouching: sight*=.49
	if g.driving: sight=38.
	if g.light.visible: sight=maxf(sight,30.)
	if m.mode==PURSUE: sight*=1.25
	var eye=b.position+Vector3.UP*(2.64 if b==g.boss else 1.42)
	m.sees=in_cone and dist<sight and clear_line(eye,g.cam.global_position)
	if m.sees:
		var rate=lerpf(1.1,3.4,1.-clampf(dist/sight,0.,1.))
		if g.crouching: rate*=.50
		if g.light.visible or g.driving: rate*=2.1
		m.focus=1. if dist<1.65 else minf(1.,m.focus+delta*rate)
		if m.focus>=1. or m.mode==PURSUE:
			m.remember(g.hero.position,3.8,true)
		elif m.lure_until<=0:
			m.remember(g.hero.position,3.6)
	else:
		m.focus=maxf(0.,m.focus-delta*.65)
	# The siren is audible even when the player breaks line of sight.
	if b==g.boss:
		m.remember(g.hero.position,4.,true)
	elif m.mode!=PURSUE and m.lure_until<=0:
		if g.defense>0 and b.position.distance_to(g.home)<55:
			m.remember(g.home,4.)
		elif g.upload>=0 and b.position.distance_to(g.WRECK)<36:
			m.remember(g.WRECK,4.)

func on_hit(b):
	b.get_meta("mind").remember(g.hero.position,4.2,true)

func tick(d,run,moving):
	warning=""
	warning_time=INF
	threat=0.
	checking=0
	chasing=0
	noise=move_toward(noise,0.,d*1.35)
	next_route=maxf(0.,next_route-d)
	if g.driving:
		if g.speed!=0 and int(g.clock*5)!=int((g.clock-d)*5):
			sound(g.hero.position,12.+absf(g.speed))
	elif moving and g.hero.is_on_floor() and g.next_step<=0.:
		sound(g.hero.position,1.25 if g.crouching else (21. if run else 8.))
	var best=-INF
	for b in g.foes.keys():
		var dist=b.position.distance_to(g.hero.position)
		if dist>95. and b!=g.boss:
			g.runners.erase(b)
			g.foes.erase(b)
			b.queue_free()
			continue
		var m=b.get_meta("mind")
		m.remaining-=d
		m.lure_until=maxf(0.,m.lure_until-d)
		m.replan-=d
		m.rest-=d
		m.next_scan-=d
		if m.next_scan<=0. or dist<2.7:
			sense(b,m,dist,d if dist<2.7 else .115)
			m.next_scan=.11 if dist<40 else .28
		if m.mode==PURSUE and m.sees: m.goal=g.hero.position
		var close=Vector2(b.position.x-m.goal.x,b.position.z-m.goal.z).length()<.78
		if m.mode==PURSUE and not m.sees and b!=g.boss and (close or m.remaining<=0):
			m.mode=SEARCH
			m.remaining=3.3
			m.look_yaw=b.rotation.y
			m.path.clear()
		elif m.mode==CHECK and not m.sees and (close or m.remaining<=0):
			m.mode=SEARCH
			m.remaining=3.3
			m.look_yaw=b.rotation.y
			m.path.clear()
		elif m.remaining<=0. and m.mode in [ROAM,SEARCH]:
			m.mode=ROAM
			m.remaining=randf_range(5.,9.)
			m.goal=b.position+Vector3.FORWARD.rotated(Vector3.UP,randf()*TAU)*randf_range(2.,6.)
			m.path.clear()
		step(b,m,d,dist,close)
		if m.mode==PURSUE: chasing+=1
		elif m.mode!=ROAM and dist<32.: checking+=1
		var level=1. if m.mode==PURSUE else maxf(m.focus,.16 if m.mode!=ROAM else 0.)
		if level>0. and (m.mode==PURSUE or dist<32.) and level*100.-dist>best:
			best=level*100.-dist
			threat=level
			var rel=g.hero.to_local(b.position)
			bearing=atan2(rel.x,-rel.z)

func stagger(b,seconds):
	var m=b.get_meta("mind")
	m.stun=maxf(m.stun,seconds)
	m.action=IDLE
	m.swing=0.
	m.sprint=0.
	m.rest=maxf(m.rest,seconds+.25)
	m.special=maxf(m.special,2.8)
	var actor=b.get_node("Model")
	actor.reach=0.
	actor.flinch=1.

func begin(b,m,action,time):
	m.action=action
	m.duration=time
	m.swing=time
	m.aim=g.hero.position-b.position
	m.aim.y=0.
	m.aim=m.aim.normalized()
	if m.aim.is_zero_approx(): m.aim=-b.basis.z
	b.rotation.y=atan2(-m.aim.x,-m.aim.z)
	var actor=b.get_node("Model")
	actor.side=1-actor.side

func warn(b,m):
	if m.swing>=warning_time: return
	warning_time=m.swing
	warning_total=m.duration
	warning=["","ЗАМАХ","КРИКУН   /   СБЕЙ КРИК","РЫВОК   /   В СТОРОНУ","ТАРАН   /   ОТОЙДИ"][m.action]
	var rel=g.hero.to_local(b.position)
	warning_direction=atan2(rel.x,-rel.z)

func strike(b,m,reach,power,cone):
	var diff=g.hero.position-b.position
	if g.hurt>0. or diff.length()>reach: return
	diff.y=0.
	if m.aim.dot(diff.normalized())<cone: return
	if not clear_line(b.position+Vector3.UP*1.17,g.cam.global_position): return
	g.hp-=power*(1.-.1*g.perks[0])
	g.hurt=.85
	g.say("Удар Тарана" if b==g.boss else "Атака заражённого")

func resolve(b,m,actor):
	match m.action:
		HOWL:
			m.special=14.
			m.rest=.85
			actor.cry()
			for other in g.foes:
				if other==b or other==g.boss or other.position.distance_squared_to(b.position)>42.*42.: continue
				var ally=other.get_meta("mind")
				if ally.lure_until<=0. and not (ally.mode==PURSUE and ally.sees): ally.remember(m.goal,7.,true)
			g.say("Крикун позвал стаю")
		DASH:
			m.sprint=.52
			m.special=5.5
		SLAM:
			strike(b,m,3.65,28,-1.)
			m.rest=1.22
		CLAW:
			strike(b,m,1.97,16 if actor.mode==6 else 12,.38)
			m.rest=.72
	m.action=IDLE

# Repulsion only changes local steering, never the stored last sighting.
func separate(b,m,d):
	m.spacing-=d
	if m.spacing>0.: return
	m.spacing=.14
	m.spread=Vector3.ZERO
	for other in g.foes:
		if other==b: continue
		var away=b.position-other.position
		away.y=0.
		var sq=away.length_squared()
		if sq<2.89 and sq>.0001:
			m.spread+=away.normalized()*(1.-sqrt(sq)/1.7)
	m.spread=m.spread.limit_length(.8)

func step(b,m,d,dist,close):
	var giant=b==g.boss
	var actor=b.get_node("Model")
	var runner=actor.mode==1
	m.special=maxf(0.,m.special-d)
	m.limp=maxf(0.,m.limp-d)
	m.stun=maxf(0.,m.stun-d)
	var targeting=m.mode==PURSUE and m.sees
	var can_strike=targeting and dist<(3.1 if giant else 1.82)
	if targeting and m.rest<=0. and m.swing<=0. and m.sprint<=0. and actor.flinch<.6 and m.stun<=0.:
		if can_strike:
			if giant: begin(b,m,SLAM,.9)
			else: begin(b,m,CLAW,.32 if runner else (.63 if actor.mode==6 else .47))
		elif actor.mode==5 and m.special<=0. and dist<22.:
			begin(b,m,HOWL,1.35)
		elif runner and m.special<=0. and m.limp<=0. and dist>=4. and dist<=8.:
			begin(b,m,DASH,.59)
	if m.swing>0.:
		m.swing=maxf(0.,m.swing-d)
		if m.swing==0.: resolve(b,m,actor)
		else: warn(b,m)
	var dir=m.goal-b.position
	dir.y=0.
	var speed=.88 if m.mode==ROAM else 1.95
	if m.mode==PURSUE:
		speed=5.4 if runner else 2.3+.33*g.fixed.size()
	elif m.mode==CHECK and runner: speed=3.4
	if actor.mode==6: speed*=.8
	if m.limp>0.: speed*=.38
	var rushing=m.sprint>0.
	if rushing:
		dir=m.aim
		speed=13.
		m.sprint=maxf(0.,m.sprint-d)
	elif m.swing>0. or m.stun>0.:
		speed=0.
	elif m.mode==SEARCH:
		speed=0.
		b.rotation.y=lerp_angle(b.rotation.y,m.look_yaw+sin(m.remaining*2.)*1.34,d*6.)
	elif close or can_strike:
		speed=0.
	elif m.mode in [PURSUE,CHECK]:
		if b.is_on_wall() and m.replan<=0 and next_route<=0.:
			m.path=routes.plan(g,b.position,m.goal,giant)
			m.replan=1.35
			next_route=.08
		while not m.path.is_empty() and b.position.distance_to(m.path[0])<.45: m.path.pop_front()
		if not m.path.is_empty():
			dir=m.path[0]-b.position
			dir.y=0.
		elif targeting and dist>2.2 and dist<15. and not giant:
			separate(b,m,d)
			dir=dir.normalized()+m.spread
	if not rushing and m.swing<=0. and m.mode!=SEARCH and dir.length_squared()>.005:
		b.rotation.y=lerp_angle(b.rotation.y,atan2(-dir.x,-dir.z),minf(1.,d*9.))
	b.velocity=dir.normalized()*speed*(1.-actor.flinch*.7)+Vector3.DOWN*3.
	b.move_and_slide()
	if rushing:
		var contact=b.position.distance_to(g.hero.position)<=1.55
		if contact: strike(b,m,1.55,15,.1)
		if contact or b.is_on_wall() or m.sprint<=0.:
			m.sprint=0.
			m.rest=1.1
			m.stun=.62
			actor.attack()
	actor.pose(m.action,1.-m.swing/maxf(.01,m.duration),rushing,m.limp>0.,m.stun>0.)
	actor.attention(d,2 if m.mode==PURSUE else (0 if m.mode==ROAM else 1))
	actor.animate(d,b.get_real_velocity().length(),dist if m.mode==PURSUE else 12.)

func identify(aiming):
	identification=""
	if not aiming: return
	var start=g.cam.global_position
	var ray=PhysicsRayQueryParameters3D.create(start,start-g.cam.global_basis.z*110.,11,[g.hero.get_rid()])
	var hit=g.get_world_3d().direct_space_state.intersect_ray(ray)
	if not hit or not g.foes.has(hit.collider): return
	var b=hit.collider
	var actor=b.get_node("Model")
	var m=b.get_meta("mind")
	identification=TITLES[actor.mode]
	if m.limp>0.: identification+="   /   ХРОМАЕТ"
	elif actor.mode==6: identification+="   /   БРОНЯ  %d"%m.plates
	elif m.action==HOWL: identification+="   /   СБЕЙ КРИК"

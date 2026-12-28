extends Node3D
const Kit=preload("res://art/mesh.gd")
const DARK="283238"
const STEEL="878779d1"
const WHITE="dfd6baeb"
const ORANGE="da5627eb"
var hub
var tail
var beacon
var beam=SpotLight3D.new()
var engine=AudioStreamPlayer3D.new()
var touchdown=0.

func _ready():
	hide()
	var m=Kit.new()
	m.loft(Vector3.ZERO,[[-1.05,.68,1.48,-.16],[-.87,1.,2.13,-.19],[-.44,1.14,2.62,-.24],[.18,1.19,2.64,-.22],[.72,1.03,2.24,-.07],[1.,.71,1.59,.09]],WHITE,32)
	m.oval(Vector3(0,.22,-1.49),Vector3(1.13,.81,1.52),"2a454cb8",28)
	m.oval(Vector3(0,1.02,.4),Vector3(.9,.49,1.57),ORANGE,20)
	m.tube(Vector3(0,.19,1.65),Vector3(0,.81,7.16),.67,.158,ORANGE,16)
	m.box(Vector3(0,1.38,6.87),Vector3(.19,2.76,.7),WHITE,.09,Vector3(.37,0,0))
	m.box(Vector3(0,.88,5.7),Vector3(3.33,.105,.58),DARK,.04)
	m.bar(Vector3(0,1.32,.22),Vector3(0,1.84,.22),.117,STEEL)
	m.bar(Vector3(0,.95,-1.99),Vector3(0,.12,-3.02),.058,WHITE)
	for s in [-1,1]:
		m.box(Vector3(s*1.105,-.05,.21),Vector3(.12,1.48,1.92),ORANGE,.057)
		for z in [-.29,.58]:
			m.box(Vector3(s*1.17,.29,z),Vector3(.043,.59,.74),"1d303db8",.02)
		m.box(Vector3(s*1.176,-.41,.11),Vector3(.031,.57,.154),WHITE)
		m.box(Vector3(s*1.18,-.41,.11),Vector3(.035,.15,.57),WHITE)
		m.bar(Vector3(s*1.13,-1.58,-1.95),Vector3(s*1.13,-1.58,2.),.074,DARK)
		m.bar(Vector3(s*1.13,-1.58,-1.95),Vector3(s*1.13,-1.23,-2.5),.074,DARK)
		for z in [-1.1,1.1]:
			m.bar(Vector3(s*.56,-.75,z),Vector3(s*1.13,-1.58,z),.071,STEEL)
		m.bar(Vector3(.48*s,1.08,.85),Vector3(.48*s,1.09,2.06),.19,DARK)
	m.attach(self)
	hub=Kit.node(self,Vector3(0,1.81,.22))
	tail=Kit.node(self,Vector3(.205,1.34,7.01))
	var blades=Kit.new()
	var fan=Kit.new()
	for i in 4:
		blades.pivot=Transform3D(Basis(Vector3.UP,i*PI*.5),Vector3.ZERO)
		blades.box(Vector3(3.,0,0),Vector3(5.88,.061,.29),DARK)
		blades.box(Vector3(6.,0,0),Vector3(.25,.065,.29),ORANGE)
		fan.pivot=Transform3D(Basis(Vector3.RIGHT,i*PI*.5),Vector3.ZERO)
		fan.box(Vector3(0,.51,0),Vector3(.04,1.,.14),DARK)
	blades.attach(hub)
	fan.attach(tail)
	var bulb=Kit.new()
	bulb.oval(Vector3.ZERO,Vector3.ONE*.14,"ff541a")
	beacon=bulb.attach(self,Vector3(0,2.76,7.39),"",Kit.glow("ff541a"))
	bulb.attach(self,Vector3(0,-.88,-1.82),"",Kit.glow("fff1c9"))
	add_child(beam)
	beam.position=Vector3(0,-.92,-1.82)
	beam.spot_range=58.
	beam.spot_angle=16.
	beam.spot_attenuation=.55
	beam.light_energy=5.
	beam.light_color=Color("fff2d3")
	add_child(engine)
	engine.max_distance=125.
	engine.unit_size=21.
	engine.volume_db=-12
	engine.stream=rotor_loop()

func rotor_loop():
	var clip=AudioStreamWAV.new()
	clip.mix_rate=16000
	clip.format=AudioStreamWAV.FORMAT_16_BITS
	var data=PackedByteArray()
	data.resize(64000)
	var rng=RandomNumberGenerator.new()
	rng.seed=20
	var wind=0.
	for i in 32000:
		var t=i/16000.
		wind=lerpf(wind,rng.randf_range(-1.,1.),.092)
		var thump=pow(.5+.5*cos(TAU*17.*t),3.)
		var v=(.17+thump*.79)*(.43*sin(TAU*68.*t)+.78*wind)+.07*sin(TAU*204.*t)
		data.encode_s16(i*2,int(30000.*clampf(v,-1.,1.)))
	clip.data=data
	clip.loop_mode=AudioStreamWAV.LOOP_FORWARD
	clip.loop_end=32000
	return clip

func fly(g,d,ending=false):
	if not visible:
		show()
		engine.play()
	var t=g.clock
	var far=smoothstep(0.,24.,g.defense)
	var a=t*.165
	if ending:
		touchdown=minf(1.,touchdown+d*.22)
		far=0.
	var hover=Vector3(0,9.8+.33*sin(t*2.1),-29)
	var orbit=Vector3(49.*sin(a),30.,-48.*cos(a))
	position=g.home+hover.lerp(orbit,far)-Vector3.UP*(7.9*smoothstep(0.,1.,touchdown))
	rotation=Vector3(-.05*far,1.73+far*.42*sin(a),.09*far)
	hub.rotation.y+=d*26.7
	tail.rotation.x+=d*67.
	beacon.visible=fmod(t,1.3)<.24
	beam.visible=g.quality>0 and not ending
	if beam.visible: beam.look_at(g.home+Vector3(4.*sin(t),0,4.*cos(t)),Vector3.UP)

# The cinematic has already shown touchdown. Keep flying north behind the
# results menu without letting menu time advance the campaign clock.
var depart_time=0.
func depart(g,d):
	depart_time+=d
	var t=depart_time
	beam.hide()
	hub.rotation.y+=d*26.7
	tail.rotation.x+=d*67.
	beacon.visible=fmod(t,1.3)<.24
	var dist=minf(t,22.)
	position=g.home+Vector3(dist*2.15,9.8+dist*2.8,-29.-dist*10.2)
	rotation=Vector3(-.093,-.216,.082*cos(t*.72))
	var frame=g.home+Vector3(-5.,9.8,-30.5)
	g.launch_cam.look_at(frame+Vector3(0,1.6*(1.-exp(-t*.74)),0))
	if t>14. and visible:
		hide()
		engine.stop()

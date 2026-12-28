extends Node

# Local Foley only. The mixer is independent of the paused gameplay voices.
const Sound=preload("res://art/foley.gd")
const RATE=16000
var backgrounds=[]
var hits=[]
var cursor=0
var cache={}
var chapter=""
var engine_gain=-23.
var wind_gain=-20.

func _ready():
	for i in 6:
		var p=AudioStreamPlayer.new()
		add_child(p)
		if i<2: backgrounds.append(p)
		else: hits.append(p)

func voices():
	return backgrounds+hits

func start(g,id):
	chapter=id
	var aerial=id in ["flight","second","dawn"]
	wind_gain=-15. if id in ["road","breach"] or aerial else -23.
	backgrounds[0].stream=g.wind.stream
	backgrounds[0].pitch_scale=.63 if id=="tunnel" else 1.
	backgrounds[0].volume_db=-60.
	backgrounds[0].play()
	if aerial or id in ["road","convoy","breach"]:
		backgrounds[1].stream=g.evac.engine.stream if aerial or id=="breach" else g.motor.stream
		backgrounds[1].pitch_scale=.93
		backgrounds[1].volume_db=-60.
		backgrounds[1].play()
	engine_gain=-17. if aerial else -22.

func mix_levels(t,fade):
	var falloff=32.*fade
	backgrounds[0].volume_db=wind_gain-falloff+1.4*sin(.87*t)
	if not backgrounds[1].playing: return
	var add=0.
	if chapter=="road":
		var park=smoothstep(7.6,12.15,t)
		add=6.*sin(park*PI)-park*14.
		backgrounds[1].pitch_scale=1.26-.54*park+.044*sin(t*2.)
	elif chapter=="convoy":
		add=-16.*smoothstep(5.,7.5,t)
		backgrounds[1].pitch_scale=1.07-.44*smoothstep(4.,6.8,t)
	else:
		add=2.3*sin(.58*t-.8)
		backgrounds[1].pitch_scale=.94+.027*sin(t*.81)
	backgrounds[1].volume_db=engine_gain+add-falloff

func pause_all(value):
	for p in voices():
		if p.playing or p.stream_paused: p.stream_paused=value

func silence():
	for p in voices():
		p.stream_paused=false
		p.stop()
		p.stream=null

func play(id,gain=0.,pitch=1.):
	if id=="": return
	var p=hits[cursor]
	cursor=(cursor+1)%hits.size()
	p.stop()
	p.pitch_scale=pitch
	p.volume_db=-8.+gain
	match id:
		"thunder": p.stream=Sound.weather_fx(false)
		"rotor": p.stream=Sound.weather_fx(true)
		"impact":
			p.stream=Sound.cue(1)
			p.pitch_scale*=.52
		"growl":
			p.stream=Sound.howl()
			p.pitch_scale*=.58
		_:
			if not cache.has(id): cache[id]=sample(id)
			p.stream=cache[id]
	p.play()

# Mechanical double clicks, dry gravel, receiver squelch, distant metal.
func sample(id):
	var clip=AudioStreamWAV.new()
	clip.mix_rate=RATE
	clip.format=AudioStreamWAV.FORMAT_16_BITS
	var length={"radio":.65,"hiss":1.8,"switch":.27,"tape":1.35,"knock":.94,"steps":1.32,"engine":1.89,"brake":1.21}.get(id,.34)
	var count=int(length*RATE)
	var data=PackedByteArray()
	data.resize(count*2)
	var rng=RandomNumberGenerator.new()
	rng.seed=137
	var low=0.
	var band=0.
	var phase=0.
	for j in count:
		var t=float(j)/RATE
		var n=rng.randf_range(-1.,1.)
		band=lerpf(band,n,.6)
		low=lerpf(low,band,.108)
		var v=0.
		match id:
			"radio","hiss":
				var tail=exp(-t*5.2) if id=="radio" else .42
				v=(band-low)*tail*(.52+.13*sin(t*126.))
				if id=="radio":
					v+=.15*sin(t*TAU*1140.)*smoothstep(.044,.059,t)*(1.-smoothstep(.12,.15,t))
					v+=.24*(n-low)*exp(-absf(t-.27)*42.)
			"steps","knock":
				var period=.53 if id=="steps" else .31
				var edge=fmod(t,period)
				var hz=(79. if id=="steps" else 134.)+8.*floorf(t/period)
				v=(.41*sin(TAU*hz*edge/(1.+edge*3.))+.99*low)*exp(-edge*18.)
				v+=band*exp(-edge*9.)*(.31 if id=="steps" else .13)
			"engine","brake":
				phase+=TAU/RATE*(64.+(83.*smoothstep(0.,length,t) if id=="engine" else 557.-t*215.))
				v=(.39*sin(phase)+.23*sin(phase*1.98)+low*.65) if id=="engine" else (.08*sin(phase)+band*.35)
				v*=sin(PI*t/length)
			_:
				var pulse=exp(-t*90.)+.62*exp(-absf(t-.076)*113.)
				if id=="tape":
					pulse+=exp(-absf(t-.31)*61.)
					v+=.07*band+.023*sin(t*TAU*314.)
				v+=(.79*n+.36*sin(2050.*t)+.24*sin(871.*t))*pulse
		v*=smoothstep(0.,.001,t)*(1.-smoothstep(length*.83,length,t))
		data.encode_s16(j*2,int(clampf(v,-.99,.99)*31500.))
	clip.data=data
	return clip

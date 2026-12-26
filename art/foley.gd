extends RefCounted

# Cache PCM cues at startup instead of rebuilding a noise buffer for every shot.
static var cache={}
static func cue(id):
	if cache.has(id): return cache[id]
	var rand=RandomNumberGenerator.new()
	rand.seed=117+id*419
	var t_end=[.34,.55,.27,.67,.22,.12][id]
	var stream=AudioStreamWAV.new()
	stream.mix_rate=22050
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	var samples=PackedByteArray()
	var count=int(t_end*stream.mix_rate)
	samples.resize(count*2)
	var bass=0.
	var low=0.
	var freq=[133.,67.,151.,89.,72.,1680.][id]
	for j in count:
		var t=j/float(stream.mix_rate)
		var s=t/t_end
		var noise=rand.randf_range(-1.,1.)
		low=lerpf(low,noise,.38)
		bass=lerpf(bass,low,.078)
		var value=sin(TAU*freq*t/(1.+5.*t))*.49*exp(-12.*s)
		value+=(noise*.49+low*.48)*exp(-30.*s)
		value+=(low*.41+bass*1.85)*exp(-4.6*s)
		if id==4: value=(bass*2.36+low*.21)*sin(s*PI)
		if id==5: value=(noise*.39+sin(t*TAU*freq)*.24+sin(t*1470.)*.38)*exp(-8.*s)
		samples.encode_s16(j*2,int(31000.*clampf(value,-.98,.98)))
	stream.data=samples
	cache[id]=stream
	return stream

# A single shared, non-musical distress call, spatialized at the caller.
static func howl():
	if cache.has("howl"): return cache["howl"]
	var sample=AudioStreamWAV.new()
	sample.mix_rate=16000
	sample.format=AudioStreamWAV.FORMAT_16_BITS
	var data=PackedByteArray()
	data.resize(32000)
	var rng=RandomNumberGenerator.new()
	rng.seed=847
	var phase=0.
	var air=0.
	for i in 16000:
		var t=i/16000.
		air=lerpf(air,rng.randf_range(-1.,1.),.4)
		phase+=TAU*(89.+175.*sin(pow(t,.54)*PI)+air*45.)/16000.
		var gate=smoothstep(0.,.06,t)*(1.-smoothstep(.44,1.,t))
		var rasp=sin(phase+sin(phase*2.08)*1.92)+sin(phase*3.14)*.53+air*.88
		data.encode_s16(i*2,int(20100.*gate*tanh(rasp)))
	sample.data=data
	cache["howl"]=sample
	return sample

# Distant rolling thunder and a short rising rotor whir. Generated once.
static func weather_fx(rotor):
	var key="rotor" if rotor else "thunder"
	if cache.has(key): return cache[key]
	var clip=AudioStreamWAV.new()
	clip.mix_rate=16000
	clip.format=AudioStreamWAV.FORMAT_16_BITS
	var data=PackedByteArray()
	var n=20800 if rotor else 57600
	data.resize(n*2)
	var rng=RandomNumberGenerator.new()
	rng.seed=264
	var low=0.
	var rumble=0.
	var phase=0.
	for j in n:
		var t=j/16000.
		var noise=rng.randf_range(-1.,1.)
		low=lerpf(low,noise,.093)
		rumble=lerpf(rumble,low,.033)
		var value=0.
		if rotor:
			phase+=TAU*(66.+102.*smoothstep(.015,.47,t)+4.*sin(28.*t))/16000.
			value=(.27*sin(phase)+.17*sin(phase*2.04)+.45*low)*(.73+.21*sin(68.*t))
			value*=smoothstep(0.,.12,t)*(1.-smoothstep(.44,1.3,t))
		else:
			var roll=exp(-2.6*t)+.56*exp(-absf(t-.85)*4.)+.31*exp(-absf(t-1.7)*3.)
			value=(rumble*3.5+low*.66+noise*.22*exp(-15.*t))*roll*smoothstep(0.,.032,t)*(1.-smoothstep(2.,3.6,t))
		data.encode_s16(j*2,int(30300.*clampf(value,-1.,1.)))
	clip.data=data
	cache[key]=clip
	return clip

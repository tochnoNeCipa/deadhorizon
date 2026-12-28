extends RefCounted

# One pair of permanently allocated emitters per contact patch. Particles
# stay in world space after release, even when cornering or backing up.
var haze=[]
var fragments=[]

func setup(parent):
	var veil=QuadMesh.new()
	veil.size=Vector2.ONE*.77
	var fade=GradientTexture2D.new()
	fade.width=64
	fade.height=64
	fade.fill=GradientTexture2D.FILL_RADIAL
	fade.fill_from=Vector2(.5,.5)
	fade.fill_to=Vector2(.5,1.)
	fade.gradient=Gradient.new()
	fade.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,0)])
	var soft=StandardMaterial3D.new()
	soft.albedo_texture=fade
	soft.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	soft.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	soft.vertex_color_use_as_albedo=true
	soft.roughness=1.
	veil.material=soft
	var grow=Curve.new()
	grow.add_point(Vector2(0,.24))
	grow.add_point(Vector2(.58,.84))
	grow.add_point(Vector2(1.,1.))
	var opacity=Gradient.new()
	opacity.offsets=PackedFloat32Array([0.,.14,1.])
	opacity.colors=PackedColorArray([Color(1,1,1,.43),Color.WHITE,Color(1,1,1,0)])
	var grit=BoxMesh.new()
	grit.size=Vector3(.042,.027,.055)
	var dirt=StandardMaterial3D.new()
	dirt.vertex_color_use_as_albedo=true
	grit.material=dirt
	var shrink=Curve.new()
	shrink.add_point(Vector2(0.,1.))
	shrink.add_point(Vector2(.72,.78))
	shrink.add_point(Vector2(1.,0.))
	for i in 4:
		var fog=emitter(parent,veil,18,.56)
		fog.color_ramp=opacity
		fog.scale_amount_curve=grow
		fog.gravity=Vector3.DOWN*1.6
		fog.spread=16.
		haze.append(fog)
		var flecks=emitter(parent,grit,12,.49)
		flecks.gravity=Vector3.DOWN*12.
		flecks.angular_velocity_min=-370.
		flecks.angular_velocity_max=370.
		flecks.scale_amount_curve=shrink
		flecks.spread=24.
		fragments.append(flecks)

func emitter(parent,mesh,count,seconds):
	var fx=CPUParticles3D.new()
	fx.emitting=false
	fx.local_coords=false
	fx.mesh=mesh
	fx.amount=count
	fx.lifetime=seconds
	fx.randomness=.35
	fx.lifetime_randomness=.19
	fx.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	fx.emission_box_extents=Vector3(.1,.034,.075)
	fx.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(fx)
	return fx

func contact(i,g,hub,loose,depth):
	var mist=haze[i]
	var chip=fragments[i]
	var ford=smoothstep(0.,.19,depth)
	var wet=maxf(g.saturation,ford)
	var energy=smoothstep(1.4,22.,absf(g.speed)+ford*4.)
	var slide=smoothstep(.09,.56,absf(g.slip))
	var intensity=maxf(maxf(loose,wet),slide*.53)*energy
	var active=g.driving and g.quality>0 and absf(g.speed)>1. and intensity>.025
	mist.emitting=active
	chip.emitting=active and g.quality==2 and (loose>.35 or wet>.32)
	if not active: return
	var side=signf(hub.x)
	var travel=signf(g.speed)
	var offset=Vector3(.084*side,-.326+depth,.23*travel)
	var sideways=.26*side+g.slip*travel
	mist.position=hub+offset
	mist.direction=Vector3(sideways,.28+ford*.43,travel)
	mist.initial_velocity_min=.5+intensity
	mist.initial_velocity_max=1.9+2.*energy+ford*1.2
	mist.scale_amount_min=.31+ford*.24
	mist.scale_amount_max=1.+intensity*.88
	var dust=Color("c9af8a").lerp(Color("745740"),loose*wet)
	var spray=Color("b8cbd2").lerp(Color("70543d"),loose*(1.-ford))
	var tint=dust.lerp(spray,wet)
	tint.a=(.16+ford*.18)*intensity
	mist.color=tint
	if not chip.emitting: return
	chip.position=mist.position
	chip.direction=Vector3(.52*side+g.slip*travel,.89+ford*.54,travel)
	chip.initial_velocity_min=1.9+intensity
	chip.initial_velocity_max=3.1+energy*2.5+ford*1.1
	chip.scale_amount_min=.21
	chip.scale_amount_max=.46+loose*.89+ford*.39
	chip.color=Color("59412f").lerp(Color("b6cdd4"),maxf(ford,wet*(1.-loose)))

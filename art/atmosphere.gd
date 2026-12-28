# The same lens sees the valley from the driver's seat, the chase rig and on foot.
# Cinematics have their own viewport and grading.
extends RefCounted
const Kit=preload("res://art/mesh.gd")
var quad=MeshInstance3D.new()
var optics=ShaderMaterial.new()
var grade=ShaderMaterial.new()
var micro
var level=-1
var last_surface=Vector3(-1,-1,-1)

func install(g):
	# One tiled normal map shared by the world, held equipment and the rover.
	var relief=g.noise_map.get_image()
	relief.clear_mipmaps()
	relief.convert(Image.FORMAT_RGB8)
	relief.bump_map_to_normal_map(3.4)
	relief.generate_mipmaps()
	micro=ImageTexture.create_from_image(relief)
	Kit.palette.set_shader_parameter("micro",micro)
	g.gun.mat.set_shader_parameter("micro",micro)
	grade.shader=preload("res://art/press.gdshader")
	g.print_layer.material=grade
	quad.name="ValleyLight"
	quad.mesh=QuadMesh.new()
	quad.mesh.size=Vector2(2,2)
	quad.extra_cull_margin=1500.
	quad.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	optics.shader=preload("res://art/valley_light.gdshader")
	optics.render_priority=-110
	optics.set_shader_parameter("weather",g.noise_map)
	quad.material_override=optics
	g.add_child(quad)
	# Match the terrain grid so only ground and river pixels receive reflections.
	var side=g.land.N
	var heights=Image.create_from_data(side,side,false,Image.FORMAT_RF,g.land.levels.to_byte_array())
	optics.set_shader_parameter("heights",ImageTexture.create_from_image(heights))

func configure(g):
	level=g.quality
	quad.visible=level==2
	g.print_layer.visible=level>0
	grade.set_shader_parameter("ink",g.ink_enabled)
	grade.set_shader_parameter("strength",.82 if level==1 else 1.)
	grade.set_shader_parameter("halation",level==2)
	g.gun.mat.set_shader_parameter("detail",level>0)
	g.env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY if level>0 else Environment.REFLECTION_SOURCE_DISABLED
	g.env.sky.radiance_size=Sky.RADIANCE_SIZE_64
	g.env.sky.process_mode=Sky.PROCESS_MODE_QUALITY
	g.env.sky.sky_material.set_shader_parameter("layers",level)
	g.sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if level==2 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	g.sun.directional_shadow_split_1=.105 if level==2 else .26
	g.sun.directional_shadow_split_2=.27
	g.sun.directional_shadow_split_3=.54
	g.sun.directional_shadow_fade_start=.78
	g.sun.shadow_blur=1.35 if level==2 else 1.0
	g.sun.shadow_bias=.06
	g.sun.shadow_normal_bias=1.18
	g.rain.amount=[260,560,850][level]
	surfaces(g,true)
	motion(g)

func surfaces(g,force=false):
	# Update new chunks immediately. Stationary dry weather requires no uploads.
	var params=Vector3(g.saturation,g.wetness,level)
	var dirty=force or not params.is_equal_approx(last_surface)
	for mat in g.surfaces.values():
		if dirty or not mat.has_meta("climate"):
			mat.set_shader_parameter("wet",g.saturation)
			mat.set_shader_parameter("rain_rate",smoothstep(.52,.88,g.wetness))
			if force or not mat.has_meta("climate"):
				mat.set_shader_parameter("detail",level)
				mat.set_meta("climate",true)
	last_surface=params

func lighting(g,solar,day,dusk,storm):
	update_grid(g,day,storm)
	var direct=day*(1.-storm*.9)
	var key=Color("fff1d2").lerp(Color("ffb079"),dusk)
	var horizon=Color("a9c6d9").lerp(Color("ffc297"),dusk)
	var tint=Color("8196bf").lerp(horizon,day).lerp(Color("869aa7"),storm*.76)
	g.env.fog_density=.011+.019*storm+.003*dusk
	g.env.fog_light_color=tint
	g.env.fog_light_energy=.52+.45*day
	g.env.fog_sun_scatter=.24*direct
	g.env.ambient_light_color=Color("829ac5").lerp(Color("c0cfd8").lerp(Color("b9b6c9"),dusk),day)
	g.env.ambient_light_energy=.34+day*(.35-.075*storm)
	# Transition to moonlight with one shadow map.
	var lunar=Vector3(.26,.42,-1.).normalized()
	var source=lunar.lerp(solar,day).normalized()
	g.sun.look_at(-source*10.,Vector3.UP)
	g.sun.light_color=Color("9dbfff").lerp(key,day)
	g.sun.light_energy=(.17+1.28*day)*(1.-.77*storm)
	g.sun.shadow_opacity=.88-.55*storm
	g.gun.mat.set_shader_parameter("sun_dir",source)
	g.gun.mat.set_shader_parameter("sun_tint",Vector3(key.r,key.g,key.b))
	g.gun.mat.set_shader_parameter("storm",storm)
	Kit.palette.set_shader_parameter("bounce",Vector3(.75,.48,.28)*(.075*direct))
	grade.set_shader_parameter("daylight",day)
	grade.set_shader_parameter("dusk",dusk)
	grade.set_shader_parameter("storm",storm)
	if level==2:
		optics.set_shader_parameter("solar",solar)
		optics.set_shader_parameter("haze",direct*(.084+.102*dusk))
		optics.set_shader_parameter("mist",storm)
		optics.set_shader_parameter("daylight",day)
		optics.set_shader_parameter("wet",g.saturation)
		optics.set_shader_parameter("hours",g.clock)
		optics.set_shader_parameter("torch",g.light.visible and not g.driving and g.state=="play")

func motion(g):
	var blur=0.
	if g.driving and g.rover.chase and not g.gun.reduced and g.state=="play" and g.speed_blur:
		blur=smoothstep(14.,35.,g.speed)
	grade.set_shader_parameter("speed",blur)

# Restoring a relay makes its maintenance deck a night landmark. The plant
# also feeds the four physical street fixtures on the northbound approach.
var circuits=[]
func install_grid(g):
	for i in 4:
		fixture(g,i,g.towers[i]+Vector3(0,7.82,1.45),"8affd2",.27,Vector3(-1.0,PI,0))
	for z in [-208,-176,-144,-112]:
		fixture(g,1,Vector3(-1.36,7.49,z),"ffce89",.74,Vector3(-1.49,-PI*.5,0))

func fixture(g,index,p,tint,width,angle):
	var base=Kit.node(g,p)
	var bulb=Kit.new()
	bulb.box(Vector3.ZERO,Vector3(width,.054,.23),tint)
	var lit=bulb.attach(base,Vector3.ZERO,"",Kit.glow(tint))
	lit.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var beam=SpotLight3D.new()
	base.add_child(beam)
	beam.position.y=-.085
	beam.rotation=angle
	beam.light_color=Color(tint)
	beam.spot_range=17.
	beam.spot_angle=43.
	beam.spot_angle_attenuation=.82
	beam.spot_attenuation=.72
	beam.distance_fade_enabled=true
	beam.distance_fade_begin=36.
	beam.distance_fade_length=18.
	base.hide()
	circuits.append([index,base,beam])

func update_grid(g,day,storm):
	var intensity=1.-smoothstep(.31,.95,day-.41*storm)
	for circuit in circuits:
		var enabled=circuit[0] in g.fixed and intensity>.002
		circuit[1].visible=enabled
		if enabled:
			circuit[2].visible=level>0
			circuit[2].light_energy=5.3*intensity

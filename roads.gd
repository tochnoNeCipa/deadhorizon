extends RefCounted
# Shared centre lines. Matching vertices are junctions.
static var graph=AStar2D.new()
static var segments=[]
static var ids={}
static var raster:Image

static func build():
	if not segments.is_empty(): return
	for line in [
		[0,-500,-38,-422,-42,-346,0,-272,0,-192,0,-128,0,-64,0,0,0,64,0,128,0,192,0,248,38,330,12,410,-60,500],
		[-500,44,-408,4,-324,-22,-232,0,-140,36,-64,0,0,0,64,0,110,0,186,0,244,26,335,8,419,-53,500,-70],
		[-500,-279,-391,-262,-309,-202,-226,-183,-182,-168,-125,-192,-64,-192,0,-192,64,-192,110,-192,186,-192,224,-212,307,-296,402,-330,500,-305],
		[-64,-192,-64,-128,-64,-82,-64,0,-64,68,-64,128,-94,177,-155,203,-251,230,-349,192,-431,198,-500,245],
		[64,-192,64,-128,64,-64,64,0,85,72,110,160,186,160,253,160,325,118,401,148,500,233],
		[-64,-128,0,-128,64,-128],
		[-64,128,0,128,42,152,110,160],
		[-155,203,-97,264,0,248,86,269,173,323,266,302,323,222,325,118,335,8,307,-108,224,-212,208,-292,244,-388,320,-456,356,-500],
		[-391,-262,-349,-147,-324,-22,-307,94,-349,192,-346,284,-270,358,-188,392,-58,360,38,330],
		[-182,-168,-207,-95,-232,0,-199,93,-155,203],
		[-309,-202,-231,-303,-152,-374,-42,-346,42,-325,110,-336,186,-336,208,-292],
		[253,160,244,26,206,-56,186,-192],
		[173,323,209,397,300,423,438,391,500,335],
		[-270,358,-306,442,-388,500]
	]:
		var prev=-1
		var chain=0.
		for j in range(0,line.size(),2):
			var p=Vector2(line[j],line[j+1])
			if not ids.has(p):
				ids[p]=ids.size()
				graph.add_point(ids[p],p)
			var id=ids[p]
			if prev>=0:
				graph.connect_points(prev,id)
				var first=graph.get_point_position(prev)
				segments.append([first,p,prev,id,chain])
				chain+=first.distance_to(p)
			prev=id
	# Distance field in metres, with a nine metre shoulder.
	raster=Image.create(1024,1024,false,Image.FORMAT_L8)
	for e in segments:
		var a=e[0]+Vector2.ONE*512
		var b=e[1]+Vector2.ONE*512
		var dir=a.direction_to(b)
		var span=a.distance_to(b)
		for y in range(int(minf(a.y,b.y))-9,int(maxf(a.y,b.y))+10):
			for x in range(int(minf(a.x,b.x))-9,int(maxf(a.x,b.x))+10):
				var v=Vector2(x,y)-a
				var dist=(v-dir*clampf(v.dot(dir),0.,span)).length()
				if dist>=9.: continue
				var level=1.-dist/9.
				if raster.get_pixel(x,y).r<level: raster.set_pixel(x,y,Color(level,0,0))

static func distance(p):
	var x=roundi(p.x)+512
	var z=roundi(p.z)+512
	if x<0 or z<0 or x>=1024 or z>=1024: return 9.
	return 9.*(1.-raster.get_pixel(x,z).r)

# Sub-metre tyre samples. The quantized lookup above stays unchanged for
# seeded world generation so the same camps and boxes load from old saves.
static func contact_distance(p):
	var corner=Vector3(floorf(p.x),0.,floorf(p.z))
	var u=p.x-corner.x
	var v=p.z-corner.z
	var a=lerpf(distance(corner),distance(corner+Vector3.RIGHT),u)
	var b=lerpf(distance(corner+Vector3.BACK),distance(corner+Vector3(1,0,1)),u)
	return lerpf(a,b,v)

static func nearest(p):
	var best=INF
	var found=[]
	for e in segments:
		var q=Geometry2D.get_closest_point_to_segment(p,e[0],e[1])
		var d=p.distance_squared_to(q)
		if d<best:
			best=d
			found=[q,e]
	return found

# Each streamed tile carries its local road axes plus a margin for shoulders.
static func bind_tile(mat,origin):
	var bounds=Rect2(Vector2(origin.x,origin.z)-Vector2.ONE*41.,Vector2.ONE*82.)
	var axes=PackedVector4Array()
	var paint=PackedVector4Array()
	for e in segments:
		if not bounds.intersects(Rect2(e[0],e[1]-e[0]).abs().grow(.01)): continue
		var dir=e[0].direction_to(e[1])
		var span=e[0].distance_to(e[1])
		axes.append(Vector4(e[0].x,e[0].y,dir.x,dir.y))
		var start=5. if graph.get_point_connections(e[2]).size()>2 else 0.
		var end=5. if graph.get_point_connections(e[3]).size()>2 else 0.
		paint.append(Vector4(span,fmod(e[4],8.),start,end))
	assert(axes.size()<=16)
	mat.set_shader_parameter("count_axes",axes.size())
	axes.resize(16)
	paint.resize(16)
	mat.set_shader_parameter("axes",axes)
	mat.set_shader_parameter("chain",paint)

extends RefCounted
const Roads=preload("res://roads.gd")
var entry
var exit_point
var path=[]
var cost=INF
var length=0.
var roads=true
var towards=Vector2.ZERO
var instruction=""
var source=Vector2.INF
var dest=Vector2.INF
var last_mode=false

func consider(points,penalty):
	var clean=[]
	for p in points:
		if clean.size()>0 and clean.back().distance_squared_to(p)<.000001: continue
		# Merge straight segments to announce the real turn ahead.
		if clean.size()>1 and clean.back()!=entry and clean.back()!=exit_point:
			if clean[-2].direction_to(clean.back()).dot(clean.back().direction_to(p))>.99999:
				clean.pop_back()
		clean.append(p)
	var distance=0.
	for i in range(1,clean.size()): distance+=clean[i-1].distance_to(clean[i])
	var score=distance+penalty+clean.size()*.32
	if score<cost:
		path=clean
		length=distance
		cost=score

func plan(a,b):
	source=a
	dest=b
	last_mode=roads
	cost=INF
	entry=null
	exit_point=null
	if not roads or a.distance_to(b)<12.:
		consider([a,b],0.)
		return
	Roads.build()
	var start=Roads.nearest(a)
	var end=Roads.nearest(b)
	entry=start[0]
	exit_point=end[0]
	if start[1]==end[1]:
		consider([a,entry,exit_point,b],0.)
	else:
		for i in [2,3]:
			for j in [2,3]:
				var segment=Roads.graph.get_point_path(start[1][i],end[1][j])
				consider([a,entry]+Array(segment)+[exit_point,b],0.)
	# A nearby off-road destination can be closer than rejoining the road.
	if a.distance_to(b)<70. and length>a.distance_to(b)*2.2 and a.distance_to(entry)>8.:
		entry=null
		exit_point=null
		consider([a,b],0.)

func update(a,b,yaw):
	if dest!=b or last_mode!=roads or source.distance_squared_to(a)>.81:
		plan(a,b)
	towards=b
	instruction="На месте"
	if a.distance_to(b)<5.0: return
	var i=1
	while i<path.size()-1 and a.distance_to(path[i])<4.5: i+=1
	if i>=path.size(): return
	towards=path[i]
	var direction=a.direction_to(towards)
	var face=Vector2.UP.rotated(-yaw)
	var angle=face.angle_to(direction)
	var metres=roundi(a.distance_to(towards))
	if absf(angle)>2.48:
		instruction="Разворот"
	elif absf(angle)>.78:
		instruction="Направо" if angle>0 else "Налево"
	elif i+1<path.size():
		var turn=direction.angle_to(towards.direction_to(path[i+1]))
		instruction=("Прямо   %d м"%metres) if absf(turn)<.42 else ("Направо" if turn>0. else "Налево")+" через %d м"%metres
	else:
		instruction="К цели   %d м"%metres

func paint(c,offset,k,color,mini=false):
	for i in range(1,path.size()):
		var a=offset+path[i-1]*k
		var b=offset+path[i]*k
		if a.distance_squared_to(b)<1.: continue
		var road=roads and entry!=null and not (i==1 and path[0]!=entry) and not (i==path.size()-1 and path[-1]!=exit_point)
		c.draw_line(a,b,Color("091722"),7.,true)
		if road: c.draw_line(a,b,color,4.,true)
		else: c.draw_dashed_line(a,b,color,3.,6.)
		if i<path.size()-1: c.draw_circle(b,3.5,color)
		if a.distance_to(b)>38. and not mini:
			var p=(a+b)*.5
			var d=a.direction_to(b)
			c.draw_colored_polygon(PackedVector2Array([p+d*6,p-d*4+d.orthogonal()*5,p-d*4-d.orthogonal()*5]),color)

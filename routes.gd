# A small local grid, rebuilt only after a collision. No navigation bake or map-wide grid.
extends RefCounted
const SIDE=32
const CELL=.65
var grid=AStarGrid2D.new()

func _init():
	grid.region=Rect2i(-SIDE,-SIDE,2*SIDE+1,2*SIDE+1)
	grid.cell_size=Vector2.ONE*CELL
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()

func plan(g,source,destination,big):
	grid.fill_solid_region(grid.region,false)
	var clearance=.86 if big else .40
	for body in g.get_tree().get_nodes_in_group("cover"):
		if body.is_queued_for_deletion(): continue
		var shape=body.get_child(0)
		var size=shape.shape.size*.5
		var shift=shape.global_position-source
		if shift.y-size.y>1.85*(2. if big else 1.) or absf(shift.x)>28. or absf(shift.z)>28.: continue
		var x=Vector2(shape.global_basis.x.x,shape.global_basis.x.z)
		var z=Vector2(shape.global_basis.z.x,shape.global_basis.z.z)
		var center=Vector2(shift.x,shift.z)
		var margin=Vector2.ONE*clearance
		var bounds=x.abs()*size.x+z.abs()*size.z+margin
		var start=Vector2i(((center-bounds)/CELL).ceil()).maxi(-SIDE)
		var end=Vector2i(((center+bounds)/CELL).floor()).mini(SIDE)
		for i in range(start.x,end.x+1):
			for j in range(start.y,end.y+1):
				var diff=Vector2(i,j)*CELL-center
				if absf(diff.dot(x))<=size.x+clearance and absf(diff.dot(z))<=size.z+clearance:
					grid.set_point_solid(Vector2i(i,j))
	grid.set_point_solid(Vector2i.ZERO,false)
	var p=destination-source
	var goal=Vector2i((Vector2(p.x,p.z)/CELL).round()).clampi(-SIDE,SIDE)
	var cells=grid.get_id_path(Vector2i.ZERO,goal,true)
	var result=[]
	for i in range(1,cells.size()):
		if i<cells.size()-1 and cells[i]-cells[i-1]==cells[i+1]-cells[i]: continue
		result.append(g.land.snap(Vector3(source.x+cells[i].x*CELL,0.,source.z+cells[i].y*CELL)))
	return result

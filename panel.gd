extends Control
const INK=Color("0b121c")
const BASE=Color("121f2b")
const PLATE=Color("1b3040")
const LINE=Color("344959")
const PAPER=Color("f6f0de")
const MUTED=Color("abc0cd")
const FOCUS=Color("ffc369")
const LIVE=Color("64e1c2")
const HOT=Color("ff8569")
var g
var regular=ThemeDB.fallback_font
var bold=FontVariation.new()
var rectangles=[]
var selection=0
var active_ids=[]
func _ready():
	size=Vector2(1280,720)
	bold.base_font=regular
	bold.variation_embolden=.68

func reset_buttons():
	rectangles.clear()
	active_ids.clear()

func tile(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)

func line(x,y,w):
	tile(x,y,w,1,LINE)

func words(x,y,str_,sz=16,c=PAPER,w=0,strong=false,align=HORIZONTAL_ALIGNMENT_LEFT):
	var f=bold if strong else regular
	var n=sz
	while w>0 and n>11 and f.get_string_size(str_,0,-1,n).x>w: n-=1
	draw_string(f,Vector2(x,y),str_,align,w if w>0 else -1,n,c)

func paragraph(x,y,str_,w,sz=17,c=MUTED,spacing=27):
	var buf=""
	for s in str_.split(" "):
		if regular.get_string_size(buf+" "+s,0,-1,sz).x>w and buf!="":
			words(x,y,buf,sz,c,w)
			y+=spacing
			buf=""
		buf+=(" " if buf!="" else "")+s
	words(x,y,buf,sz,c,w)
	return y+spacing

func button(id,x,y,w,h,name_,right="",enabled=true):
	var on=selection==id and enabled
	var r=Rect2(x,y,w,h)
	if enabled:
		active_ids.append(id)
		rectangles.append([r,id])
	tile(x,y,w,h,FOCUS if on else (PLATE if enabled else BASE))
	tile(x,y+1,4,h-2,HOT if on else (LINE if enabled else INK))
	var span=0 if right=="" else mini(w*.56,regular.get_string_size(right,0,-1,14).x+24)
	words(x+18,y+h*.5+6,name_,17,INK if on else (PAPER if enabled else MUTED),w-35-span,true)
	if right!="": words(x+w-span-15,y+h*.5+5,right,14,INK if on else (LIVE if enabled else MUTED),span,false,HORIZONTAL_ALIGNMENT_RIGHT)

func move_selection(n):
	if active_ids.is_empty(): return
	selection=active_ids[posmod(active_ids.find(selection)+n,active_ids.size())]
	queue_redraw()

func _gui_input(e):
	if e is InputEventMouseMotion or (e is InputEventMouseButton and e.pressed):
		for row in rectangles:
			if row[0].has_point(e.position):
				selection=row[1]
				mouse_default_cursor_shape=CURSOR_POINTING_HAND
				queue_redraw()
				if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
					accept_event()
					activate(selection)
				return
		mouse_default_cursor_shape=CURSOR_ARROW

func activate(_id):
	pass

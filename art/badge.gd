extends Control
const INK=Color("13162e")
const BLAZE=Color("ff613e")
const AMBER=Color("ffbd48")
const PAPER=Color("fff1cc")
var bold=FontVariation.new()
var wide=FontVariation.new()

func _ready():
	mouse_filter=MOUSE_FILTER_IGNORE
	bold.base_font=ThemeDB.fallback_font
	bold.variation_embolden=.72
	bold.variation_transform=Transform2D(Vector2(.81,0),Vector2(0,1),Vector2.ZERO)
	wide.base_font=ThemeDB.fallback_font
	wide.variation_embolden=.68
	wide.spacing_glyph=3

func _draw():
	for j in 3:
		draw_line(Vector2(2+j*8,19),Vector2(7+j*8,7),BLAZE,5,true)
	draw_string(wide,Vector2(36,19),"КОРДОН   07     /     98.4 МГц",0,-1,14,AMBER)
	for i in 2:
		var pos=Vector2(-5,110+87*i)
		var word=["DEAD","HORIZON"][i]
		var height=[100,92][i]
		draw_string(bold,pos+Vector2(-3,4),word,0,-1,height,BLAZE)
		draw_string(bold,pos,word,0,-1,height,PAPER if i==0 else AMBER)
	draw_set_transform(Vector2(342,73))
	draw_circle(Vector2.ZERO,45,BLAZE,true,-1,true)
	for i in 6:
		var y=-39+7*i
		var w=sqrt(45*45-y*y)
		draw_line(Vector2(-w,y),Vector2(w,y),AMBER.lerp(BLAZE,i*.17),6,true)
	draw_colored_polygon(PackedVector2Array([Vector2(-51,21),Vector2(-25,0),Vector2(-18,8),Vector2(8,-12),Vector2(19,0),Vector2(27,-4),Vector2(50,25),Vector2(50,46),Vector2(-51,46)]),INK)
	for side in [-1,1]:
		draw_line(Vector2(8,-31),Vector2(8+side*6,-6),INK,2.4,true)
		var angle=0 if side>0 else PI
		for r in [6,11]: draw_arc(Vector2(8,-31),r,angle-.74,angle+.74,12,INK,1.6,true)
	draw_circle(Vector2(8,-31),2.5,INK)
	for j in 4:
		draw_rect(Rect2(-41+j*6,18+j*6,82-j*12,4-j*.7),BLAZE)
	draw_set_transform(Vector2.ZERO)

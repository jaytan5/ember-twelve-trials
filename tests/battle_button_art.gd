extends Node2D
var texture: Texture2D
var font: Font
var words=""
var dimensions=Vector2(240,64)
var font_size=25
var center_caption=false
var pressed_caption=false
func _draw():
 var factor=minf(float(dimensions.x)/texture.get_width(),float(dimensions.y)/texture.get_height())
 var extent=texture.get_size()*factor
 draw_texture_rect(texture,Rect2((dimensions-extent)*0.5,extent),false)
 var text_size=font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size)
 var x=(dimensions.x-text_size.x)*0.5 if center_caption else 328.0
 var y=(dimensions.y-font.get_height(font_size))*0.5+font.get_ascent(font_size)-2
 if pressed_caption: y+=16
 if center_caption:
  draw_string_outline(font,Vector2(x+8,y+16),words,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,10,Color(0.18,0.055,0.015,0.7))
  draw_string_outline(font,Vector2(x,y),words,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,12,Color("5b2811"))
 else:
  draw_string_outline(font,Vector2(x,y),words,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,6,Color.WHITE)
 draw_string(font,Vector2(x,y),words,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,Color("fff0cc") if center_caption else Color("482109"))

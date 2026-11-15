extends RefCounted
## Dark ink gets a clean white contour; pale ink gets the warm receiving shadow.
static func apply(node: Control, ink: Color) -> void:
 var light=ink.get_luminance()>0.5
 node.add_theme_color_override("font_shadow_color",Color(0.22,0.09,0.03,0.82) if light else Color.TRANSPARENT)
 node.add_theme_constant_override("shadow_offset_x",1 if light else 0)
 node.add_theme_constant_override("shadow_offset_y",2 if light else 0)
 node.add_theme_color_override("font_outline_color",Color.WHITE)
 node.add_theme_constant_override("outline_size",0 if light else (2 if node.get_theme_font_size("font_size")>=30 else 1))

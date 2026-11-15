extends TextureRect
## A bright floor ellipse, painted below the shield rather than hidden inside it.
var phase = 0.0

func _ready() -> void:
 size = Vector2(152,112)
 mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(delta: float) -> void:
 phase += delta*3.5
 queue_redraw()

func _draw() -> void:
 var points = PackedVector2Array()
 for i in range(97):
  var angle = TAU*float(i)/96
  points.append(size*.5+Vector2(cos(angle)*67,sin(angle)*43))
 var pulse = .88+sin(phase)*.12
 draw_polyline(points,Color(1,.65,.03,.16*pulse),19,true)
 draw_polyline(points,Color(1,.8,.08,.38*pulse),10,true)
 draw_polyline(points,Color(1,.93,.35,.9*pulse),4,true)
 draw_polyline(points,Color(1,1,.79,.95*pulse),1.5,true)

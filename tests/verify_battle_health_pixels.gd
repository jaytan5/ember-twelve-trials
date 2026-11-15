extends SceneTree
const ROOT="res://test-results/"
const Health=preload("res://Game/Scenes/Battle/Components/HealthControl.gd")
func _initialize(): call_deferred("run")
func run():
 var view=SubViewport.new()
 view.size=Vector2i(1080,252)
 view.transparent_bg=true
 view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 root.add_child(view)
 var health=Health.new()
 health.size=Vector2(350,74)
 health.position=Vector2(12,9)
 health.scale=Vector2(3,3)
 view.add_child(health)
 health.set_health(82,82)
 for i in range(4): await process_frame
 await RenderingServer.frame_post_draw
 var output=view.get_texture().get_image()
 output.save_png(ROOT+"battle-hd-health-full-native.png")
 health.set_health(0,82)
 for i in range(3): await process_frame
 await RenderingServer.frame_post_draw
 var empty=view.get_texture().get_image()
 var first=roundi(9+89.0/452*74*3)+2
 var last=roundi(9+365.0/452*74*3)-2
 var red=0
 for y in range(first,last):
  var c=output.get_pixel(250,y)
  var e=empty.get_pixel(250,y)
  if c.a>0.8 and absf(c.r-e.r)+absf(c.g-e.g)+absf(c.b-e.b)>0.075: red+=1
 var ratio=float(red)/(last-first)
 print("FULL_HEALTH_INTERIOR_RED_COVERAGE: ",ratio," (required >0.93)")
 quit(0 if ratio>0.93 else 1)

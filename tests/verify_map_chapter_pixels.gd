extends SceneTree
const TERRAIN = preload("res://Game/Scenes/Map/MapChapterTerrain.gd")
var failures = 0

func _initialize() -> void:
 call_deferred("run")

func check(ok: bool, note: String) -> void:
 if not ok:
  failures += 1
  printerr("FAIL: ",note)

func delta(a: Color, b: Color) -> float:
 return maxf(absf(a.r-b.r),maxf(absf(a.g-b.g),absf(a.b-b.b)))

func shot(view: SubViewport) -> Image:
 for _i in range(3): await process_frame
 await RenderingServer.frame_post_draw
 return view.get_texture().get_image()

func run() -> void:
 var view = SubViewport.new()
 view.size = Vector2i(1671,941)
 view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
 root.add_child(view)
 var terrain = TERRAIN.new()
 view.add_child(terrain)
 terrain.setup(1,1)
 var original = terrain.texture.get_image()
 original.convert(Image.FORMAT_RGBA8)
 var image = await shot(view)
 for point in [Vector2i(350,650),Vector2i(1500,850),Vector2i(600,90),Vector2i(120,350),Vector2i(150,150),Vector2i(800,210),Vector2i(1450,140),Vector2i(1505,500),Vector2i(1480,870),Vector2i(1000,890)]:
  check(delta(image.get_pixelv(point),original.get_pixelv(point)) < .035,"unlocked area preserves original color "+str(point))
 for point in [Vector2i(330,300),Vector2i(1100,300),Vector2i(1100,650)]:
  var pixel = image.get_pixelv(point)
  check(absf(pixel.r-pixel.g)<.02 and absf(pixel.g-pixel.b)<.02,"future territory is gray "+str(point))
 # A feather crosses the landscape divider over multiple pixels rather than a hard step.
 var partial = 0
 var mask = load("res://Game/Assets/UI/AdventureMap/定稿_v2/chapter-masks-v4.png").get_image()
 for y in range(460,510):
  var coverage = mask.get_pixel(460,y).r*mask.get_pixel(460,y).a
  if coverage > .08 and coverage < .92: partial += 1
 check(partial >= 10,"chapter divider has a smooth feather")
 var page = load("res://tools/map-v4-page-boundary.svg").get_image()
 var escaped = 0
 for y in range(0,941,2):
  for x in range(0,1671,2):
   if page.get_pixel(x,y).a == 0 and mask.get_pixel(x,y).a > 0: escaped += 1
 check(escaped == 0,"no desaturation coverage escapes the traced paper silhouette")
 terrain.current_chapter = 2
 terrain.set_reveal(.35)
 image = await shot(view)
 var near = Vector2i(360,400)
 var far = Vector2i(650,220)
 check(delta(image.get_pixelv(near),original.get_pixelv(near)) < .035,"ink reveals near the new chapter entrance first")
 var locked = image.get_pixelv(far)
 check(absf(locked.r-locked.g)<.02 and absf(locked.g-locked.b)<.02,"distant area stays gray during spreading")
 terrain.set_reveal(1)
 image = await shot(view)
 check(delta(image.get_pixelv(far),original.get_pixelv(far)) < .035,"completed reveal exactly restores original color")
 image.save_png("res://test-results/map-v4-terrain-verified.png")
 image = null
 original = null
 view.queue_free()
 for _i in range(4): await process_frame
 print("MAP CHAPTER PIXELS: ",failures," failures")
 quit(1 if failures else 0)

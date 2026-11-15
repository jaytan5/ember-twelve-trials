extends SceneTree
const HUD = preload("res://Game/Scenes/Map/MapHealthUnit.gd")
var errors = 0
var checks = 0

func _initialize() -> void:
 call_deferred("run")

func check(ok: bool, message: String) -> void:
 checks += 1
 if not ok:
  errors += 1
  printerr("FAIL: ",message)

func delta(a: Color, b: Color) -> float:
 return maxf(absf(a.r-b.r),maxf(absf(a.g-b.g),absf(a.b-b.b)))

func shot(view: SubViewport) -> Image:
 for _i in range(3): await process_frame
 await RenderingServer.frame_post_draw
 return view.get_texture().get_image()

func run() -> void:
 var view = SubViewport.new()
 view.size = Vector2i(366,140)
 view.transparent_bg = true
 view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
 root.add_child(view)
 var hud = HUD.new()
 view.add_child(hud)
 hud.set_health(0,88)
 var empty = await shot(view)
 empty.save_png("res://test-results/map-v4-hud-empty.png")
 hud.set_health(88,88)
 var full = await shot(view)
 full.save_png("res://test-results/map-v4-hud-full.png")
 # Sample both visible slot ends and the entire formerly empty left seam.
 for p in [Vector2i(136,61),Vector2i(135,69),Vector2i(134,80),Vector2i(153,50),Vector2i(153,90),Vector2i(335,70)]:
  var c = full.get_pixelv(p)
  check(c.r > .45 and c.r > c.g*2.0 and c.r > c.b*2.0,"red fills the original well to its border "+str(p))
 var changed_gold = 0
 for y in range(140):
  for x in range(366):
   var in_slot = x >= 100 and x < 341 and y >= 48 and y < 93
   # Text changes with HP; ignore only its own bounded face area.
   var in_text = x >= 173 and x < 306 and y >= 46 and y < 95
   if not in_slot and not in_text and delta(full.get_pixel(x,y),empty.get_pixel(x,y)) > .04: changed_gold += 1
 check(changed_gold == 0,"changing health never paints across the gold frame")
 var avatar = hud.portrait.texture.get_image()
 check(delta(full.get_pixel(101,79),avatar.get_pixel(101,79)) < .035,"blood housing never occludes the avatar's face")
 var skin = hud.frame.texture.get_image()
 # All four cardinal edges use the same radius, with no elliptical scaling.
 for p in [Vector2i(6,69),Vector2i(133,69),Vector2i(70,5),Vector2i(70,132)]:
  check(skin.get_pixelv(p).a > .9,"round frame cardinal edge "+str(p))
 hud.set_health(44,88)
 var half = await shot(view)
 half.save_png("res://test-results/map-v4-hud-half.png")
 check(half.get_pixel(150,70).r > .45 and half.get_pixel(310,70).r < .4,"half health follows the actual value and leaves the remaining well empty")
 check(half.get_pixel(232,89).r > .45 and half.get_pixel(245,89).r < .4,"half health ends at the middle of the visible slot, excluding the hidden extension")
 hud.set_health(1,88)
 var low = await shot(view)
 low.save_png("res://test-results/map-v4-hud-low.png")
 check(low.get_pixel(135,70).r > .45 and low.get_pixel(143,70).r < .4,"one remaining HP stays visible at the slot's left edge")
 check(hud.health_copy.FONT.variation_embolden >= .4,"health digits use a visibly heavier font")
 view.queue_free()
 for _i in range(4): await process_frame
 print("MAP HUD PIXELS: %d checks, %d errors" % [checks,errors])
 quit(1 if errors else 0)

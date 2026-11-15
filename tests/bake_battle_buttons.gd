extends SceneTree
const Bake=preload("res://tests/battle_button_art.gd")
const FONT=preload("res://Game/Assets/Fonts/战斗界面标题粗体.tres")
func _initialize(): call_deferred("run")
func run():
 for item in [["draw_blank","draw_fixed","抽牌堆",Vector2i(240,64),25],["discard_blank","discard_fixed","弃牌堆",Vector2i(240,64),25],["exile_blank","exile_fixed","本场移除",Vector2i(240,64),25],["end","end_fixed","结束回合",Vector2i(270,160),49],["end_pressed_blank","end_pressed","结束回合",Vector2i(270,160),49]]:
  var viewport=SubViewport.new()
  viewport.size=item[3]*4
  viewport.transparent_bg=true
  viewport.disable_3d=true
  viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
  root.add_child(viewport)
  var draw=Bake.new()
  draw.texture=load("res://Game/Assets/UI/BattleHD/"+("v6/" if item[0]=="end_pressed_blank" else "v5/")+item[0]+".png")
  draw.font=FONT.duplicate()
  if item[0].begins_with("end"): draw.font.variation_opentype={2003265652:900.0,1111840332:100.0}
  draw.words=item[2]
  draw.dimensions=Vector2(item[3])*4.0
  draw.font_size=item[4]*4
  draw.center_caption=item[0].begins_with("end")
  draw.pressed_caption=item[0]=="end_pressed_blank"
  viewport.add_child(draw)
  await process_frame
  await RenderingServer.frame_post_draw
  viewport.get_texture().get_image().save_png("res://Game/Assets/UI/BattleHD/v6/"+item[1]+".png")
  viewport.queue_free()
  await process_frame
 print("BATTLE BUTTON ART: original project font, weight 800, shadow, 4x resolution")
 quit()

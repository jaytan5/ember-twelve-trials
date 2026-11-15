extends SceneTree
const Main=preload("res://main.tscn")
func _initialize(): call_deferred("run")
func run():
 root.size=Vector2i(1600,900)
 var ui=Main.instantiate()
 root.add_child(ui)
 await process_frame
 ui.game.new_run("fury",18,"easy")
 ui.game.s.stage=2
 ui.game.start_battle()
 ui.game.s.hp=68
 ui.game.s.block=6
 ui.game.s.strength=3
 ui.game.s.hand=["strike","guard","quick","rage","cleave"]
 ui.screen="run"
 ui.message=""
 ui.render()
 await create_timer(0.7).timeout
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://test-results/battle-hd-installed.png")
 if "--interactive" in OS.get_cmdline_user_args():
  DisplayServer.window_set_title("小泥团，出击！ · 战斗 UI 实装检查")
  root.size=Vector2i(1280,720)
  return
 var record=ui.find_child("BattleRecordWindow",true,false)
 record.set_expanded(true)
 await create_timer(0.4).timeout
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://test-results/battle-hd-installed-log-open.png")
 print("BATTLE HD: actual game screenshots captured")
 quit()

extends SceneTree
const BattleArt=preload("res://Game/Scenes/Battle/Components/BattleSkin.gd")
const ORIGINAL="F:/Godot/ember-maintenance/backups/before-battle-ui-v6-20261114-140508/Game/Assets/UI/BattleHD/v4/tray.png"
func _initialize(): call_deferred("run")
func run():
 var original=ImageTexture.create_from_image(Image.load_from_file(ORIGINAL))
 var viewport=SubViewport.new()
 viewport.size=original.get_size()
 viewport.transparent_bg=true
 viewport.disable_3d=true
 viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 root.add_child(viewport)
 var art=BattleArt.new()
 art.asset_directory="F:/Godot/ui-previews/battle-ui-hd-v3/assets"
 art.size=original.get_size()
 viewport.add_child(art)
 # Edge bleed is flattened into the original PNG, with no runtime overlay nodes.
 for edge in [[0.0,-65.0],[2137.0,65.0]]:
  var clip=Control.new()
  clip.position=Vector2(edge[0],0)
  clip.size=Vector2(33,598)
  clip.clip_contents=true
  art.add_child(clip)
  var extension=TextureRect.new()
  extension.texture=original
  extension.position=Vector2(edge[1]-edge[0],0)
  extension.size=original.get_size()
  clip.add_child(extension)
 var base=TextureRect.new()
 base.texture=original
 base.size=original.get_size()
 art.add_child(base)
 art.sprite_region("v6/left_divider","DividerEdit",Rect2(410,91,94,457),Rect2(185,15,407,2002),art,true)
 for i in range(3): await process_frame
 await RenderingServer.frame_post_draw
 var result=viewport.get_texture().get_image()
 result.save_png("res://test-results/tray-original-edited-v6.png")
 print("TRAY ORIGINAL EDIT: original grain plus left boundary and edge fills flattened into one PNG")
 quit()

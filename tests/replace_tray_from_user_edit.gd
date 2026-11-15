extends SceneTree
## Export normalization only: crop transparent vertical padding from the imagegen edit.
## The edited artwork itself is supplied by imagegen, not assembled from overlay PNGs.
func _initialize():
 var args=OS.get_cmdline_user_args()
 if args.size()!=1:
  printerr("Expected the edited source PNG path")
  quit(1)
  return
 var edited=Image.load_from_file(args[0])
 if edited.is_empty() or edited.get_width()!=2172 or edited.get_height()!=724:
  printerr("Unexpected edited image dimensions")
  quit(1)
  return
 var ready_image=edited.get_region(Rect2i(0,52,2172,598))
 var result=ready_image.save_png("res://Game/Assets/UI/BattleHD/v4/tray.png")
 print("Original tray.png replaced from the edited user reference; one PNG, no overlay")
 quit(0 if result==OK else 1)

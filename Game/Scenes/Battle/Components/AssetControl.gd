extends Control
const Typography=preload("BattleTypography.gd")
@export_dir var asset_directory = "res://Game/Assets/UI/BattleHD"
const SHADOW_SHADER="shader_type canvas_item; uniform vec4 tint:source_color=vec4(0.29,0.14,0.06,0.4); uniform float radius=2.0; void fragment(){vec2 d=TEXTURE_PIXEL_SIZE*radius;float a=texture(TEXTURE,UV).a*0.24; a+=(texture(TEXTURE,UV+vec2(d.x,0)).a+texture(TEXTURE,UV-vec2(d.x,0)).a+texture(TEXTURE,UV+vec2(0,d.y)).a+texture(TEXTURE,UV-vec2(0,d.y)).a)*0.12; a+=(texture(TEXTURE,UV+d).a+texture(TEXTURE,UV-d).a+texture(TEXTURE,UV+vec2(d.x,-d.y)).a+texture(TEXTURE,UV+vec2(-d.x,d.y)).a)*0.07;COLOR=vec4(tint.rgb,a*tint.a);}"
func texture(filename: String) -> Texture2D:
 var path = asset_directory.path_join(filename + ".png")
 if path.begins_with("res://"): return load(path)
 return ImageTexture.create_from_image(Image.load_from_file(path))
func image(filename: String, node_name: String, parent: Node = self) -> TextureRect:
 var node = TextureRect.new()
 node.name = node_name
 node.texture = texture(filename)
 node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 node.mouse_filter = Control.MOUSE_FILTER_IGNORE
 parent.add_child(node)
 node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 return node
func caption(node_name: String, parent: Node = self) -> Label:
 var node = Label.new()
 node.name = node_name
 node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
 node.mouse_filter = Control.MOUSE_FILTER_IGNORE
 node.add_theme_color_override("font_color", Color("fff1d3"))
 node.add_theme_font_override("font",game_font(true))
 node.add_theme_font_size_override("font_size", 32)
 Typography.apply(node,Color("fff1d3"))
 parent.add_child(node)
 node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 return node
func game_font(reading: bool = false) -> Font:
 var game_path="res://Game/Assets/Fonts/战斗界面正文粗体.tres" if reading else "res://Game/Assets/Fonts/战斗界面标题粗体.tres"
 if ResourceLoader.exists(game_path): return load(game_path)
 var file=FontFile.new()
 file.data=FileAccess.get_file_as_bytes(asset_directory.path_join("MiSans-Regular.ttf" if reading else "AlimamaFangYuanTiVF.ttf"))
 if reading: return file
 var display=FontVariation.new()
 display.base_font=file
 display.variation_opentype={2003265652:600.0,1111840332:100.0}
 return display
func add_layer_shadows(source: Control):
 var layers=[]
 for item in [["CastShadow",Vector2(3,8),4.0,0.34],["ContactShadow",Vector2(0,3),1.8,0.52]]:
  var shadow=source.duplicate()
  shadow.name=item[0]+str(source.name)
  shadow.mouse_filter=Control.MOUSE_FILTER_IGNORE
  shadow.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
  var shader=Shader.new()
  shader.code=SHADOW_SHADER
  var material=ShaderMaterial.new()
  material.shader=shader
  material.set_shader_parameter("tint",Color(0.29,0.14,0.06,item[3]))
  shadow.material=material
  source.get_parent().add_child(shadow)
  source.get_parent().move_child(shadow,source.get_index())
  layers.append({"node":shadow,"offset":item[1],"blur":item[2]})
 source.set_meta("receiving_shadow_layers",layers)
 source.resized.connect(func(): sync_layer_shadows(source))
 sync_layer_shadows(source)
func sync_layer_shadows(source: Control):
 if not source.has_meta("receiving_shadow_layers"): return
 for layer in source.get_meta("receiving_shadow_layers"):
  var node: Control=layer.node
  node.size=source.size
  node.scale=source.scale
  node.position=source.position+layer.offset
  var factor=maxf(0.001,source.scale.x)
  if source is TextureRect and source.texture:
   factor*=minf(source.size.x/source.texture.get_width(),source.size.y/source.texture.get_height())
  node.material.set_shader_parameter("radius",layer.blur/factor)

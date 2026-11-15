extends "AssetControl.gd"
const INK=Color("482109")
const CREAM=Color("fff0d0")
func style_text(node: Control, points: int, tint: Color = INK, display: bool = false):
 node.add_theme_font_override("font",game_font(not display))
 node.add_theme_font_size_override("font_size",points)
 node.add_theme_color_override("font_color",tint)
 node.add_theme_color_override("font_hover_color",tint)
 node.add_theme_color_override("font_pressed_color",tint)
 Typography.apply(node,tint)
func text(value: String, rect: Rect2, points: int, tint: Color = INK, display: bool = false, parent: Node = self) -> Label:
 var node=Label.new()
 node.text=value
 node.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 node.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 node.mouse_filter=Control.MOUSE_FILTER_IGNORE
 parent.add_child(node)
 node.position=rect.position
 node.size=rect.size
 style_text(node,points,tint,display)
 return node
func transparent_button(node_name: String, rect: Rect2, action: Callable, parent: Node = self) -> Button:
 var node=Button.new()
 node.name=node_name
 for key in ["normal","hover","pressed","disabled","focus"]: node.add_theme_stylebox_override(key,StyleBoxEmpty.new())
 node.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
 node.focus_mode=Control.FOCUS_NONE
 parent.add_child(node)
 node.position=rect.position
 node.size=rect.size
 if action.is_valid(): node.pressed.connect(action)
 node.mouse_entered.connect(func():
  if not node.disabled: node.self_modulate=Color(1.06,1.06,1.04))
 node.mouse_exited.connect(func():node.self_modulate=Color.WHITE)
 return node
func plate(file: String, node_name: String, rect: Rect2, parent: Node = self, shadow: bool = true) -> NinePatchRect:
 var node=NinePatchRect.new()
 node.name=node_name
 node.texture=texture(file)
 var factor=rect.size.y/node.texture.get_height()
 var cap=roundi(node.texture.get_height()*0.5)
 node.patch_margin_left=cap
 node.patch_margin_right=cap
 node.patch_margin_top=roundi(node.texture.get_height()*0.25)
 node.patch_margin_bottom=node.patch_margin_top
 node.mouse_filter=Control.MOUSE_FILTER_IGNORE
 parent.add_child(node)
 node.position=rect.position
 node.scale=Vector2(factor,factor)
 node.size=rect.size/factor
 if shadow: add_layer_shadows(node)
 return node
func sprite(file: String, node_name: String, rect: Rect2, parent: Node = self, shadow: bool = false) -> TextureRect:
 var node=image(file,node_name,parent)
 node.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
 node.position=rect.position
 node.size=rect.size
 if shadow: add_layer_shadows(node)
 return node
func sprite_region(file: String, node_name: String, rect: Rect2, region: Rect2, parent: Node = self, shadow: bool = false) -> TextureRect:
 var node=sprite(file,node_name,rect,parent,false)
 var atlas=AtlasTexture.new()
 atlas.atlas=node.texture
 atlas.region=region
 node.texture=atlas
 if shadow: add_layer_shadows(node)
 return node

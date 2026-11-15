extends "AssetControl.gd"
## Root name must remain HeroHealth / EnemyHealth{i} at integration.
## BattleAnimator requires ProgressBar HealthFill and Label HealthCaption.
var fill: ProgressBar
var health_caption: Label
var animation: Tween
var frame: NinePatchRect
var fill_texture: Texture2D
@export var show_heart=false
func _ready():
 if has_node("HealthFrame"):
  # Authored children keep the positions, textures and typography saved in the editor.
  frame=get_node("HealthFrame")
  fill=get_node("HealthFill")
  health_caption=get_node("HealthCaption")
  fill_texture=fill.get_theme_stylebox("fill").texture
  resized.connect(layout_layers)
  fill.value_changed.connect(func(v): health_caption.text = "%d/%d" % [roundi(v),roundi(fill.max_value)])
  return
 custom_minimum_size = Vector2(90,36)
 frame=NinePatchRect.new()
 frame.name="HealthFrame"
 frame.texture=texture("v4/health")
 frame.patch_margin_left=roundi(frame.texture.get_height()*0.55)
 frame.patch_margin_right=frame.patch_margin_left
 frame.patch_margin_top=roundi(frame.texture.get_height()*0.29)
 frame.patch_margin_bottom=frame.patch_margin_top
 frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
 add_child(frame)
 add_layer_shadows(frame)
 fill = ProgressBar.new()
 fill.name = "HealthFill"
 fill.show_percentage = false
 fill.step = 0.01
 fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
 fill.add_theme_stylebox_override("background",StyleBoxEmpty.new())
 var style = StyleBoxTexture.new()
 fill_texture=texture("v4/health_fill_face")
 style.texture = fill_texture
 style.texture_margin_left = fill_texture.get_height()*0.5
 style.texture_margin_right = style.texture_margin_left
 fill.add_theme_stylebox_override("fill",style)
 add_child(fill)
 health_caption = caption("HealthCaption")
 if show_heart: image("heart","HeartIcon")
 resized.connect(layout_layers)
 layout_layers()
 fill.value_changed.connect(func(v): health_caption.text = "%d/%d" % [roundi(v),roundi(fill.max_value)])
 set_health(0,1)
func layout_layers():
 if not is_instance_valid(frame): return
 var frame_scale=size.y/frame.texture.get_height()
 frame.scale=Vector2(frame_scale,frame_scale)
 frame.size=size/frame_scale
 sync_layer_shadows(frame)
 var height=276.0*frame_scale
 var width=size.x-183.0*frame_scale
 var fill_scale=height/fill_texture.get_height()
 fill.scale=Vector2(fill_scale,fill_scale)
 fill.position=Vector2(91.0,89.0)*frame_scale
 fill.size=Vector2(width,height)/fill_scale
 health_caption.add_theme_font_size_override("font_size",roundi(size.y*0.43))
 var heart=get_node_or_null("HeartIcon")
 if heart:
  heart.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
  heart.position=Vector2(size.y*0.08,size.y*0.1)
  heart.size=Vector2.ONE*size.y*0.72
func set_health(current: int, maximum: int, animate: bool = false):
 if is_instance_valid(animation): animation.kill()
 fill.max_value = maxi(1,maximum)
 var value = clampi(current,0,maximum)
 if animate:
  animation = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
  animation.tween_property(fill,"value",float(value),0.18)
 else: fill.value=value
 health_caption.text="%d/%d" % [roundi(fill.value),roundi(fill.max_value)]

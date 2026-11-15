extends TextureButton
## Fixed silhouette, animated inner face, and an alpha-matched shadow shared by all actions.
var hovered = false
var linked_caption: Control
var caption_origin = Vector2.ZERO
var feedback_tween: Tween
var shadow: TextureRect
var press_depth = 0.0:
 set(value):
  press_depth = value
  if material != null: material.set_shader_parameter("press_depth",value)
  if is_instance_valid(shadow): shadow.position = Vector2(1,6-value*2.5)
  if is_instance_valid(linked_caption): linked_caption.position = caption_origin+Vector2(0,value*2.5)

func _ready() -> void:
 ignore_texture_size = true
 stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
 texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 pivot_offset = size*.5
 material = ShaderMaterial.new()
 material.shader = preload("res://Game/Scenes/Map/MapButtonFace.gdshader")
 material.set_shader_parameter("round_face",name == "SettingsButton")
 var mask = BitMap.new()
 mask.create_from_image_alpha(texture_normal.get_image(),.2)
 texture_click_mask = mask
 shadow = TextureRect.new()
 shadow.name = "ActionDropShadow"
 shadow.texture = texture_normal
 shadow.position = Vector2(1,6)
 shadow.size = size
 shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 shadow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
 shadow.show_behind_parent = true
 var ink = ShaderMaterial.new()
 ink.shader = preload("res://Game/Scenes/Map/MapButtonShadow.gdshader")
 ink.set_shader_parameter("blur_step",Vector2(3.0/texture_normal.get_width(),3.0/texture_normal.get_height()))
 shadow.material = ink
 add_child(shadow)
 mouse_entered.connect(func(): hovered = true; update_feedback())
 mouse_exited.connect(func(): hovered = false; update_feedback())
 focus_entered.connect(update_feedback)
 focus_exited.connect(update_feedback)
 button_down.connect(func(): update_feedback(true))
 button_up.connect(update_feedback)
 update_feedback()

func set_caption_origin() -> void:
 if is_instance_valid(linked_caption): caption_origin = linked_caption.position

func update_feedback(pressed: bool = false) -> void:
 mouse_default_cursor_shape = Control.CURSOR_ARROW if disabled else Control.CURSOR_POINTING_HAND
 var tint = Color(.72,.70,.67,.96) if disabled else (Color(.92,.90,.86) if pressed else (Color(1.07,1.045,1.015) if hovered or has_focus() else Color.WHITE))
 if is_instance_valid(feedback_tween): feedback_tween.kill()
 feedback_tween = create_tween().set_parallel()
 feedback_tween.tween_property(self,"press_depth",1.0 if pressed and not disabled else 0.0,.08 if pressed else .16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
 feedback_tween.tween_property(self,"modulate",tint,.08 if pressed else .16)
 scale = Vector2.ONE
 if is_instance_valid(linked_caption):
  linked_caption.scale = Vector2.ONE
  feedback_tween.tween_property(linked_caption,"modulate",tint,.08 if pressed else .16)

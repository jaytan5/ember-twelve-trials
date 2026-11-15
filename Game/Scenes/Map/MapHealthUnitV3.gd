extends Control
## One frame skin, a replaceable portrait, and a full-size fill behind the gold rim.
const ART = "res://Game/Assets/UI/AdventureMap/定稿_v2/"
const COPY = preload("res://Game/Scenes/Map/MapHealthText.gd")
@export var portrait_texture: Texture2D = preload("res://Game/Assets/UI/AdventureMap/定稿_v2/portrait-v4.png")
var frame: NinePatchRect
var portrait: TextureRect
var portrait_overflow: TextureRect
var health_bar: TextureProgressBar
var health_ink: NinePatchRect
var health_copy: Control

func _ready() -> void:
 mouse_filter = Control.MOUSE_FILTER_IGNORE
 size = Vector2(366,140)
 var well = _image("HealthWell",load(ART+"health-well-v4.png"),Rect2(100,48,241,45))
 add_child(well)
 health_bar = TextureProgressBar.new()
 health_bar.name = "HealthFill"
 health_bar.position = Vector2(100,48)
 health_bar.size = Vector2(241,45)
 health_bar.nine_patch_stretch = true
 health_bar.stretch_margin_left = 22
 health_bar.stretch_margin_right = 22
 health_bar.stretch_margin_top = 22
 health_bar.stretch_margin_bottom = 22
 health_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
 add_child(health_bar)
 # The left extension hides underneath the portrait. Measure progress only across
 # the visible slot, so even 1 HP remains visible instead of vanishing under it.
 health_ink = NinePatchRect.new()
 health_ink.name = "SeamlessHealthInk"
 health_ink.texture = load(ART+"health-fill-v4.png")
 health_ink.size = health_bar.size
 health_ink.patch_margin_left = 22
 health_ink.patch_margin_right = 22
 health_ink.patch_margin_top = 22
 health_ink.patch_margin_bottom = 22
 health_ink.mouse_filter = Control.MOUSE_FILTER_IGNORE
 var fill_material = ShaderMaterial.new()
 fill_material.shader = preload("res://Game/Scenes/Map/MapHealthFill.gdshader")
 health_ink.material = fill_material
 health_bar.add_child(health_ink)
 portrait = _image("ReplaceablePortrait",portrait_texture,Rect2(0,0,140,140))
 add_child(portrait)
 frame = NinePatchRect.new()
 frame.name = "CombinedPortraitHealthFrame"
 frame.texture = load(ART+"hud-frame-v4.png")
 frame.size = size
 frame.patch_margin_left = 140
 frame.patch_margin_right = 35
 frame.patch_margin_top = 37
 frame.patch_margin_bottom = 35
 frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
 add_child(frame)
 portrait_overflow = _image("PortraitAboveFrame",portrait_texture,Rect2(0,0,140,140))
 var shader = Shader.new()
 shader.code = "shader_type canvas_item; void fragment(){vec4 p=COLOR; p.a*=1.0-smoothstep(0.365,0.385,UV.y); COLOR=p;}"
 var skin = ShaderMaterial.new()
 skin.shader = shader
 portrait_overflow.material = skin
 add_child(portrait_overflow)
 health_copy = COPY.new()
 health_copy.name = "HealthValue"
 add_child(health_copy)

func _image(node_name: String, texture_value: Texture2D, rect: Rect2) -> TextureRect:
 var image = TextureRect.new()
 image.name = node_name
 image.texture = texture_value
 image.position = rect.position
 image.size = rect.size
 image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 image.mouse_filter = Control.MOUSE_FILTER_IGNORE
 return image

func set_portrait(texture_value: Texture2D) -> void:
 if texture_value == null: return
 portrait_texture = texture_value
 if is_instance_valid(portrait): portrait.texture = texture_value
 if is_instance_valid(portrait_overflow): portrait_overflow.texture = texture_value

func set_health(hp: int, maximum: int) -> void:
 health_bar.max_value = maxi(1,maximum)
 health_bar.value = clampi(hp,0,maxi(1,maximum))
 health_ink.material.set_shader_parameter("health_fraction",health_bar.ratio)
 health_copy.configure("%d/%d" % [hp,maximum],Vector2(238,70),34)

func _draw() -> void:
 for rect in [Rect2(5,4,130,130),Rect2(112,39,245,72)]:
  var shadow = StyleBoxFlat.new()
  shadow.bg_color = Color.TRANSPARENT
  shadow.set_corner_radius_all(65 if rect.size.x == 130 else 35)
  shadow.shadow_color = Color(.18,.075,.025,.38)
  shadow.shadow_size = 7
  shadow.shadow_offset = Vector2(1,4)
  draw_style_box(shadow,rect)
 draw_circle(Vector2(70,69),56,Color("4d2915"),true,-1,true)

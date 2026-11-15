extends Button
## Perspective is baked into these PNGs. Never compress the artwork or its number.
const ART = "res://Game/Assets/UI/AdventureMap/定稿_v2/"
const MANIFEST = preload("res://Game/Assets/UI/AdventureMap/定稿_v2/manifest.json")
const COPY = preload("res://Game/Scenes/MainMenu/Components/TalentText.gd")
var stage_number = 1
var state_key = "ordinary"
var badge: Texture2D
var badge_image: Image
var art_rect = Rect2()
var uniform_scale = 1.0
var number_copy: Control
var hovered = false
var pressing = false
var gray_amount = 0.0

func _ready() -> void:
 flat = true
 material = ShaderMaterial.new()
 material.shader = preload("res://Game/Scenes/Map/MapStageGray.gdshader")
 size = Vector2(140,150)
 mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
 for state in ["normal","hover","pressed","focus"]:
  add_theme_stylebox_override(state,StyleBoxEmpty.new())
 number_copy = COPY.new()
 number_copy.name = "CenteredStageNumber"
 add_child(number_copy)
 number_copy.use_parent_material = true
 mouse_entered.connect(func(): hovered = true; queue_redraw())
 mouse_exited.connect(func(): hovered = false; pressing = false; queue_redraw())
 button_down.connect(func(): pressing = true; queue_redraw())
 button_up.connect(func(): pressing = false; queue_redraw())
 focus_entered.connect(queue_redraw)
 focus_exited.connect(queue_redraw)

func configure(number: int, completed: bool) -> void:
 stage_number = number
 var boss = number%3 == 0
 state_key = ("bossComplete" if boss else "complete") if completed else ("boss" if boss else "ordinary")
 set_meta("state",state_key)
 badge = load(ART+state_key+".png")
 badge_image = badge.get_image()
 var info = MANIFEST.data.sprites[state_key]
 var body_width = float(info.bodyRect[2])
 var anchor = Vector2(info.faceCenter[0],info.faceCenter[1])
 var native = badge.get_size()
 uniform_scale = minf(101.0/body_width,minf(138.0/native.x,142.0/native.y))
 art_rect = Rect2(Vector2(70,97)-anchor*uniform_scale,native*uniform_scale)
 number_copy.configure("%02d" % number,Vector2(70,97),34)
 queue_redraw()

func set_access(active: bool, grayscale: float) -> void:
 disabled = not active
 focus_mode = Control.FOCUS_ALL if active else Control.FOCUS_NONE
 mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if active else Control.CURSOR_ARROW
 set_gray(grayscale)

func set_gray(value: float) -> void:
 gray_amount = clampf(value,0,1)
 material.set_shader_parameter("gray_amount",gray_amount)
 queue_redraw()

func _has_point(point: Vector2) -> bool:
 if disabled or not is_instance_valid(badge) or not art_rect.has_point(point): return false
 var pixel = Vector2i((point-art_rect.position)/uniform_scale)
 return pixel.x >= 0 and pixel.y >= 0 and pixel.x < badge_image.get_width() and pixel.y < badge_image.get_height() and badge_image.get_pixelv(pixel).a > .15

func _draw() -> void:
 if badge == null: return
 var tint = Color(.85,.82,.77) if pressing and not disabled else (Color(1.08,1.055,1.02) if not disabled and (hovered or has_focus()) else Color.WHITE)
 draw_texture_rect(badge,art_rect,false,tint)
 if is_instance_valid(number_copy): number_copy.modulate = tint

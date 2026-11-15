extends "AssetControl.gd"
var fill_core: TextureRect
var use_effect: TextureRect
var energy_caption: Label
var effect: Tween
const CLIP = "shader_type canvas_item; uniform float ratio:hint_range(0.0,1.0)=1.0; void fragment(){vec4 c=texture(TEXTURE,UV);c.a*=step(1.0-ratio,UV.y);COLOR=c;}"
func _ready():
 if has_node("FillCore"):
  fill_core=get_node("FillCore")
  use_effect=get_node("UseEffect")
  energy_caption=get_node("EnergyCaption")
  fill_core.material=fill_core.material.duplicate()
  return
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 custom_minimum_size=Vector2(100,100)
 var empty=image("energy_empty","EmptyCore")
 fill_core=image("energy_full","FillCore")
 use_effect=image("energy_use","UseEffect")
 for core in [empty,fill_core,use_effect]:
  core.anchor_left=0.15
  core.anchor_top=0.15
  core.anchor_right=0.85
  core.anchor_bottom=0.85
 var ring=image("energy_ring","Ring")
 add_layer_shadows(ring)
 energy_caption=caption("EnergyCaption")
 energy_caption.add_theme_font_size_override("font_size",44)
 var shader=Shader.new()
 shader.code=CLIP
 var material=ShaderMaterial.new()
 material.shader=shader
 fill_core.material=material
 set_energy(0,3)
func set_energy(current: int, maximum: int, consuming: bool = false):
 var limit=maxi(1,maximum)
 energy_caption.text="%d/%d" % [maxi(0,current),limit]
 fill_core.material.set_shader_parameter("ratio",clampf(float(current)/limit,0.0,1.0))
 if is_instance_valid(effect): effect.kill()
 use_effect.modulate.a=1.0 if consuming else 0.0
 if consuming:
  effect=create_tween()
  effect.tween_property(use_effect,"modulate:a",0.0,0.7)

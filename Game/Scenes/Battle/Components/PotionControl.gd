extends "AssetControl.gd"
signal use_requested
var hitbox: Button
var count_label: Label
var heal_label: Label
func _ready():
 if has_node("UsePotion"):
  hitbox=get_node("UsePotion")
  count_label=get_node("Quantity")
  heal_label=get_node("HealCaption")
  hitbox.pressed.connect(func(): use_requested.emit())
  return
 custom_minimum_size=Vector2(140,80)
 var backplate=image("dark_plate","PotionBackplate")
 add_layer_shadows(backplate)
 var bottle=image("potion","PotionIcon")
 bottle.anchor_left=0.09
 bottle.anchor_top=0.15
 bottle.anchor_right=0.4
 bottle.anchor_bottom=0.81
 count_label=caption("Quantity")
 count_label.anchor_left=0.4
 count_label.anchor_right=0.91
 count_label.anchor_top=0.16
 count_label.anchor_bottom=0.52
 heal_label=caption("HealCaption")
 heal_label.add_theme_font_size_override("font_size",20)
 heal_label.anchor_left=0.35
 heal_label.anchor_right=0.94
 heal_label.anchor_top=0.49
 heal_label.anchor_bottom=0.79
 hitbox=Button.new()
 hitbox.name="UsePotion"
 hitbox.flat=true
 for key in ["normal","hover","pressed","disabled","focus"]: hitbox.add_theme_stylebox_override(key,StyleBoxEmpty.new())
 hitbox.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
 add_child(hitbox)
 hitbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 hitbox.pressed.connect(func(): use_requested.emit())
 set_state(0,20,82,82)
func set_state(quantity: int, heal: int, hp: int, maximum: int, busy: bool = false, wording: String = "恢复"):
 count_label.text="×%d" % quantity
 heal_label.text="%s %d" % [wording, clampi(maximum - hp, 0, heal)]
 hitbox.disabled=busy or quantity<=0 or hp>=maximum or hp<=0
 modulate=Color(0.65,0.65,0.65) if hitbox.disabled else Color.WHITE

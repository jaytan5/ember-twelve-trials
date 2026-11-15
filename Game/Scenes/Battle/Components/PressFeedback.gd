extends RefCounted
## Compress each clickable module around its center, then spring back on release.
static func attach(button: BaseButton, visual: Control = null):
 if button.has_meta("press_feedback"): return
 button.set_meta("press_feedback", true)
 var target: Control = visual if visual != null else button
 var rest_scale = target.scale
 var rest_tint = target.modulate
 var animate = func(held: bool, hovered: bool):
  if not is_instance_valid(target): return
  if target.has_meta("press_tween"):
   var previous: Tween = target.get_meta("press_tween")
   if is_instance_valid(previous): previous.kill()
  target.pivot_offset = target.size * 0.5
  var tween = target.create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
  var duration = 0.07 if held else 0.16
  tween.tween_property(target, "scale", rest_scale * (0.95 if held else 1.0), duration)
  tween.tween_property(target, "modulate", rest_tint * (Color(0.84, 0.80, 0.76) if held else (Color(1.08, 1.06, 1.02) if hovered else Color.WHITE)), duration)
  target.set_meta("press_tween", tween)
 button.button_down.connect(func():
  if not button.disabled: animate.call(true, true))
 button.button_up.connect(func(): animate.call(false, button.is_hovered()))
 button.mouse_entered.connect(func():
  if not button.disabled: animate.call(button.is_pressed(), true))
 button.mouse_exited.connect(func(): animate.call(false, false))
 button.focus_exited.connect(func(): animate.call(false, false))

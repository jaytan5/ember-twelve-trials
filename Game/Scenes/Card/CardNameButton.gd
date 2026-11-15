extends Button
## Compact owned-card entry; native hover popup uses the full card view.
var host: Control
var card_id: String
var owned_drag_active = false

func begin_owned_drag() -> void:
 owned_drag_active = true
 modulate.a = 0.35
 host.settings.play_card_pickup()

func _notification(what: int) -> void:
 if what == NOTIFICATION_DRAG_END and owned_drag_active:
  owned_drag_active = false
  modulate.a = 1.0
  if is_instance_valid(host): host.settings.play_card_drop()

func animate_arrival() -> void:
 pivot_offset = size * 0.5
 scale = Vector2.ONE * 0.84
 modulate.a = 0.55
 var tween = create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
 tween.tween_property(self, "scale", Vector2.ONE, 0.22)
 tween.tween_property(self, "modulate:a", 1.0, 0.16)

func _make_custom_tooltip(_for_text: String) -> Object:
 if not is_instance_valid(host): return null
 var preview: Button = host.card_view(card_id, func(): pass)
 preview.name = "OwnedCardTooltip"
 preview.theme = host.theme
 preview.custom_minimum_size = Vector2(300, 450)
 preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
 preview.tooltip_text = ""
 return preview

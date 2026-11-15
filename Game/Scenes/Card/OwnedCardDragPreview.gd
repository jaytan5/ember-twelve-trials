extends Control
## Native drag preview follows the pointer; the lifted card tilts with hand motion.
var face: Control
var previous_pointer = Vector2.ZERO
var elapsed = 0.0

func setup(host: Control, id: String) -> void:
 name = "OwnedCardDragPreview"
 z_as_relative = false
 z_index = 200
 mouse_filter = Control.MOUSE_FILTER_IGNORE
 face = host.card_view(id, func(): pass)
 face.name = "LiftedCard"
 face.custom_minimum_size = Vector2(210, 300)
 face.size = face.custom_minimum_size
 face.mouse_filter = Control.MOUSE_FILTER_IGNORE
 face.tooltip_text = ""
 face.position = Vector2(-105, -220)
 face.pivot_offset = Vector2(105, 150)
 face.scale = Vector2.ONE * 0.65
 face.modulate.a = 0.65
 add_child(face)

func _ready() -> void:
 previous_pointer = get_viewport().get_mouse_position()
 var tween = create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
 tween.tween_property(face, "scale", Vector2.ONE, 0.18)
 tween.tween_property(face, "modulate:a", 1.0, 0.12)

func _process(delta: float) -> void:
 elapsed += delta
 var pointer = get_viewport().get_mouse_position()
 var tilt = clampf((pointer.x - previous_pointer.x) * 0.007, -0.16, 0.16)
 face.rotation = lerp_angle(face.rotation, tilt, 1.0 - exp(-delta * 12.0))
 face.position.y = -220.0 + sin(elapsed * 7.0) * 2.0
 previous_pointer = pointer

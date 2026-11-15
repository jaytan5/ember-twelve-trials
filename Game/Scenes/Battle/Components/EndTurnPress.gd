extends Button
## A separate depressed PNG is used while the pointer is held; release restores it.
@export var normal_texture: Texture2D
@export var pressed_texture: Texture2D
var artwork: TextureRect
var visually_pressed=false
var caption: Label
var caption_position: Vector2
func _ready():
 artwork=get_node("EndTurnArtwork")
 caption=get_node_or_null("EndTurnCaption")
 if caption: caption_position=caption.position
 set_pressed_visual(false)
 button_down.connect(func():set_pressed_visual(true))
 button_up.connect(func():set_pressed_visual(false))
 mouse_exited.connect(func():
  if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):set_pressed_visual(false))
func set_pressed_visual(value: bool):
 visually_pressed=value and not disabled
 if is_instance_valid(artwork): artwork.texture=pressed_texture if visually_pressed else normal_texture
 if is_instance_valid(caption): caption.position=caption_position+Vector2(0,4 if visually_pressed else 0)
func _notification(what: int):
 if what==NOTIFICATION_WM_WINDOW_FOCUS_OUT: set_pressed_visual(false)

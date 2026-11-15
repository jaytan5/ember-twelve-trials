extends Control
## The number plate plus the actual name glyphs form a single centered group.
const COPY = preload("res://Game/Scenes/MainMenu/Components/TalentText.gd")
const FONT = preload("res://Game/Assets/Fonts/天赋界面方圆体.tres")
const PLATE = preload("res://Game/Assets/UI/AdventureMap/定稿_v1/按钮_进入关卡_无字.png")
var text = ""
var number_plate: NinePatchRect
var number_copy: Control
var name_copy: Control

func configure(value: String, center: Vector2, pixels: int = 35, _light: bool = false) -> void:
 text = value
 mouse_filter = Control.MOUSE_FILTER_IGNORE
 if number_plate == null:
  number_plate = NinePatchRect.new()
  number_plate.name = "StageNumberPlate"
  number_plate.texture = PLATE
  number_plate.patch_margin_left = 180
  number_plate.patch_margin_right = 180
  number_plate.patch_margin_top = 180
  number_plate.patch_margin_bottom = 180
  number_plate.scale = Vector2.ONE*.14
  number_plate.size = Vector2(91,67)/.14
  number_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
  add_child(number_plate)
  number_copy = COPY.new()
  number_copy.name = "StageNumber"
  add_child(number_copy)
  name_copy = COPY.new()
  name_copy.name = "StageName"
  add_child(name_copy)
 var chapter = value.substr(3)
 var name_width = FONT.get_string_size(chapter,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x
 size = Vector2(91+13+name_width,67)
 position = center-size*.5
 number_copy.configure(value.substr(0,2),Vector2(45.5,33.5),43)
 name_copy.configure(chapter,Vector2(104+name_width*.5,33.5),pixels,false)

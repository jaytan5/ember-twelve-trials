extends TextureRect
const ART = "res://Game/Assets/UI/AdventureMap/定稿_v2/"
var current_chapter = 1
var reveal_progress = 1.0

func setup(chapter: int, progress: float) -> void:
 texture = load(ART+"background.png")
 size = Vector2(1671,941)
 expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 mouse_filter = Control.MOUSE_FILTER_IGNORE
 material = ShaderMaterial.new()
 material.shader = preload("res://Game/Scenes/Map/MapChapterTerrain.gdshader")
 material.set_shader_parameter("chapter_mask",load(ART+"chapter-masks-v4.png"))
 current_chapter = chapter
 set_reveal(progress)

func set_reveal(value: float) -> void:
 reveal_progress = clampf(value,0,1)
 var values = Vector3.ZERO
 if current_chapter >= 2: values.x = reveal_progress if current_chapter == 2 else 1.0
 if current_chapter >= 3: values.y = reveal_progress if current_chapter == 3 else 1.0
 if current_chapter >= 4: values.z = reveal_progress
 material.set_shader_parameter("chapter_reveal",values)

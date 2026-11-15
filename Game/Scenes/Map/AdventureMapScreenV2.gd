extends Control
## Approved book-map layers, native aspect ratios, and the existing adventure actions.
const ART = "res://Game/Assets/UI/AdventureMap/定稿_v2/"
const OLD_ART = "res://Game/Assets/UI/AdventureMap/定稿_v1/"
const COPY = preload("res://Game/Scenes/MainMenu/Components/TalentText.gd")
const ART_BUTTON = preload("res://Game/Scenes/Map/MapArtButton.gd")
const MARKER = preload("res://Game/Scenes/Map/MapStageMarker.gd")
const HEALTH = preload("res://Game/Scenes/Map/MapHealthUnit.gd")
const HEADING = preload("res://Game/Scenes/Map/MapStageHeading.gd")
const DESIGN_SIZE = Vector2(1671,941)
const POINTS = [Vector2(315,728),Vector2(456,742),Vector2(597,726),Vector2(341,432),Vector2(501,420),Vector2(656,423),Vector2(923,434),Vector2(1067,434),Vector2(1206,428),Vector2(865,722),Vector2(1005,740),Vector2(1168,723)]
const CHAPTERS = ["汤泉村落","街口集市","飞机展馆","汤山洞穴"]
var host: Control
var design: Control
var selected_stage = 1
var hero: TextureRect
var glow: TextureRect
var foot_shadow: TextureRect
var thumbnail: TextureRect
var title_copy: Control
var enter_copy: Control
var enter_button: TextureButton
var enter_clear: NinePatchRect
var health_unit: Control
var health_bar: TextureProgressBar
var health_copy: Control
var stage_buttons: Array[Button] = []
var actor_tween: Tween
var state_signature = ""

func setup(ui: Control) -> void:
 host = ui
 mouse_filter = Control.MOUSE_FILTER_IGNORE
 design = Control.new()
 design.name = "MapCanvas"
 design.size = DESIGN_SIZE
 design.mouse_filter = Control.MOUSE_FILTER_IGNORE
 add_child(design)
 image("MapBackground","background.png",Rect2(Vector2.ZERO,DESIGN_SIZE))
 glow = TextureRect.new()
 glow.name = "SelectedStageGlow"
 glow.texture = load(OLD_ART+"光圈_圆盘脚下.png")
 glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 glow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
 glow.size = glow.texture.get_size()*(142.0/glow.texture.get_width())
 design.add_child(glow)
 for i in range(12):
  var button = MARKER.new()
  button.name = "MapStage_%d" % (i+1)
  button.position = POINTS[i]-Vector2(70,97)
  button.tooltip_text = "%02d %s · %s" % [i+1,CHAPTERS[i/3],host.Data.STAGE_NAMES[i]]
  design.add_child(button)
  button.configure(i+1,i+1 <= int(host.game.s.wins))
  button.pressed.connect(func(): host.settings.play_click(); select_stage(i+1))
  stage_buttons.append(button)
 foot_shadow = _foot_shadow()
 design.add_child(foot_shadow)
 hero = image("MapHero","traveler.png",Rect2(0,0,168,132))
 image("StageDetailFrame","panel.png",Rect2(1267,372,401,558))
 var crop = Control.new()
 crop.name = "ThumbnailClip"
 crop.position = Vector2(1323,583)
 crop.size = Vector2(287,167)
 crop.clip_contents = true
 crop.mouse_filter = Control.MOUSE_FILTER_IGNORE
 design.add_child(crop)
 thumbnail = TextureRect.new()
 thumbnail.name = "ChapterThumbnail"
 thumbnail.size = crop.size
 thumbnail.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 thumbnail.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
 thumbnail.mouse_filter = Control.MOUSE_FILTER_IGNORE
 crop.add_child(thumbnail)
 title_copy = HEADING.new()
 title_copy.name = "StageDetailTitle"
 design.add_child(title_copy)
 enter_button = art_button("MapEnterButton","enter.png",Rect2(1309,770,309,118),func(): host.enter_map_stage(selected_stage))
 # The approved raster itself leans clockwise. Rotate the complete art uniformly.
 enter_button.rotation_degrees = -1.5
 enter_clear = NinePatchRect.new()
 enter_clear.name = "DynamicCaptionBackground"
 enter_clear.texture = load(OLD_ART+"按钮_进入关卡_无字.png")
 enter_clear.scale = Vector2.ONE*.2
 enter_clear.size = Vector2(309,118)/.2
 enter_clear.patch_margin_left = 180
 enter_clear.patch_margin_right = 180
 enter_clear.patch_margin_top = 180
 enter_clear.patch_margin_bottom = 180
 enter_clear.mouse_filter = Control.MOUSE_FILTER_IGNORE
 enter_clear.hide()
 enter_button.add_child(enter_clear)
 enter_copy = COPY.new()
 enter_copy.name = "MapEnterCaption"
 design.add_child(enter_copy)
 enter_button.linked_caption = enter_copy
 art_button("MapBack","back.png",Rect2(13,12,118,114),host.return_home)
 art_button("SettingsButton","settings.png",Rect2(1544,10,118,122),host.show_game_menu)
 health_unit = HEALTH.new()
 health_unit.name = "PortraitHealthUnit"
 health_unit.position = Vector2(139,0)
 design.add_child(health_unit)
 health_bar = health_unit.health_bar
 health_copy = health_unit.health_copy
 health_unit.portrait_button.pressed.connect(host.settings.play_click)
 health_unit.portrait_button.pressed.connect(_show_hero)
 selected_stage = clampi(int(host.game.s.stage),1,12)
 refresh_state()
 select_stage(selected_stage,false)
 resized.connect(update_layout)
 update_layout()

func image(node_name: String, filename: String, rect: Rect2) -> TextureRect:
 var result = TextureRect.new()
 result.name = node_name
 result.texture = load(ART+filename)
 result.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 result.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 result.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 result.mouse_filter = Control.MOUSE_FILTER_IGNORE
 result.position = rect.position
 result.size = rect.size
 design.add_child(result)
 return result

func art_button(node_name: String, filename: String, rect: Rect2, action: Callable) -> TextureButton:
 var result = TextureButton.new()
 result.set_script(ART_BUTTON)
 result.name = node_name
 result.texture_normal = load(ART+filename)
 result.position = rect.position
 result.size = rect.size
 result.pressed.connect(host.settings.play_click)
 result.pressed.connect(action)
 design.add_child(result)
 return result

func _foot_shadow() -> TextureRect:
 var gradient = Gradient.new()
 gradient.set_color(0,Color(.14,.065,.015,.5))
 gradient.set_color(1,Color(.14,.065,.015,0))
 var texture_value = GradientTexture2D.new()
 texture_value.width = 80
 texture_value.height = 16
 texture_value.gradient = gradient
 texture_value.fill = GradientTexture2D.FILL_RADIAL
 texture_value.fill_from = Vector2(.5,.5)
 texture_value.fill_to = Vector2(1,.5)
 var result = TextureRect.new()
 result.name = "HeroGroundShadow"
 result.texture = texture_value
 result.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 result.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 result.size = Vector2(80,16)
 result.mouse_filter = Control.MOUSE_FILTER_IGNORE
 return result

func select_stage(stage: int, animated: bool = true) -> void:
 if stage < 1 or stage > 12: return
 selected_stage = stage
 var chapter = (stage-1)/3
 thumbnail.texture = load(ART+"thumbnail-%d.png" % (chapter+1))
 thumbnail.visible = chapter != 1
 title_copy.configure("%02d %s" % [stage,CHAPTERS[chapter]],Vector2(1467.5,516),35)
 var point: Vector2 = POINTS[stage-1]
 var hero_target = point-Vector2(78,141+(20 if stage%3 == 0 else 0))
 var shadow_target = hero_target+Vector2(44,122)
 if is_instance_valid(actor_tween): actor_tween.kill()
 if animated and is_inside_tree():
  actor_tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
  actor_tween.tween_property(hero,"position",hero_target,.35)
  actor_tween.tween_property(foot_shadow,"position",shadow_target,.35)
 else:
  hero.position = hero_target
  foot_shadow.position = shadow_target
 glow.position = point-glow.size*.5+Vector2(0,8)
 for i in range(stage_buttons.size()): stage_buttons[i].set_meta("selected",i+1 == stage)
 _update_entry()

func _update_entry() -> void:
 var current = selected_stage == int(host.game.s.stage)
 var completed = selected_stage <= int(host.game.s.wins)
 enter_button.disabled = not current
 var action = "进入关卡"
 if not current: action = "已通关" if completed else "尚未解锁"
 else:
  match str(host.game.s.phase):
   "battle": action = "进入关卡" if int(host.game.s.turn) == 1 and int(host.game.s.played) == 0 else "继续战斗"
   "reward", "relic": action = "领取战利品"
   "camp": action = "继续补给"
   _: action = "查看结果"
 enter_copy.configure(action,Vector2(1463.5,829),43 if action.length() <= 4 else 37)
 enter_copy.visible = action != "进入关卡"
 enter_clear.visible = enter_copy.visible
 # Alternate phase labels use a whole nine-sliced background, never a pasted strip.
 enter_button.self_modulate = Color(1,1,1,0) if enter_copy.visible else Color.WHITE
 enter_button.rotation_degrees = 0 if enter_copy.visible else -1.5
 enter_button.update_feedback()

func refresh_state() -> void:
 health_unit.set_health(int(host.game.s.hp),int(host.game.s.max_hp))
 for i in range(stage_buttons.size()): stage_buttons[i].configure(i+1,i+1 <= int(host.game.s.wins))
 _update_entry()
 state_signature = _signature()

func _signature() -> String:
 var s = host.game.s
 return "%d:%d:%d:%d:%s:%d:%d" % [s.hp,s.max_hp,s.wins,s.stage,s.phase,s.turn,s.played]

func _process(_delta: float) -> void:
 if is_instance_valid(host) and is_instance_valid(health_unit) and _signature() != state_signature: refresh_state()

func _show_hero() -> void:
 var body = host.ADVENTURE_UI.begin(host,"冒险者状态",Vector2(680,430))
 var paper = host.ADVENTURE_UI.paper(host,22)
 body.add_child(paper)
 var details = host.column(14)
 paper.add_child(details)
 details.add_child(host.ADVENTURE_UI.heading(host,host.Data.ROUTES[host.game.s.route].name,28))
 details.add_child(host.ADVENTURE_UI.note(host,"生命 %d / %d\n金币 %d\n当前关卡 %02d · %s\n%s难度" % [host.game.s.hp,host.game.s.max_hp,host.game.s.gold,host.game.s.stage,CHAPTERS[(int(host.game.s.stage)-1)/3],host.game.difficulty_info().name],20))
 body.add_child(host.ADVENTURE_UI.button(host,"返回地图",host.close_modal,false,Vector2(224,60)))

func update_layout() -> void:
 if not is_instance_valid(design): return
 var factor = minf(size.x/DESIGN_SIZE.x,size.y/DESIGN_SIZE.y)
 design.scale = Vector2.ONE*factor
 design.position = (size-DESIGN_SIZE*factor)*.5

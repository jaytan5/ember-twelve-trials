extends "res://Game/Scenes/Map/AdventureMapScreenV2.gd"
const TERRAIN = preload("res://Game/Scenes/Map/MapChapterTerrain.gd")
const HALO = preload("res://Game/Scenes/Map/MapSelectionHalo.gd")
var terrain: TextureRect
var current_chapter = 1
var transitioning = false
var chapter_reveal_progress = 1.0
var intro_tween: Tween
var motion_progress = 1.0
var motion_active = false
var motion_jump = false
var travel_points: Array[Vector2] = []
var travel_length = 0.0
var entry_from_stage = 1
var entry_phase = "ready"

func setup(ui: Control) -> void:
 host = ui
 mouse_filter = Control.MOUSE_FILTER_IGNORE
 current_chapter = (int(host.game.s.stage)-1)/3+1
 var seen = int(host.game.presentation.get("map_seen_chapter",current_chapter))
 transitioning = seen < current_chapter
 entry_from_stage = int(host.game.presentation.get("map_last_stage",host.game.s.stage))
 design = Control.new()
 design.name = "MapCanvas"
 design.size = DESIGN_SIZE
 design.mouse_filter = Control.MOUSE_FILTER_IGNORE
 add_child(design)
 terrain = TERRAIN.new()
 terrain.name = "MapBackground"
 design.add_child(terrain)
 terrain.setup(current_chapter,0.0 if transitioning else 1.0)
 chapter_reveal_progress = terrain.reveal_progress
 glow = HALO.new()
 glow.name = "SelectedStageGlow"
 design.add_child(glow)
 for i in range(12):
  var button = MARKER.new()
  button.name = "MapStage_%d" % (i+1)
  button.position = POINTS[i]-Vector2(70,97)
  button.tooltip_text = "%02d · %s" % [i+1,host.Data.STAGE_NAMES[i]]
  design.add_child(button)
  button.configure(i+1,i+1 <= int(host.game.s.wins))
  button.pressed.connect(func(): host.settings.play_click(); select_stage(i+1))
  stage_buttons.append(button)
 foot_shadow = _foot_shadow()
 design.add_child(foot_shadow)
 hero = image("MapHero","traveler.png",Rect2(0,0,168,132))
 hero.pivot_offset = Vector2(84,128)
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
 # Keep the approved lettering and silhouette for every stage, including disabled ones.
 enter_clear = NinePatchRect.new()
 enter_clear.name = "SharedEntryButtonSkin"
 enter_clear.texture = load(OLD_ART+"按钮_进入关卡_无字.png")
 enter_clear.scale = Vector2.ONE*.2
 enter_clear.size = Vector2(309,118)/.2
 enter_clear.patch_margin_left = 180
 enter_clear.patch_margin_right = 180
 enter_clear.patch_margin_top = 180
 enter_clear.patch_margin_bottom = 180
 enter_clear.mouse_filter = Control.MOUSE_FILTER_IGNORE
 enter_clear.use_parent_material = true
 enter_button.add_child(enter_clear)
 enter_clear.hide()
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
 selected_stage = clampi(int(host.game.s.stage),1,12)
 refresh_state()
 _select_visual(selected_stage,false)
 if entry_from_stage != selected_stage:
  hero.position = _hero_position(entry_from_stage)
  foot_shadow.position = hero.position+Vector2(44,122)
 glow.visible = not transitioning
 resized.connect(update_layout)
 update_layout()
 call_deferred("_play_entry")

func _hero_position(stage: int) -> Vector2:
 return POINTS[clampi(stage,1,12)-1]-Vector2(78,141+(20 if stage%3 == 0 else 0))

func chapter_of(stage: int) -> int:
 return (stage-1)/3+1

func select_stage(stage: int, animated: bool = true) -> void:
 if transitioning or stage < 1 or stage > 12 or chapter_of(stage) != current_chapter: return
 _select_visual(stage,animated)

func _select_visual(stage: int, animated: bool) -> void:
 var previous = selected_stage
 selected_stage = stage
 var chapter = chapter_of(stage)-1
 thumbnail.texture = load(ART+"thumbnail-%d.png" % (chapter+1))
 thumbnail.visible = chapter != 1
 title_copy.configure("%02d %s" % [stage,host.Data.STAGE_NAMES[stage-1]],Vector2(1467.5,516),35)
 if animated: _start_motion(stage,false,previous)
 else:
  hero.position = _hero_position(stage)
  foot_shadow.position = hero.position+Vector2(44,122)
 glow.position = POINTS[stage-1]-glow.size*.5+Vector2(0,8)
 for i in range(stage_buttons.size()): stage_buttons[i].set_meta("selected",i+1 == stage)
 _update_entry()

func _start_motion(stage: int, jump: bool = false, from_stage: int = -1) -> void:
 if is_instance_valid(actor_tween): actor_tween.kill()
 motion_jump = jump
 motion_active = true
 motion_progress = 0.0
 travel_points = [hero.position]
 if not jump and from_stage >= 1 and abs(stage-from_stage) > 1:
  var direction = 1 if stage > from_stage else -1
  for middle in range(from_stage+direction,stage,direction): travel_points.append(_hero_position(middle))
 travel_points.append(_hero_position(stage))
 travel_length = 0
 for i in range(1,travel_points.size()): travel_length += travel_points[i-1].distance_to(travel_points[i])
 var duration = 1.0 if jump else minf(1.1,.3*(travel_points.size()-1)+.3)
 actor_tween = create_tween()
 actor_tween.tween_method(_travel,0.0,1.0,duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
 actor_tween.tween_callback(_finish_motion)

func _travel(value: float) -> void:
 motion_progress = value
 var remaining = travel_length*value
 var base = travel_points[-1]
 for i in range(1,travel_points.size()):
  var segment = travel_points[i-1].distance_to(travel_points[i])
  if remaining <= segment:
   base = travel_points[i-1].lerp(travel_points[i],remaining/maxf(1,segment))
   break
  remaining -= segment
 var lift = sin(PI*value) if motion_jump else absf(sin(PI*value*3*(travel_points.size()-1)))
 hero.position = base-Vector2(0,lift*(88 if motion_jump else 9))
 hero.rotation = sin(TAU*value*(1 if motion_jump else 3))*deg_to_rad(5 if motion_jump else 2.5)
 foot_shadow.position = base+Vector2(44,122)
 foot_shadow.scale = Vector2.ONE*(1.0-lift*(.35 if motion_jump else .1))
 foot_shadow.modulate.a = 1.0-lift*.32

func _finish_motion() -> void:
 hero.position = travel_points[-1]
 hero.rotation = 0
 foot_shadow.position = hero.position+Vector2(44,122)
 foot_shadow.scale = Vector2.ONE
 foot_shadow.modulate.a = 1
 motion_active = false
 motion_progress = 1

func _play_entry() -> void:
 if transitioning:
  entry_phase = "arriving"
  # This node-bound sequence starts after the map has appeared, never on unlock in battle.
  intro_tween = create_tween()
  intro_tween.tween_interval(.45)
  intro_tween.tween_callback(func(): entry_phase = "revealing")
  intro_tween.tween_method(_set_reveal,0.0,1.0,1.85)
  intro_tween.tween_callback(_jump_after_reveal)
 elif entry_from_stage != selected_stage:
  _start_motion(selected_stage,false,entry_from_stage if chapter_of(entry_from_stage) == current_chapter else -1)
  actor_tween.tween_callback(_finish_entry)
 else: _finish_entry()

func _jump_after_reveal() -> void:
 _set_reveal(1.0)
 entry_phase = "traveling"
 glow.show()
 _start_motion(selected_stage,true)
 actor_tween.tween_callback(_finish_entry)

func _set_reveal(value: float) -> void:
 chapter_reveal_progress = value
 terrain.set_reveal(value)
 _apply_access()

func _finish_entry() -> void:
 entry_phase = "ready"
 transitioning = false
 chapter_reveal_progress = 1
 terrain.set_reveal(1)
 glow.show()
 _apply_access()
 _update_entry()
 var changed = int(host.game.presentation.get("map_seen_chapter",0)) != current_chapter or int(host.game.presentation.get("map_last_stage",0)) != int(host.game.s.stage)
 host.game.presentation.map_seen_chapter = current_chapter
 host.game.presentation.map_last_stage = int(host.game.s.stage)
 if changed: host.persist()

func _apply_access() -> void:
 for i in range(stage_buttons.size()):
  var chapter = chapter_of(i+1)
  var gray = 1.0 if chapter > current_chapter else 0.0
  if chapter == current_chapter and transitioning:
   var first: Vector2 = POINTS[(current_chapter-1)*3]
   var edge = (POINTS[i].distance_to(first)+80)/930.0
   gray = 1.0-smoothstep(edge-.055,edge+.055,chapter_reveal_progress)
  stage_buttons[i].set_access(chapter == current_chapter and not transitioning,gray)

func _update_entry() -> void:
 var current = selected_stage == int(host.game.s.stage) and not transitioning
 enter_button.disabled = not current
 enter_copy.configure("进入关卡",Vector2(1463.5,829),43)
 enter_copy.hide()
 enter_clear.hide()
 enter_button.tooltip_text = "进入关卡" if current else ("地图恢复彩色后可进入" if transitioning else "此关卡当前不可进入")
 enter_button.rotation_degrees = -1.5
 enter_button.self_modulate = Color.WHITE
 enter_button.set_caption_origin()
 enter_button.update_feedback()

func refresh_state() -> void:
 health_unit.set_health(int(host.game.s.hp),int(host.game.s.max_hp))
 for i in range(stage_buttons.size()): stage_buttons[i].configure(i+1,i+1 <= int(host.game.s.wins))
 _apply_access()
 _update_entry()
 state_signature = _signature()

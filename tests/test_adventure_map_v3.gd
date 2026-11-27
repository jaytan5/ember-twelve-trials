extends SceneTree
const MAIN = preload("res://main.tscn")
const RUN = preload("res://Game/Scripts/Combat/CombatState.gd")
var ui
var checks = 0
var errors = 0

func _initialize() -> void:
 call_deferred("run")

func expect(ok: bool, title: String) -> void:
 checks += 1
 if not ok:
  errors += 1
  printerr("FAIL: ",title)

func settle() -> void:
 for _i in range(6): await process_frame

func click(control: Control, wait: float = .08) -> void:
 var p = control.get_global_rect().get_center()
 var motion = InputEventMouseMotion.new()
 motion.position = p
 root.push_input(motion,true)
 for pressed in [true,false]:
  var event = InputEventMouseButton.new()
  event.position = p
  event.button_index = MOUSE_BUTTON_LEFT
  event.pressed = pressed
  root.push_input(event,true)
 await create_timer(wait).timeout
 await settle()

func map_screen():
 return ui.find_child("AdventureMapScreen",true,false)

func open_map() -> void:
 ui.screen = "map"
 ui.render()
 await settle()

func capture(tag: String) -> void:
 await settle()
 if DisplayServer.get_name() != "headless":
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("res://test-results/map-v4-"+tag+".png")

func run() -> void:
 root.size = Vector2i(1600,900)
 ui = MAIN.instantiate()
 root.add_child(ui)
 ui.game.new_run("bastion",183)
 ui.game.s.hp = 37
 await open_map()
 var screen = map_screen()
 expect(screen.current_chapter == 1 and not screen.transitioning,"new run starts in chapter one without a fake unlock")
 expect(screen.title_copy.text == "01 竹林庭院","detail uses the individual stage name")
 expect(screen.terrain.material.get_shader_parameter("chapter_reveal") == Vector3.ZERO,"chapters two through four start entirely gray")
 expect(screen.glow.visible and screen.glow.get_script().resource_path.ends_with("MapSelectionHalo.gd"),"selected badge has a visible pulsing floor halo")
 for i in range(12):
  expect(screen.stage_buttons[i].disabled == (i >= 3),"only current chapter accepts input %02d" % (i+1))
  expect(is_equal_approx(screen.stage_buttons[i].gray_amount,1.0 if i >= 3 else 0.0),"future badge is grayscale %02d" % (i+1))
 var state = ui.game.s.duplicate(true)
 var rng_before = ui.game.rng.state
 await click(screen.stage_buttons[3])
 screen.select_stage(7)
 expect(screen.selected_stage == 1 and not screen.motion_active,"locked chapter rejects mouse and direct selection")
 await click(screen.stage_buttons[1],.12)
 expect(screen.selected_stage == 2 and screen.motion_active and screen.motion_progress > 0 and screen.motion_progress < 1,"current-chapter selection visibly animates")
 expect(absf(screen.hero.rotation) > .001 or screen.hero.position.y < screen.foot_shadow.position.y-120,"token has hopping or stepping motion rather than only linear translation")
 expect(screen.enter_button.disabled and screen.enter_copy.text == "进入关卡","future stage keeps original entry art while remaining non-enterable")
 var locked_skin = screen.enter_button.texture_normal
 await capture("walking")
 await create_timer(.7).timeout
 expect(screen.hero.position.is_equal_approx(screen._hero_position(2)) and not screen.motion_active,"token lands exactly on selected marker")
 expect(screen.title_copy.text == "02 砖墙窄巷","second-stage title is not the chapter title")
 await click(screen.enter_button)
 expect(ui.screen == "map" and ui.game.s == state and ui.game.rng.state == rng_before,"browsing cannot skip combat or mutate RNG")
 await click(screen.stage_buttons[0],.7)
 expect(screen.enter_button.texture_normal == locked_skin and screen.enter_copy.text == "进入关卡" and not screen.enter_clear.visible and not screen.enter_copy.visible and screen.enter_button.self_modulate == Color.WHITE,"locked and available states use the original raster including its lettering")
 expect(is_equal_approx(screen.enter_button.rotation_degrees,-1.5) and screen.enter_copy.scale == Vector2.ONE,"original entry art is straightened uniformly without stretched lettering")
 expect(screen.title_copy.get_rect().get_center().is_equal_approx(Vector2(1467.5,516)),"number and individual name remain centered as a group")
 for id in ["MapEnterButton","MapBack","SettingsButton"]:
  var button = screen.design.get_node(id)
  expect(button.has_node("ActionDropShadow"),"consistent alpha shadow exists on "+id)
  var rect = button.get_global_rect()
  button.update_feedback(true)
  await create_timer(.11).timeout
  expect(button.press_depth > .9 and button.scale == Vector2.ONE and button.get_global_rect() == rect,"press animates internal depth while preserving art proportions: "+id)
  button.update_feedback(false)
  await create_timer(.19).timeout
  expect(button.press_depth < .02,"release springs back: "+id)
 var hud = screen.health_unit
 expect(hud.frame is NinePatchRect and hud.portrait.texture != hud.frame.texture,"portrait is separate while the two outer frames remain one skin")
 var skin = hud.frame.texture
 var old_portrait = hud.portrait.texture
 var other_portrait = load("res://Game/Assets/UI/AdventureMap/定稿_v2/traveler.png")
 hud.set_portrait(other_portrait)
 expect(hud.portrait.texture == other_portrait and hud.portrait_overflow.texture == other_portrait and hud.frame.texture == skin,"replacing the avatar leaves the frame untouched")
 hud.set_portrait(old_portrait)
 ui.game.s.hp = 0
 await settle()
 expect(screen.health_bar.value == 0 and screen.health_copy.text.begins_with("0/"),"empty blood uses real state")
 ui.game.s.hp = ui.game.s.max_hp
 await settle()
 expect(screen.health_bar.value == screen.health_bar.max_value and screen.health_bar.position == Vector2(100,48) and screen.health_bar.size == Vector2(241,45),"full blood extends underneath the round portrait frame and fits the original opening")
 await capture("chapter1-full-health")
 var e = InputEventMouseButton.new()
 e.position = hud.get_global_rect().position+Vector2(65,65)*screen.design.scale
 e.button_index = MOUSE_BUTTON_LEFT
 e.pressed = true
 root.push_input(e,true)
 e = e.duplicate()
 e.pressed = false
 root.push_input(e,true)
 await settle()
 expect(not is_instance_valid(ui.modal),"clicking the portrait frame does not open a window")
 ui.game.s.hp = 37
 await settle()
 await click(screen.design.get_node("SettingsButton"))
 expect(is_instance_valid(ui.modal),"settings still opens the original menu")
 ui.close_modal()
 await click(screen.enter_button)
 expect(ui.screen == "run","available stage still opens actual battle")
 for phase in ["reward","relic","camp","victory","defeat"]:
  ui.game.s.phase = phase
  await open_map()
  screen = map_screen()
  state = ui.game.s.duplicate(true)
  expect(not screen.enter_button.disabled and screen.enter_button.texture_normal == locked_skin and not screen.enter_copy.visible,"all phases use the original enter button: "+phase)
  await click(screen.enter_button)
  expect(ui.screen == "run" and ui.game.s == state,"phase resumes unchanged: "+phase)
 ui.game.s.phase = "battle"
 # Exercise each real chapter boundary and its once-only persisted ink reveal.
 for chapter in range(2,5):
  var first = (chapter-1)*3+1
  ui.game.s.stage = first
  ui.game.s.wins = first-1
  ui.game.presentation = {"map_seen_chapter":chapter-1,"map_last_stage":first-1}
  await open_map()
  screen = map_screen()
  expect(screen.transitioning and screen.chapter_reveal_progress < .05,"new chapter begins gray %d" % chapter)
  expect(screen.hero.position.is_equal_approx(screen._hero_position(first-1)),"token begins on the previous chapter's last stage")
  expect(screen.enter_button.disabled,"entry waits for the chapter intro")
  await capture("chapter%d-before" % chapter)
  await create_timer(.82).timeout
  expect(screen.transitioning and screen.chapter_reveal_progress > .15 and screen.chapter_reveal_progress < .9,"color spreads gradually rather than switching instantly")
  expect(not screen.motion_active and screen.hero.position.is_equal_approx(screen._hero_position(first-1)),"traveler waits until the entire chapter has recovered its color")
  await capture("chapter%d-ink" % chapter)
  # Leave room for both fast headless frames and rendered screenshot overhead.
  await create_timer(1.6).timeout
  expect(screen.chapter_reveal_progress == 1 and screen.motion_active and screen.motion_jump,"only after full color restoration does the traveler jump")
  await capture("chapter%d-jump" % chapter)
  await create_timer(1.15).timeout
  expect(not screen.transitioning and screen.chapter_reveal_progress == 1,"chapter reveal finishes")
  expect(screen.hero.position.is_equal_approx(screen._hero_position(first)),"token lands on the new chapter's first stage")
  expect(screen.title_copy.text == "%02d %s" % [first,ui.Data.STAGE_NAMES[first-1]],"chapter entrance uses its actual level title")
  expect(ui.game.presentation.map_seen_chapter == chapter and ui.game.presentation.map_last_stage == first,"completed intro is journaled")
  for i in range(12): expect(screen.stage_buttons[i].disabled == (screen.chapter_of(i+1) != chapter),"only the current chapter remains selectable after reveal")
  var selected = screen.selected_stage
  await click(screen.stage_buttons[0])
  expect(screen.selected_stage == selected,"past chapter cannot move the traveler backwards")
  await capture("chapter%d-color" % chapter)
  var restored = RUN.new()
  var save_path = "user://map-chapter-%d.json" % chapter
  expect(ui.game.save_run(save_path) == OK and restored.load_run(save_path),"chapter journal saves and reloads")
  expect(restored.s == ui.game.s and restored.presentation == ui.game.presentation and restored.rng.state == ui.game.rng.state,"UI journal does not change battle state or RNG")
  restored = null
  await open_map()
  screen = map_screen()
  expect(not screen.transitioning,"reopening an already-seen chapter does not replay unlock")
  if chapter == 4:
   for stage in range(10,13):
    await click(screen.stage_buttons[stage-1],.7)
    expect(screen.title_copy.text == "%02d %s" % [stage,ui.Data.STAGE_NAMES[stage-1]],"last chapter shows individual stage names")
 # Stage-to-stage entry within a chapter walks from the last actual progress point.
 ui.game.s.stage = 11
 ui.game.s.wins = 10
 ui.game.presentation = {"map_seen_chapter":4,"map_last_stage":10}
 await open_map()
 screen = map_screen()
 await create_timer(.17).timeout
 expect(screen.motion_active and not screen.motion_jump,"normal next-stage entry uses stepping motion")
 await create_timer(.65).timeout
 expect(screen.hero.position.is_equal_approx(screen._hero_position(11)),"normal entry lands on the actual next stage")
 for dimensions in [Vector2i(1280,720),Vector2i(1024,768)]:
  root.size = dimensions
  await settle()
  expect(is_equal_approx(screen.design.scale.x,screen.design.scale.y),"viewport remains uniformly scaled")
  await click(screen.stage_buttons[11],.7)
  expect(screen.selected_stage == 12 and screen.enter_button.disabled,"scaled input keeps stage gating")
  await capture("scaled-%dx%d" % [dimensions.x,dimensions.y])
 root.size = Vector2i(1600,900)
 await settle()
 state = ui.game.s.duplicate(true)
 await click(screen.design.get_node("MapBack"))
 expect(ui.screen == "home" and ui.game.s == state,"return saves without changing battle state")
 # An interrupted unlock is retried, while a legacy save starts already revealed.
 ui.game.s.stage = 4
 ui.game.s.wins = 3
 ui.game.presentation = {"map_seen_chapter":1,"map_last_stage":3}
 await open_map()
 await create_timer(.24).timeout
 ui.return_home()
 await settle()
 expect(ui.game.presentation.map_seen_chapter == 1 and ui.game.presentation.map_last_stage == 3,"leaving midway does not prematurely consume the unlock effect")
 var legacy = ui.game.s.duplicate(true)
 legacy.rng_state = str(ui.game.rng.state)
 var file = FileAccess.open("user://map-v3-legacy.json",FileAccess.WRITE)
 file.store_string(JSON.stringify(legacy))
 file.close()
 var loaded_legacy = RUN.new()
 expect(loaded_legacy.load_run("user://map-v3-legacy.json") and loaded_legacy.presentation.map_seen_chapter == 2,"legacy saves initialize cosmetic chapter history without relocking progress")
 loaded_legacy = null
 ui.game.new_run("bastion",184)
 expect(ui.game.presentation.map_seen_chapter == 1 and ui.game.presentation.map_last_stage == 1,"new adventures reset cosmetic chapter history")
 print("ADVENTURE MAP V4: %d checks, %d errors" % [checks,errors])
 other_portrait = null
 old_portrait = null
 skin = null
 locked_skin = null
 ui.settings.menu_music_player.stop()
 ui.home_view_component.video.stop()
 await create_timer(0.2).timeout
 ui.queue_free()
 await settle()
 quit(1 if errors else 0)

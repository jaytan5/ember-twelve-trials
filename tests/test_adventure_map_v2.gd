extends SceneTree
const MAIN = preload("res://main.tscn")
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
 for _frame in range(6): await process_frame

func click(control: Control) -> void:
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
 await create_timer(.38).timeout
 await settle()

func capture(filename: String) -> void:
 await settle()
 if DisplayServer.get_name() != "headless":
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("res://test-results/map-v2-"+filename+".png")

func map_screen():
 return ui.find_child("AdventureMapScreen",true,false)

func open_map() -> void:
 ui.screen = "map"
 ui.render()
 await settle()

func hero_target(screen, stage: int) -> Vector2:
 return screen.POINTS[stage-1]-Vector2(78,141+(20 if stage%3 == 0 else 0))

func run() -> void:
 root.size = Vector2i(1600,900)
 ui = MAIN.instantiate()
 root.add_child(ui)
 ui.game.new_run("bastion",183)
 ui.game.s.hp = 37
 await open_map()
 var screen = map_screen()
 expect(ui.layout == null and screen != null,"map remains independent of shell header/footer")
 expect(screen.design.get_node("MapBackground").texture.resource_path.ends_with("定稿_v2/background.png"),"approved clean book background is used")
 expect(screen.health_copy.text == "37/%d" % ui.game.s.max_hp,"HUD uses real health")
 expect(screen.health_bar.value == 37 and screen.health_bar.max_value == ui.game.s.max_hp,"health fill reflects actual ratio")
 expect(screen.health_unit.frame is NinePatchRect,"combined original portrait and health skin uses protected corners")
 expect(screen.health_unit.frame.texture.get_size() == Vector2(366,140),"original compound skin retains native size")
 expect(screen.hero.texture.resource_path.ends_with("定稿_v2/traveler.png"),"original cartoon token is installed")
 expect(is_equal_approx(screen.hero.size.x/screen.hero.size.y,168.0/132.0),"token preserves source aspect")
 expect(screen.title_copy.get_rect().get_center().is_equal_approx(Vector2(1467.5,516)),"number and chapter name form one centered header group")
 expect(is_equal_approx(screen.enter_button.rotation_degrees,-1.5),"original leaning entry art is straightened")
 expect(screen.enter_button.size == screen.enter_button.texture_normal.get_size(),"entry text and corners preserve native dimensions")
 expect(not screen.enter_button.texture_click_mask.get_bitv(Vector2i.ZERO),"transparent entry corners do not accept clicks")
 for button_name in ["MapBack","SettingsButton"]:
  var art = screen.design.get_node(button_name)
  expect(art.stretch_mode == TextureButton.STRETCH_KEEP_ASPECT_CENTERED,"button keeps aspect: "+button_name)
  expect(art.size == art.texture_normal.get_size(),"native button geometry: "+button_name)
 ui.game.s.hp = 12
 await settle()
 expect(screen.health_bar.value == 12 and screen.health_copy.text.begins_with("12/"),"HP updates live without rebuilding or separating the frame")
 ui.game.s.hp = 37
 await settle()
 await capture("01-current")
 var state = ui.game.s.duplicate(true)
 var rng_before = ui.game.rng.state
 for stage in range(1,13):
  await click(screen.stage_buttons[stage-1])
  expect(screen.selected_stage == stage,"real input selects %02d" % stage)
  expect(screen.hero.position.is_equal_approx(hero_target(screen,stage)),"token previews selected stage %02d" % stage)
  expect(screen.enter_button.disabled == (stage != 1),"entry still follows real progress %02d" % stage)
  expect(ui.game.s == state and ui.game.rng.state == rng_before,"browsing does not mutate progress or RNG")
  var marker = screen.stage_buttons[stage-1]
  var ratios = marker.art_rect.size/marker.badge.get_size()
  expect(is_equal_approx(ratios.x,ratios.y),"native-perspective badge is scaled uniformly %02d" % stage)
  expect(marker.number_copy.position+marker.number_copy.size*.5 == Vector2(70,97),"number is centered on the art face %02d" % stage)
  if stage in [4,7,12]: await capture("%02d-preview" % stage)
 await click(screen.enter_button)
 expect(ui.screen == "map","locked stage cannot enter")
 await click(screen.stage_buttons[0])
 var original_rect = screen.enter_button.get_global_rect()
 screen.enter_button.update_feedback(true)
 expect(screen.enter_button.get_global_rect() == original_rect and screen.enter_button.scale == Vector2.ONE,"press feedback keeps outline and glyph proportions fixed")
 screen.enter_button.update_feedback()
 await click(screen.design.get_node("SettingsButton"))
 expect(is_instance_valid(ui.modal),"existing settings menu opens")
 await click(screen.stage_buttons[8])
 expect(screen.selected_stage == 1,"modal prevents background map selection")
 ui.close_modal()
 await click(screen.health_unit.portrait_button)
 expect(is_instance_valid(ui.modal),"integrated cartoon portrait opens real player status")
 ui.close_modal()
 await click(screen.enter_button)
 expect(ui.screen == "run" and ui.game.s == state and ui.game.rng.state == rng_before,"entry resumes actual battle unchanged")
 for phase in ["reward","relic","camp","victory","defeat"]:
  ui.game.s.phase = phase
  await open_map()
  screen = map_screen()
  state = ui.game.s.duplicate(true)
  expect(not screen.enter_button.disabled,"current stage is enterable in "+phase)
  expect(screen.enter_clear is NinePatchRect and screen.enter_copy.visible,"alternate action uses a protected background and real text")
  await click(screen.enter_button)
  expect(ui.screen == "run" and ui.game.s == state,"entry restores existing phase without resetting "+phase)
 ui.game.s.phase = "battle"
 ui.game.s.stage = 4
 ui.game.s.wins = 3
 await open_map()
 screen = map_screen()
 expect(screen.stage_buttons[0].state_key == "complete","completed ordinary badge is blue with check")
 expect(screen.stage_buttons[2].state_key == "bossComplete","completed Boss is blue with crown and check")
 expect(screen.stage_buttons[3].state_key == "ordinary","ordinary uncleared stage is brown")
 expect(screen.stage_buttons[5].state_key == "boss","uncleared Boss is red with crown")
 await capture("04-current")
 for dimensions in [Vector2i(1280,720),Vector2i(1024,768)]:
  root.size = dimensions
  await open_map()
  screen = map_screen()
  expect(is_equal_approx(screen.design.scale.x,screen.design.scale.y),"uniform viewport scaling "+str(dimensions))
  expect(screen.title_copy.text == "04 街口集市","chapter text follows selected stage")
  await click(screen.stage_buttons[5])
  expect(screen.selected_stage == 6 and screen.enter_button.disabled,"scaled selection cannot bypass locked progress")
  expect(screen.title_copy.get_rect().get_center().is_equal_approx(Vector2(1467.5,516)),"scaled header stays centered as one group")
  await capture("scaled-%dx%d" % [dimensions.x,dimensions.y])
 root.size = Vector2i(1600,900)
 await open_map()
 state = ui.game.s.duplicate(true)
 await click(map_screen().design.get_node("MapBack"))
 expect(ui.screen == "home" and ui.game.s == state,"return saves and opens home without resetting adventure")
 print("ADVENTURE MAP V2: %d checks, %d errors" % [checks,errors])
 ui.queue_free()
 await settle()
 quit(1 if errors else 0)

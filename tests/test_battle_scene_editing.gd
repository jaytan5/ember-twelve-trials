extends SceneTree
## Verify saved editor changes survive instantiation and live combat data binding.
const Main = preload("res://main.tscn")
const Layout = preload("res://Game/Scenes/Battle/BattleScreen.tscn")
var failures = 0
var checks = 0

func _initialize(): call_deferred("run")

func check(ok: bool, message: String):
 checks += 1
 if not ok:
  failures += 1
  printerr("FAIL: ", message)

func run():
 root.size = Vector2i(1600, 900)
 var edited = Layout.instantiate()
 var canvas = edited.get_node("BattleCanvas")
 canvas.get_node("HeroPortrait").position += Vector2(24, -8)
 canvas.get_node("HeroPanel/HeroHealth").position += Vector2(4, 3)
 canvas.get_node("HeroPanel/HeroHealth/HealthCaption").add_theme_font_size_override("font_size", 25)
 canvas.get_node("HeroPanel/HeroEnergy/EnergyCaption").add_theme_color_override("font_color", Color("f5dc8b"))
 canvas.get_node("BattleActions/EndTurn").position += Vector2(-7, -9)
 canvas.get_node("EnemyFormation2/EnemyPanel1").position += Vector2(-30, -15)
 canvas.get_node("EnemyFormation2/EnemyPanel1/EnemyHealth").position += Vector2(1, 4)
 canvas.get_node("BattleRecordWindow").size.y = 164
 canvas.get_node("HandScroll").position.x += 20
 canvas.get_node("StageDetails/StageCaption").add_theme_font_size_override("font_size", 26)
 var decoration = Label.new()
 decoration.name = "EditorAddedLabel"
 decoration.text = "自定义装饰"
 canvas.add_child(decoration)
 decoration.owner = edited
 var saved = PackedScene.new()
 check(saved.pack(edited) == OK, "edited scene packs")
 check(ResourceSaver.save(saved, "user://battle-layout-check.tscn") == OK, "edited scene saves")
 edited.free()
 var reloaded = ResourceLoader.load("user://battle-layout-check.tscn", "PackedScene", ResourceLoader.CACHE_MODE_IGNORE)
 var ui = Main.instantiate()
 root.add_child(ui)
 await process_frame
 ui.game.new_run("venom", 831, "easy")
 ui.game.s.enemies = [ui.Data.enemy("甲", 123, [ui.Data.attack(12)]), ui.Data.enemy("乙", 234, [ui.Data.defend(3)])]
 ui.game.s.hp = 47
 ui.game.s.gold = 321
 ui.game.s.energy = 2
 ui.game.s.potions = 4
 ui.game.s.hand = ["strike", "guard"]
 ui.game.s.relics = []
 ui.game.s.strength = 0
 ui.screen = "run"
 ui.render()
 var old = ui.find_child("BattleScreen", true, false)
 ui.remove_child(old)
 old.queue_free()
 var screen = reloaded.instantiate()
 ui.add_child(screen)
 screen.setup(ui)
 await create_timer(0.4).timeout
 canvas = screen.get_node("BattleCanvas")
 check(canvas.get_node("HeroPortrait").position == Vector2(309, 101), "saved portrait position is used at runtime")
 var health = canvas.get_node("HeroPanel/HeroHealth")
 check(health.position == Vector2(28, 49), "saved health position is preserved")
 check(health.health_caption.get_theme_font_size("font_size") == 25, "saved health typography is preserved")
 check(health.health_caption.text == "47/%d" % ui.game.s.max_hp, "health uses combat state instead of editor sample")
 check(health.find_children("HealthFrame", "", true, false).size() == 1, "authored health children are not duplicated")
 check(canvas.get_node("HeroPanel/HeroEnergy/EnergyCaption").get_theme_color("font_color") == Color("f5dc8b"), "saved energy text color is preserved")
 check(canvas.get_node("HeroPanel/HeroEnergy/EnergyCaption").text == "2/3", "energy uses live state")
 check(canvas.get_node("HeroPanel/BattlePotion/Quantity").text == "×4", "potion uses live state")
 check(canvas.get_node("BattleActions/EndTurn").position == Vector2(0, 232), "saved end-turn location is preserved")
 var enemy = canvas.get_node("EnemyFormation2/EnemyPanel1")
 check(enemy.position == Vector2(1047, 155), "saved two-enemy formation is preserved")
 check(enemy.get_node("EnemyHealth1").position == Vector2(13, 255), "saved enemy health location is preserved")
 check(enemy.get_node("EnemyName").text == "乙" and enemy.get_node("EnemyHealth1/HealthCaption").text == "234/234", "enemy labels use live state")
 check(not canvas.has_node("EnemyFormation1") and not canvas.has_node("EnemyFormation3"), "unused formations do not interfere with target lookup")
 check(canvas.get_node("HandScroll/HandCards").get_child_count() == 2, "sample cards are replaced by actual hand")
 var hand = canvas.get_node("HandScroll")
 check(is_equal_approx(hand.position.x + (hand.slots[0].position.x + hand.slots[1].position.x + hand.CARD_SIZE.x) * 0.5, 860), "moving hand region moves the visible cards")
 check(canvas.get_node("StageDetails/StageCaption").get_theme_font_size("font_size") == 26, "saved header typography survives binding")
 check(canvas.get_node("GoldPanel/GoldCaption").text == "321", "gold uses live state")
 check(is_equal_approx(canvas.get_node("BattleRecordWindow").size.y, 164), "saved collapsed log height is preserved")
 check(canvas.get_node("EditorAddedLabel").text == "自定义装饰", "additional authored decorations survive binding")
 for dimensions in [Vector2i(1280,720), Vector2i(1024,768)]:
  root.size = dimensions
  await process_frame
  check(Rect2(Vector2.ZERO, ui.size).encloses(canvas.get_node("BattleActions/EndTurn").get_global_rect()), "edited layout scales to " + str(dimensions))
 ui.queue_free()
 await process_frame
 print("EDITABLE BATTLE SCENE: ", checks, " passed: ", checks - failures, " failed: ", failures)
 quit(0 if failures == 0 else 1)

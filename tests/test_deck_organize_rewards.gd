extends SceneTree
const Run = preload("res://Game/Scripts/Combat/CombatState.gd")
const Data = preload("res://Game/Scripts/CardSystem/CardCatalog.gd")
const SAVE = "res://test-results/organize-rewards-save.json"

class TestShell:
 extends "res://Game/Scenes/UI/GameShell.gd"
 func persist() -> void:
  game.save_run("res://test-results/organize-rewards-save.json")

var checks = 0
var failures = 0
var ui

func _initialize() -> void:
 call_deferred("run")

func check(ok: bool, title: String) -> void:
 checks += 1
 if not ok:
  failures += 1
  printerr("FAIL: ", title)

func settle() -> void:
 for _i in range(6): await process_frame

func multiset(cards: Array) -> Array:
 var result = cards.duplicate()
 result.sort()
 return result

func test_rules() -> void:
 var g = Run.new()
 g.new_run("venom", 14)
 var battle = g.s.duplicate(true)
 check(not g.organize_deck() and g.s == battle, "organizing during battle is rejected without mutation")
 g.enter_camp()
 g.s.deck = ["detonate+", "mend", "venom_dart", "stockpile+", "sting+", "quick", "stunning_blow+", "sting", "stunning_blow", "mend+", "stockpile", "sting", "quick", "mend", "venom_dart+"]
 for id in Data.CARDS:
  g.s.reserve.append(id + "+")
  g.s.reserve.append(id)
 var before_deck = multiset(g.s.deck)
 var before_reserve = multiset(g.s.reserve)
 var rng_before = g.rng.state
 var hand = g.s.hand.duplicate()
 var draw = g.s.draw.duplicate()
 check(g.organize_deck(), "organizing is allowed outside battle")
 check(g.s.deck == ["quick", "quick", "mend", "mend", "mend+", "stunning_blow", "stunning_blow+", "stockpile", "stockpile+", "venom_dart", "venom_dart+", "sting", "sting", "sting+", "detonate+"], "common then talent, base energy ascending, X last, same-name variants together")
 check(multiset(g.s.deck) == before_deck and multiset(g.s.reserve) == before_reserve, "each zone preserves every card copy and upgrade")
 check(g.s.hand == hand and g.s.draw == draw and g.rng.state == rng_before, "organizing leaves shuffled battle piles and RNG unchanged")
 var seen_talent = false
 var previous_cost = -1
 var finished_names: Array = []
 var previous_name = ""
 for id in g.s.reserve:
  var c: Dictionary = Data.CARDS[id.trim_suffix("+")]
  if c.route != "neutral" and not seen_talent:
   seen_talent = true
   previous_cost = -1
  check(not seen_talent or c.route != "neutral", "all common cards precede all talent cards")
  var cost: int = 99 if c.cost < 0 else c.cost
  check(cost >= previous_cost, "energy ascends within common/talent sections")
  previous_cost = cost
  if c.name != previous_name:
   check(c.name not in finished_names, "same-name cards never split into separate groups")
   finished_names.append(c.name)
   previous_name = c.name
 var organized = g.s.duplicate(true)
 check(g.organize_deck() and g.s == organized, "organizing twice is stable")
 check(g.save_run(SAVE) == OK, "organized deck saves")
 var loaded = Run.new()
 check(loaded.load_run(SAVE) and loaded.s.deck == g.s.deck and loaded.s.reserve == g.s.reserve, "organized order survives reload")
 g.s.phase = "defeat"
 check(g.organize_deck(), "retryable defeat permits organization")
 g.s.difficulty = "legendary"
 check(not g.organize_deck(), "non-retryable defeat stays read-only")
 for route in Data.ROUTES:
  for stage in range(1, 13):
   g.new_run(route, 14)
   g.s.stage = stage
   g.start_battle()
   for enemy in g.s.enemies: enemy.hp = 0
   g.check_outcome()
   var boss: bool = Data.is_boss_stage(stage)
   check(g.s.reward_cards.size() == Data.REWARD.choices and g.s.reward_cards.all(func(id): return id.ends_with("+") == boss), "upgraded rewards only after boss %s/%d" % [route, stage])
   if stage == 12: continue
   g.take_card(-1)
   if boss: g.take_relic(0)
   check(g.s.shop_cards.all(func(id): return not id.ends_with("+")), "shops offer only basic cards")
   check(g.can_forge() and g.upgrade_card(0), "every cleared stage permits forging")
   check(g.s.deck[0].ends_with("+") and g.s.camp_used and not g.upgrade_card(1), "forging upgrades once and consumes camp opportunity")

func click(control: Control) -> void:
 var point = control.get_global_rect().get_center()
 var motion = InputEventMouseMotion.new()
 motion.position = point
 root.push_input(motion)
 for pressed in [true, false]:
  var event = InputEventMouseButton.new()
  event.position = point
  event.button_index = MOUSE_BUTTON_LEFT
  event.pressed = pressed
  root.push_input(event)
 await settle()

func capture(filename: String) -> void:
 if DisplayServer.get_name() != "headless":
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("res://test-results/" + filename + ".png")

func check_camp_warning(offer: String) -> void:
 ui.show_unused_camp_warning()
 var labels = ui.modal.find_children("*", "Label", true, false)
 check(labels.any(func(label): return label.text.get_slice("\n", 0) == offer), "camp warning offers available actions: " + offer)
 check(root.gui_get_focus_owner() == ui.modal.find_child("ReturnToCamp", true, false), "camp warning focuses the safe return action")
 ui.close_modal()

func test_ui() -> void:
 root.size = Vector2i(1600, 900)
 ui = TestShell.new()
 root.add_child(ui)
 ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 ui.game.new_run("venom", 15)
 ui.game.enter_camp()
 ui.game.s.reserve = ["detonate+", "quick", "sting", "stockpile", "quick+"]
 ui.screen = "run"
 ui.render()
 await settle()
 check(not ui.find_child("CampForge", true, false).disabled, "ordinary camp forge button is enabled")
 check_camp_warning("你仍可以免费升级一张牌。")
 ui.game.s.hp -= 1
 check_camp_warning("你仍可以免费休息或升级一张牌。")
 var equipped: Array = ui.game.s.deck
 ui.game.s.deck = equipped.map(func(id): return id.trim_suffix("+") + "+")
 check_camp_warning("你仍可以免费休息。")
 ui.game.s.hp = ui.game.s.max_hp
 check(not ui.show_unused_camp_warning() and ui.modal == null, "full health and fully upgraded deck allow departure without a warning")
 ui.game.s.deck = equipped
 ui.show_deck_manager()
 await settle()
 var organize = ui.find_child("OrganizeDeck", true, false)
 check(organize != null and not organize.disabled, "organize button exists and is enabled in camp")
 var old_revision: int = ui.deck_manager.revision
 var old_card: String = ui.game.s.deck[0]
 await click(organize)
 check(ui.game.s.reserve == ["quick", "quick+", "stockpile", "sting", "detonate+"], "real mouse click sorts reserve cards")
 check(ui.deck_manager.revision > old_revision and not ui.deck_manager.accepts({"kind":"owned_card", "revision":old_revision, "source":"deck", "index":0, "id":old_card}, "reserve"), "sorting invalidates old drag indices")
 var loaded = Run.new()
 check(loaded.load_run(SAVE) and loaded.s.deck == ui.game.s.deck and loaded.s.reserve == ui.game.s.reserve, "organize click immediately saves both zones")
 for zone in ["deck", "reserve"]:
  for i in range(ui.game.s[zone].size()):
   var node = ui.find_child(("DeckCard" if zone == "deck" else "ReserveCard") + str(i), true, false)
   check(node.card_id == ui.game.s[zone][i], "rebuilt card buttons retain correct indices")
 var done = ui.find_child("FinishDeckManagement", true, false)
 check(done.get_global_rect().end.x <= ui.size.x and done.get_global_rect().end.y <= ui.size.y, "footer buttons stay inside the canvas")
 await capture("nov14-deck-organized")
 ui.close_modal()
 ui.game.s.stage = 3
 ui.game.enter_camp()
 ui.render()
 await settle()
 check(not ui.find_child("CampForge", true, false).disabled, "boss camp forge button is enabled")
 ui.game.next_stage()
 ui.show_deck_manager()
 await settle()
 check(ui.find_child("OrganizeDeck", true, false).disabled, "organize button is disabled during battle")
 ui.queue_free()
 await process_frame

func run() -> void:
 test_rules()
 await test_ui()
 print("DECK ORGANIZE / BOSS REWARDS: ", checks, " passed: ", checks - failures, " failed: ", failures)
 quit(0 if failures == 0 else 1)

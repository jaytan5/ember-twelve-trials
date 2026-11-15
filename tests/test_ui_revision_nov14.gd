extends SceneTree
const SAVE = "res://test-results/ui-revision-save.json"

class TestShell:
 extends "res://Game/Scenes/UI/GameShell.gd"
 func persist() -> void:
  game.save_run("res://test-results/ui-revision-save.json")

var ui
var checks = 0
var failures = 0

func _initialize() -> void:
 call_deferred("run")

func check(ok: bool, title: String) -> void:
 checks += 1
 if not ok:
  failures += 1
  printerr("FAIL: ", title)

func settle() -> void:
 for _i in range(8): await process_frame

func node(name_value: String):
 return ui.find_child(name_value, true, false)

func text_of(parent: Node) -> String:
 var result = ""
 if parent is Label: result += parent.text + "\n"
 for child in parent.get_children(): result += text_of(child)
 return result

func motion(point: Vector2, held: bool = false) -> void:
 var event = InputEventMouseMotion.new()
 event.position = point
 event.global_position = point
 event.relative = Vector2(30, 10)
 event.button_mask = MOUSE_BUTTON_MASK_LEFT if held else 0
 root.push_input(event)

func mouse(point: Vector2, held: bool) -> void:
 var event = InputEventMouseButton.new()
 event.position = point
 event.global_position = point
 event.button_index = MOUSE_BUTTON_LEFT
 event.pressed = held
 event.button_mask = MOUSE_BUTTON_MASK_LEFT if held else 0
 root.push_input(event)

func click(control: Control) -> void:
 var point = control.get_global_rect().get_center()
 motion(point)
 mouse(point, true)
 mouse(point, false)
 await settle()

func escape() -> void:
 for held in [true, false]:
  var event = InputEventKey.new()
  event.keycode = KEY_ESCAPE
  event.pressed = held
  root.push_input(event)
 await settle()

func capture(filename: String) -> void:
 if DisplayServer.get_name() != "headless":
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("res://test-results/ui-revision-" + filename + ".png")

func test_catalog() -> void:
 ui.show_catalog_card("sting", "venom")
 await settle()
 var details = ui.modal
 var cards = details.find_children("*", "Button", true, false).filter(func(item): return item.get_meta("card_view", false))
 check(cards.size() == 2, "detail displays both card versions")
 for entry in [["BaseEffectCaption", 0], ["UpgradeEffectCaption", 1]]:
  check(absf(node(entry[0]).get_global_rect().get_center().x - cards[entry[1]].get_global_rect().get_center().x) < 1.0, "effect caption centers on its card")
 check(not text_of(details).contains("返回图鉴"), "old return button is removed")
 await capture("card-details")
 await click(node("ViewCardIllustration"))
 check(node("FullscreenCardIllustration") != null and node("FullIllustrationArtwork").texture == preload("res://Game/Scripts/CardSystem/CardArtCatalog.gd").illustration("sting"), "illustration button opens corresponding artwork")
 check(ui.illustration_overlay.get_global_rect().size == ui.size, "illustration covers game viewport")
 await capture("illustration")
 await click(ui.illustration_overlay)
 check(ui.illustration_overlay == null and ui.modal == details, "click returns to the same card detail without rebuilding")
 await click(node("ViewCardIllustration"))
 await escape()
 check(ui.illustration_overlay == null and ui.modal == details, "escape closes only artwork overlay")
 await click(node("CloseSettingsButton"))
 check(node("CatalogCard_sting") != null, "upper-right close returns to original catalog category")
 ui.show_catalog_card("guard", "neutral")
 await escape()
 check(node("CatalogCard_guard") != null, "detail escape also returns to catalog")
 ui.close_modal()

func test_menus() -> void:
 ui.show_help()
 await settle()
 var copy: String = text_of(ui.modal)
 check(not copy.contains("快捷键") and not copy.contains("Space") and not copy.contains("数字 1") and not copy.contains("Esc"), "help no longer shows shortcut instructions")
 check(copy.contains("每关通关后的营火均可免费休息或锻造"), "help describes restored per-stage forging")
 await capture("help")
 ui.show_settings()
 await settle()
 copy = text_of(ui.modal)
 check(not copy.contains("快捷键") and not copy.contains("Space") and not copy.contains("1–0"), "sound/display no longer shows shortcut strip")
 await capture("settings")
 ui.show_game_menu()
 await settle()
 copy = text_of(ui.modal)
 check(not copy.contains("冒险会自动保存") and not copy.contains("返回冒险") and copy.contains("退出游戏"), "adventure menu copy and exit button are updated")
 check(node("MenuExitGame").pressed.get_connections().any(func(connection): return connection.callable.get_method() == "exit_game"), "exit button is wired to actual exit function")
 await capture("menu")
 ui.close_modal()

func begin_drag(source: Control, destination: Vector2) -> void:
 var point = source.get_global_rect().get_center()
 motion(point)
 mouse(point, true)
 await process_frame
 motion(point + Vector2(30, 12), true)
 await process_frame
 motion(destination, true)
 await create_timer(0.2).timeout

func test_deck_drag() -> void:
 ui.game.new_run("venom", 14)
 ui.game.enter_camp()
 ui.game.s.reserve = ["detonate+"]
 ui.screen = "run"
 ui.render()
 ui.show_deck_manager()
 await settle()
 await click(node("OrganizeDeck"))
 check(not text_of(ui.modal).contains("已整理") and not text_of(ui.modal).contains("换牌免费且即时保存") and not text_of(ui.modal).contains("满编时先拖出一张"), "deck notices and lower-left instructions are removed")
 await capture("deck")
 var source = node("DeckCard0")
 var id: String = source.card_id
 var before: int = ui.game.s.deck.size()
 var destination = node("ReserveCard0").get_global_rect().get_center()
 await begin_drag(source, destination)
 check(root.gui_is_dragging() and source.owned_drag_active and source.modulate.a < 0.5, "drag lifts card and fades source")
 check(root.find_child("OwnedCardDragPreview", true, false) != null, "drag renders animated card preview")
 check(root.find_child("OwnedCardDragPreview", true, false).z_index > ui.modal.z_index, "drag preview draws above modal backdrop")
 check(ui.settings.card_motion_player.stream == ui.settings.card_pickup_sound, "drag pickup plays distinct lift sound")
 await capture("deck-drag")
 mouse(destination, false)
 await settle()
 check(ui.game.s.deck.size() == before - 1 and ui.game.s.reserve[-1] == id, "animated drop transfers the exact card")
 check(ui.settings.card_motion_player.stream == ui.settings.card_drop_sound, "release plays drop sound")
 var returning = node("ReserveCard1")
 await begin_drag(returning, Vector2(4, 4))
 mouse(Vector2(4, 4), false)
 await settle()
 check(ui.game.s.deck.size() == before - 1 and ui.game.s.reserve[-1] == id and is_equal_approx(returning.modulate.a, 1.0), "cancelled drag restores source and preserves cards")
 ui.close_modal()

func test_map_and_log() -> void:
 ui.game.new_run("venom", 14)
 ui.screen = "map"
 ui.render()
 await settle()
 check(node("StageProgressStatus") == null, "eight-character map status line is removed")
 var enter = node("MapEnterButton")
 var point = enter.get_global_rect().get_center()
 check(enter.position == Vector2(1309,770) and enter.size == enter.texture_normal.get_size(), "map enter button retains the approved native position and image ratio")
 motion(point)
 mouse(point, true)
 await create_timer(0.12).timeout
 check(enter.scale == Vector2.ONE and enter.modulate.r < 1.0 and node("MapEnterCaption").scale == Vector2.ONE, "map press shades the face and caption while keeping the native outline and aspect")
 await capture("map-pressed")
 mouse(point, false)
 await settle()
 check(ui.screen == "run" and node("BattleScreen") != null, "map release enters actual battle")
 check(node("RouteIcon").texture.resource_path.ends_with("talent_venom_v2.png"), "venom uses new matching talent icon")
 var log_view = node("BattleRecordWindow")
 var lines: Array = []
 for i in range(35): lines.append("第 %02d 条记录：攻击命中敌人，并结算护甲与毒素。" % i)
 log_view.set_entries(lines)
 log_view.set_expanded(true)
 await create_timer(0.35).timeout
 await settle()
 var scroll: ScrollContainer = log_view.log_scroll
 var bar = scroll.get_v_scroll_bar()
 check(bar.max_value > bar.page and absf(bar.value - (bar.max_value - bar.page)) <= 1.0, "expanding log jumps to latest record")
 scroll.scroll_vertical = 0
 lines.append("最新战斗记录：继续滚动到底部。")
 log_view.set_entries(lines)
 await settle()
 check(absf(bar.value - (bar.max_value - bar.page)) <= 1.0 and log_view.entries.get_child(-1).text.contains("最新战斗记录"), "updated expanded log continuously follows newest record")
 await capture("battle-log")
 ui.game.new_run("bastion", 15)
 ui.render()
 await settle()
 check(node("RouteIcon").texture.resource_path.ends_with("talent_bastion_v2.png"), "bastion uses matching shield talent icon")
 ui.game.new_run("fury", 16)
 ui.render()
 await settle()
 check(node("RouteIcon").texture.resource_path.ends_with("swords.png"), "fury keeps original reference icon")

func run() -> void:
 check(ProjectSettings.get_setting("display/window/size/window_width_override") == 1600 and ProjectSettings.get_setting("display/window/size/window_height_override") == 900, "default window resolution is 1600 by 900")
 root.size = Vector2i(1600, 900)
 ui = TestShell.new()
 root.add_child(ui)
 ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 ui.game.new_run("venom", 14)
 ui.game.enter_camp()
 ui.screen = "run"
 ui.render()
 await settle()
 await test_catalog()
 await test_menus()
 await test_deck_drag()
 await test_map_and_log()
 print("NOV14 UI REVISION CHECKS: ", checks, " passed: ", checks - failures, " failed: ", failures)
 if failures > 0:
  quit(1)
  return
 # Exercise actual save-and-quit through the menu as the final action.
 ui.game.s.gold = 9876
 ui.show_game_menu()
 await settle()
 var exit_point = node("MenuExitGame").get_global_rect().get_center()
 motion(exit_point)
 mouse(exit_point, true)
 mouse(exit_point, false)

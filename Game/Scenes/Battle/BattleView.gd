extends Node
## The arena and lower dock share state, while their layout remains independent.

func build_battle(ui: Control) -> void:
 var screen=preload("res://Game/Scenes/Battle/BattleScreen.tscn").instantiate()
 ui.add_child(screen)
 screen.setup(ui)

func build_hero(ui: Control) -> Control:
 var s = ui.game.s
 var player = ui.panel(Color("182738"), Color("3e5770"), 14)
 player.name = "HeroPanel"
 player.custom_minimum_size.x = 264
 var info = ui.column(8)
 player.add_child(info)
 var heading = ui.row(12)
 var portrait = ui.make_portrait()
 portrait.name = "HeroPortrait"
 portrait.custom_minimum_size = Vector2(70, 78)
 heading.add_child(portrait)
 var identity = ui.column(5)
 identity.add_child(ui.label("余烬行者", 20))
 identity.add_child(ui.label(ui.Data.ROUTES[s.route].name + " · " + ui.game.difficulty_info().name, 15, ui.GREEN))
 heading.add_child(identity)
 info.add_child(heading)
 var health = ui.health_bar(s.hp, s.max_hp, ui.GREEN, 230)
 health.name = "HeroHealth"
 info.add_child(health)
 var energy_text = "能量 %d / %d" % [s.energy, s.energy_max]
 if s.block > 0: energy_text += "    护甲 %d" % s.block
 info.add_child(ui.label(energy_text, 20, ui.GOLD))
 var status = "\n".join(active_status_lines(s))
 var status_scroll = ScrollContainer.new()
 status_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
 status_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
 status_scroll.custom_minimum_size.y = 76
 var status_label = ui.paragraph(status, 14, ui.MUTED)
 status_label.name = "HeroStatuses"
 status_label.visible = not status.is_empty()
 status_label.tooltip_text = "临时反伤在下回合开始清零。"
 if has_leech(s): status_label.tooltip_text = "汲取生机仅治疗上一轮敌方攻击造成的未恢复伤势；卸劲调息、紧急救护、全能身手可直接治疗。" + status_label.tooltip_text
 status_label.mouse_filter = Control.MOUSE_FILTER_PASS
 status_scroll.add_child(status_label)
 info.add_child(status_scroll)
 var potion = ui.button("药水 ×%d  ·  恢复 %d 生命" % [s.potions, ui.game.healing_amount(ui.Data.REWARD.potion_heal)], ui.use_battle_potion)
 potion.add_theme_font_size_override("font_size", 14)
 potion.disabled = s.potions <= 0 or s.hp >= s.max_hp
 info.add_child(potion)
 return player

func has_leech(s: Dictionary) -> bool:
 return "leech" in s.get("deck", []) or "leech+" in s.get("deck", [])

func active_status_lines(s: Dictionary) -> Array[String]:
 var lines: Array[String] = []
 if s.strength != 0: lines.append("力量 %d" % s.strength)
 if s.thorns > 0: lines.append("反伤 %d" % s.thorns)
 if s.temp_thorns > 0: lines.append("临时反伤 %d" % s.temp_thorns)
 if s.barrier > 0: lines.append("蛋壳结界 %d" % s.barrier)
 if s.recoverable_hp > 0 and has_leech(s): lines.append("汲取生机可恢复：%d 生命" % s.recoverable_hp)
 if s.lifesteal > 0: lines.append("吸血 %d%%" % s.lifesteal)
 if s.next_lifesteal > 0: lines.append("下回合吸血 %d%%" % s.next_lifesteal)
 if s.low_hp_crit > 0: lines.append("逆境觉醒 %d%%%s" % [s.low_hp_crit, "（生效中）" if s.hp * 100 < s.max_hp * s.low_hp_crit_threshold else "（需生命低于%d%%）" % s.low_hp_crit_threshold])
 if s.temporary_strength > 0: lines.append("本回合临时力量 +%d" % s.temporary_strength)
 if s.get("turn_strength", 0) > 0: lines.append("振奋战吼力量 +%d（本回合）" % s.turn_strength)
 for bomb in s.get("bombs", []):
  lines.append("发条炸弹 %d 伤害 · %s结束时" % [bomb.damage, "本回合" if bomb.turn <= s.turn else "下回合"])
 if s.next_strength > 0: lines.append("下回合力量 +%d（仅一回合）" % s.next_strength)
 if s.retain_cap > 0: lines.append("留甲上限 %d" % s.retain_cap)
 if s.coating > 0: lines.append("淬毒 %d" % s.coating)
 if s.next_block > 0: lines.append("下回合护甲 +%d" % s.next_block)
 if s.next_draw > 0: lines.append("下回合抽牌 +%d" % s.next_draw)
 if s.next_energy > 0: lines.append("下回合能量 +%d" % s.next_energy)
 return lines

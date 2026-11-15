extends SceneTree
const Main=preload("res://main.tscn")
var ui: Control
var errors=0
var checks=0
func _initialize(): call_deferred("run")
func check(value: bool,copy: String):
 checks+=1
 if not value:
  errors+=1
  printerr("FAIL: ",copy)
func settle():
 await create_timer(0.3).timeout
 while ui.busy: await process_frame
 var hand=ui.find_child("HandScroll",true,false)
 while is_instance_valid(hand) and hand.transitioning: await process_frame
func node(id: String): return ui.find_child(id,true,false)
func click(control: Control):
 var point=control.get_global_rect().get_center()
 var motion=InputEventMouseMotion.new()
 motion.position=point
 root.push_input(motion)
 for pressed in [true,false]:
  var event=InputEventMouseButton.new()
  event.position=point
  event.button_index=MOUSE_BUTTON_LEFT
  event.pressed=pressed
  root.push_input(event)
 await settle()
func capture(file: String):
 if DisplayServer.get_name()=="headless": return
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://test-results/"+file+".png")
func run():
 root.size=Vector2i(1600,900)
 ui=Main.instantiate()
 root.add_child(ui)
 await process_frame
 check(ui.theme.default_font==ui.READING_FONT and ui.DISPLAY_FONT.variation_opentype[2003265652]==600.0,"other screens retain existing default fonts")
 ui.game.new_run("fury",18,"easy")
 ui.game.s.stage=2
 ui.game.start_battle()
 ui.game.s.hp=50
 ui.screen="run"
 ui.render()
 ui.battle_animator.speed_scale=8.0
 await settle()
 check(node("BattleScreen")!=null and ui.layout==null,"actual battle uses new screen")
 check(node("WholeWoodenDock")!=null and node("BattleRelicFrame")!=null,"single wood tray and header relic frame")
 var bar=node("HeroHealth")
 check(bar.get_global_rect().position.x>=node("HeroPanel").get_global_rect().position.x+10 and bar.get_global_rect().end.x<=node("HeroPanel").get_global_rect().end.x-10,"hero health stays inside both dock boundaries")
 check(bar.frame is NinePatchRect and bar.fill is ProgressBar and bar.health_caption is Label,"protected health caps and existing animation bindings")
 var original_scale=bar.frame.scale
 bar.size.x=200
 check(bar.frame.scale==original_scale,"changing health width does not stretch corners")
 bar.size.x=282
 bar.set_health(82,82)
 check(is_equal_approx(bar.fill.value,bar.fill.max_value) and is_equal_approx(bar.fill.position.x,91*bar.frame.scale.x),"full red face fills measured interior")
 bar.set_health(50,82)
 for id in ["RoundCaption","StageCaption","DifficultyCaption","RouteCaption","GoldCaption","HealthCaption","EnergyCaption","ArmorValue","Quantity","HealCaption","PileCount"]:
  var label=node(id)
  var light=label.get_theme_color("font_color").get_luminance()>0.5
  check(label.get_theme_color("font_shadow_color").a>0.4 and label.get_theme_constant("outline_size")==0 if light else label.get_theme_color("font_shadow_color").a==0 and label.get_theme_constant("outline_size")>0 and label.get_theme_color("font_outline_color")==Color.WHITE,"light shadow / dark white outline "+id)
 check(node("RoundCaption").get_theme_font("font").variation_opentype[2003265652]==800.0,"round uses original FangYuan font with weight800")
 check(node("HeroEnergy").energy_caption.get_theme_font("font").variation_embolden>0,"numerals use bold variation of original MiSans")
 check(node("WholeWoodenDock").texture.resource_path.ends_with("/v4/tray.png"),"original wood tray path is replaced by one flattened edited PNG")
 check(node("LeftDockBleed")==null and node("RightDockBleed")==null and node("LeftBayDivider")==null,"wood modifications are in original PNG with no overlay nodes")
 check(node("TopStatusArtwork").texture.resource_path.ends_with("/v4/header.png"),"full header uses user-edited source directly")
 check(not node("HandInfo") is BaseButton,"hand count is a passive control")
 await click(node("HandInfo"))
 check(not is_instance_valid(ui.modal),"hand count click opens no dialog")
 await click(node("SettingsButton"))
 check(is_instance_valid(ui.modal),"baked settings gear still opens menu")
 ui.close_modal()
 var strength=node("HeroStatus0")
 check(strength.get_meta("status_key")=="strength" and strength.get_node("StatusValue").text==str(ui.game.s.strength),"strength value comes from numeric state, not parsed description")
 check(not node("HeroStatuses").is_visible_in_tree(),"no loose duplicate strength text below potion")
 check(absf(node("RoundGroup").get_global_rect().get_center().x-827)<1,"round content centered")
 for pair in [["StageDetails","StageIcon","StageCaption"],["DifficultyDetails","DifficultyIcon","DifficultyCaption"],["RouteDetails","RouteIcon","RouteCaption"]]:
  var module=node(pair[0])
  var icon=module.find_child(pair[1],true,false)
  var label=module.get_node(pair[2])
  check(absf(label.position.x-icon.get_rect().end.x-6)<0.1,"close header gap without overlap "+pair[0])
  check(absf((icon.position.x+label.get_rect().end.x)*0.5-module.size.x*0.5)<1,"icon and text jointly centered "+pair[0])
 check(node("TopStatusArtwork") is TextureRect and node("StagePlate")!=null and node("RoutePlate")!=null and node("SettingsIcon")==null and node("SettingsRim")==null and node("RoundPlate")==null and node("GoldPlate")==null,"user full header provides wood, turn panel, coins and settings gear without duplicate artwork")
 check(bar.frame.get_rect().size.x*bar.frame.scale.x<=bar.size.x+0.1 and bar.position.x>=24 and bar.position.x+bar.size.x<=306,"actual health artwork stays inside left bay")
 var potion=node("BattlePotion")
 check(potion.position.x+potion.size.x<=306 and is_equal_approx(potion.position.y,228),"potion fits within inner edge and raised slightly")
 check(not node("StatusMessage").visible and node("HandInfo").position.y==842,"hand hints hidden and counter moved down")
 var end_caption=node("EndTurnCaption")
 check(end_caption.get_theme_constant("outline_size")>=6 and end_caption.get_theme_color("font_outline_color").get_luminance()<0.15 and end_caption.get_theme_constant("shadow_offset_y")>=3,"end turn has dark contour and strong shadow")
 check(absf(end_caption.get_rect().get_center().x-node("EndTurn").size.x*0.5)<1,"end turn caption centered horizontally")
 for id in ["StageDetails", "DifficultyDetails", "RouteDetails"]:
  var info = node(id)
  check(not info is BaseButton and info.mouse_filter == Control.MOUSE_FILTER_IGNORE and info.focus_mode == Control.FOCUS_NONE, "header information is display-only " + id)
  check(not info.has_meta("press_feedback") and info.mouse_default_cursor_shape == Control.CURSOR_ARROW, "header has no interaction feedback " + id)
  await click(info)
  check(not is_instance_valid(ui.modal) and info.scale == Vector2.ONE, "header click opens no dialog or animation " + id)
 for button in ["SettingsButton","BattleRelicFrame","ArmorBadge","DrawPile","DiscardPile","ExhaustPile","EndTurn","UsePotion","LogToggle","EnemyPanel0"]:
  check(node(button).has_meta("press_feedback"),"tactile feedback attached to "+button)
 for id in ["easy","normal","hard","legendary"]:
  check(node("DifficultyDetails").get_node(id.capitalize()+"Visual/DifficultyIcon")!=null,"distinct authored difficulty visual "+id)
 check(node("RelicCollectionIcon").texture.resource_path.ends_with("relic_collection.svg") and node("RelicCount").text==str(ui.game.s.relics.size()),"gemmed relic emblem and live collection count")
 check(node("DrawPile").get_global_rect().position.y>=539,"three pile buttons shifted down")
 var log=node("BattleRecordWindow")
 check(not log.expanded and is_equal_approx(log.size.y,147) and log.entries.get_child_count()==2,"short log shows latest two lines by default")
 check(log.header.get_node("LogTitle").get_theme_font_size("font_size")==24 and log.header.get_node("LogTitle").get_theme_color("font_shadow_color").a>0.8,"record heading uses label shadow with smaller type")
 check(log.entries.get_child(0).get_theme_font_size("font_size")==18 and log.entries.get_child(0).horizontal_alignment==HORIZONTAL_ALIGNMENT_CENTER,"record lines smaller and centered")
 check(log.header.text=="" and log.header.get_node("LogTitle").text=="战斗记录" and log.header.get_node("FoldArrow").texture!=null,"collapse arrow is an icon, separate from shadowed title label")
 check(log.entries.get_child(0).get_theme_color("font_shadow_color").a==0,"log body has no text shadow")
 check(log.header.position.x+log.header.get_theme_stylebox("normal").content_margin_left>=60,"log title clears scroll ornament")
 await click(log.header)
 check(is_equal_approx(log.header.get_node("FoldArrow").rotation,PI),"expanded log arrow points up")
 check(log.expanded and is_equal_approx(log.get_global_rect().end.y,500),"clicked log extends down to wood tray edge")
 check(log.entries.get_child(0).size.y>=28,"expanded log text stays visible")
 var lines=[]
 for i in range(45): lines.append("回合 %d：力量 +2，角色恢复生命，护甲增加。" % i)
 log.set_entries(lines)
 await process_frame
 check(log.entries.get_child_count()==35 and log.entries.get_child(0).text.begins_with("• 回合 10"),"long log retains latest35 full records")
 await capture("battle-hd-log-stress")
 log.set_expanded(false,false)
 ui.game.s.strength=3
 ui.game.s.thorns=2
 ui.game.s.temp_thorns=1
 ui.game.s.barrier=4
 ui.game.s.coating=2
 ui.game.s.lifesteal=1
 ui.render()
 await settle()
 for i in range(6):
  var slot=node("HeroStatus%d" % i)
  check(slot.visible,"both status rows show real values "+str(i))
  check(slot.get_rect().size*0.5==slot.get_node("StatusIcon").get_rect().get_center(),"buff icon centered "+str(i))
  check(Rect2(Vector2.ZERO,slot.size).encloses(slot.get_node("StatusValue").get_rect()) and slot.get_node("StatusValue").horizontal_alignment==HORIZONTAL_ALIGNMENT_RIGHT,"buff count sits inside lower right "+str(i))
  if i>=3: check(slot.get_rect().end.y<node("BattlePotion").position.y,"second status row clears potion "+str(i))
 for text_id in ["Quantity","HealCaption"]:
  check(Rect2(Vector2.ZERO,node("BattlePotion").size).encloses(node("BattlePotion").get_node(text_id).get_rect()),"potion text stays inside frame "+text_id)
 for icon in node("BattleCanvas").find_children("*Icon","TextureRect",true,false):
  check(icon.stretch_mode==TextureRect.STRETCH_KEEP_ASPECT_CENTERED,"proportional icon scaling "+str(icon.get_path()))
 await capture("battle-v8-status-two-rows")
 var energy=node("HeroEnergy")
 for current in [0,3,5]:
  energy.set_energy(current,3,current==0)
  check(energy.energy_caption.text=="%d/3" % current,"dynamic energy %d/3" % current)
  check(is_equal_approx(energy.fill_core.material.get_shader_parameter("ratio"),minf(1,float(current)/3)),"energy fill ratio %d" % current)
 energy.set_energy(ui.game.s.energy,ui.game.s.energy_max)
 var hp_before=ui.game.s.hp
 var potions_before=ui.game.s.potions
 await click(node("BattlePotion").hitbox)
 check(ui.game.s.hp==mini(ui.game.s.max_hp,hp_before+ui.Data.REWARD.potion_heal) and ui.game.s.potions==potions_before-1,"real potion click updates hp and quantity once")
 check(node("HeroHealth").health_caption.text=="%d/%d" % [ui.game.s.hp,ui.game.s.max_hp],"health caption follows animated potion commit")
 check(node("BattlePotion").count_label.text=="×%d" % ui.game.s.potions,"potion quantity is bound to real state")
 await click(node("DrawPile"))
 check(is_instance_valid(ui.modal),"merged pile button opens actual pile")
 ui.close_modal()
 var pile_button=node("DrawPile")
 var pile_press=InputEventMouseButton.new()
 pile_press.position=pile_button.get_global_rect().get_center()
 pile_press.button_index=MOUSE_BUTTON_LEFT
 pile_press.pressed=true
 root.push_input(pile_press)
 await create_timer(0.12).timeout
 check(pile_button.scale.x<0.98,"pile artwork visibly compresses on pointer down")
 var cancel_motion=InputEventMouseMotion.new()
 cancel_motion.position=Vector2(10,90)
 root.push_input(cancel_motion)
 pile_press=pile_press.duplicate()
 pile_press.position=cancel_motion.position
 pile_press.pressed=false
 root.push_input(pile_press)
 await settle()
 check(is_equal_approx(pile_button.scale.x,1.0) and not is_instance_valid(ui.modal),"cancelled module press rebounds without invoking its action")
 await click(node("BattleRelicFrame"))
 check(is_instance_valid(ui.modal),"header relic badge opens actual relic details")
 ui.close_modal()
 var turn=ui.game.s.turn
 var end=node("EndTurn")
 var point=end.get_global_rect().get_center()
 var press=InputEventMouseButton.new()
 press.position=point
 press.button_index=MOUSE_BUTTON_LEFT
 press.pressed=true
 root.push_input(press)
 await process_frame
 check(end.visually_pressed and end.artwork.texture==end.pressed_texture,"held end turn swaps to separate depressed PNG")
 await create_timer(0.12).timeout
 check(end.scale.x<0.98 and node("EndTurnCaption").position.y>20,"end turn compresses and caption depresses with plate")
 await capture("battle-hd-end-pressed")
 var move=InputEventMouseMotion.new()
 move.position=Vector2(10,90)
 root.push_input(move)
 press=press.duplicate()
 press.position=move.position
 press.pressed=false
 root.push_input(press)
 await settle()
 check(not end.visually_pressed and end.artwork.texture==end.normal_texture and ui.game.s.turn==turn,"cancelled press restores normal PNG without ending turn")
 await click(node("EndTurn"))
 check(ui.game.s.turn==turn+1,"end-turn button resolves actual enemy turn once")
 for dimensions in [Vector2i(1280,720),Vector2i(1024,768)]:
  root.size=dimensions
  await settle()
  var hand=node("HandScroll")
  var target=node("EnemyPanel0")
  check(Rect2(Vector2.ZERO,ui.size).encloses(node("EndTurn").get_global_rect()),"end turn remains in viewport "+str(dimensions))
  var index=-1
  for i in range(ui.game.s.hand.size()):
   if ui.game.can_play_on(i,0): index=i;break
  if index>=0: check(hand.drop_target(index,target.get_global_rect().get_center())==0,"drag target coordinates survive resize "+str(dimensions))
  await capture("battle-hd-%dx%d" % [dimensions.x,dimensions.y])
 root.size=Vector2i(1600,900)
 for count in range(1,4):
  ui.game.s.difficulty="easy"
  ui.game.s.enemies=[]
  for i in range(count):
   ui.game.s.enemies.append(ui.Data.enemy("双位意图",100,[ui.Data.attack(12)]))
  ui.render()
  await settle()
  for i in range(count):
   var bubble=node("EnemyPanel%d" % i).get_node("IntentBubble")
   var icon=bubble.get_node("IntentIcon")
   var value=node("EnemyIntent%d" % i)
   check(value.text.length()>=2,"numeric intent exercises two digits")
   check(absf(value.position.x-icon.get_rect().end.x-8)<0.1,"intent icon clears number outline")
   check(absf((icon.position.x+value.get_rect().end.x)*0.5-bubble.size.x*0.5)<0.1,"intent icon and number centered together")
  if count==2: await capture("battle-v10-two-digit-intents")
 var difficulty_icons=[]
 for id in ["easy","normal","hard","legendary"]:
  ui.game.s.difficulty=id
  ui.render()
  await settle()
  var module=node("DifficultyDetails")
  for candidate in ["easy","normal","hard","legendary"]:
   check(module.get_node(candidate.capitalize()+"Visual").visible==(candidate==id),"difficulty variant binding "+id+" / "+candidate)
  difficulty_icons.append(module.get_node(id.capitalize()+"Visual/DifficultyIcon").texture.resource_path)
  await capture("battle-v7-difficulty-"+id)
 check(difficulty_icons.size()==4 and difficulty_icons[0]!=difficulty_icons[1] and difficulty_icons[1]!=difficulty_icons[2] and difficulty_icons[2]!=difficulty_icons[3],"four difficulty emblems use distinct icons")
 print("BATTLE HD INTEGRATION: ",checks," passed: ",checks-errors," failed: ",errors)
 ui.queue_free()
 await process_frame
 quit(0 if errors==0 else 1)

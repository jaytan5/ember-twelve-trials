extends "res://Game/Scenes/Battle/Components/BattleSkin.gd"
const Health=preload("res://Game/Scenes/Battle/Components/HealthControl.gd")
const Energy=preload("res://Game/Scenes/Battle/Components/EnergyControl.gd")
const Potion=preload("res://Game/Scenes/Battle/Components/PotionControl.gd")
const LogWindow=preload("res://Game/Scenes/Battle/Components/CompactLogControl.gd")
const Hand=preload("res://Game/Scenes/Battle/HandController.gd")
const SIZE=Vector2(1600,900)
var host: Control
var design: Control
var log_window: Control
var energy: Control
var last_energy=-1
func setup(ui: Control):
 host=ui
 name="BattleScreen"
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 design=Control.new()
 design.name="BattleCanvas"
 design.size=SIZE
 design.mouse_filter=Control.MOUSE_FILTER_IGNORE
 add_child(design)
 # Reuse existing project scene/character art; enemy representations remain the existing Sigil.
 var backdrop=TextureRect.new()
 backdrop.name="BattleBackground"
 backdrop.texture=load("res://Game/Assets/UI/TalentSelection/定稿_v2/背景_村庄庭院.png")
 backdrop.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 backdrop.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
 backdrop.mouse_filter=Control.MOUSE_FILTER_IGNORE
 mount(backdrop,Rect2(Vector2.ZERO,SIZE))
 var field=Control.new()
 field.name="Battlefield"
 field.mouse_filter=Control.MOUSE_FILTER_IGNORE
 mount(field,Rect2(12,83,1292,403))
 sprite("../AdventureMap/定稿_v1/主角_站立_无投影","HeroPortrait",Rect2(285,109,270,368),design)
 var rail=sprite("v4/header","TopStatusArtwork",Rect2(0,-11,1600,98),design)
 receiver_shadow(rail,Vector2(2,6),design)
 var tray=sprite("v4/tray","WholeWoodenDock",Rect2(0,488,1600,441),design)
 receiver_shadow(tray,Vector2(2,7),design)
 # Move structural shadows before their art in the same design plane.
 design.move_child(rail,design.get_child_count()-1)
 build_header()
 build_enemies()
 build_hero()
 build_actions()
 build_hand()
 build_log()
 var feedback=text(host.message,Rect2(355,865,910,23),14,CREAM,false,design)
 feedback.name="StatusMessage"
 resized.connect(layout_canvas)
 layout_canvas()
func mount(node: Control,rect: Rect2,parent: Node = null) -> Control:
 node.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
 node.position=rect.position
 node.size=rect.size
 (design if parent==null else parent).add_child(node)
 return node
func layout_canvas():
 var factor=minf(size.x/SIZE.x,size.y/SIZE.y)
 design.scale=Vector2(factor,factor)
 design.position=(size-SIZE*factor)*0.5
func receiver_shadow(source: TextureRect,offset: Vector2,parent: Node):
 var shadow=source.duplicate()
 shadow.name="ReceiverShadow"+source.name
 var shader=Shader.new()
 shader.code=SHADOW_SHADER
 var material_value=ShaderMaterial.new()
 material_value.shader=shader
 material_value.set_shader_parameter("tint",Color(0.22,0.10,0.035,0.48))
 material_value.set_shader_parameter("radius",5.0)
 shadow.material=material_value
 parent.add_child(shadow)
 shadow.position=source.position+offset
 parent.move_child(shadow,source.get_index())
func guarded(action: Callable) -> Callable:
 return func():
  if host.busy or is_instance_valid(host.modal): return
  host.settings.play_click()
  action.call()
func build_header():
 var s: Dictionary=host.game.s
 text("%02d %s" % [s.stage,host.Data.STAGE_NAMES[s.stage-1]],Rect2(69,1,201,57),25,INK,true,design).name="StageCaption"
 text(host.game.difficulty_info().name,Rect2(332,1,89,57),26,CREAM,true,design).name="DifficultyCaption"
 text(host.Data.ROUTES[s.route].name,Rect2(498,1,94,57),27,INK,true,design).name="RouteCaption"
 var round_group=HBoxContainer.new()
 round_group.name="RoundGroup"
 round_group.alignment=BoxContainer.ALIGNMENT_CENTER
 round_group.mouse_filter=Control.MOUSE_FILTER_IGNORE
 round_group.add_theme_constant_override("separation",8)
 mount(round_group,Rect2(718,0,213,61))
 text("第",Rect2(),36,INK,true,round_group).name="RoundPrefix"
 text(str(s.turn),Rect2(),38,Color("b92b14"),true,round_group).name="RoundCaption"
 text("回合",Rect2(),36,INK,true,round_group).name="RoundSuffix"
 text(str(s.gold),Rect2(1396,0,66,66),29 if s.gold<1000 else (25 if s.gold<10000 else 20),CREAM,false,design).name="GoldCaption"
 transparent_button("StageDetails",Rect2(22,2,260,61),guarded(func():host.show_stage(s.stage)),design)
 transparent_button("DifficultyDetails",Rect2(301,2,141,61),guarded(func():show_info("难度 · "+host.game.difficulty_info().name,host.game.difficulty_info().desc)),design)
 transparent_button("RouteDetails",Rect2(448,2,160,61),guarded(func():show_info(host.Data.ROUTES[s.route].name,host.Data.ROUTES[s.route].desc)),design)
 transparent_button("SettingsButton",Rect2(1506,0,85,80),guarded(host.show_game_menu),design)
 var relics=transparent_button("BattleRelicFrame",Rect2(1004,1,293,65),guarded(host.show_relics),design)
 plate("dark_plate","RelicBackplate",Rect2(0,0,293,65),relics,true)
 text("遗物",Rect2(15,5,57,49),22,CREAM,true,relics)
 var shown=mini(3,s.relics.size())
 var relic_icons={"blade_core":"swords","iron_core":"shield","venom_core":"spiral","flask":"potion","heart":"heart","coin":"coin","spikes":"strength","shell":"shield","fang":"swords","battery":"leaf","book":"draw"}
 for i in range(shown):
  var id: String=s.relics[i]
  var token=transparent_button("Relic_"+id,Rect2(78+i*54,6,48,48),guarded(host.show_relics),relics)
  token.tooltip_text="%s：%s" % [host.Data.RELICS[id].name,host.Data.RELICS[id].desc]
  sprite("coin","RelicRim",Rect2(0,0,48,48),token)
  sprite(relic_icons.get(id,"swords"),"RelicIcon",Rect2(10,7,28,29),token)
 if s.relics.size()>3: text("+%d" % (s.relics.size()-3),Rect2(239,10,43,42),20,CREAM,false,relics)
func show_info(title: String,copy: String):
 var body=host.open_modal(title,Vector2(610,410))
 body.add_child(host.paragraph(copy,20,host.TEXT))
func build_enemies():
 var enemies: Array=host.game.s.enemies
 var count=enemies.size()
 for i in range(count):
  var center=1038.0 if count==1 else lerpf(845.0 if count==2 else 718.0,1197.0,float(i)/maxi(1,count-1))
  var e: Dictionary=enemies[i]
  var panel=transparent_button("EnemyPanel%d" % i,Rect2(center-120,170,240,300),guarded(func():host.game.select_target(i);host.message="目标已锁定："+e.name;host.commit()),design)
  panel.disabled=e.hp<=0
  panel.mouse_filter=Control.MOUSE_FILTER_STOP
  var emblem=host.Sigil.new()
  emblem.name="ExistingEnemyRepresentation"
  emblem.tint=host.GOLD if e.boss else host.GREEN
  emblem.boss=e.boss
  emblem.mouse_filter=Control.MOUSE_FILTER_IGNORE
  mount(emblem,Rect2(25,18,190,184),panel)
  if e.hp<=0: panel.modulate=Color(0.55,0.55,0.55)
  var label_plate=plate("name_plate","EnemyNamePlate",Rect2(26,201,188,49),panel,false)
  label_plate.z_index=3
  add_layer_shadows(label_plate)
  text(e.name,Rect2(29,203,182,43),24,INK,true,panel).z_index=4
  var hp=Health.new()
  hp.name="EnemyHealth%d" % i
  hp.mouse_filter=Control.MOUSE_FILTER_IGNORE
  mount(hp,Rect2(12,251,216,48),panel)
  hp.set_health(e.hp,e.max_hp)
  var intent=host.game.visible_intent_text(e) if e.hp>0 else "已击败"
  var bubble=Control.new()
  bubble.name="IntentBubble"
  bubble.mouse_filter=Control.MOUSE_FILTER_IGNORE
  mount(bubble,Rect2(35,-54,170,92),panel)
  sprite("intent_bubble","IntentBackplate",Rect2(0,0,170,92),bubble,true)
  var intent_label=text(intent,Rect2(10,5,150,58),23,Color("a52d13"),true,bubble)
  intent_label.name="EnemyIntent%d" % i
  panel.tooltip_text=intent
  if not host.game.shows_intents(): intent_label.add_theme_color_override("font_color",host.MUTED)
  if e.hp>0 and e.get("frozen",0)==0 and e.get("stunned",0)==0 and host.game.shows_intents():
   var action=host.game.intent_for(e)
   var icon="swords" if action.type=="attack" else ("shield" if action.type=="defend" else "strength")
   sprite(icon,"IntentIcon",Rect2(20,18,40,40),bubble)
   intent_label.text=(str(host.game.attack_value(e,action))+("×%d" % action.hits if action.hits>1 else "")) if action.type=="attack" else "+%d" % action.amount
   if action.type=="defend": intent_label.add_theme_color_override("font_color",Color("075c9f"))
   intent_label.add_theme_font_size_override("font_size",34)
   intent_label.position.x=61
   intent_label.size.x=88
  var statuses=[]
  for pair in [["block","护甲"],["poison","毒"],["weak","虚弱"],["vulnerable","易伤"],["strength","力量"],["frozen","冰冻"],["stunned","眩晕"],["mark_turns","标记"]]:
   if e.get(pair[0],0)>0: statuses.append("%s %d" % [pair[1],e[pair[0]]])
  var status_copy=text(" · ".join(statuses),Rect2(2,300,236,22),15,CREAM,false,panel)
  status_copy.name="EnemyStatuses%d" % i
  if host.game.s.target==i and e.hp>0:
   var ring=NinePatchRect.new()
   ring.name="SelectedTargetRing"
   ring.texture=texture("target_ring")
   ring.patch_margin_left=roundi(ring.texture.get_width()*0.34)
   ring.patch_margin_right=ring.patch_margin_left
   var ratio=52.0/ring.texture.get_height()
   panel.add_child(ring)
   ring.position=Vector2(0,165)
   ring.scale=Vector2(ratio,ratio)
   ring.size=Vector2(240,52)/ratio
   ring.mouse_filter=Control.MOUSE_FILTER_IGNORE
   add_layer_shadows(ring)
func build_hero():
 var s: Dictionary=host.game.s
 var player=Control.new()
 player.name="HeroPanel"
 player.mouse_filter=Control.MOUSE_FILTER_IGNORE
 mount(player,Rect2(0,540,348,360))
 var health=Health.new()
 health.name="HeroHealth"
 health.show_heart=true
 mount(health,Rect2(16,42,310,68),player)
 health.set_health(s.hp,s.max_hp)
 var armor=transparent_button("ArmorBadge",Rect2(16,114,151,56),guarded(func():show_info("角色状态",full_status())),player)
 plate("cream_plate","ArmorBackplate",Rect2(0,0,151,56),armor,true)
 sprite("shield","ArmorIcon",Rect2(8,9,34,36),armor)
 text("护甲",Rect2(42,4,59,46),23,INK,true,armor)
 text(str(s.block),Rect2(101,4,44,46),30 if s.block<100 else (22 if s.block<1000 else 17),Color("075e92"),false,armor).name="ArmorValue"
 var lines: Array=host.battle_view_component.active_status_lines(s)
 for i in range(mini(3,lines.size())):
  var slot=transparent_button("HeroStatus%d" % i,Rect2(174+i*53,114,48,55),guarded(func():show_info("角色状态",full_status())),player)
  slot.tooltip_text=lines[i]
  sprite("status_slot","StatusSlot",Rect2(0,0,48,55),slot,true)
  sprite("strength" if "力量" in lines[i] else ("spiral" if "反伤" in lines[i] else "boots"),"StatusIcon",Rect2(6,8,34,35),slot)
  var compact_value=lines[i].get_slice(" ",1)
  text(compact_value,Rect2(27,27,19,22),16,CREAM,false,slot)
 energy=Energy.new()
 energy.name="HeroEnergy"
 mount(energy,Rect2(7,182,166,166),player)
 last_energy=int(host.get_meta("battle_energy",s.energy))
 energy.set_energy(s.energy,s.energy_max,s.energy<last_energy)
 host.set_meta("battle_energy",s.energy)
 var potion=Potion.new()
 potion.name="BattlePotion"
 mount(potion,Rect2(172,194,162,94),player)
 potion.set_state(s.potions,host.Data.REWARD.potion_heal,s.hp,s.max_hp,host.busy)
 potion.use_requested.connect(guarded(host.use_battle_potion))
 var scroll=ScrollContainer.new()
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 mount(scroll,Rect2(177,294,155,50),player)
 var summary=host.paragraph("\n".join(lines),14,CREAM)
 summary.name="HeroStatuses"
 summary.visible=not lines.is_empty()
 summary.tooltip_text=full_status()
 summary.mouse_filter=Control.MOUSE_FILTER_PASS
 scroll.add_child(summary)
func full_status() -> String:
 var lines: Array=host.battle_view_component.active_status_lines(host.game.s)
 return "当前护甲 %d\n%s" % [host.game.s.block,"\n".join(lines)]
func build_actions():
 var actions=Control.new()
 actions.name="BattleActions"
 actions.mouse_filter=Control.MOUSE_FILTER_IGNORE
 mount(actions,Rect2(1328,505,272,395))
 for i in range(3):
  var entry=[["抽牌堆","DrawPile","draw",host.game.s.draw],["弃牌堆","DiscardPile","discard",host.game.s.discard],["本场移除","ExhaustPile","exile",host.game.s.exhaust]][i]
  var button=transparent_button(entry[1],Rect2(20,34+i*67,234,60),guarded(func():host.show_pile("抽牌堆 · 按名称排列" if entry[1]=="DrawPile" else entry[0],entry[3])),actions)
  sprite("v5/"+entry[2]+"_fixed","CombinedPileButton",Rect2(0,0,234,60),button,true)
  text(str(entry[3].size()),Rect2(186,3,35,51),29,Color("c22b15"),false,button).name="PileCount"
 var end=transparent_button("EndTurn",Rect2(7,241,255,146),guarded(host.end_player_turn),actions)
 sprite("v5/end_fixed","EndTurnArtwork",Rect2(0,0,255,146),end,true)
func build_hand():
 var hand=Hand.new()
 hand.setup(host)
 mount(hand,Rect2(350,505,970,340))
 hand.z_index=10
 var info=transparent_button("HandInfo",Rect2(610,831,380,59),guarded(func():show_info("手牌","手牌 %d/%d\n回合结束保留手牌。" % [host.game.s.hand.size(),host.Data.CONFIG.hand_limit])),design)
 plate("cream_plate","HandInfoBackplate",Rect2(0,0,380,59),info,true)
 sprite("draw","HandInfoIcon",Rect2(12,10,36,37),info)
 text("手牌 %d/%d（本回合保留手牌）" % [host.game.s.hand.size(),host.Data.CONFIG.hand_limit],Rect2(48,4,322,48),21,INK,true,info)
func build_log():
 log_window=LogWindow.new()
 log_window.name="BattleRecordWindow"
 log_window.compact_height=147.0
 log_window.expanded_height=414.0
 mount(log_window,Rect2(1324,86,272,147))
 log_window.z_index=25
 log_window.set_entries(host.game.s.log)
 log_window.expanded_changed.connect(func(value):host.set_meta("battle_log_expanded",value))
 log_window.set_expanded(host.get_meta("battle_log_expanded",false),false)

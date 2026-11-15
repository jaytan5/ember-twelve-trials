extends "AssetControl.gd"
signal expanded_changed(value: bool)
var expanded=false
var header: Button
var body: Control
var frame: NinePatchRect
var entries: VBoxContainer
var animation: Tween
var stored_lines: Array=[]
var authored_layout=false
var log_scroll: ScrollContainer
@export var compact_height=153.0
@export var expanded_height=335.0
func _ready():
 if has_node("LogWindowFrame"):
  authored_layout=true
  frame=get_node("LogWindowFrame")
  body=get_node("LogBody")
  entries=get_node("LogBody/LogScroll/LogEntries")
  log_scroll=get_node("LogBody/LogScroll")
  log_scroll.get_v_scroll_bar().changed.connect(func(): call_deferred("scroll_to_latest"))
  header=get_node("LogToggle")
  preload("PressFeedback.gd").attach(header)
  compact_height=size.y
  header.pressed.connect(func(): set_expanded(not expanded))
  resized.connect(layout_window)
  return
 custom_minimum_size=Vector2(240,compact_height)
 frame=NinePatchRect.new()
 frame.name="LogWindowFrame"
 frame.texture=texture("v4/log")
 frame.patch_margin_left=roundi(frame.texture.get_width()*0.1)
 frame.patch_margin_right=roundi(frame.texture.get_width()*0.09)
 frame.patch_margin_top=roundi(frame.texture.get_height()*0.43)
 frame.patch_margin_bottom=roundi(frame.texture.get_height()*0.15)
 frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
 add_child(frame)
 add_layer_shadows(frame)
 body=Control.new()
 body.name="LogBody"
 body.mouse_filter=Control.MOUSE_FILTER_IGNORE
 add_child(body)
 body.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var scroll=ScrollContainer.new()
 log_scroll=scroll
 scroll.name="LogScroll"
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 body.add_child(scroll)
 scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 scroll.offset_left=23
 scroll.offset_top=60
 scroll.offset_right=-19
 scroll.offset_bottom=-18
 entries=VBoxContainer.new()
 entries.name="LogEntries"
 entries.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 scroll.add_child(entries)
 scroll.get_v_scroll_bar().changed.connect(func(): call_deferred("scroll_to_latest"))
 header=Button.new()
 header.name="LogToggle"
 header.text="战斗记录"
 header.add_theme_font_override("font",game_font())
 header.add_theme_font_size_override("font_size",27)
 header.add_theme_color_override("font_color",Color("fff0d0"))
 Typography.apply(header,Color("fff0d0"))
 for key in ["normal","hover","pressed","focus"]: header.add_theme_stylebox_override(key,StyleBoxEmpty.new())
 add_child(header)
 header.pressed.connect(func(): set_expanded(not expanded))
 resized.connect(layout_window)
 size.y=compact_height
 layout_window()
func layout_window():
 if not is_instance_valid(frame): return
 var factor=size.x/frame.texture.get_width()
 frame.scale=Vector2(factor,factor)
 frame.size=size/factor
 sync_layer_shadows(frame)
 call_deferred("scroll_to_latest")
 if not authored_layout:
  header.position=Vector2(33,0)
  header.size=Vector2(180,57)
func set_expanded(value: bool, animate: bool = true):
 expanded=value
 header.text="" if header.has_node("LogTitle") else "战斗记录"
 var arrow=header.get_node_or_null("FoldArrow")
 if arrow: arrow.rotation=PI if value else 0.0
 header.tooltip_text="收起战斗记录" if value else "展开战斗记录"
 if is_instance_valid(animation): animation.kill()
 var height=expanded_height if value else compact_height
 if animate:
  animation=create_tween()
  animation.tween_property(self,"size:y",height,0.24)
  animation.finished.connect(scroll_to_latest)
 else: size.y=height
 render_lines()
 expanded_changed.emit(value)
func set_entries(lines: Array):
 stored_lines=lines.slice(maxi(0,lines.size()-35))
 render_lines()
func render_lines():
 for node in entries.get_children():
  entries.remove_child(node)
  node.queue_free()
 var shown=stored_lines if expanded else stored_lines.slice(maxi(0,stored_lines.size()-2))
 for line in shown:
  var label=Label.new()
  label.text="• "+str(line)
  label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART if expanded else TextServer.AUTOWRAP_OFF
  label.text_overrun_behavior=TextServer.OVERRUN_NO_TRIMMING if expanded else TextServer.OVERRUN_TRIM_ELLIPSIS
  label.clip_text=not expanded
  label.tooltip_text=str(line)
  label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  label.add_theme_font_override("font",game_font(true))
  label.add_theme_font_size_override("font_size",18)
  label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
  var paragraph=TextParagraph.new()
  paragraph.width=maxf(60,size.x-42)
  paragraph.add_string(label.text,game_font(true),18)
  label.custom_minimum_size.y=maxf(28,paragraph.get_size().y) if expanded else 28.0
  label.add_theme_color_override("font_color",Color("482109"))
  Typography.apply(label,Color("482109"))
  label.add_theme_color_override("font_shadow_color",Color.TRANSPARENT)
  label.add_theme_constant_override("shadow_offset_x",0)
  label.add_theme_constant_override("shadow_offset_y",0)
  entries.add_child(label)
 call_deferred("scroll_to_latest")

func scroll_to_latest() -> void:
 if is_instance_valid(log_scroll):
  log_scroll.scroll_vertical = int(log_scroll.get_v_scroll_bar().max_value)

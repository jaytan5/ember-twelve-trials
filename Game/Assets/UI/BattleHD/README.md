# 战斗 UI V11 · 手牌区域匹配木托

2026-11-14 实装，`tray.png` 原图保持不变。

- 手牌控件横向范围扩大至 x340–1340，居中于木托中间凹槽 x840；取消旧的偏左 35px 与额外两侧 40px 留白。
- 排布按旋转后四角计算可用宽度；五张牌展开覆盖约 984px，十张牌使用同一范围并自然重叠。
- 卡牌底边中心沿半径 2200px 的圆弧排布，倾角沿该弧线切线计算，弧度不再随牌数突然变化。底边与木托前沿保持留白。
- 悬停时相邻卡牌仍会让位，并限制在手牌区域内；保留抬牌、拖动、取消、抽牌入场与出牌动画。
- Godot 编辑器中的五张示例牌已同步新排布。可在 `HandScroll` 的脚本导出属性中调整 `fan_radius`、`edge_padding`、`bottom_clearance` 和 `center_offset_x`。

验证：手牌交互 82/82、场景编辑 23/23、战斗实装 168/168。已查看五张、十张手牌及悬停截图。

截图：`test-results/battle-hd-installed.png`、`hand-tray-five.png`、`hand-idle-ten.png`。

修改前备份：`F:/Godot/ember-maintenance/backups/before-hand-tray-fit-20261114-213523`。

## V10 历史记录

2026-11-14 实装。使用用户自行修改的 `v4/header.png` 完整原图，未替换或编辑该图片。

- 右上角设置只显示横木条上的原有齿轮，移除额外 `SettingsIcon` / `SettingsRim`。透明按钮继续打开菜单，并通过局部着色给原图齿轮提供按下反馈。原图自带的回合框、金币栏也直接显示，取消对应重复底板。
- 小怪意图气泡的图标和数字按实际文字宽度排版，8px 间隔，组合在气泡正文区居中；双位数字不会重叠，多段或较长数字会自动收字号以适应正文宽度。图标维持等比例缩放。
- 最下方手牌统计框改为静态信息控件，点击不弹对话框。

验证：战斗实装 168/168，场景编辑 23/23。包含单怪/双怪/三怪双位数字居中、设置齿轮打开菜单、手牌框点击无弹窗、真实回合和药剂结算检查。

双位意图截图：`test-results/battle-v10-two-digit-intents.png`。

修改前备份：`F:/Godot/ember-maintenance/backups/before-battle-ui-v10-20261114-211815`。

## V8 历史记录

2026-11-14 实装，当前规则如下；下方 V7/V6 为历史记录。

- 顶部补回原 `v4/header.png` 样式的横木条。使用原图纯木纹区域和圆头区域的 AtlasTexture，独立框体、文字、图标继续保持可编辑。
- 地点、难度、天赋的图标与文字以整体宽度居中，相距 6px；图标使用等比例居中缩放。战斗场景其他图标同样保持原比例。
- 战斗记录标题右移以避开卷轴装饰；`LogToggle/LogTitle` 为独立 Label，显示实际深色文字阴影。正文取消文字阴影；`FoldArrow` 为单独 SVG 图标，展开时旋转朝上。
- 六个 buff 格子中的图标居中，数字位于格子内右下角。
- 药瓶上移至角色面板 y228，数量与恢复量使用独立固定文字区域，保持在底板内。

验证：战斗实装检查 149/149、场景编辑检查 23/23；已查看双行 buff、记录展开、四档难度及缩小窗口的实装截图。测试使用独立存档目录。

截图：`test-results/battle-v8-status-two-rows.png`、`battle-hd-installed.png`、`battle-hd-installed-log-open.png`。

修改前备份：`F:/Godot/ember-maintenance/backups/before-battle-ui-v8-20261114-165437`。

## V7 历史记录

2026-11-14 实装。打开 `Game/Scenes/Battle/BattleScreen.tscn` 编辑；运行游戏进入战斗即可查看。

- 血条外框与红色填充同步收窄，左侧安全范围为 x24–306；药瓶移至角色面板 y238，右端同样不超过 x306。
- 状态区为两行六格，直接显示六项真实状态数字，第二行与药瓶保留间隔。
- 顶部关卡、难度、路线、回合、遗物、金币和设置都是独立节点，底板、图标、文字可分别修改；不再依赖整张 header.png。
- `DifficultyDetails` 下预留 `EasyVisual`、`NormalVisual`、`HardVisual`、`LegendaryVisual` 四套外观：绿叶/绿色、盾牌/蓝色、双剑/橙红色、力量拳套/紫色；按当前难度显示。独立 ShaderMaterial 只改变绿色珐琅面，保留原金色包边。
- 遗物入口改用带金色底座的紫晶徽章，并显示实际遗物数量。
- `EndTurn/EndTurnCaption` 为独立文字节点，粗体、深棕描边、投影均可编辑；空白正常/按下底板与文字同步下压。
- 战斗记录标题 24px、正文 18px，加投影并居中；隐藏手牌操作底部小字，手牌统计框下移至 y842。
- 可点击入口使用 `PressFeedback.gd`：按下缩小并压暗，松开回弹，移出取消；药瓶反馈包含整个图文模块。手牌保持已有的抬起、放大与拖拽反馈。

验证：战斗实装 104/104、场景编辑 23/23、手牌交互 74/74，UI smoke 0 失败。已检查 1600×900、1280×720、1024×768 的布局与四档难度截图。测试使用独立存档目录。

截图：`test-results/battle-hd-installed.png`、`battle-v7-status-two-rows.png`、`battle-v7-difficulty-*.png`、`battle-hd-end-pressed.png`。

修改前备份：`F:/Godot/ember-maintenance/backups/before-battle-ui-v7-20261114-162852`。

## V6 历史记录

已实装，运行启动游戏.cmd，进入战斗即可查看。可编辑布局保存在 Game/Scenes/Battle/BattleScreen.tscn，动态绑定在同名.gd。

- 深色字：取消文字阴影，使用白色描边。浅色文字/数字：保留暖色阴影。
- 顶部关卡、难度、天赋、回合信息按底图预留区域重新居中，字号略增。回合数字保持红色。
- 状态角标直接读取状态数字，去掉药剂下方重复露出的“力量 1”文字；完整状态仍可点击护甲/图标查看。
- 遗物：木条上仅一个图标+“遗物”入口，不列出具体遗物或数量；点击打开完整说明。
- 木托：保留旧木纹与造型，只补左右边缘和左侧分隔。修改已经合并进原 Game/Assets/UI/BattleHD/v4/tray.png 并替换；场景不再放置 LeftDockBleed、RightDockBleed、LeftBayDivider 等叠加节点。
- 结束回合：原方圆体 wght900，字号49（源素材逻辑尺寸270×160），浅色字+深棕描边+阴影。end_fixed.png 为正常态，end_pressed.png 为下凹按下态；按住/释放切换真实PNG，取消点击不结算。

## 素材

- Game/Assets/UI/BattleHD/v4/tray.png：原路径直接替换。
- Game/Assets/UI/BattleHD/v6/end_fixed.png / end_pressed.png：正常 / 按下按钮。
- Game/Assets/UI/BattleHD/v6/draw_fixed.png / discard_fixed.png / exile_fixed.png：深色文字白描边。

木托原文件已备份到 F:/Godot/ember-maintenance/backups/before-battle-ui-v6-20261114-140508/Game/Assets/UI/BattleHD/v4/tray.png。

## 验证

实装检查49通过（含PNG按下切换、取消点击、真实回合结算、药剂、遗物入口、缩放和文字效果），拖牌74通过，UI smoke 0失败，反馈102通过。最终资源导入没有脚本/资源错误，仅原有Windows证书存储提示。验证使用独立测试存档目录。

实际截图：test-results/battle-hd-installed.png；按下截图：battle-hd-end-pressed.png。

## 美术制作记录

使用内置imagegen。木托本体未采用整张重绘候选：只用与原右侧同风格的独立分隔边制作局部修改，再与原纹理及边缘补齐一并渲染合并回原PNG；运行时只有这一张木托图。主体木纹保留。按下按钮基于原空白红金按钮制作，再用游戏字体合成文字。

最终生成提示的核心约束：
1. “Generate ONE isolated narrow vertical separator trim … equivalent of existing right bay upright inner golden border, mirrored for left bay … warm honey gold … transparent … no whole board, no text.”
2. “Precise button STATE edit … preserve same outline, golden border and rich red center … PRESSED DOWN / DEPRESSED state … red face sunk lower, dark warm inset contact shadow along top edge … no text, transparent PNG.”

弃用的整张木托与复杂遗物挂架候选未安装。遗物入口复用项目原有图标。


最新木托修订：以用户附件 exec-1f49bc1c-4b52-47f8-bc21-8a9eac1077cf.png 为原图直接编辑并替换 tray.png。左侧为连贯的木质内边，不使用先前细杆合成版本；运行时仍为单张PNG。详细提示词见 Game/Assets/UI/BattleHD/TRAY_EDIT.md。

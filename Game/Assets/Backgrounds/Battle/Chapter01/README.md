# 第一章战斗场景

2026-11-14 更新为用户确认的精致卡通 3D 版本，来源为项目内 `战斗场景插画/第一章_精致卡通3D_预览_v1`，该目录保留完整生成提示词。三张图采用圆润砖瓦、雕塑感植物、细腻哑光材质及柔和暖光。

- 01_bamboo_courtyard.png：第一关「竹林庭院」，后墙蓝色双扇大铁门、移至中右侧的砖砌狗窝、水井，以及明确种在院墙内侧的竹林。
- 02_brick_alley.png：第二关「砖墙窄巷」，砖墙为主、少窗的封闭窄巷。
- 03_old_street_corner.png：第三关「老街拐角」，老树与农村砖房转角。

每张 2172×800，保留 1990 年代中国农村场景主题、主要构图和前景战斗留白。所选预览图分别为 2066×761、2065×761、2066×761，使用 Godot Lanczos 重采样统一到现有画布尺寸；宽高比调整均小于 0.1%，不裁切画面。通过各关 LevelData 的 battle_background 关联；BattleScreen.tscn 中 BattleSceneBackground 提供独立横幅层，在 (0,30) 处以1600×589.32按原比例显示，沿用现有 UI 和角色站位。没有插画的关卡继续使用原背景。

本次替换前备份：F:/Godot/ember-maintenance/backups/before-chapter1-cartoon3d-20261114-233214。

验证：Godot 重新导入成功；复用现有关卡背景检查，44 项检查全部通过，覆盖第 1～3 关切换、第 4 关回退、重新渲染、背景层级、鼠标穿透及 1280×720 / 1024×768 缩放。实际运行截图保存在 `test-results/chapter1-cartoon3d-installed-*.png`，检查日志为 `test-results/chapter1-cartoon3d-backgrounds.log`。

本轮修改前备份：F:/Godot/ember-maintenance/backups/before-chapter1-800px-20261114。

修改前代码与关卡资源备份：F:/Godot/ember-maintenance/backups/before-chapter1-backgrounds-20261114。

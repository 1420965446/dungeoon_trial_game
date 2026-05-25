# 地牢试炼 V0.1 移动端冒烟验证记录

## 准备

- APK：`builds/android/dungeon_trial_v0_1_debug.apk`
- 安装命令：`powershell -ExecutionPolicy Bypass -File tools\install_android_debug.ps1`
- 多设备安装命令：`powershell -ExecutionPolicy Bypass -File tools\install_android_debug.ps1 -DeviceSerial <设备序列号>`
- 安装日志：`.godot-user/temp/android-install-check.log`
- 启动日志：`.godot-user/temp/android-launch-logcat.log`
- 日志分析命令：`powershell -ExecutionPolicy Bypass -File tools\analyze_android_launch_logs.ps1`
- 自动触控烟测：`powershell -ExecutionPolicy Bypass -File tools\run_android_touch_smoke.ps1`
- 升级面板截图烟测：`powershell -ExecutionPolicy Bypass -File tools\run_android_panel_smoke.ps1 -PanelMode upgrade`
- Boss 奖励截图烟测：`powershell -ExecutionPolicy Bypass -File tools\run_android_panel_smoke.ps1 -PanelMode boss_reward`
- 升级 / Boss 奖励面板本地回归：`tools\godot-portable\Godot_v4.6.3-stable_win64_console.exe --headless --path . --script res://tools/verify_upgrade_boss_panels.gd`
- 自动触控烟测截图：`.godot-user/temp/mobile-smoke/01_menu.png`、`02_combat_entry.png`、`03_after_touch_inputs.png`、`04_after_restart.png`
- 面板烟测截图：`.godot-user/temp/mobile-smoke/05_upgrade_panel.png`、`06_boss_reward_panel.png`
- 面板烟测会使用非增量安装，并校验启动日志中包含 `--mobile-smoke-panel=<mode>`，避免模拟器增量安装缓存导致截图落到旧 APK 或主菜单。
- 若模拟器启动后只显示黑屏，先检查 `project.godot` 是否包含 `renderer/rendering_method.mobile="gl_compatibility"`，并重新导出 APK。

## 设备信息

- 设备/模拟器：
- ADB 序列号：
- Android 版本：
- 屏幕比例：
- 验证日期：

## 必测流程

- [ ] 应用可启动到主菜单，无黑屏、闪退或明显拉伸错位。
- [ ] 角色选择可读，可进入一局。
- [ ] 第 1 波入场提示显示触控说明：左下摇杆、右下按住普攻、技能点按。
- [ ] 虚拟摇杆可连续移动，松手后角色停止。
- [ ] 攻击按钮可持续射击，技能按钮可释放主动技能。
- [ ] 底部系统手势区/导航栏不会遮挡摇杆、普攻或技能按钮。
- [ ] 暂停菜单可打开/关闭，设置项不会挡住核心按钮。
- [x] W1-W3 可完成至少一次升级选择，三张卡可读且可点。
- [ ] 多重射击/高弹道构筑能正常发射，不出现“点了攻击但无子弹”。
- [x] Boss 奖励界面可读，可选择奖励并继续下一波。
- [ ] 失败结算可读，能返回主菜单或重开。
- [ ] 最近战报/营地信息在移动端字号可读。

## 观察项

- 平均帧率/明显卡顿：
- 触控误触或遮挡：
- 文本溢出或按钮太小：
- 黑屏/渲染异常：
- 崩溃/错误日志摘要：
- 日志分析结果：

## 结论

- [ ] 通过，可继续发布准备。
- [ ] 阻塞，需先修复：

## 最近自动烟测

- `Pixel_8` x86_64 模拟器：`tools/run_android_touch_smoke.ps1 -DeviceSerial emulator-5554` 已完成主菜单、第一波战斗、触控输入和失败结算截图留档。
- 自动截图：`.godot-user/temp/mobile-smoke/01_menu.png`、`02_combat_entry.png`、`03_after_touch_inputs.png`。
- 重开截图：`.godot-user/temp/mobile-smoke/04_after_restart.png`，用于确认失败后“立即重开”可触达。
- 自动日志：`.godot-user/temp/android-touch-smoke-logcat.log`，已确认 `gl_compatibility` 渲染、无明显崩溃/ANR/渲染失败。
- 本地面板回归：`tools/verify_upgrade_boss_panels.gd` 已覆盖普通升级三卡、Boss 遗物三卡、标题/提示和选择后继续战斗。
- 面板烟测入口：`tools/run_android_panel_smoke.ps1` 已验证可用调试启动参数直达升级或 Boss 奖励面板；脚本默认使用 `adb install --no-incremental -r` 并校验面板参数，避免增量安装缓存误导截图；截图留档为 `.godot-user/temp/mobile-smoke/05_upgrade_panel.png`、`06_boss_reward_panel.png`，日志分析无明显崩溃/ANR/渲染失败。
- 面板烟测后已重新导出普通 Debug APK，确认 `export_presets.cfg` 中 `command_line/extra_args=""`，避免 APK 停留在直达面板模式。

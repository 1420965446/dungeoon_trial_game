# 地牢试炼 V0.1 发布准备清单

## 当前发布元数据

- 项目名：地牢试炼 V0.1
- 项目版本：0.1.0
- Android 包名：com.dungeontrial.v01
- Android 应用名：地牢试炼
- Android 导出路径：builds/android/dungeon_trial_v0_1.apk
- Android 架构：`arm64-v8a` 用于真机，`x86_64` 用于本机模拟器烟测。

## 已通过检查

- Godot headless 项目加载检查通过。
- 弹幕延续推荐回归检查通过：`tools/verify_projectile_followup.gd`。
- 多重射击发弹回归检查通过：`tools/verify_multishot_projectiles.gd`。
- 升级选择 / Boss 奖励面板回归检查通过：`tools/verify_upgrade_boss_panels.gd`，覆盖三卡填充、标题提示、Boss 遗物池和选择后继续战斗。
- 发布前一键基础检查入口已添加：`tools/verify_release_checks.ps1`。
- Android Debug 包安装/启动辅助入口已添加：`tools/install_android_debug.ps1`。
- Android 设备发现辅助入口已添加：`tools/list_android_devices.ps1`。
- Android 模拟器启动辅助入口已添加：`tools/start_android_emulator.ps1`。
- Android 设备/模拟器启动完成等待入口已添加：`tools/wait_android_boot.ps1`。
- Android 模拟器冒烟验证编排入口已添加：`tools/run_android_emulator_smoke_flow.ps1`。
- Android 启动日志分析入口已添加：`tools/analyze_android_launch_logs.ps1`。
- Android 自动触控烟测入口已添加：`tools/run_android_touch_smoke.ps1`。
- Android 升级 / Boss 奖励面板截图烟测入口已添加：`tools/run_android_panel_smoke.ps1`，配合 `--mobile-smoke-panel=upgrade|boss_reward` 调试启动参数直达关键构筑面板。
- 移动端冒烟验证记录模板已添加：`tools/mobile_smoke_test.md`。
- 一键基础检查会报告 Debug APK、Android SDK/ADB 和当前设备连接状态，并区分 `device` / `unauthorized` / `offline`。
- 安装脚本支持 `-DeviceSerial`，多设备环境可明确选择目标设备。
- Android 导出预设已从临时占位信息改为 V0.1 可追踪信息。
- Android 导出预设已启用 `x86_64`，避免本机模拟器安装时报 `INSTALL_FAILED_NO_MATCHING_ABIS`。
- Android debug APK 导出复验通过：`builds/android/dungeon_trial_v0_1_debug.apk`，约 56.6 MiB，已完成调试签名和 APK 校验。
- `Pixel_8` x86_64 模拟器安装/启动烟测已通过，logcat 未发现明显崩溃、ANR 或安装失败模式。
- Android 模拟器黑屏风险已修复：移动端导出显式使用 `gl_compatibility`，避免本机 x86_64 模拟器走 Vulkan 时出现黑帧和 `QueuePresentKHR failed`。
- `Pixel_8` 截图留档已覆盖主菜单、第一波战斗 HUD/触控提示、失败结算：`.godot-user/temp/mobile-smoke/after_render_fix.png`、`combat_after_start.png`、`combat_after_touch_inputs.png`。
- 自动触控烟测脚本已完整通过：`tools/run_android_touch_smoke.ps1` 可启动游戏、进入第 1 波、执行触控移动/普攻/技能、失败后点击立即重开，并留存截图与 logcat；日志分析无明显崩溃/ANR/渲染失败。
- Android 面板截图烟测已通过：`tools/run_android_panel_smoke.ps1 -PanelMode upgrade` 与 `-PanelMode boss_reward` 均可重新导出带调试参数的 APK、安装、直达关键面板并留存截图；完成后已重新导出普通 Debug APK，避免构建产物停留在烟测直达模式。
- 升级 / Boss 奖励面板截图已留档：`.godot-user/temp/mobile-smoke/05_upgrade_panel.png`、`.godot-user/temp/mobile-smoke/06_boss_reward_panel.png`。
- 主菜单详细战报已显示项目版本和存档诊断。

## 当前导出状态

- Android debug/release 导出模板已存在。
- Godot 编辑器设置中的 Java SDK 与 Android SDK 路径已存在。
- Debug APK 可导出并通过 Godot 校验。
- Pixel_8 x86_64 模拟器可安装、启动并正常显示主菜单和战斗 HUD。
- 发布签名策略仍需确认；当前 debug APK 使用本地 debug keystore，不应直接作为正式商店包发布。

## 复验命令

```powershell
powershell -ExecutionPolicy Bypass -File tools\verify_release_checks.ps1
```

```powershell
tools\godot-portable\Godot_v4.6.3-stable_win64_console.exe --headless --path . --log-file D:\Godot\.godot-user\temp\headless-check.log --quit
```

```powershell
tools\godot-portable\Godot_v4.6.3-stable_win64_console.exe --headless --path . --script res://tools/verify_projectile_followup.gd
```

```powershell
tools\godot-portable\Godot_v4.6.3-stable_win64_console.exe --headless --path . --script res://tools/verify_upgrade_boss_panels.gd
```

```powershell
tools\godot-portable\Godot_v4.6.3-stable_win64_console.exe --headless --path . --export-debug Android builds\android\dungeon_trial_v0_1_debug.apk --log-file D:\Godot\.godot-user\temp\android-export-check.log
```

```powershell
powershell -ExecutionPolicy Bypass -File tools\install_android_debug.ps1
```

```powershell
powershell -ExecutionPolicy Bypass -File tools\list_android_devices.ps1
```

```powershell
powershell -ExecutionPolicy Bypass -File tools\start_android_emulator.ps1 -List
```

```powershell
powershell -ExecutionPolicy Bypass -File tools\start_android_emulator.ps1 -AvdName Pixel_8
```

```powershell
powershell -ExecutionPolicy Bypass -File tools\run_android_emulator_smoke_flow.ps1 -AvdName Pixel_8
```

```powershell
powershell -ExecutionPolicy Bypass -File tools\wait_android_boot.ps1
```

```powershell
powershell -ExecutionPolicy Bypass -File tools\install_android_debug.ps1 -DeviceSerial <设备序列号>
```

```powershell
powershell -ExecutionPolicy Bypass -File tools\analyze_android_launch_logs.ps1
```

```powershell
powershell -ExecutionPolicy Bypass -File tools\run_android_touch_smoke.ps1
```

```powershell
powershell -ExecutionPolicy Bypass -File tools\run_android_panel_smoke.ps1 -PanelMode upgrade
```

```powershell
powershell -ExecutionPolicy Bypass -File tools\run_android_panel_smoke.ps1 -PanelMode boss_reward
```

## 发布前仍需确认

- 按 `tools/mobile_smoke_test.md` 完成更长一轮手动触控验证，重点覆盖真实流程中的升级点击、Boss 奖励点击、结算重开和 10-15 分钟连续体验。
- 确认最终签名策略，避免使用临时 debug 签名发布。
- 补齐商店页基础素材：图标、截图、短描述、长描述、隐私说明。
- 至少完成一轮 10-15 分钟实机单局验证，覆盖开始、升级、Boss 奖励、失败结算和重开。

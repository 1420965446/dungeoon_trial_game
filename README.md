# 地牢试炼 V0.1

一款使用 Godot 4 制作的 2D 地牢试炼游戏。玩家在地牢中移动、射击、释放技能，抵御敌人波次并通过升级和 Boss 奖励强化构筑。

## 项目信息

- 项目名：地牢试炼 V0.1
- 当前版本：0.1.0
- 引擎版本：Godot 4.6
- 主场景：`res://scenes/menu/Menu.tscn`
- Android 包名：`com.dungeontrial.v01`

## 目录结构

```text
assets/   游戏美术和导入资源
scenes/   Godot 场景文件
scripts/  游戏逻辑脚本
tools/    发布、验证和 Android 烟测辅助脚本
```

## 运行项目

1. 安装 Godot 4.6 或兼容版本。
2. 使用 Godot 打开本目录中的 `project.godot`。
3. 点击运行，默认会从主菜单场景启动。

## 操作方式

- 移动：`W` / `A` / `S` / `D`
- 普攻：鼠标左键
- 技能：`Space`
- 暂停：`Esc`
- 重开：`R`

## Android 导出

项目已包含 Android 导出预设，默认导出路径为：

```text
builds/android/dungeon_trial_v0_1.apk
```

发布前请确认正式签名策略，不要直接使用本地 debug 签名包作为商店正式包。

## 验证命令

基础发布检查：

```powershell
powershell -ExecutionPolicy Bypass -File tools\verify_release_checks.ps1
```

关键玩法回归检查：

```powershell
tools\godot-portable\Godot_v4.6.3-stable_win64_console.exe --headless --path . --script res://tools/verify_projectile_followup.gd
tools\godot-portable\Godot_v4.6.3-stable_win64_console.exe --headless --path . --script res://tools/verify_multishot_projectiles.gd
tools\godot-portable\Godot_v4.6.3-stable_win64_console.exe --headless --path . --script res://tools/verify_upgrade_boss_panels.gd
```

Android 安装和烟测脚本位于 `tools/` 目录，可参考 `RELEASE_CHECKLIST.md` 和 `tools/mobile_smoke_test.md`。

## 发布状态

当前 V0.1 已完成 Godot headless 加载检查、关键玩法回归检查、Android debug 导出和模拟器基础烟测。发布前仍建议进行 10-15 分钟真机体验验证，并补齐商店页素材、隐私说明和正式签名配置。

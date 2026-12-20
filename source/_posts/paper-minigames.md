---
title: Paper Minigames：面向 Minecraft Paper 26.3 的小游戏插件合集
date: 2026-12-20 17:24:00
description: 包含 MinigameArena、Minecart Explode、TNT Run 与 Shovel War 四个独立 Gradle 项目的 Minecraft Paper 26.3 小游戏插件合集。
categories:
  - 项目
  - 游戏开发
tags:
  - Minecraft
  - Paper
  - 插件开发
  - 开源项目
---

**Paper Minigames** 是一套面向 Minecraft Java 版 **Paper 26.3** 的小游戏插件合集。由宿主插件 **MinigameArena** 统一负责组织赛事和管理克隆地图，其余三个玩法插件各自提供局内机制，每个目录都是独立的 Gradle 项目。

<!-- more -->

## 仓库入口

- **GitHub 仓库**：[https://github.com/TinxG/paper-minigames](https://github.com/TinxG/paper-minigames)

## 插件组成

| 插件（附使用手册） | 当前源码版本 | 构建产物 | 职责 |
| :--- | :--- | :--- | :--- |
| [MinigameArena](https://github.com/TinxG/paper-minigames/blob/main/minigame_arena/README.md) | `2.2.4` | `minigame-arena-2.2.4.jar` | 大厅菜单、名单、Multiverse 地图克隆、倒计时、旁观和计分 |
| [Minecart Explode](https://github.com/TinxG/paper-minigames/blob/main/minecart_explode_plugin/README.md) | `1.1.0` | `minecart-explode-plugin-1.1.0.jar` | TNT 矿车发射、加速、引信和对战装备 |
| [TNT Run](https://github.com/TinxG/paper-minigames/blob/main/tnt_run/README.md) | `1.2.3` | `tnt-run-1.2.3.jar` | 沙子、砂砾和红沙的踩踏下落、死亡高度和方块保护 |
| [Shovel War](https://github.com/TinxG/paper-minigames/blob/main/shovel_war/README.md) | `1.0.2` | `shovel-war-1.0.2.jar` | 固定钻石铲、雪块挖掘规则和死亡高度 |

## 从源码构建

需要安装 **JDK 25**（Wrapper 使用 Gradle `9.9.1`，首次构建需联网获取依赖）。在仓库根目录执行：

```powershell
# Windows PowerShell
$projects = 'minigame_arena', 'minecart_explode_plugin', 'tnt_run', 'shovel_war'
foreach ($project in $projects) {
    & "./$project/gradlew.bat" -p $project clean build
    if ($LASTEXITCODE -ne 0) { throw "构建失败 $project" }
}
```

Linux / macOS：

```sh
set -e
for project in minigame_arena minecart_explode_plugin tnt_run shovel_war; do
    "./$project/gradlew" -p "$project" clean build
done
```

各个模块的 JAR 产物输出在各自的 `build/libs/` 目录下，`build` 同时会运行宿主已有的 JUnit 测试。

## 快速部署流程

1. 使用 **Java 25** 启动 Paper 26.3，并安装 **Multiverse-Core**（支持宿主管理与克隆地图）。可选装 PlaceholderAPI 与 TAB 配置计分板。
2. 停服备份原有配置与模板世界，将四个 JAR 放入 `plugins/`（每个插件仅保留一个版本）。
3. 重启后运行 `/plugins` 确认启用。MinigameArena 在 Bukkit 中的插件名为 `DuelArena`，配置位于 `plugins/DuelArena/config.yml`。
4. 在大厅返回点执行 `/duel setlobby`，用 Multiverse 加载模板世界并按各手册配置出生点、旁观点和玩法参数。
5. 使用 `/minigame validate` 检查配置，通过大厅回响指南针或 `/minigame join <游戏> <在线玩家>` 报名，再用 `/minigame start <游戏>` 开局；游戏 ID 为 `minecart_explode`、`tnt_run`、`shovel_war`。

> 如果只需要基础玩法，也可以单独安装某个玩法 JAR，在测试世界中使用对应手册里的管理命令操作。

## 常见问题排查

- **启动报 Java 版本错误**：检查启动脚本实际调用的 `java -version` 是否为 25。
- **开局失败或无法克隆地图**：确认 Multiverse-Core、模板世界和对应玩法插件都已启用，执行 `/minigame validate <游戏>`。
- **TNT Run / Shovel War 未触发**：在克隆世界执行 `/tntrun status` 或 `/shovelwar status`，确认参赛者处于生存模式。
- **计分侧边栏闪烁或被覆盖**：在宿主原版侧边栏和 TAB 侧边栏之间只启用一种。

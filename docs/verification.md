# 首期验证记录

## 环境与结果

- 环境：Windows x64，Steam《铁锈战争》1.15（构建 `9902063`），单机；上游正式版 RFL `0.5.5`、RFL API `0.3.28`。模板用 JDK 17 编译，输出 Java 13 字节码（主版本号 `57`），游戏用自带的 Java 运行。
- 安装：从 [RFL 官方发布件](https://github.com/DXENDBucket/Rusted-Fabric-Loader/releases/tag/v0.5.5) 中取核心 `fabric-libs`、`rusted-fabric-loader` 和 API 的 `javamods`，仅布置到隔离副本。用[安装指南的命令行入口](install.md#命令行启动)进入主菜单；为便于观察，测试还加了窗口尺寸和静音参数。图形安装器、启动器 EXE、备用 BAT 和 Steam 按钮未实测。
- 指纹：正式游戏和测试副本的 `game-lib.jar` 均为 `8a550a37e2d8a5430866090d4e7d5892f9010b47f52a5a09350fc66c620deec9`；实际加载的 API JAR 为 `46d94aef5a4d139ecf279be3531892e0cd10cf8f85ddc5fdbaaf575de7704485`。安装器指纹见[安装指南](install.md)。

| 验收项 | 观察结果 |
| --- | --- |
| 从干净目录编译 | 生成了 `rfl-starter-example.jar`，根目录含 `fabric.mod.json`，并有 `starter/ExampleMod.class`。 |
| 模板实机加载 | 装模板时，初始化日志出现 1 次；不装模板时出现 0 次。两次都进了主菜单。 |
| 原版模组共存 | 原版模组页识别 `AbyssStars 深渊星辰 0.8.1`；可禁用、重新启用并重载。Java 模组继续工作。 |
| 游戏就绪和单位类型 | `GAME_READY` 收到后可读清单。该 `.rwmod` 关闭时有 173 种单位，开启时有 818 种，增加的 645 种归属该模组。清单统计的是类型，不是场上单位。 |
| 地图开始 | `AFTER_CURRENT_MAP_STARTED` 在主菜单背景记录 `menu`，在实际打开的单人战役「分水岭河」记录 `normal`。 |
| 回到原版 | 保留同一副本里的 RFL 文件及 `javamods`，切换到原版 Java 入口并进入主菜单。日志有 `Init completed`，无 Fabric 加载和模板初始化标记，界面上也没有 Java 模组按钮。 |

## 原版重载候选验证

RFL 的 `ModResourceReloadEvents.AFTER_RELOAD` 表示一轮资源刷新结束。为核实它和原版菜单重载的关系，本地测试模组做了两件事：注册一个真正读取并应用 `probe.txt` 的资源处理器；用 Mixin（在游戏方法指定位置插入一小段代码）记录原版 `Mods.reloadModData()V` 的进入和正常返回。这个方法在命名映射中属于 `ModsScript`。测试钩子只读单位清单和写日志。

| 在界面做什么 | 原版菜单完成次数 | 清单或资源结果 |
| --- | ---: | --- |
| 正常启动，未点重载 | 0 | 启动会刷新资源。 |
| 取消勾选原版模组，保存，关闭提示，再点 `Reload` | 1 | 818 → 173；菜单进入到返回之间收到 4 次资源刷新完成通知。 |
| 不改勾选状态，再点 `Reload` | 1 | 173 → 173；期间收到 4 次资源刷新完成通知。 |
| 勾选原版模组，再点 `Reload` | 1 | 173 → 818；期间收到 4 次资源刷新完成通知。 |
| 单机关卡中用暂停菜单返回主菜单（仍显示「继续」），进「模组」页点 `Reload`，在结束当前对局的确认框里点「取消」 | 0 | 日志记录了打开、关闭确认，没有进入原版重载方法。 |
| 单独启动一轮并加装上游可选组件 Java Mod Menu `0.3.0`，进入「Java模组」点「重新加载单位/资源」 | 0 | 调用 RFL 的 `DevelopmentReloads.reloadInPlace()`；收到 1 次 `MANUAL` 资源刷新完成，1 个处理器成功，失败数 0。 |

完成行读到的是更新后的清单；「正常返回」只表示原版走完了这次操作，不保证每个模组都没有警告。例如，本次样本模组本身有原版报出的重复键警告。上表的资源次数只统计进入与返回之间，保存等动作也可以在这段之外触发资源刷新。

**最小上游建议：** 如果作者需要对外开放「原版菜单重载完成」这个信号，可以在现有原版菜单方法正常返回时，用 RFL 已有的 `RustedFabricEvent` 发一条通知。保留原版重载流程，不从资源重建去推算点击次数。这个建议已用本地钩子验证，尚未加入公开 API，也不影响使用首期入门包。

## 复核线索

本地项目的 `build/rfl-starter-verification/` 保存了 `start-test.ps1`、`reload-probe/` 和 `logs/`。这些测试材料不在入门包里。主要信号如下：

| 日志文件 | 可核对的信号 |
| --- | --- |
| `rfl-no-template.log`、`rfl-with-template.log` | `[RFL Starter] Example initialized.` 分别出现 0、1 次。 |
| `rfl-reload-candidate.log` | `GAME_READY`、`AFTER_CURRENT_MAP_STARTED`、三对 `MENU_BEGIN` / `MENU_END`，以及真实关卡中的取消确认。 |
| `rfl-development-reload.log` | `RESOURCE_END reason=MANUAL failures=0`，无 `MENU_BEGIN` 或 `MENU_END`。 |
| `vanilla-fallback.log` | 原版 `Init completed`，无 RFL 测试标记。 |

本次使用官方发布件，未修改上游源码，未运行上游 Gradle `check` 或 `verifyDistribution`。未验证联机、Android、逐局结束回调或帧率表现。

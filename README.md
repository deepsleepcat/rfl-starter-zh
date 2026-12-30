# 铁锈战争代码模组中文入门包

想给《铁锈战争》加上原版模组难以实现的功能？从这里的空白 Java 模组开始。入门包包含中文安装说明、接口清单和可编译的模板，适合第一次写代码模组的作者。

代码模组加载器 [Rusted Fabric Loader（RFL）](https://github.com/DXENDBucket/Rusted-Fabric-Loader) 由 **EndXiom-WaterBucket** 开发。本仓库维护中文资料和起步模板。加载器请从 [RFL 0.5.5 官方发布页](https://github.com/DXENDBucket/Rusted-Fabric-Loader/releases/tag/v0.5.5) 获取；游戏和加载器均不随仓库分发。

## 从哪里开始

1. [安装、启动与回到原版](docs/install.md)：先确认 RFL 能运行。
2. [编译第一个代码模组](docs/quickstart.md)：用 [Java 模组模板](template/) 生成 `.jar`，放进 `javamods`，启动游戏确认初始化日志。
3. [查看可用接口](docs/capabilities.md)：了解何时能读到单位类型、如何判断地图开局，以及现有接口的边界。

已验收范围：**Windows x64、Steam《铁锈战争》1.15（构建 9902063）、单机、RFL 0.5.5 + API 0.3.28**。原版 `.rwmod` 仍由游戏的原版模组菜单管理。具体实测路径和限制见[验证记录](docs/verification.md)。

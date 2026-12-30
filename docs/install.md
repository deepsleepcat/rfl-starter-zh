# 安装与回到原版

本入门包的验证范围：Windows x64、Steam《铁锈战争》1.15（构建 9902063）、单机，**RFL 0.5.5 + RFL API 0.3.28**。RFL 和游戏由各自的原作者提供，本入门包不含游戏或加载器安装包。

## 安装官方 RFL

1. 在 Steam 的《铁锈战争》管理菜单里选择「浏览本地文件」，确认游戏目录里有 `game-lib.jar` 和 `jvm64\bin\java.exe`。想先试用时，可准备一份游戏副本，安装时明确选择副本目录。
2. 从 [RFL 0.5.5 官方发布页](https://github.com/DXENDBucket/Rusted-Fabric-Loader/releases/tag/v0.5.5) 下载 `Rusted-Fabric-Installer-0.5.5-Windows-x64-EndXiom-self-signed.exe`。可在 PowerShell 里比较下载件的 SHA-256（文件指纹）：

   ```powershell
   Get-FileHash -Algorithm SHA256 '.\Rusted-Fabric-Installer-0.5.5-Windows-x64-EndXiom-self-signed.exe'
   ```

   本次验证的该资产指纹：`d6e3b269200eb2b428ad1dc350246cb82f1cc39a1c74d6b7d38be791a807ca37`。这是作者自签名的安装器。若来源、指纹不符，或系统阻止运行，先停下来核对来源和提示；不要修改系统安全设置。Java 模组可以运行代码，只装你信任的模组。
3. 按[上游 Windows 安装说明](https://github.com/DXENDBucket/Rusted-Fabric-Loader/blob/v0.5.5/installer/windows/README.md)选择游戏目录。做最小安装时保留 **Rusted Fabric API**，取消可选的 Java Mod Menu、Performance Profiler 等组件。若装到隔离副本，明确选中该副本，并取消「创建桌面快捷方式」，避免影响现有快捷方式。安装后从游戏目录里的 `RustedFabricLauncher.exe` 启动；上游另有备用的 `run-rusted-fabric.bat`。
4. Java 模组 `.jar` 放 `javamods`；原版 `.rwmod` 仍由游戏原版模组菜单管理。RFL 用来加载给《铁锈战争》写的 Java 模组。

安装完成后，可以按[中文入门教程](quickstart.md)编译并运行第一个模组。

## 命令行启动

如果想在 PowerShell 里直接看到初始化日志，可以在**已经安装好核心和 API 的游戏目录**运行下面这条与上游备用启动脚本同类的命令。它使用游戏自带的 64 位 Java，不传 `-steam`，本指南只用于单机。

```powershell
Set-Location -LiteralPath 'D:\Games\Rusted Warfare'
& '.\jvm64\bin\java.exe' '-Xmx1000M' '-Dfile.encoding=UTF-8' '-Djava.library.path=.' -cp 'fabric-libs/*;rusted-fabric-loader/rusted-fabric-loader-0.5.5.jar' net.fabricmc.loader.impl.launch.knot.KnotClient
```

找不到启动主类时，检查是不是在游戏根目录、`fabric-libs` 和 `rusted-fabric-loader` 是否都在。遇到缺少 `rusted_fabric_api` 的提示，检查 `javamods\rusted-fabric-api-0.3.28.jar`。不要把依赖 JAR 放去原版 `mods\units`。

## 回到原版

退出 RFL 后，用 Steam 的原版启动入口。独立副本里也可以在游戏根目录运行原版 `fallback64.bat`（如果复制了该文件），或用原版入口启动：

```powershell
Set-Location -LiteralPath 'D:\Games\Rusted Warfare'
& '.\jvm64\bin\java.exe' '-Xmx1000M' '-Dfile.encoding=UTF-8' '-Djava.library.path=.' -cp 'game-lib.jar;libs/*' com.corrodinggames.rts.java.Main
```

这是切换启动方式，不会删除你的模组或设置。安装器管理的文件清单在 `rusted-fabric-loader\install-manifest.json`，不要为停用 RFL 就删除整个游戏目录或原版模组目录。

本次用官方发布件里的核心文件和 API 手工布置游戏副本，实测了上述两条 PowerShell 启动路径。图形安装器、启动器 EXE 和备用 BAT 未实测，操作步骤来自上游说明。详见[验证记录](verification.md)。

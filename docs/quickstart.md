# 第一个 RFL 代码模组

适用：Windows x64、Steam《铁锈战争》1.15（构建 9902063）、单机，RFL 0.5.5 与 RFL API 0.3.28。[先按安装指南确认 RFL 能启动](install.md)。

## 编译并放进游戏

1. 安装 Windows x64 **JDK 17**。JDK 是写 Java 程序用的开发工具，提供编译器和打包器；游戏自己的 Java 运行环境用来启动游戏。
2. 复制 [template](../template/) 整个目录到你自己的开发目录。在该目录打开 PowerShell，把下面的示例路径换成你的游戏目录。这个游戏目录里应当有 `fabric-libs`、`rusted-fabric-loader` 和 `javamods`。

   ```powershell
   .\build.ps1 -RflDir 'D:\Games\Rusted Warfare'
   ```

   脚本优先用 `JAVA_HOME`，未设置则从系统命令路径找 `javac.exe`。也可以明确告诉它 JDK 装在哪里：

   ```powershell
   .\build.ps1 -RflDir 'D:\Games\Rusted Warfare' -JdkHome 'C:\Java\jdk-17'
   ```

3. 得到 `build\rfl-starter-example.jar`。`.jar` 是 Java 模组的打包文件。退出游戏后，把整个文件复制进游戏目录的 `javamods`，再从 RFL 启动游戏。
4. 检查启动输出中是否出现 `[RFL Starter] Example initialized.`。这行每次使用该模组启动时出现一次；它表示代码入口确实运行了。用[安装指南的命令行启动方式](install.md#命令行启动)可以直接看到输出。

## 从模板开始改

- `fabric.mod.json`：填写自己的模组 ID、显示名和版本。模组 ID 是给程序识别的名字，别跟其他模组重复。如果改了 Java 类的包名或类名，也要改 `entrypoints` 里的完整类名。
- `src/starter/ExampleMod.java`：代码入口只打一行日志。可以从这里订阅你需要的游戏事件。`before_game` 在游戏引擎正式就绪前调用；要读取已经加载好的游戏数据，看 [能力清单里的游戏就绪通知](capabilities.md)。
- `build.ps1`：只读取指定安装中的编译依赖，使用 `--release 13` 生成游戏 Java 13 可运行的类。游戏目录不需要有开发工具，也不会在编译时被修改。

找不到依赖时，先检查 `-RflDir` 是否指向游戏根目录，并确认安装了对应版本的 RFL API。打包成功却没有初始化日志时，先确认是从 RFL 启动、放进的是 `javamods`，以及里面没有相同 ID 的旧副本。

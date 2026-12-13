# 接入项目

本文把 EsyLuban 装进一个游戏项目：下载发布包，确认包能运行，拷进项目，改输出路径，最后导出一次代码和数据，确认产物落在游戏工程里。一个项目只做一次。

## 1. 下载发布包

在 [Releases](https://github.com/bryanT4N/EsyLuban/releases/latest) 下载其中一个包。两个包功能相同，区别在于要不要预先安装 .NET：

| 包 | 下载大小 | 前提 | 每个项目占用 |
|---|---|---|---|
| `EsyLuban-<版本>-win-x64-standalone.zip` | 约 37 MB | 无，解压即用 | 约 84 MB |
| `EsyLuban-<版本>-win-x64.zip` | 约 2 MB | 电脑上装有 .NET 10 运行时 | 约 6 MB |

每个项目带一套自己的工具，所以要在安装一次运行时与每个项目的磁盘占用之间选择。团队的电脑都装了 .NET 10 时用小包，否则用 standalone 包。

用小包时，先确认运行时已安装：

```
dotnet --list-runtimes
```

输出里要有一行 `Microsoft.NETCore.App 10.x.x`。没有时安装 [.NET 10 运行时](https://dotnet.microsoft.com/download/dotnet/10.0)（选 Runtime，不需要 SDK），或者改用 standalone 包。

版本号的格式是 `0.5.0+luban5.2.0`：`+` 前是 EsyLuban 自己的版本，`+luban` 后是所基于的上游 Luban 版本。

## 2. 确认包能运行

解压后不做任何修改，在解压出来的文件夹里运行：

```
Tools\Luban\gen.bat -t client -d json
```

`Generated\Data\` 下出现这些文件：

```
demo_tbitem.json
demo_tbmonster.json
demo_tbnpc.json
text_tbtext.json
en\                  英文版，同样是这四个文件
```

这些文件由包里的示例表导出，示例是一个中英双语的项目，组织方式见[多语言](localization.md)。看到这些文件，说明工具在这台电脑上能用。先确认这一步，再改配置，出了问题才分得清是包的问题还是配置的问题。

用小包而电脑上没有 .NET 10 时，这一步失败，`gen.bat` 会报出缺少的组件。

`-t` 是 target 的名字，取自 `luban.conf` 里 `targets` 的 `name`。`-d` 是数据格式。不带参数运行 `gen.bat` 时打印用法。

## 3. 拷进项目

发布包解压出来的结构就是推荐的项目布局。把 `Tools` 和 `DataTables` 两个文件夹拷到项目的根目录：

```
项目根目录/
├─ DataTables/              从包里拷来，策划的 Excel 都放在这里
│  ├─ items.xlsx ...         示例表，换成自己的表
│  ├─ text/                  文本表
│  └─ variant_en/            英文版不同的数据
├─ Tools/                   从包里拷来
│  └─ Luban/
│     ├─ runtime/            工具本体
│     ├─ luban.conf          配置文件
│     ├─ gen.bat             命令行导出
│     ├─ check.bat           只检查、不导出
│     └─ contextmenu/        右键菜单的安装脚本与导出脚本，不能删
└─ Source/                  游戏工程
   └─ MyGame/
      ├─ Code/Generated/     导出的代码放这里
      └─ Run/Data/Generated/ 导出的数据放这里
```

| 规则 | 原因 |
|---|---|
| Excel 只放在 `DataTables` 里 | 游戏工程里只有产物，没有源表。策划改表不碰游戏工程 |
| `Tools` 与 `DataTables` 放在同一层 | 工具服务于整个项目，有几个客户端或服务端工程时都用这一套 |
| `luban.conf` 与 `runtime` 放在一起 | 右键菜单先向上找 `Tools\Luban\luban.conf`，再在同一个文件夹里找 `runtime\Luban.exe`。分开放就找不到工具 |

每个项目带一套自己的 `Tools/Luban/`，各个项目的工具版本互不影响。

## 4. 改 luban.conf 里的输出路径

打开 `Tools\Luban\luban.conf`，要改的是 `xargs` 里的两个输出路径：

```json
  "xargs":
  [
    "outputDataDir=../../Generated/Data",
    "outputCodeDir=../../Generated/Code",
    "esyluban.variants=en"
  ],
```

所有相对路径都以 `Tools/Luban/` 为起点。按上面的布局改成：

```json
  "xargs":
  [
    "outputDataDir=../../Source/MyGame/Run/Data/Generated",
    "outputCodeDir=../../Source/MyGame/Code/Generated",
    "esyluban.variants=en"
  ],
```

- **输出文件夹只放产物。** 全量导出前，Luban 删掉输出文件夹里不属于这次产物的所有文件，不论文件是不是 Luban 生成的。不要指向放着美术资源或手写配置的文件夹。用 `Run/Data/Generated` 这种一看就是生成物的路径。
- **`esyluban.variants=en` 对应示例表里的 `variant_en` 文件夹。** 项目里有要按语言分开的数据时照着改，见[多语言](localization.md)。没有时删掉这一项和 `variant_en` 文件夹。
- **`dataDir` 一般不用改。** 按推荐的布局，`../../DataTables` 已经正确。
- **不要在 `luban.conf` 里写 JSON 注释或末尾多余的逗号。** Luban 能读，右键菜单读不了。

文件末尾的 `contextMenu` 是右键菜单用的配置：

```json
  "contextMenu":
  {
    "data": { "targets": ["client"], "dataTarget": "json", "extraArgs": [] },
    "code": { "targets": ["client"], "codeTargets": ["cs-simple-json"], "extraArgs": [] }
  }
```

`dataTarget` 是数据格式，`codeTargets` 是代码语言。Unity 加 json 用这份缺省配置即可。其他组合见[导出格式与输出目录](targets-and-output.md)，每一项的含义见[右键菜单](context-menu.md#配置菜单)。

## 5. 导出代码和数据

改完后运行：

```
Tools\Luban\gen.bat -t client -d json -c cs-simple-json
```

日志里每生成一个文件就有一行 `[new]`，路径以 `Tools\Luban` 为起点：

```
...|INFO|[new] ../../Source/MyGame/Run/Data/Generated/demo_tbitem.json
...|INFO|[new] ../../Source/MyGame/Code/Generated/Tables.cs
...|INFO|[new] ../../Source/MyGame/Code/Generated/demo/Item.cs
```

游戏工程里出现这些文件，接入就完成了。`Tables.cs` 是读取所有表的入口，用法见[在游戏里读取](loading-in-game.md)。

`check.bat` 只检查、不导出，有一处检查不通过就以退出码 1 结束，适合放进提交前的检查，见[常见配置](recipes.md#把校验接进提交流程)。

## 接下来

- 安装右键菜单，让策划自己导出数据：[右键菜单](context-menu.md)
- 在游戏代码里读表：[在游戏里读取](loading-in-game.md)
- 客户端和服务端分字段、产物分文件夹、测试数据不进正式包：[常见配置](recipes.md)
- 让策划开始填表：[写第一张表](writing-tables.md)
- 项目里已经在用上游 Luban：[迁移与升级](migration-and-upgrade.md)

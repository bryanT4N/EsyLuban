# EsyLuban

Excel 配置表的导出工具。不写代码的策划右键自己那张表，就能导出这张表的数据，不用打开命令行。每张表在自己的第一行声明自己（A1 写 `##export`，B1 写 `full_name="..."`），不用维护集中登记所有表的文件。

EsyLuban 基于 [Luban](https://github.com/focus-creative-games/luban)，导出的数据与上游逐字节相同。本包是编译好的成品，不用构建。

## 先确认包能运行

解压后不做任何修改，在解压出来的文件夹里运行：

```
Tools\Luban\gen.bat -t client -d json
```

`Generated\Data\` 下出现 json 文件，说明这个包在这台电脑上能用。先确认这一步再改配置，出了问题才分得清是包的问题还是配置的问题。

示例表是一个中英双语的项目：`Generated\Data\` 是默认的一份，`Generated\Data\en\` 是英文版，文字在 `text_tbtext.json` 里，每种语言一列，见[多语言](docs/localization.md)。

不能运行时：

| 现象 | 处理 |
|---|---|
| 提示缺少 .NET | 下载的是小包（约 2 MB）。安装 [.NET 10 运行时](https://dotnet.microsoft.com/download/dotnet/10.0)，或者换 `standalone` 包（约 37 MB，解压即用） |
| 其他报错 | 见[报错速查](docs/troubleshooting.md) |

两个包功能相同。每个项目带一套工具，小包每个项目占约 6 MB，standalone 包约 84 MB。团队的电脑都装了 .NET 10 时用小包，否则用 standalone 包。

## 接下来读哪一份

完整的文档在 `docs` 文件夹里，[文档索引](docs/README.md)按角色列出了每一份。常用的几份：

| 要做的事 | 文档 |
|---|---|
| 把 EsyLuban 装进项目 | [接入项目](docs/setup.md) |
| 让策划右键导出 | [右键菜单](docs/context-menu.md) |
| 在游戏代码里读表 | [在游戏里读取](docs/loading-in-game.md) |
| 教策划写表 | [写第一张表](docs/writing-tables.md) |
| 报错了 | [报错速查](docs/troubleshooting.md) |

## 包里有什么

```
Tools/Luban/
  gen.bat            导出
  check.bat          只检查、不导出
  luban.conf         配置文件
  runtime/           Luban 本体
  contextmenu/       右键菜单的安装脚本与导出脚本
DataTables/          示例表
  text/              文本表
  variant_en/        英文版不同的数据
docs/                完整的文档
CHANGELOG.md         每个版本的改动，要你动手的改动写在每个版本的「升级须知」里
LICENSE              许可（MIT）
THIRD-PARTY-NOTICES.txt  包里第三方组件的许可声明
```

`contextmenu` 文件夹每次右键导出都要用到，不能删，删掉后右键报 `Export script not found`。

## 升级

用新包里的 `Tools/Luban/` 更新项目里的 `Tools/Luban/`，保留项目自己的 `luban.conf`。右键菜单不用重新安装。详细的步骤见[迁移与升级](docs/migration-and-upgrade.md#升级-esyluban)。

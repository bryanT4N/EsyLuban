<div align="center">

# EsyLuban

简体中文 ｜ [English](README_EN.md)

[![release](https://img.shields.io/github/v/release/bryanT4N/EsyLuban?style=flat-square)](https://github.com/bryanT4N/EsyLuban/releases/latest)
[![platform](https://img.shields.io/badge/platform-Windows-lightgrey?style=flat-square)](#快速开始)
[![license](https://img.shields.io/github/license/bryanT4N/EsyLuban?style=flat-square)](LICENSE)

</div>

EsyLuban 是一个基于 [Luban](https://github.com/focus-creative-games/luban) 开发的，对策划友好的游戏配置 Excel 表导出工具。策划可直接在 Windows 资源管理器对选中的表格右键导出。EsyLuban 改变了 Luban 集中登记的声明方式，每张 Excel 表在自身 A1、B1 单元格进行声明。

**[下载](https://github.com/bryanT4N/EsyLuban/releases/latest)**

<p align="center"><img src="esyluban/docs/images/context-menu-rounded.png" alt="在资源管理器里选中几张 xlsx 后右键，菜单中有 Luban Export (Code) 与 Luban Export (Data) 两项" width="534"></p>

## 怎样使用

程序员先把 EsyLuban 放进游戏项目，设好导出文件的输出目录，一个项目只做一次，步骤见[快速开始](#快速开始)。之后策划和程序员这样分工：

1. 策划在项目的 `DataTables` 文件夹里写 Excel 表，写法见[表的写法](#表的写法)。
2. 策划改完一张表，右键这张表，选 **Luban Export (Data)**。这张表的数据写进游戏工程里程序员设好的文件夹。
3. 表结构变了时，比如新建表、加列、改类型，策划通知程序员。程序员右键这张表，选 **Luban Export (Code)**，重新生成所有表的读表代码。
4. 游戏用生成的代码读取导出的数据，C# 的写法见[在游戏里读取](esyluban/docs/loading-in-game.md)。

导出的数据格式与代码语言和上游 Luban 相同，例如 json 与二进制数据，C#、C++、Lua、TypeScript、GDScript 代码。缺省配置导出 json 数据和读取 json 的 C# 代码，适合 Unity 项目，其余组合见[导出格式与输出目录](esyluban/docs/targets-and-output.md)。

## 快速开始

只支持 Windows。[发布页](https://github.com/bryanT4N/EsyLuban/releases/latest)有两个包，功能相同。文件名带 `standalone` 的包自带 .NET 运行时，解压即用。另一个小包要求电脑上装有 [.NET 10 运行时](https://dotnet.microsoft.com/download/dotnet/10.0)。

1. 下载一个包，解压到任意文件夹。
2. 以管理员身份运行解压出来的 `Tools\Luban\contextmenu\install_luban_context_menu.bat`，装上右键菜单。一台电脑装一次，这台电脑上的所有项目共用。菜单写在注册表里，卸载时以管理员身份运行同一文件夹里的 `uninstall_luban_context_menu.bat`。
3. 右键解压出来的 `DataTables\items.xlsx`，选 **Luban Export (Data)**。Windows 11 上先点「显示更多选项」，或者[换回完整的右键菜单](esyluban/docs/context-menu.md#在-windows-11-上换回完整的右键菜单)。弹出的窗口里，日志的最后一行是 `Done.`，`Generated\Data\` 下多了这张表的数据 `demo_tbitem.json`。
4. 照[接入项目](esyluban/docs/setup.md)把 `Tools` 和 `DataTables` 拷进你的游戏项目，在 `luban.conf` 里改好数据和代码的输出目录。
5. 让策划照[写第一张表](esyluban/docs/writing-tables.md)开始写表。

## 表的写法

|  | A | B | C | D |
|---|---|---|---|---|
| **1** | `##export` | `full_name="skill.TbSkill" & read_schema_from_file="true"` | | |
| **2** | `##var` | `id` | `name` | `cooldown` |
| **3** | `##type` | `int` | `string` | `float` |
| **4** | | 1001 | 火球术 | 1.5 |

- A1 写 `##export`，这张 sheet 才会导出。
- B1 写表的设置，各项之间用 ` & ` 连接。`full_name` 是表的全名，写成 `模块.表名`，必填。`read_schema_from_file="true"` 表示字段写在这张表里。其余各项都有缺省值，见[表格式参考](esyluban/docs/table-format.md#b1-单元格)。
- 第 2 行的 `##var` 写字段名，第 3 行的 `##type` 写字段类型，第 4 行起每行一条记录。
- 列表、结构和引用别的表的写法见[填写数据](esyluban/docs/filling-data.md)。

这张表导出成 `skill_tbskill.json`：

```json
[
  {
    "id": 1001,
    "name": "火球术",
    "cooldown": 1.5
  }
]
```

## 与 Luban 的区别

| | Luban | EsyLuban |
|---|---|---|
| 表的登记 | 在 `__tables__.xlsx` 或 XML 里登记，或者文件名以 `#` 开头 | 表在自己的 A1、B1 里声明 |
| 结构与枚举的定义 | XML，或单独的 `__beans__.xlsx`、`__enums__.xlsx` | 还可以写在表所在文件的 `__beans__`、`__enums__` sheet 里 |
| 策划导出数据 | 命令行 | 右键表或文件夹，只导出选中的表 |
| 同一张表的几个版本，比如按语言 | 表变体、字段变体，每次导出选一份 | `variant_<名字>` 文件夹只放差异，一次导出全部版本 |

两种定义方式可以在一个项目里共存，已有的 `__tables__.xlsx` 与 XML 继续有效。文件名以 `#` 开头的文件自动成为表的约定在 EsyLuban 里不生效，这样的表要补上 A1、B1。

同一批表换成 A1、B1 写法后，导出的数据与 Luban 逐字节相同，游戏里读取数据的代码不用改。迁移的步骤见[迁移与升级](esyluban/docs/migration-and-upgrade.md)。版本号中 `+luban` 后面是所基于的上游 Luban 版本。

## 文档

- 策划：[写第一张表](esyluban/docs/writing-tables.md)、[填写数据](esyluban/docs/filling-data.md)、[安排表格](esyluban/docs/organizing-tables.md)
- 程序员：[接入项目](esyluban/docs/setup.md)、[右键菜单](esyluban/docs/context-menu.md)、[在游戏里读取](esyluban/docs/loading-in-game.md)、[迁移与升级](esyluban/docs/migration-and-upgrade.md)
- 报错的原因和处理办法：[报错速查](esyluban/docs/troubleshooting.md)
- 每个版本的改动：[更新日志](CHANGELOG.md)
- 报告问题、提建议：[Issues](https://github.com/bryanT4N/EsyLuban/issues)

其余文档见[文档索引](esyluban/docs/README.md)。

## 参与开发

从源码构建、运行测试的方法见[参与开发](esyluban/docs/contributing.md)。EsyLuban 改了上游 Luban 的哪些文件、为什么改，列在 [`upstream_boundary.txt`](esyluban/upstream_boundary.txt)。

## 许可

[MIT](LICENSE)。上游 Luban 的版权归 Code Philosophy Technology Ltd. 所有，EsyLuban 所做改动的版权归 bryanT4N 所有。发布包里的第三方组件各有许可，见 [THIRD-PARTY-NOTICES.txt](esyluban/scripts/release/THIRD-PARTY-NOTICES.txt)。

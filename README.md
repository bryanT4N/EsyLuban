<div align="center">

# EsyLuban

简体中文 ｜ [English](README_EN.md)

[![release](https://img.shields.io/github/v/release/bryanT4N/EsyLuban?style=flat-square)](https://github.com/bryanT4N/EsyLuban/releases/latest)
[![platform](https://img.shields.io/badge/platform-Windows-lightgrey?style=flat-square)](#快速开始)
[![license](https://img.shields.io/github/license/bryanT4N/EsyLuban?style=flat-square)](LICENSE)

</div>

EsyLuban 是一个基于 [Luban](https://github.com/focus-creative-games/luban) 开发的，对策划友好的游戏配置 Excel 表导出工具，游戏策划可直接在 Windows 资源管理器对选中的 Excel 文件右键导出。EsyLuban 改变了集中登记的使用方式，每张 Excel 表在自身 A1、B1 单元格位置进行声明。

**[下载](https://github.com/bryanT4N/EsyLuban/releases/latest)**

<p align="center"><img src="esyluban/docs/images/context-menu-rounded.png" alt="在资源管理器里选中几张 xlsx 后右键，菜单中有 Luban Export (Code) 与 Luban Export (Data) 两项" width="534"></p>

## 表的写法

|  | A | B | C | D |
|---|---|---|---|---|
| **1** | `##export` | `full_name="item.TbItem" & read_schema_from_file="true"` | | |
| **2** | `##var` | `id` | `name` | `price` |
| **3** | `##type` | `int` | `string` | `int` |
| **4** | | 1001 | Sword | 200 |

- A1 写 `##export`，这张 sheet 才会导出。
- B1 的 `full_name` 是表的全名，写成 `模块.表名`，必填。
- 字段名与类型写在本表的 `##var`、`##type` 两行时，B1 还要写 `read_schema_from_file="true"`。
- B1 的其余项都有缺省值，写法见[写一张表](esyluban/docs/writing-tables.md)。

## 快速开始

只支持 Windows。程序员把 EsyLuban 接入游戏项目一次，之后策划只需要右键导表。

[发布页](https://github.com/bryanT4N/EsyLuban/releases/latest)有两个包，功能相同。文件名带 `standalone` 的包解压即用，另一个小包要求机器上装有 [.NET 10 运行时](https://dotnet.microsoft.com/download/dotnet/10.0)。

1. 下载一个包，解压。
2. 在解压出来的目录里打开命令行，运行下面的命令，把包里的示例表导出成 json。`Generated\Data\` 下出现 json 文件，说明这个包在你的机器上能用。

   ```bat
   Tools\Luban\gen.bat -t client -d json
   ```

3. 照[接入你的项目](esyluban/docs/setup.md)把 EsyLuban 接入你的游戏项目，在 `luban.conf` 里写好数据与代码的输出目录。
4. 在每台要右键导表的机器上，以管理员身份运行一次 `Tools\Luban\contextmenu\install_luban_context_menu.bat`。之后右键 xlsx 文件或文件夹，菜单里就有「Luban Export (Data)」与「Luban Export (Code)」两项，见[右键菜单](esyluban/docs/context-menu.md)。

## 与 Luban 的区别

| | Luban | EsyLuban |
|---|---|---|
| 表的登记 | 在 `__tables__.xlsx` 或 XML 里登记，或者文件名以 `#` 开头 | 表在自己的 A1、B1 里声明 |
| 结构与枚举的定义 | XML，或单独的 `__beans__.xlsx`、`__enums__.xlsx` | 还可以写在表所在文件的 `__beans__`、`__enums__` sheet 里 |
| 策划导表 | 命令行 | 右键表或文件夹，只导选中的表 |
| 同一张表的几个版本，比如按语言 | 表变体、字段变体，每次导出选一份 | `variant_<名字>` 文件夹只放差异，一次导出全部版本 |

两种定义方式可以在一个项目里共存，已有的 `__tables__.xlsx` 与 XML 继续有效。文件名以 `#` 开头就自动导表的约定在 EsyLuban 里不生效，这样的表要补上 A1、B1。

同一批表换成 A1、B1 写法后，导出的数据与 Luban 逐字节相同，游戏里读取数据的代码不用改。

## 文档

- 策划填表：[写一张表](esyluban/docs/writing-tables.md)
- 程序员接入：[接入你的项目](esyluban/docs/setup.md)
- 报错的原因与处置：[出错了怎么办](esyluban/docs/troubleshooting.md)
- 每个版本的改动：[更新日志](CHANGELOG.md)

全部文档按读者分好了入口，见[文档索引](esyluban/docs/README.md)。

## 参与开发

从源码构建、运行测试的方法见[参与开发](esyluban/docs/contributing.md)。EsyLuban 改了上游 Luban 的哪些文件、为什么改，列在 [`upstream_boundary.txt`](esyluban/upstream_boundary.txt)。

## 许可

[MIT](LICENSE)。上游 Luban 的版权归 Code Philosophy Technology Ltd. 所有。

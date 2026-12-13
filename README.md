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

## 快速开始

1. 前往[发布页](https://github.com/bryanT4N/EsyLuban/releases/latest)下载解压，其中 `standalone` 版本自带 .NET 运行时。
2. 以管理员身份运行解压后的 `Tools\Luban\contextmenu\install_luban_context_menu.bat`，注册右键菜单。
3. 游戏程序：[接入项目](esyluban/docs/setup.md)、[右键菜单](esyluban/docs/context-menu.md)、[在游戏里读取](esyluban/docs/loading-in-game.md)
4. 游戏策划：[写第一张表](esyluban/docs/writing-tables.md)、[填写数据](esyluban/docs/filling-data.md)、[安排表格](esyluban/docs/organizing-tables.md)
5. 其它问题请查阅[文档索引](esyluban/docs/README.md)。

## 与 Luban 的差异

| | Luban | EsyLuban |
|---|---|---|
| 表的登记 | 在 `__tables__.xlsx` 或 XML 里登记，或者文件名以 `#` 开头 | 表在自己的 A1、B1 里声明 |
| 结构与枚举的定义 | XML，或单独的 `__beans__.xlsx`、`__enums__.xlsx` | 还可以写在表所在文件的 `__beans__`、`__enums__` sheet 里 |
| 策划导出数据 | 命令行 | 右键表或文件夹，只导出选中的表 |
| 同一张表的几个版本，比如按语言 | 表变体、字段变体，每次导出选一份 | `variant_<名字>` 文件夹只放差异，一次导出全部版本 |

两种定义方式可以在一个项目里共存，已有的 `__tables__.xlsx` 与 XML 继续有效。文件名以 `#` 开头的文件自动成为表的约定在 EsyLuban 里不生效，这样的表要补上 A1、B1，导出的数据与 Luban 逐字节相同。

需要从 Luban 迁移至 EsyLuban 请阅读[迁移与升级](esyluban/docs/migration-and-upgrade.md)。


## 许可

[MIT](LICENSE)

Luban 的版权归 Code Philosophy Technology Ltd. 所有。

发布包中的第三方组件许可见 [THIRD-PARTY-NOTICES.txt](esyluban/scripts/release/THIRD-PARTY-NOTICES.txt)。

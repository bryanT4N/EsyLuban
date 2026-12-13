# EsyLuban 文档

按自己的角色找要读的文档。

## 策划

策划自己导出数据。表结构变了（新建表、加列、删列、改字段名、改类型）时，通知程序员导出代码。

| 要做的事 | 文档 |
|---|---|
| 第一次写表，从空文件到导出数据 | [写第一张表](writing-tables.md) |
| 填各种字段：数字、引用别的表、玩家看得到的文字、列表与结构、几种情况各要不同的参数 | [填写数据](filling-data.md) |
| 写注释、停用一行或一列、单例表、拆成几个文件、同一张表的几个版本 | [安排表格](organizing-tables.md) |
| 查某种写法的完整规则 | [表格式参考](table-format.md) |
| 导出报错或结果不对 | [报错速查](troubleshooting.md) |

## 程序员

| 要做的事 | 文档 |
|---|---|
| 把 EsyLuban 装进项目 | [接入项目](setup.md) |
| 安装和配置右键菜单 | [右键菜单](context-menu.md) |
| 选代码语言和数据格式，安排输出文件夹 | [导出格式与输出目录](targets-and-output.md) |
| 在游戏代码里读表 | [在游戏里读取](loading-in-game.md) |
| 客户端和服务端分字段、产物分文件夹、测试数据不进正式包、提交检查、工具生成的数据、共用的结构与枚举 | [常见配置](recipes.md) |
| 支持几种语言，玩家在游戏里随时切换 | [多语言](localization.md) |
| 从上游 Luban 迁过来，或者升级 EsyLuban | [迁移与升级](migration-and-upgrade.md) |
| 查 `luban.conf` 的某一项或某个命令行参数 | [配置参考](configuration.md) |
| 了解导出的过程和 EsyLuban 的设计 | [工作原理](how-it-works.md) |
| 导出报错或结果不对 | [报错速查](troubleshooting.md) |

## 维护者

修改 EsyLuban 本身：[参与开发](contributing.md)。

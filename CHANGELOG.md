# 更新日志

本文按版本列出 EsyLuban 的改动，新版本在前，格式参照 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/)。「升级须知」列出升级时需要手动处理的事项，没有这类事项的版本不设这一组。

升级方法：用新包里的 `Tools/Luban/` 更新项目里的 `Tools/Luban/`，保留项目自己的 `luban.conf`，表格不动。版本号的格式是 `0.5.0+luban5.2.0`，加号前是 EsyLuban 的版本，加号后是所基于的上游 Luban 版本。

## [未发布]

## [0.5.5+luban5.2.0] - 2026-12-24

A1 或定义表里的名字带有看不见的字符时，导出中止，报错指出位置。

### 升级须知

- A1 的 `##export`，枚举、枚举项、结构、字段的名字，或者 `__tables__.xlsx` 里表的名字带有看不见的字符时，升级后导出中止。按报错指出的位置删除整段内容，重新输入。其他项目不需要改动。

### 修复

- A1 的 `##export` 带有零宽空格这类看不见的字符时，以前这张表不导出，字符在开头时也没有告警。现在导出中止，报 `error.schema.identifier_format_character`，并指出 A1 所在的文件和 sheet。
- `__enums__`、`__beans__` 和 `__tables__.xlsx` 里的名字带有看不见的字符时，以前有时导出成功，字符写入生成的代码和 json 的键，有时报出看不出原因的错误。现在导出中止，报同一个错误码，并指出名字和所在的文件。

## [0.5.4+luban5.2.0] - 2026-12-24

合入上游 Luban 5.2.0 之后的两个提交。字段名、B1 或 XML 定义里的名字带有看不见的字符时，导出中止，报错指出位置。

### 升级须知

- 字段名、B1 或 XML 定义里的名字带有看不见的字符时，升级后导出中止。按报错指出的位置删除整个名字，重新输入。其他项目不需要改动。

### 修复

- 从网页或聊天软件复制名字时，可能带入零宽空格这类看不见的字符。以前导出成功，没有告警，字符写入生成的代码、json 的键和文件名。现在字段名、B1 和 XML 定义里有这类字符时，导出中止，报 `error.schema.identifier_format_character`，并指出单元格或 B1 里的项。B1 的 `comment`、`tags`、`input` 不检查。字段名和 XML 的检查来自上游。
- B1 的键带有看不见的字符时，以前这一项被忽略，没有告警，例如写了 `mode="one"` 的表仍按 `map` 导出。现在同样报错。

## [0.5.3+luban5.2.0] - 2026-12-24

修复导出之后命令行窗口显示乱码、鼠标不能选中文字的问题。写表和导出的方法与 0.5.2 相同。

### 修复

- 在已经打开的命令行窗口里运行 `gen.bat` 或 `Luban.exe` 之后，同一窗口里后续程序的输出在中文 Windows 上可能显示为乱码，鼠标也不能再选中文字。原因是 Luban 启动时把窗口的输出编码改为 UTF-8，并关闭快速编辑。现在 Luban 退出时恢复窗口原来的设置。

## [0.5.2+luban5.2.0] - 2026-12-13

只改动发布包附带的文件，工具的功能与 0.5.1 相同。

### 变更

- `LICENSE` 在上游 Luban 的版权行之后加入 EsyLuban 改动部分的版权声明，许可仍是 MIT。

### 修复

- 发布包缺少第三方组件的许可声明。现在附带 `THIRD-PARTY-NOTICES.txt`，写明 `runtime` 里每个第三方库的版本、源码地址和许可原文。standalone 包还附带 .NET 运行时的许可与第三方声明。
- 发布包的 `runtime` 里有以前构建时留下的 `MessagePack.Annotations.dll` 和 `Microsoft.NET.StringTools.dll`，工具用不到这两个文件。现在构建脚本先清空输出文件夹，发布包不再包含这两个文件。

## [0.5.1+luban5.2.0] - 2026-12-13

右键导出代码时总是为全部的表生成代码，发布包附带 `LICENSE`，文档按读者和任务重新组织。写表的方法与 0.5.0 相同。

### 修复

- 右键一张表或一个文件夹选择 Luban Export (Code) 时，生成的 `Tables.cs` 只列出所选的表，游戏里引用其他表的代码无法编译。把所有表写进同一个文件的语言也有同样的问题，例如 TypeScript、Lua、Python 和 C++。现在代码菜单总是为全部的表生成代码，内容没有变化的文件不重写。
- 没有以管理员身份运行安装脚本时，右键菜单没有写入注册表，安装脚本却显示安装成功。现在安装脚本和卸载脚本先检查管理员权限，没有权限时报错退出，不做任何改动。写入或删除注册表失败时也报错。
- 右键导出数据失败时，窗口里总是附带一段关于 `contextMenu.data.targets` 的英文提示，失败的原因是单元格填错时也附带。现在只在「ref 引用的表没有导出」这个错误之后附带该提示。
- 发布包缺少许可文件。现在附带 `LICENSE`，内容是上游 Luban 的 MIT 许可。

### 文档

- 文档按读者和任务重新组织，分为策划阅读的文档和程序员阅读的文档，目录见 `docs/README.md`。
- 新增「在游戏里读取」（`docs/loading-in-game.md`）、「迁移与升级」（`docs/migration-and-upgrade.md`）、「填写数据」（`docs/filling-data.md`）和「安排表格」（`docs/organizing-tables.md`）。删除 `docs/filling-structures.md` 和 `docs/data-sources.md`，内容并入新增的文档和「常见配置」（`docs/recipes.md`）。
- 「写第一张表」改为从空文件开始的教程，写出每一步在窗口里的显示，以及导出中止与校验失败的区别。策划只导出数据，表结构改变时通知程序员导出代码。
- 写明导出时读入 `DataTables` 里所有的表。任何一张表有导出中止的错误时，右键导出其他表也会中止。其他表的校验失败也出现在日志里。
- 「写第一张表」「填写数据」「安排表格」加入 Excel 截图。「写第一张表」还加入导出成功和导出出错时的窗口截图。
- 「右键菜单」写明在 Windows 11 上恢复完整右键菜单的方法，恢复后不需要再点击「显示更多选项」。
- 仓库首页说明策划与程序员的分工。快速开始改为安装右键菜单后，在示例工程里右键导出一张表。表的写法附有导出的 json。
- 改正以下与实际不符的说明：
  - 开关字段也接受 `yes`、`no`、`y`、`n`。
  - 在 Excel 里打开表时，不影响导出。
  - 校验失败的报错里，方括号中是记录的主键，不是行号。
  - 右键菜单的套件名直接写在安装脚本后面，没有 `--suite` 参数。
  - 表头行的标签以 `#` 连接。
  - json 数据漏写 `*` 时导出中止。
  - 升级时保留项目自己的 `luban.conf`。

## [0.5.0+luban5.2.0] - 2026-12-13

基于上游 Luban 5.2.0，上一版基于 5.1.0。小包改为需要 .NET 10 运行时，`bigint` 类型已删除。示例工程的数据输出和 C# 生成代码不变。

### 升级须知

- 小包改为需要 .NET 10 运行时，以前需要 .NET 8。电脑上没有 .NET 10 时，先安装运行时，或者改用 standalone 包。standalone 包不受影响。
- 上游删除了 `bigint` 类型。把使用 `bigint` 的字段改为 `long`，否则导出中止，报 `invalid type`。
- `long` 字段的取值范围改为 ±9007199254740991（2^53−1）。超出范围时导出中止，报 `error.data.long_out_of_range`，并指出单元格。
- 表的 `input` 写 sheet 名时，只支持 `sheet名@目录/文件`。上游以前也支持 `目录/sheet名@文件`，5.2.0 起这种写法报错「找不到文件」。EsyLuban 的文档和 B1 的缺省值一直使用前一种写法。

### 变更

- 上游 5.2.0 有一处回归，使以下两种写法报错「找不到文件」。EsyLuban 已经修正，两种写法都能正常导出：
  - 从数据表读取结构，并且 `input` 写成 `sheet名@文件` 的表。B1 写了 `read_schema_from_file="true"`、没有写 `input` 的表都属于这种情况。
  - `luban.conf` 的 `schemaFiles` 里写成 `sheet名@文件` 的项。
- Java 和 TypeScript 的生成代码里，表的集合改为只读。Rust 的生成代码按完整的命名空间组织模块。这两项改动来自上游。
- 注释里的换行在生成代码里统一替换为 `<br/>`，Windows 换行不再残留回车符。这项改动来自上游。

### 修复

- 数据目录的路径包含 `@` 时，例如 Jenkins 的 `job@2` 工作区，`@` 不再被当作 sheet 分隔符。这项修复来自上游。

### 文档

- 「表格式参考」和「写一张表」加入 `long` 的取值范围，类型表删除 `bigint`。报错速查加入 `long` 超出范围的报错，`invalid type` 一条加入 `bigint` 的情况。
- 写明在 Excel 的 `__beans__` 里填写多态的分隔符 `=,` 时，要先输入单引号，写成 `'=,`。Excel 把以 `=` 开头的内容当作公式，拒绝输入，单元格留空，导出随后报错。

0.5.0 之前的改动不列在这里，见 `git log`。

[未发布]: https://github.com/bryanT4N/EsyLuban/compare/v0.5.5%2Bluban5.2.0...HEAD
[0.5.5+luban5.2.0]: https://github.com/bryanT4N/EsyLuban/compare/v0.5.4%2Bluban5.2.0...v0.5.5%2Bluban5.2.0
[0.5.4+luban5.2.0]: https://github.com/bryanT4N/EsyLuban/compare/v0.5.3%2Bluban5.2.0...v0.5.4%2Bluban5.2.0
[0.5.3+luban5.2.0]: https://github.com/bryanT4N/EsyLuban/compare/v0.5.2%2Bluban5.2.0...v0.5.3%2Bluban5.2.0
[0.5.2+luban5.2.0]: https://github.com/bryanT4N/EsyLuban/compare/v0.5.1%2Bluban5.2.0...v0.5.2%2Bluban5.2.0
[0.5.1+luban5.2.0]: https://github.com/bryanT4N/EsyLuban/compare/v0.5.0%2Bluban5.2.0...v0.5.1%2Bluban5.2.0
[0.5.0+luban5.2.0]: https://github.com/bryanT4N/EsyLuban/releases/tag/v0.5.0%2Bluban5.2.0

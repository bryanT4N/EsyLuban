# 更新日志

EsyLuban 每个版本的改动，新版本在前。格式参照 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/)：「升级须知」写换版本时要你动手的事，有才写；其余按新增、变更、修复分组。

升级方式：用新包里的 `Tools/Luban/` 更新项目里的 `Tools/Luban/`，保留项目自己的 `luban.conf`，表格不动。版本号形如 `0.5.0+luban5.2.0`，加号后面是本 fork 基于的上游 Luban 版本。

## [未发布]

## [0.5.5+luban5.2.0] - 2026-12-24

A1 和定义表的名字里有看不见的字符时，导出中止并指出位置。

### 升级须知

- A1 看上去是 `##export`、实际带有看不见的字符的 sheet，以及名字里带有这类字符的枚举、枚举项、结构、字段和 `__tables__.xlsx` 里的表，升级后导出会中止。按报错指出的位置，把内容整个删掉，重新输入一遍。其他项目不用改。

### 修复

- A1 的 `##export` 里有零宽空格这类看不见的字符时，以前这张表不导出，字符在开头时没有任何提示。现在导出中止，报 `error.schema.identifier_format_character`，并指出是哪张 sheet 的 A1。
- `__enums__`、`__beans__` 和 `__tables__.xlsx` 里的名字带有这类字符时，以前要么没有提示，字符进了生成的代码和 json 的键，要么报一条看不出原因的错。现在导出中止，报的是同一个错误码，并指出是哪个名字。

## [0.5.4+luban5.2.0] - 2026-12-24

跟进上游 Luban 5.2.0 之后的两个提交。名字里有看不见的字符时，导出中止并指出位置。

### 升级须知

- 名字里已经带有看不见的字符的项目，升级后导出会中止。按报错指出的位置，把名字整个删掉，重新输入一遍。其他项目不用改。

### 修复

- 从网页或聊天软件复制名字时，容易带进零宽空格这类看不见的字符。以前导出照常成功，没有提示，字符进了生成的代码、json 的键和文件名。现在字段名、B1 和 XML 定义里有这类字符时，导出中止，报 `error.schema.identifier_format_character`，并指出是哪个单元格，或者 B1 的哪一项。B1 的 `comment`、`tags`、`input` 不检查。字段名和 XML 的检查来自上游。
- B1 的键里有看不见的字符时，以前这一项不生效，也没有提示，比如写了 `mode="one"` 的表仍按 `map` 导出。现在同样报错。

## [0.5.3+luban5.2.0] - 2026-12-24

写表和导出的方式与 0.5.2 相同。

### 修复

- 在已经打开的命令行窗口里运行 `gen.bat` 或 `Luban.exe` 之后，同一个窗口里后面的程序在中文 Windows 上可能显示乱码，鼠标也不能再选中文字。Luban 启动时把窗口的输出改成 UTF-8、关闭快速编辑，现在退出时改回原来的设置。

## [0.5.2+luban5.2.0] - 2026-12-13

工具的功能与 0.5.1 相同，这一版只改了发布包附带的文件。

### 变更

- `LICENSE` 在上游 Luban 的版权行下加上 EsyLuban 所做改动的版权声明，许可仍是 MIT。

### 修复

- 发布包里没有第三方组件的许可声明。现在随包附上 `THIRD-PARTY-NOTICES.txt`，写明 runtime 里每个第三方库的版本、源码地址和许可原文。standalone 包里还附上 .NET 运行时的许可与第三方声明。
- 发布包的 runtime 里带着 `MessagePack.Annotations.dll` 和 `Microsoft.NET.StringTools.dll` 两个用不到的文件，是以前的构建留下的。构建脚本改为先清空输出文件夹，这两个文件不再进包。

## [0.5.1+luban5.2.0] - 2026-12-13

### 修复

- 右键一张表或一个文件夹选 Luban Export (Code) 时，生成的 `Tables.cs` 只列出所选的表，游戏里用到其他表的代码编译不过。TypeScript、Lua、Python、C++ 这类把所有表写进同一个文件的语言，那个文件同样只剩所选的表。代码菜单改为总是为全部的表生成代码，内容没有变化的文件不重写。
- 不是以管理员身份运行安装脚本时，右键菜单没有写进注册表，安装脚本却显示安装成功。安装脚本和卸载脚本改为先检查管理员权限，没有时报错退出，不做任何改动。写入或删除注册表失败时也报错。
- 右键导出数据失败时，不论什么原因，比如单元格填错，窗口里都附上一段关于 `contextMenu.data.targets` 的英文提示。改为只在「ref 引用的表没有导出」这种错误之后附上。
- 发布包里没有许可文件。现在随包附上 `LICENSE`，即上游 Luban 的 MIT 许可。

### 文档

- 文档按读者和要做的事重新组织。策划读写第一张表、填写数据、安排表格、表格式参考、报错速查。程序员读接入项目、右键菜单、导出格式与输出目录、在游戏里读取、常见配置、多语言、迁移与升级、配置参考、工作原理。
- 新增在游戏里读取（`docs/loading-in-game.md`）、迁移与升级（`docs/migration-and-upgrade.md`）、填写数据（`docs/filling-data.md`）、安排表格（`docs/organizing-tables.md`）。原来的 `docs/filling-structures.md` 与 `docs/data-sources.md` 删去，内容并入这几份和常见配置。
- 写第一张表改为从空文件开始的教程，写出每一步在窗口里看到什么，以及导出中止和校验失败的区别。策划只导出数据，表结构变了时通知程序员导出代码。
- 改正与实际不符的说法：开关字段也接受 `yes`、`no`、`y`、`n`。Excel 开着表不影响导出。校验失败的报错里，方括号中是记录的主键，不是行号。右键菜单的套件名直接写在安装脚本后面，没有 `--suite`。表头行的标签用 `#` 连接。json 数据漏写 `*` 时导出中止。升级时保留项目自己的 `luban.conf`。
- 写明导出时读入 `DataTables` 里所有的表：任何一张表有导出中止的错误，右键导出别的表也会中止。别的表的校验失败也出现在日志里。
- 写第一张表、填写数据、安排表格加了 Excel 截图。写第一张表还加了导出成功和导出出错时的窗口截图。截图由 `esyluban/scripts/authoring/doc_images/` 里的脚本生成。
- 右键菜单写明怎样在 Windows 11 上换回完整的右键菜单，换回后不用再点「显示更多选项」。
- 仓库首页先讲策划和程序员怎样分工。快速开始改为装上右键菜单后，在示例工程里右键导出一张表。表的写法附上导出的 json。

## [0.5.0+luban5.2.0] - 2026-12-13

跟进上游 Luban 5.2.0，此前基于 5.1.0。示例工程的数据输出和 C# 生成代码不变。

### 升级须知

- 小包改为需要 .NET 10 运行时，以前是 .NET 8。机器上没有的先装运行时，或者改用 standalone 包；standalone 包不受影响。
- 上游删除了 `bigint` 类型。用到它的字段改写成 `long`，否则报 `invalid type`，整次导出中止。
- `long` 字段的值不能超过 ±9007199254740991（2^53−1），超出时整次导出中止，报 `error.data.long_out_of_range`，并指出是哪一格。
- 表的 `input` 只认 sheet 名在前的写法 `sheet名@目录/文件`。上游以前也接受 sheet 名夹在路径中间的 `目录/sheet名@文件`，5.2.0 起不再拆分，会报找不到文件。EsyLuban 的文档和 B1 的缺省值一直用前一种。

### 变更

- 基于 Luban 5.2.0。
- 上游 5.2.0 有一处回归，写了 sheet 名的两种路径会报找不到文件：从数据表读结构、`input` 又写成 `sheet名@文件` 的表（B1 写了 `read_schema_from_file="true"`、没写 `input` 的表都属于这种），以及 `luban.conf` 的 `schemaFiles` 里写成 `sheet名@文件` 的项。EsyLuban 修正了这两处，照常导出。
- Java、TypeScript 生成代码里表的集合改为只读，Rust 生成代码按完整命名空间组织模块（上游）。
- 注释里的换行在生成代码里统一换成 `<br/>`，Windows 换行不再残留回车（上游）。

### 修复

- 数据目录的路径里带 `@` 时（比如 Jenkins 的 `job@2` 工作区），不再被误当成 sheet 分隔符（上游）。

### 文档

- 表格式参考和写一张表补上 `long` 的取值范围，类型表删去 `bigint`；排错页收录 `long` 超出范围的报错，`invalid type` 一条补上 `bigint` 的情况。
- 用多态时，分隔符 `=,` 写在 Excel 的 `__beans__` 里要先打单引号（`'=,`）：以 `=` 开头的内容 Excel 会当成公式拒绝，格子留空，导出报错（`docs/filling-structures.md`）。

## [0.4.2+luban5.1.0] - 2026-09-29

这一版只改了文档，工具本身和 0.4.1 相同。

### 文档

- 填复杂结构改为推荐整体填：一个整体的结构填在一格里，不把字段全部平铺成很多列。几种情况各要不同参数的数据也整体填，用 Luban 的多态（可以写成 `Circle=100;Rectangle=10,20`，子类型可以起别名）或项目自己约定格式（约定写在注释行，可以加正则检查格式）都行。讲清一格的四种写法（分隔符、lite、lua、json）各怎么配、长什么样、填错了会怎样（`docs/filling-structures.md`）。
- 改正：自带分隔符的结构（比如 `vec3`）也能占多格填，原来说「只能填在一个格子里」是错的。
- 新增「分隔符的几条规则」：容器没有默认分隔符，一个都不写整格只算一个值；只按写出来的字符切；写在类型上是一层层切，写在字段名上是整格一次切平，两者不等效；外层用过的字符里层不能再用；值里不能出现分隔符（`docs/filling-structures.md`）。
- 改正「字段名上的 `sep` 和写进类型里等效」的说法，以及一个没写出列表分隔符、读起来像默认按逗号切的例子。
- 写一张表补上 `##` 注释行：放在 `##var`、`##type` 下面，紧挨 A1 的第二行会被当成字段名行。填复杂结构里和写一张表重复的「`##` 行」「常见的踩坑」两节删掉，每个坑只在它该出现的地方写一次。

## [0.4.1+luban5.1.0] - 2026-09-27

### 变更

- A1 写 `##export=true` 和 `##export` 一样导出。0.3.0 起它会告警、不导出；还留着这种写法的表，升级后会开始导出。

### 修复

- A1 写成 `#export`（少一个 `#`）时也给 `[bad A1]` 告警。以前只有 `##` 开头的写错才告警，这张表会悄悄不导出。

### 文档

- 改正：`sep` 写在类型里是生效的，要加括号写成 `(list#sep=;),int`，原来踩坑一节说「写在类型上不生效」是错的；A1 不分大小写，`##Export` 也会导出。
- 补上变体漏写的几处：变体的产物在输出目录下以变体命名的子目录里（`docs/targets-and-output.md`）；导表流程图去掉了本地化那一步（`docs/how-it-works.md`）。
- 标明不推荐用上游的字段变体和表变体（`--variant`），同一份数据的几个版本只用 `variant_` 文件夹（`docs/table-format.md`）；README 的「与 Luban 的区别」加上变体这一行。

## [0.4.0+luban5.1.0] - 2026-09-27

不写 `esyluban.variants` 的项目，写表和导出方式不变。

### 升级须知

- 用了 0.3.0 B1 表变体的：把写了 `variant` 的 sheet 挪进 `variant_<名字>` 文件夹、删掉 B1 里的 `variant`，在 `luban.conf` 写 `esyluban.variants`，再删掉 `contextMenu` 的 `extraArgs` 里的 `--variant`。

### 新增

- 变体：同一张表的几个版本放进 `variant_<名字>` 文件夹，表名不变。`luban.conf` 写 `esyluban.variants=en`，一次导出出默认版和每个变体各一份，变体在输出目录下以名字命名的子目录里。主键相同的行整行替换，新主键追加，单例表和 list 表整张替换；代码只生成一份，`--strict` 和 `check.bat` 每个版本都校验。见 `docs/writing-tables.md`。
- 右键只导选中的表影响到的版本：选中 `variant_en` 里的表只导 `en`，改默认版的表每个版本都导。
- `-o 表名@变体` 只导那个变体。
- 示例表改成一个中英双语的项目：文字字段填 key、一张每种语言一列的文本表、`variant_en` 里的英文配音。
- 发布包带上 `CHANGELOG.md`。

### 移除

- B1 的 `variant`（0.3.0 加入），写了会报 `esyluban.b1.variant_key`。同一张表的几个版本改用 `variant_<名字>` 文件夹。

### 文档

- 多语言改为推荐运行时按语言取文字，玩家能在游戏里随时切换：文字字段填 key、用 `ref` 校验，文本表作为普通的表原样导出；文本表可以每种语言一列，也可以每种语言一张。不再推荐 Luban 自带的本地化（导出时把 key 换成文字）。见 `docs/localization.md`。
- 仓库里的 Unity 示例（`examples/release`）也改成这套做法：不再配 `l10n.*`，文本表作为普通的表导出，`Main.cs` 演示按语言取文字。

## [0.3.0+luban5.1.0] - 2026-09-26

不用表变体的话，写表和导出方式不变，数据输出与 0.2.0 逐字节相同。

### 新增

- B1 表支持表变体：同一个 `full_name` 再建一张 sheet，B1 写 `variant="en"`；导出用 `--variant` 选，右键由 `contextMenu` 的 `extraArgs` 决定。同一张表各份的 `output`、`mode`、`index` 要写成一样的。见 `docs/localization.md`。
- EsyLuban 自己的报错带 `esyluban.*` 错误码，`--errorFormat json` 里可见。

### 变更

- EsyLuban 的报错和告警跟随系统语言，和上游一致；B1 写错时直接给出文件和 sheet。
- 两条告警改为以 `[bad A1]`、`[empty B1]` 开头。按旧文字（如 `no table metadata in B1`）匹配日志的脚本，要改成匹配标签或错误码。
- 右键只导出选中范围里的表。XML 或 `__tables__.xlsx` 里定义的表，只在选中它的数据文件时导出。
- A1 写 `##export=true` 这类无效标记会给出 `[bad A1]` 告警；导不导出的规则没变。
- B1 写 `variants`（字段变体的写法）会报错，并说明该怎么写。

### 修复

- 默认版留在 B1、其余几份在 XML 里标 `variant` 时，右键别的目录不再报「没有 fallback」而中止。

### 文档

- 新增：`convertTextKeyToValue=1` 时写错的文本 key 不算校验失败，会原样进产物；`docs/localization.md` 写了怎样用 `check.bat` 拦下。
- 新增：字段里常有逗号、分号时，可以把数据放进 tsv，见 `docs/data-sources.md`。

## [0.2.0+luban5.1.0] - 2026-09-26

跟进上游 Luban 5.1.0，此前基于 4.10.2。数据输出不变，只有一张表的生成代码多了一段注释。上游的 AI 工具链（Luban.Agent、MCP）不在发布包里。

### 升级须知

- 这次 `gen.bat`、`check.bat` 和右键脚本都改了，要替换整个 `Tools/Luban/`，只换 `runtime/` 不够。
- `--validationFailAsError` 改名为 `--strict`，旧名字会让整次运行直接失败。写进了 CI、提交钩子、自己的脚本或 `contextMenu` 的 `extraArgs` 的要改；`check.bat` 已经改好。

### 新增

- `--errorFormat json`（上游）：报错以 JSON 写到 stderr，带稳定的错误码，适合 CI 解析。
- `schema-json` codeTarget（上游）：导出工程结构描述，列出每张表、结构和枚举定义在哪个文件的哪张 sheet。

### 变更

- 报错语言跟随 Windows 界面语言，英文系统上是英文，加 `--locale zh` 切回中文（右键写进 `extraArgs`）。文档提到报错改写错误码，排错页的速查表列出中英文原文。
- 表级报错（如 `index` 写了不存在的字段）会给出文件和 sheet。
- 两张 sheet 写了同一个 `full_name`，报错列出每一处，以前是 `table:'x' duplicated`。
- B1 写 `variant` 会报错：上游 5.1 的表变体 B1 表暂不支持，以前会被悄悄忽略。
- 右键菜单的 `extraArgs` 也传给「列出选中的表」这一步。
- B1 写了 `comment`、又从数据表读结构的表，生成的记录类带上这段注释（上游的修复）。

## [0.1.1+luban4.10.2] - 2026-09-26

基线仍是 Luban 4.10.2。只有 `runtime/` 和 `docs/` 变了，升级不需要改任何东西。

### 修复

- B1 的 `group` 也认分号。`group="c;s"` 以前会报 `group:c;s not found`，现在和 `__tables__.xlsx`、XML 一样解析。

### 文档

- 新增 `data-sources.md`（数据从哪来）、`filling-structures.md`（列表、字典、嵌套结构怎么填）、`recipes.md`（常见需求的配法）。
- 排错文档新增「没报错，但结果不对」一节，报错速查表多收 8 条。
- 改正「多格」「多行」两种填法的示例；多格原来用的 `Vector3` 在 Luban 4.x 里已经移除。
- 讲清 `editor` target 为什么绑 `c` 组；`setup.md` 补已在用 Luban 的项目怎么接入；`localization.md` 补按语言分目录出包；右键菜单文档加了截图。

## [0.1.0+luban4.10.2] - 2026-07-27

首个公开版本，基于 Luban 4.10.2。可以和已有的 `__tables__.xlsx` 共存，数据输出与上游逐字节相同（`baselines/core/` 每次回归比对）。工具链仅支持 Windows；小包需要 .NET 8，standalone 包不需要。暂无自动迁移工具。

### 新增

- 自包含表定义：A1 写 `##export`、B1 写表定义，不再需要 `__tables__.xlsx`。B1 只有 `full_name` 必填。
- Windows 右键导表：右键文件夹或表格即可导出。注册表指向转发器，随项目升级不用重装；多个项目用 `--suite <名字>` 各装一套。
- 内联 bean / enum：在数据表文件里加 `__beans__` 或 `__enums__` sheet，就地声明嵌套结构。
- 输出目录清理的安全闸：一个产物都没有、或要删的比产出的多时，拒绝清理并说明理由，`-x forceCleanUpOutputDir=1` 放行。
- 无效 xargs 键告警：`client.outputDataDir=` 这类永远不生效的写法会给出 `[dead xargs]` 警告。

首个公开版本之前的开发历史不列在这里，`git log` 里每条提交都写了什么坏了、为什么。

[未发布]: https://github.com/bryanT4N/EsyLuban/compare/v0.5.5%2Bluban5.2.0...HEAD
[0.5.5+luban5.2.0]: https://github.com/bryanT4N/EsyLuban/compare/v0.5.4%2Bluban5.2.0...v0.5.5%2Bluban5.2.0
[0.5.4+luban5.2.0]: https://github.com/bryanT4N/EsyLuban/compare/v0.5.3%2Bluban5.2.0...v0.5.4%2Bluban5.2.0
[0.5.3+luban5.2.0]: https://github.com/bryanT4N/EsyLuban/compare/v0.5.2%2Bluban5.2.0...v0.5.3%2Bluban5.2.0
[0.5.2+luban5.2.0]: https://github.com/bryanT4N/EsyLuban/compare/v0.5.1%2Bluban5.2.0...v0.5.2%2Bluban5.2.0
[0.5.1+luban5.2.0]: https://github.com/bryanT4N/EsyLuban/compare/v0.5.0%2Bluban5.2.0...v0.5.1%2Bluban5.2.0
[0.5.0+luban5.2.0]: https://github.com/bryanT4N/EsyLuban/compare/v0.4.2%2Bluban5.1.0...v0.5.0%2Bluban5.2.0
[0.4.2+luban5.1.0]: https://github.com/bryanT4N/EsyLuban/compare/v0.4.1%2Bluban5.1.0...v0.4.2%2Bluban5.1.0
[0.4.1+luban5.1.0]: https://github.com/bryanT4N/EsyLuban/compare/v0.4.0%2Bluban5.1.0...v0.4.1%2Bluban5.1.0
[0.4.0+luban5.1.0]: https://github.com/bryanT4N/EsyLuban/compare/v0.3.0%2Bluban5.1.0...v0.4.0%2Bluban5.1.0
[0.3.0+luban5.1.0]: https://github.com/bryanT4N/EsyLuban/compare/v0.2.0%2Bluban5.1.0...v0.3.0%2Bluban5.1.0
[0.2.0+luban5.1.0]: https://github.com/bryanT4N/EsyLuban/compare/v0.1.1%2Bluban4.10.2...v0.2.0%2Bluban5.1.0
[0.1.1+luban4.10.2]: https://github.com/bryanT4N/EsyLuban/compare/v0.1.0%2Bluban4.10.2...v0.1.1%2Bluban4.10.2
[0.1.0+luban4.10.2]: https://github.com/bryanT4N/EsyLuban/releases/tag/v0.1.0%2Bluban4.10.2

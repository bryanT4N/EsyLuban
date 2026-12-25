# 参与开发

本文说明怎样构建和测试 EsyLuban，改动会被哪些检查拦下，以及文档、提交信息和更新日志的写法。只是使用 EsyLuban 时，从[文档索引](README.md)开始。

## 环境

| 需要 | 说明 |
|---|---|
| Windows | 工具链是 `.bat` 和 Windows PowerShell 5.1。核心库跨平台，工具链不跨平台 |
| .NET 10 SDK | 构建要用 `dotnet publish`，只有运行时不够 |
| git | 几个守卫要调用 git |
| Python 与 openpyxl | 回归测试用脚本生成部分测试表 |

```bat
git clone <你的 fork>
cd EsyLuban
esyluban\scripts\build.bat
```

构建产物在 `esyluban/runtime/`，不进版本控制，所以克隆之后要先构建。打 standalone 包时另外运行 `esyluban\scripts\build.bat --self-contained`，产物在 `esyluban/runtime-standalone/`。

仓库的根目录是上游 Luban 的原样内容，EsyLuban 自己的文件都在 `esyluban/` 里，各个文件夹的用途见 `esyluban/README.md`。

## 运行测试

CI 运行的是这两条：

```bat
esyluban\tests\run_unit_tests.bat    :: 上游的单元与集成测试，加上 EsyLuban 的测试
esyluban\tests\run_regression.bat    :: 全量回归，约 1 分钟
```

全量回归通过时报 `REGRESSION PASSED - N/N checks`。N 是断言过的：增删了检查而没有同步 `EXPECTED_CHECKS` 时，报 `INCONCLUSIVE` 并以非零的退出码结束。不知道自己有多少项检查的测试套件，可能悄悄丢掉检查。

### 回归检查什么

- **基线比对。** 导出的产物与基线逐个文件比较 SHA256。`core/` 是上游在改写之前的示例表上导出的产物，证明换了表的写法、结果一字未变，不能重新生成。每套基线的用途见 `esyluban/tests/baselines/README.md`。
- **负例。** 示例表里有故意写错的记录。校验器失效时产物的字节不变，基线发现不了，所以按来源分类计数，哪一类校验器不工作一眼可见。会让导出中止的错误单独放在 `esyluban/tests/projects/negatives_hard/`，断言的方向相反：必须失败，而且必须因为那一条错误失败。这里覆盖重复的主键、`mode="one"` 填了几行、两张表的 B1 同名、看不见的字符（在 A1、B1 或枚举项的名字里），以及变体的各种写错。
- **使用者的入口。** 回归通过 `gen.bat` 和右键菜单导出，不直接运行 `Luban.exe`，这样 `gen.bat` 自己的问题也能被发现。右键菜单列出所选表的那一步另有一套小语料 `esyluban/tests/projects/listing_scope/`。变体有一套语料 `esyluban/tests/projects/variants/`，覆盖各种表的叠加、文字字段引用文本表、每种语言一张文本表、代码只生成一次、两次导出之间各版本各自清理，并走一遍真实的右键脚本，包括 target 的分组不含所选的表时窗口里的提示。这两套语料、变体的负例和名字以 `_invisible` 结尾的负例由 `tests/generators/create_variant_cases.py` 生成，改语料先改脚本。发布包里的示例工程（`package/`）按包的布局搭好导出一遍，示例表由 `scripts/create_template_tables.py` 生成。
- **守卫。** 见下面[守卫](#守卫)。

### 新增一条断言

`run_regression.bat` 里，一条断言的写法：

```bat
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0check_something.ps1"
if errorlevel 1 set /a FAILED+=1
set /a CHECKS+=1
```

然后把 `EXPECTED_CHECKS` 加一。三条约束：

1. **`.bat` 与 `.ps1` 只用 ASCII 字符。** cmd 按系统的 ANSI 代码页解析 `.bat`，Windows PowerShell 5.1 解析没有 BOM 的 `.ps1` 也一样。中文注释会变成乱码，还可能破坏解析。
2. **`( )` 块里一律用 `!VAR!`，不用百分号。** cmd 在读入整个块时就展开百分号，路径里的 `)` 会让块提前结束，脚本在解析时就出错。
3. **新断言要反向验证过。** 故意把要检查的东西弄坏一次，确认断言报错，而且报的是那一条。不会失败的断言比没有断言更糟，会让人以为这里有覆盖。

### 刷新基线

```bat
esyluban\tests\refresh_baselines.bat [coverage | xml | code | l10n | all]
```

先运行一次回归，产物齐全了再刷新。刷新用 `robocopy /MIR` 镜像同步，刷错就覆盖了参照。只在确认产物的变化符合预期时才刷新，刷完看一眼 `git diff --stat esyluban/tests/baselines` 再提交。传 `core` 会被拒绝：`core` 一旦覆盖就无法恢复。

## 守卫

| 守卫 | 检查的内容 |
|---|---|
| `check_upstream_boundary.ps1` | 对上游的改动与 `esyluban/upstream_boundary.txt` 完全一致 |
| `check_tool_copies.ps1` | 三份 `gen.bat`、`check.bat` 的副本一致，发布给用户的是 `package/Tools/Luban/` 里的那份 |
| `check_doc_facts.ps1` | 文档里能被源码证否的说法：target 的数量、右键的实现方式、安装脚本的行为、带 `##type` 的表格例子都写了 `read_schema_from_file`、链接和图片存在、提到的报错码存在、报错速查里的中英文原文与消息一致、`VERSION` 与 CHANGELOG 一致 |
| `check_xml_comments.ps1` | 示例里来自上游的几份 XML 恢复的注释还在，没有混进 `<table>` 声明，测试主工程与 Unity 示例的两份逐字节一致 |
| `check_gitignore_traps.ps1` | `esyluban/` 里除构建产物以外的文件，没有一个被 `.gitignore` 悄悄忽略 |

**可以改上游的文件**，但要先在 `upstream_boundary.txt` 里登记这个文件和绕不开的原因，否则回归失败。新增的文件也要登记，守卫看不到没有 `git add` 的文件，登记之前先暂存。

## 代码风格

- C# 跟随上游的 `.editorconfig`。提交前在仓库根目录运行 `dotnet format src/Luban.sln --severity error --include <改过的文件>`，只格式化自己改过的文件。整个解决方案一起格式化会改动上游的文件，回归里的边界检查随即报错。
- `.bat` 和 `.ps1` 只用 ASCII，注释用英文。
- `.md`、`.py` 和 C# 的注释用中文。
- 注释写原因，尤其是没有采用另一种做法的原因。

## 文档

文档在 `esyluban/docs/`，随发布包整个发布。

- **一份文档对应一类读者和一件事**，写法是教程、操作指南、参考、解释四种之一，不混写。文件名就是那件事。
- **每个容易出错的地方只写一处**，别处需要时写链接。
- **能被源码证否的说法由回归检查**，见上面的 `check_doc_facts.ps1`。新写了这类说法，就给守卫加一条检查。
- **提到报错时写错误码**，比如 `error.data.duplicate_key`。报错的文字随 Windows 的界面语言变化，错误码不变。EsyLuban 自己的报错码以 `esyluban.` 开头。报错的中英文原文集中写在[报错速查](troubleshooting.md)里。
- **只写现在的行为。** 修复和改动的经过写进 CHANGELOG 和提交信息，不写进文档。
- **一个东西全文只有一个名字：**

| 用这个词 | 指 |
|---|---|
| 导出 | 运行 Luban 生成产物 |
| 产物 | 导出生成的数据文件和代码文件 |
| 缺省 | 不写某一项时取的值 |
| 默认版 | 不在 `variant_` 文件夹里的那一份数据 |
| 变体 | 同一张表的另一个版本，放在 `variant_<名字>` 文件夹里 |
| 结构 | Luban 的 bean，几个字段组成的整体 |
| 多态 | 几种情况各要不同参数的结构 |
| 导出中止 | 让整次导出失败、不生成文件的错误 |
| 校验失败 | 校验器不通过，数据照常导出 |
| 告警 | 日志里的 WARN |
| 记录标签 | 数据行 A 列里的标签 |
| 转发脚本 | `menu_entry_*.bat`，装在 `%ProgramData%` 里 |
| 实现脚本 | `run_luban_context_menu_*.bat`，在项目的 `Tools\Luban\contextmenu\` 里 |

`esyluban/docs/images/` 里的 Excel 截图和导出窗口的截图由 `esyluban/scripts/doc_images/make_doc_images.ps1` 生成，改了例子就重新运行一次，用法写在脚本开头。脚本在一个临时的项目里写出例子表，先导出一遍确认每张表都能导出，再用 Excel 把表的区域打印成 PDF 转成图片，并在控制台窗口里实际运行右键导出、截下窗口。右键菜单的截图 `context-menu.png` 是手工截的。

## 提交信息

```
<类型>: <一句话说明修好了什么问题或加了什么>

（正文：为什么这样改，怎样验证）
```

类型用 `feat`、`fix`、`test`、`docs`、`refactor`、`chore`、`ci`。标题写修好了什么问题，不写改了哪些文件。

## 更新日志与发版

[CHANGELOG](https://github.com/bryanT4N/EsyLuban/blob/main/CHANGELOG.md) 按 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/) 写：

- 使用者看得到的改动合进 main 时，在顶部的「未发布」一节加一两行，写对使用者变了什么。用法写文档的路径，原因写在提交信息里。
- 分组：升级须知（要使用者动手的，有才写，放在最前面）、新增、变更、修复，需要时加移除、弃用、文档。
- 每个版本的标题下面先写一两句概括，再写各组。
- 发版时把「未发布」改成 `[版本号] - 日期`，在上面补一个新的空「未发布」，在文件末尾补上比较链接，再改 `esyluban/VERSION`。回归检查 `VERSION` 与 CHANGELOG 最新的版本号一致。

GitHub 的发布页：原样粘贴 CHANGELOG 里该版本的一节，最后说明两个包的区别，并附上与上一版的比较链接。

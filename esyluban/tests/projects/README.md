# 测试工程：出处与构成

## 数据的出处

本文件夹下的大部分表，以及 `esyluban/unity-example` 的表，来自上游的示例仓库 [`focus-creative-games/luban_examples`](https://github.com/focus-creative-games/luban_examples)。那是与 Luban 主仓库分开的仓库，许可是 MIT License，Copyright (c) 2020 focus creative games。

| | |
|---|---|
| 取自 | `luban_examples@879f5c5`（Luban v4.5.0 时期） |
| 取数时间 | 2026-01-22 至 23 |
| 许可的核实 | 2026-07-26 |

改写做的事：把上游集中在 `__tables__.xlsx` 里的表定义，改写成每张 Excel 自己的 `A1=##export` 加 B1。数据的内容基本没改，改的是表定义写在哪里。

回归的 `core` 基线因此有意义：`esyluban/tests/baselines/core` 是上游改写之前的版本导出的产物，拿这套基线逐字节比对，证明换了定义的写法，结果一字未变。

## XML 与上游的差异

`Defines/` 下的 XML 里，`matrix.xml` 由本仓库自建，其余来自上游。来自上游的这些 XML 没有经过改写脚本（`migrate_xlsx.py` 只处理 xlsx、xls、xlsm、csv），可以与上游逐字节对照。去掉格式上的差别之后，除了 `<table>` 声明，差异只有下面几类。

### 注释

改写时这批 XML 被解析后重新写出过，解析再写出的过程不保留注释，所以每个文件的注释都丢了。注释对导出没有影响，基线发现不了，所以由 `esyluban/tests/check_xml_comments.ps1` 检查。

主体仍在 XML 里、能原样放回的三条已经恢复：

| 文件 | 注释 |
|---|---|
| `ai.xml` | `<!--bean name="TickableTask">…`，停用的结构定义 |
| `common.xml` | `<!-- 背包相关 -->`，分节标题 |
| `test.xml` | `<!--var name="multi_rows3" …/-->`，停用的字段 |

另外七条不恢复。这七条的主体是 `<table>` 声明，而 EsyLuban 把 `<table>` 搬进了各表自己的 B1，注释留在 XML 里就是在给不存在的东西写说明：

| 注释 | 不恢复的原因 |
|---|---|
| `test.xml` 两条 `index=` 写法的说明 | 说明的是下一行 `<table index=…>` 的写法，主体已经迁走，而且内容是错的，见下 |
| `test.xml` 三条注释掉的 `<table>` 声明 | 集中定义写法的停用示例，放回去等于示范已经不用的写法 |
| `tag.xml` 的 `TagSwitch`、`test.xml` 的 `TestJson2` | 注释里结构与 `<table>` 声明混写，整段放回会带回集中定义的写法 |

那两条 `index=` 说明的上游原文：

```xml
<!-- index="id1,id2,id3" index="id1+id2+id3" index="id1&id2&id3" 都可以表达是 (id1,id2,id3) 联合唯一索引 -->
<!-- index="id1|id2|id3" 表示这3个key分别都是唯一索引 -->
```

对照实现 `src/Luban.Core/Defs/DefTable.cs`：

```csharp
var indexs = Index.Split('+', ',')...                          // 分隔符只有 + 和 ,
IsUnionIndex = IndexList.Count > 1 && !Index.Contains(',');    // 不含逗号 -> 联合
MultiKey     = IndexList.Count > 1 &&  Index.Contains(',');    // 含逗号   -> 各自独立
```

三个说法都不对：逗号表示各自独立的索引，不是联合索引。`&` 和 `|` 不是分隔符，写了会被当成一个名为 `id1&id2&id3` 的字段，报 `index:'…' 字段不存在`。上游在 `879f5c5` 之后删掉了这两行。正确的说法见[表格式参考](../../docs/table-format.md#index-的含义随-mode-变化)。

### 属性里的空格

`alias= "换装场景"` 写成了 `alias="换装场景"`，没有语义差别。

### 两处有意的偏离

**`DemoGroup` 删掉了三行错位的说明文字。** `test.xml` 的 `DemoGroup` 里，`x1` 至 `x3` 后面的说明文字整体错了一位：

```xml
<var name="x1" … group="c" /> 默认属于所有分组c,s,e   ← 实际写了 group="c"
<var name="x2" … group="s" />属于 c 分组              ← 实际是 s
<var name="x3" … group="e" />属于s分组                ← 实际是 e
```

这三行是 `/>` 后面的文本节点，不是注释，所以没有丢失。这三行复制自旁边的 `InnerGroup`，在那里每一行都对，复制到 `DemoGroup` 后每个字段多了一个分组，说明文字没有跟着改。上游在 `879f5c5` 之后删掉了这三行，本仓库跟着删掉。

**`DemoExplicitType.x7` 的类型由 `bigint` 改为 `long`。** 上游 Luban 5.2.0 删除了 `bigint` 类型，不改会报 `invalid type`，导出中止。`bigint` 与 `long` 生成的代码相同（C# 里都是 `long`），各套基线不受影响，也没有表用到 `DemoExplicitType`。

### 复核方法

重新比对一遍：

```bash
git clone https://github.com/focus-creative-games/luban_examples
git -C luban_examples checkout 879f5c5
# 逐个比对 luban_examples/DataTables/Defines/*.xml 与本仓库的同名文件，
# 把 `\s*/>` 统一为 ` />`、统一缩进之后，差异只剩四类：
#   1. <table> 声明行，已经搬进各表的 B1
#   2. 上面列出的七条没有恢复的注释
#   3. DemoGroup x1 至 x3 的三行错位说明文字，跟着上游删掉
#   4. DemoExplicitType x7 的 bigint 改为 long，上游 5.2.0 删除了 bigint
```

`esyluban/tests/check_xml_comments.ps1` 把其中能离线检查的部分接进了回归：恢复的三条注释必须在，不能出现生效的 `<table>` 声明，`main` 与 `unity-example` 的两份副本必须逐字节一致。

## 语料停在 879f5c5

跟进上游更新的语料要重新运行一次改写，而改写工具没有在复杂的语料上验证过（见 `esyluban/tests/generators/migrate_xlsx.py` 的文件头）。上游在 `879f5c5` 之后对 `DataTables` 的改动以文件夹改名为主，没有新增表，所以语料停在 `879f5c5`。上游出现新的表或新功能的语料时再评估。

## EsyLuban 自建的文件

`main/DataTables` 里由本仓库自建的文件：

| 路径 | 用途 |
|---|---|
| `matrix/` | 功能覆盖的测试表，其中 `group_fields.xlsx` 覆盖字段分组的三种写法与优先级 |
| `Defines/matrix.xml` | 唯一一份自建的 XML 定义。声明带分组的结构和枚举，上游的语料里没有这两种写法，没有这份定义就测不到类型的分组。有意不被任何表引用：类型的分组在 `CollectRefTypes` 里判定，与有没有表引用无关 |
| `negatives/` | 故意写错、让校验器报错的负例 |
| `Assets/` | `path` 检查用的占位资源 |
| `test/inline_defs.xlsx` | 表内 `__enums__`、`__beans__` sheet 的测试表 |
| `test/minimal_b1.xlsx` | 最简的 B1 写法（只有 `full_name` 和 `read_schema_from_file`） |

其余文件夹（`ai`、`blueprint`、`bonus`、`clothes`、`common`、`error`、`item`、`l10n`、`mail`、`role`、`tag_datas`、`test`、`Defines`）的内容来自上游。`test.TestExcelBean1`、`ai.TbBlackboard`、`通用道具表` 这类看起来突兀的表名，都是上游的测试数据。

## main 与 unity-example 的分工

上游 `luban_examples` 按目标语言和数据格式分工程（`Csharp_Unity_json`、`Csharp_DotNet_bin`、`Cpp_rawptr_bin` 这样二十多个，各带一套 `gen.bat`）。EsyLuban 按用途分：

| | 回答的问题 | 特征 |
|---|---|---|
| `main` | 生成的结果对不对 | 含 `matrix/`、`negatives/`、`Assets/`。产物输出到 `TestOutputs/`，与基线逐个文件比较 SHA256 |
| `esyluban/unity-example` | 生成的东西能不能用 | 数据干净，没有负例。产物输出到真实的 Unity 工程 `Projects/Csharp_Unity_json` |

两者不能合并：`unity-example` 加了负例就不能当示例（满屏报错），`main` 去掉负例就失去了负向的覆盖。上游按语言分的工程里，本仓库只保留了 `Csharp_Unity_json`，这个工程本身仍是上游的内容。

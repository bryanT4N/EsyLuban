# 工作原理

本文讲一次导出经过哪些阶段，EsyLuban 在哪几处介入上游 Luban，以及右键导出、变体、清理检查采用当前设计的原因。读者是要修改 EsyLuban，或者要判断某个行为来自上游还是 EsyLuban 的人。

## 一次导出的过程

```
luban.conf 加命令行参数
        │
        ▼
   SchemaCollector ──────► 有哪些表，每张表的结构
        │
        ▼
    RawAssembly  ────────► 未编译的原始定义
        │
        ▼
    DefAssembly  ────────► 编译后的类型系统（类型错误在这里暴露）
        │
        ├──────────────────────────┐
        ▼                          ▼
    DataLoader                 CodeTarget
    读 Excel、JSON、CSV         生成 C#、Java 等代码
        │                          │
        ▼                          │
   DataValidator                   │
   校验器                           │
        │                          │
        ▼                          │
    DataTarget                     │
    序列化成 json、bin、xml          │
        │                          │
        └──────────┬───────────────┘
                   ▼
              OutputSaver
              清理输出文件夹，写入文件
```

用了变体时，这个过程对默认版和每个变体各走一遍：DataLoader 读完每张表后，叠加这个变体在 `variant_` 文件夹里的差异。CodeTarget 只在第一遍运行。OutputSaver 把变体的数据写进以变体命名的子文件夹。

出了问题时，按现象找阶段：

| 现象 | 所在的阶段 |
|---|---|
| 表根本没有被发现 | SchemaCollector、TableImporter |
| `invalid type` | DefAssembly，结构没找到 |
| 某个单元格的值报错 | DataLoader |
| 变体的数据不对 | DataLoader 叠加变体差异的那一步（`VariantFolders`） |
| `error.validator.regex.mismatch`、`error.validator.path.not_found` 这类校验报错 | DataValidator |
| 产物的形状不对 | DataTarget |
| 输出文件夹里别的文件不见了 | OutputSaver |

## EsyLuban 的介入点

上游 Luban 用 `Priority` 属性做扩展点：同名的实现里，`Priority` 高的胜出。EsyLuban 的主要功能靠新增的文件注册自己，不改上游对应的代码：

| 扩展点 | 新增的实现 | 作用 |
|---|---|---|
| `[TableImporter("default", Priority = 100)]` | `SelfContainedTableImporter` | 扫描 Excel，认出 A1 的 `##export` 与 B1 的表定义，不再需要 `__tables__.xlsx` |
| `[SchemaCollector("default", Priority = 100)]` | `SelfContainedSchemaCollector` | 把数据表文件里的 `__beans__`、`__enums__` sheet 当成结构定义读取 |
| `[OutputSaver("local", Priority = 100)]` | `SafeLocalFileSaver` | 清理输出文件夹之前判断这次清理是否可疑，可疑时拒绝并说明理由。把变体的数据写进以变体命名的子文件夹 |

这些实现替换上游的实现，不修改上游的代码，跟进上游时不产生合并冲突。

替换是彻底的。以 TableImporter 为例：上游「文件名以 `#` 开头就自动导出」的 `DefaultTableImporter` 源码原样保留，但注册的名字同样是 `default`，被更高的 `Priority` 压过之后，没有别的名字能选回这个实现。`tableImporter.name` 只有两个取值有意义：缺省的 `default`，得到 EsyLuban 的实现，以及 `none`，不发现任何表。写别的名字报 `error.behaviour.not_exists`。

这是有意的取舍。A1、B1 的写法覆盖了文件名以 `#` 开头的所有用法，还支持后者不支持的三样：几个数据源合成一张表、一个文件里的几张 sheet 各是一张表、`one` 和 `list` 两种 mode。两套发现方式并存，只会让「这张表为什么被导出」多一条要排查的路。

## 必须修改的上游文件

有六处绕不开扩展点。修改的范围登记在 [`upstream_boundary.txt`](https://github.com/bryanT4N/EsyLuban/blob/main/esyluban/upstream_boundary.txt) 里，回归测试逐条比对：

| 文件 | 绕不开的原因 |
|---|---|
| `Excel/SheetLoadUtil.cs` | Excel 的读取是静态方法，没有扩展点。认出 A1 的 `##export`，并把这一行造成的行偏移带到合并单元格和报错的坐标，只能改这里 |
| `Luban/Program.cs` | 命令行选项和整次运行的流程都没有注册机制。`--listTables`、无效 `xargs` 键的告警，以及按 `esyluban.variants` 在默认版之后为每个变体各运行一遍导出，都加在这里 |
| `CustomBehaviourManager.cs` | 加了一个只做查询的 `HasBehaviour<C>()` 方法，供上面的告警判断一个名字是不是已注册的 dataTarget 或 codeTarget |
| `DataLoader/DataLoaderManager.cs` | 数据的读取是一段固定的流程，没有扩展点。变体要把 `variant_` 文件夹里的差异行交给上游已有的按主键合并的代码，只能改读完每张表的那一行 |
| `DefaultSchemaCollector.cs` | 修上游 5.2.0 的一处回归：从数据表读结构、`input` 写成 `sheet名@文件` 的表找不到文件。出错的是一个私有方法里拼路径的一行，没有扩展点。改为先分出 sheet 名再拼数据文件夹，与 `DataLoaderManager.cs` 一致。上游修好后撤回 |
| `GlobalConfigLoader.cs` | 同一个回归的另一处：`luban.conf` 的 `schemaFiles` 写成 `sheet名@文件` 时找不到文件。读配置的流程没有扩展点，同样改为先分后拼。上游修好后撤回 |

`SheetLoadUtil.cs` 的风险最高：这处修改给一段已有的行游标逻辑整体加了一维偏移量，改动散布在整个文件里，并且必须互相一致。回归的每一套基线都经过这条路径。

## 右键导出比全量导出多做了什么

数据菜单要只导出选中的表，但不能只读取选中范围的结构：范围外被引用的表会找不到，导出中止。所以右键导出数据分两步：

1. `--listTables <所选路径>`：只收集表名，列出范围里的表，一行一个。选中的只是 `variant_<名字>` 里的表时，写成 `表名@变体`。这一步不编译、不检查、不生成，也不选上游的表变体，所以范围外的引用和同名表在范围外的其他定义都不会让这一步中止。
2. 正常导出，用 `-o <表名>` 逐个指定要导出的表，`-o 表名@变体` 只导出这个变体。结构仍然全部读取。

所以右键菜单不改 `tableImporter.scanPath`：那会真的缩小读取的范围。

右键导出固定传 `-x cleanUpOutputDir=0`。Luban 缺省删掉输出文件夹里不属于这次产物的所有文件，与 `-o` 一起用时，导出一张表就会删光其他表的产物。全量导出保留清理，全量导出时清理删的是已删除的表留下的产物。

数据菜单的某个 target 导出失败时，日志里已经写着原因。只有 `error.validator.ref.not_exported` 另附一段提示。这个错误表示被引用的表不在这个 target 的分组里，所选的表也不在这些分组里时，要改的是 `contextMenu.data.targets`，不是表。日志的文字随 Windows 的界面语言，所以数据菜单带 `--errorFormat json` 把同样的导出再运行一次，按输出里的错误码判断，是这个错误才在窗口里附上提示。

代码菜单不传 `-o`，总是为 target 的全部表生成代码。`Tables.cs` 列出所有的表，TypeScript、Lua、Python 和 C++ 还把所有的表写进同一个文件，只为所选的表生成代码，这些文件就只剩所选的表。内容没有变化的文件不重写，没改的表的代码文件连修改时间都不变。所选的范围只用来确认里面有表。代码菜单同样关掉清理，删掉的表留下的代码由全量导出清理。

### 转发脚本与实现脚本

注册表指向 `%ProgramData%\EsyLuban\` 里的转发脚本 `menu_entry_*.bat`。转发脚本不含导出逻辑，只有两条约定：

- `luban.conf` 在 `<项目>\Tools\Luban\`，从右键的位置向上最多 5 层。
- 实现脚本 `run_luban_context_menu_*.bat` 在这个文件夹下的 `contextmenu\` 里。

导出逻辑全部在项目里的实现脚本中：找运行时、读配置、列出表、拼 `-o`、关清理、按 target 分文件夹、所有的提示文字。实现脚本随项目的 `Tools\Luban\` 升级，替换这个文件夹就升级了右键的行为。

如果把实现脚本装进 `%ProgramData%`，逻辑就固定在安装那一刻：升级工具不会升级右键的行为，界面上也看不出来。所以安装脚本只复制转发脚本，并删掉 `%ProgramData%` 里旧的实现脚本副本。只有上面两条约定变了，才要重新安装。

### 读不了配置就停止

右键菜单用 Windows 自带的 PowerShell 5.1 读 `luban.conf`。PowerShell 5.1 的 `ConvertFrom-Json` 不接受 `//` 注释和末尾多余的逗号，而 Luban 自己的解析器两样都接受（`ReadCommentHandling.Skip` 与 `AllowTrailingCommas`）。同一份配置，Luban 读得了，右键菜单读不了。PowerShell 7 两样都接受，在 `pwsh` 下看不到这个问题。

实现脚本先整体解析一次配置，失败就报错并以退出码 7 结束。如果解析失败时逐项查询，每一项都返回空，脚本就会用写死的缺省值继续运行：菜单照常执行，打印 `Done`，却忽略了 `contextMenu` 的整节配置。悄悄用另一套设置运行，比拒绝运行更危险。

## 变体比普通导出多做了什么

变体是同一份数据的几个版本，最常见的是按语言分：对话配音、带文字的图片、每种语言一张的文本表。国服、海外服这类分支版本不是变体：各分支由版本控制合并主干的改动，分别导出，导出工具不参与。

**变体在 `luban.conf` 里声明**（`esyluban.variants=en`，EsyLuban 加的键），`variant_` 后面的名字必须是声明过的。默认版导出到输出文件夹本身，每个变体导出完整的一份，放在下面以变体命名的子文件夹里。没写 `esyluban.variants` 的项目里，`variant_` 是普通的文件夹，不用变体的项目升级前后完全一样。

**`variant_<名字>` 里只放差异。** 默认版一直在改，各个版本应该自动跟上，而不是每改一次就手动同步一份副本。所以变体里的表按主键叠加在默认版上：

- 主键相同的行整行替换默认版的那一行，主键是新的就追加。
- 整张复制过来也能用，效果是整张替换，代价是以后要自己同步。
- 单例表和没有主键的表无法按主键对应，有变体时整张替换。
- 同一个变体里同一个主键出现两次时报错。

几份同名的定义、导出时各取一份，这个思路与上游 Luban 5.1 的表变体相同：变体里的表与默认版是同一个 `full_name`，产物的文件名和生成的类都相同，游戏代码不用区分版本。不同的是合并方式和选择方式。上游的表变体要求每一份都是完整的表，写在 XML 或 `__tables__.xlsx` 里，导出时用 `--variant` 选一份。EsyLuban 按主键叠加，一次导出生成所有版本，变体由文件夹决定。合并这一步用的是 Luban 1.x「main 加 patch」留下的代码，5.x 里仍然保留。整张复制进 `variant_` 文件夹的效果，就是上游表变体的整张替换。

**上游的表变体和字段变体都不推荐使用。** 这两个功能没有被删除，用 XML 声明的表照常能用。两套一起用时，`--variant` 在默认版和每个变体里选的是同一份，某个版本最后用了哪份数据，要同时看两处才知道。

**表的对应。** `variant_<名字>` 可以在数据文件夹的任何一层，里面的表按 `full_name` 对应默认版，与放在哪一层无关。

- 对应不上时报错。只有某个变体才有的表，要在默认版里建一张只有表头的空表，这样各个版本生成的代码完全相同。
- 变体那一份的 B1 照抄默认版，`output`、`mode`、`index` 写得不同时报错。
- B1 里不写 `variant`，版本由文件夹决定。

**导出的范围。** 两条规则：选中了什么、文件夹里有什么，就导出什么。影响到什么，就导出什么。

- 默认版的表影响默认版和每个变体，`variant_<名字>` 里的表只影响这个变体。
- 全量导出等于选中了整个数据文件夹。

默认版和每个变体各走一遍完整的导出，变体越多越慢，代码只在第一遍生成。默认版的清理跳过各个变体的子文件夹，不会把变体的产物当成多余的文件删掉。`check.bat` 检查每一个版本，任何一个不通过都算不通过。

## 清理前的安全检查

上游的清理（`cleanUpOutputDir`）无条件删掉输出文件夹里不属于这次产物的文件，不管这次是否真的产出了东西。有四条互不相关的路径通向批量删除，而且退出码都是 0：分组把表全部过滤掉了、几个 target 共用一个文件夹、`-o` 只导出几张表时没关清理、输出文件夹里放着别的东西。

`SafeLocalFileSaver` 比较这次的产物数与要删的文件数：产物为 0，或者要删的比产出的多，就告警并跳过清理。正常的全量导出要删的只是已删除的表留下的产物，远少于产物数，不受影响。确实要强制清理时传 `-x forceCleanUpOutputDir=1`。

## json 是缺省数据格式的原因

`json2` 的形状更自然，但 `json2` 表达不了所有合法的表。JSON 对象的键只能是文字，`json2` 要把字典的键转成文字，负责转换的 `ToJsonPropertyNameVisitor` 遇到 `bool`、`float`、`double`、`datetime`、结构就抛异常。而定义这一侧（`DefAssembly.CreateMapType`）允许任何非容器类型当字典的键。缺省的格式必须能导出所有合法的配置，所以缺省是 `json`，代价是所有人都要接受 `[[键,值]]` 的形状。

## 验证这些说法

```bat
esyluban\scripts\test\run_full_tests_example.bat
```

回归测试报告运行了多少项检查，其中有产物的 SHA256 基线，也有守卫，包括上面「必须修改的上游文件」一表是否仍然属实。每一项在检查什么，见[参与开发](contributing.md)。

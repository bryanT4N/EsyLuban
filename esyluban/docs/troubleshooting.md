# 报错速查

本文按看到的现象查找原因和处理办法，策划和程序员都适用。先找现象所在的一节，再在表里找对应的一行。

## 表没导出来

| 现象 | 原因与处理 |
|---|---|
| 整张表没有产物，也没有报错 | A1 写错了。只有 `##export` 导出，大小写不同的 `##Export` 也导出，`##exportt`、`## export`、`#export` 都不导出。日志里有一条 `[bad A1]` 告警，指出是哪张 sheet |
| 表没有产物，A1 确实是 `##export` | B1 空着，日志里有一条 `[empty B1]` 告警。B1 至少要写 `full_name="模块.表名"` |
| 右键导出自己的表，导出中止，报错的 `文件` 一行是别的表 | 导出时读入 `DataTables` 里所有的表，任何一张表有导出中止的错误，这次导出都会中止。改好那张表，或者请负责那张表的人改，再导出 |
| 改了表，产物没有变化 | 改的表不在右键的范围里，或者 A1 写成了 `##export=false`，或者改动没有存盘。导出读的是磁盘上的文件 |
| `No exportable tables found under: ...` | 右键的范围里没有 A1 是 `##export` 的表 |
| 某个文件夹里的表全部被忽略 | 文件夹的名字以 `_`、`.` 或 `~` 开头。这样的文件夹和文件一律跳过，改名即可 |
| 改了 `variant_en` 里的表，输出文件夹里的产物没有变化 | `variant_<名字>` 里的差异只进这个变体的产物，在输出文件夹下以变体命名的子文件夹里，比如 `Data/en/` |
| 变体里某一行的其他列变成了空的或 0 | 主键相同的行整行替换，没改的列也要照抄默认版 |
| 变体里没有主键的表或单例表只剩几行 | `mode="list"` 和 `mode="one"` 的表没有主键可以对应，`variant_` 里的那份整张替换默认版，要填全 |

## 报了具体的错

报错的语言随 Windows 的界面语言，所以每一行都列出中文和英文原文，按屏幕上的文字查哪种都能找到。错误码不随语言变化，其他文档提到报错时写的是错误码。导出中止的报错加 `--errorFormat json` 运行时，输出里有错误码。校验器的报错只输出文字。

| 报错原文（中文和英文） | 错误码 | 原因与处理 |
|---|---|---|
| `invalid type. module:'x' type:'Y'` | 无 | B1 少了 `read_schema_from_file="true"`。字段定义写在本表的 `##var`、`##type` 行里时必须加这一项。不加时缺省为 `false`，表示结构由别处定义，于是去找一个不存在的定义。报错里是 `type:'bigint'` 时，原因是 Luban 5.2.0 及以后的版本没有 `bigint` 类型，改写成 `long` |
| `主键值:'x' 重复`<br>`primary key field:'x' value:'y' is duplicated` | `error.data.duplicate_key` | 同一张表里两条记录的主键相同。导出中止，不生成任何文件 |
| `是单值表 mode=one，但数据个数:N != 1`<br>`is a singleton table mode=one, but record count:N != 1` | `error.data.singleton_count` | 写了 `mode="one"` 的表填了不止一行 |
| `x 不是 bool 类型的值`<br>`x is not a bool value` | `error.data.invalid_bool_excel` | 开关字段只接受 `true`、`false`、`1`、`0`、`yes`、`no`、`y`、`n`，不分大小写。`是`、`√` 都不行 |
| `'x' 不是 enum:'y' 的有效枚举值`<br>`'x' is not a valid value of enum:'y'` | `error.def.enum.invalid_name` | 填了不存在的枚举项。枚举项的名字区分大小写 |
| `字段不允许为空`<br>`field cannot be empty` | `error.data.field_not_empty` | 不能空着的单元格空着。第一个字段（主键）和字段名前有 `!` 的字段不能空着。报错的 `错误位置` 指出是哪个单元格 |
| `long 值 x 超出 double 安全整数范围`<br>`long value x is outside the safe integer range for double` | `error.data.long_out_of_range` | `long` 字段的值超出了 ±9007199254740991，报错指出是哪个单元格。这是上游 Luban 的限制：超出这个范围的整数，在按 double 读数字的环境（比如 JavaScript）里会失去精度。确实要存更大的数时，字段改用 `string` |
| `生成的 c# 字段名与类型名相同`<br>`generated C# field name is the same as the type name` | `error.def.field.csharp_name_conflict` | 字段名转成 C# 的名字后与记录的结构名相同，比如表 `mail.TbRewards` 的记录结构是 `Rewards`，字段 `rewards` 在 C# 里也是 `Rewards`。把字段改名，比如 `reward_ids` |
| `表:'x' 与表:'y' 的表名重复`<br>`table:'x' and table:'y' have the same table name` | `error.def.table.duplicate_name` | 两张表的表名相同，模块不同也不行。改掉其中一张的表名 |
| `缺失 type 行`<br>`missing type row` | `error.excel.missing_type_row` | 拆成几个文件或几张 sheet 的表，有一个文件或 sheet 少了 `##type` 行。不写 B1 的那些 sheet 也要以 `##var`、`##type` 两行开头 |
| `简单数据类型字段不支持子列名或者多行`<br>`simple data type field does not support sub-columns or multi-row` | `error.excel.simple_field_no_sub` | 数字或文字字段下面写了下一层的字段名，或者跨了几行。常见的原因有两个：注释行放在了 A1 下面的第一行，被当成了字段名行。或者值是数字的字典按行填写，这种字典要填在一个单元格里 |
| `在引用表:x 中不存在`<br>`does not exist in ref table:x` | `error.validator.ref.not_found` | `ref` 指向的记录不存在。检查拼写，以及被引用的表是否在同一次导出的范围里。文字字段填的 key 在文本表里找不到时，报的也是这一条 |
| `找不到对应文件`<br>`corresponding file not found` | `error.validator.path.not_found` | `path` 检查没找到资源文件。路径相对于 `pathValidator.rootDir`，检查拼写 |
| `不符合正则表达式`<br>`does not match regex` | `error.validator.regex.mismatch` | 值不符合 `regex` 写的格式 |
| `值不在 set`<br>`value is not in set` | `error.validator.set.not_in_set` | `set` 检查，报错里写出允许的值 |
| `size:N，但要求为`<br>`size:N, but required` | `error.validator.size.mismatch` | `size` 检查，报错里写出要求的个数 |
| `是一个默认值`<br>`is a default value` | `error.validator.not_default` | `not-default` 检查，这个字段的值不能是缺省值 |
| `ref 引用的表:'x' 没有导出`<br>`ref table:'x' is not exported` | `error.validator.ref.not_exported` | 被引用的表不在当前 target 的分组里。右键菜单常见这一条，见下面[右键菜单](#右键菜单)一节 |
| `类型:x group:y 未找到`<br>`type:x group:y not found` | `error.def.type.group_not_found` | 表、结构或枚举上的分组名不在 `luban.conf` 的 `groups` 里。报错里的分组名可能是你没写过的：分隔符写错时（`group="c\|s"`，`\|` 不是分隔符）整串被当成一个名字。分隔符只有 `,` 和 `;` |
| `target:x group:\`y\` 未定义`<br>`target:x group:\`y\` not defined` | `error.def.target.group_not_defined` | `luban.conf` 里某个 target 绑定了一个没有声明的分组。检查 `targets[].groups` 与 `groups[].names` 是否对应 |
| `index:'a+b' 字段不存在`<br>`index:'a+b' field does not exist` | `error.def.table.index_not_exist` | `mode="map"` 的表只能有一个索引字段。联合索引 `a+b+c` 只在 `mode="list"` 下有效 |
| `属于 type 的属性，必须用 # 分割，尝试 '<类型>#ref=...'`<br>`belongs to type attributes and must be split with #, try '<type>#ref=...'` | `error.schema.title_type_attr` | 把 `ref`、`index`、`path`、`range`、`sep`、`regex` 写到了 `&` 后面。`&` 后面只接受 `group=`、`comment=`、`tags=` |
| `group 为保留属性，只能用于 table 或 var 定义`<br>`group is a reserved attribute and can only be used on table or var definitions` | `error.schema.group_reserved` | 把 `group` 写进了类型（`#group=`）。在 Excel 里要写成 `&group=xxx`，不加引号 |
| `字段切割应该用 'sep'，而不是 'seq'`<br>`field splitting should use 'sep', not 'seq'` | `error.schema.seq_typo` | 拼写错误，是 `sep` 不是 `seq` |
| `excel 标题头不再使用 '&' 作为分隔符`<br>`excel title no longer uses '&' as separator` | `error.excel.ampersand_separator` | 表头行的标签用 `&` 连接了。标签之间用 `#` 连接，比如 `##var#column` |
| `schema 标识符包含 Unicode 格式字符`<br>`schema identifier contains Unicode format character` | `error.schema.identifier_format_character` | 名字或 A1 里有看不见的字符，比如零宽空格，从网页或聊天软件复制文字时容易带进来。报错开头写着位置：`R2C3` 是第 2 行第 3 列，即 C2 单元格。`Sheet1@文件 A1` 是 A1 单元格，`Sheet1@文件 B1 full_name` 是 B1 里的 `full_name` 一项。`__enums__@文件 item.EQuality.White` 是 `__enums__` sheet 里枚举 `item.EQuality` 的 `White` 一项，`__beans__` 同理。把报错指出的内容整个删掉，重新输入一遍 |
| `behaviour:x 类型:ITableImporter 不存在`<br>`behaviour:x type:ITableImporter not exists` | `error.behaviour.not_exists` | `tableImporter.name` 写了一个不存在的名字。有意义的取值只有缺省的 `default` 和 `none` |
| `B1 缺少 full_name`<br>`B1 is missing full_name` | `esyluban.b1.missing_full_name` | B1 至少要写 `full_name="模块.表名"`，其他各项都可以省略 |
| `B1 的 mode 写成了 'x'`<br>`B1 mode is 'x'` | `esyluban.b1.bad_mode` | `mode` 只能是 `map`、`list`、`one` |
| `B1 的 x 写成了 'y'`<br>`B1 x is 'y'` | `esyluban.b1.bad_bool` | `read_schema_from_file` 只接受 `true`、`false`、`1`、`0` |
| `B1 里的双引号没有配对`<br>`B1 has an unmatched double quote` | `esyluban.b1.unmatched_quote` | 常见的原因是输入法打出了中文引号。B1 里的引号一律用英文的 `"` |
| `B1 里的 'x' 缺少 =`<br>`B1 item 'x' has no '='` | `esyluban.b1.missing_equals` | 每一项写成 `key="value"`，项与项之间用 ` & ` 连接，`&` 两边各有一个空格 |
| `表 x 被定义了 N 次`<br>`Table x is defined N times` | `esyluban.b1.duplicate_full_name` | 两张 sheet 的 B1 写了同一个 `full_name`，常见于复制 sheet 后忘了改。要做成同一张表的变体，放进 `variant_<名字>` 文件夹，见[安排表格](organizing-tables.md#同一张表要有几个版本)。已经放进 `variant_` 文件夹还报这一条时，原因是 `luban.conf` 里没写 `esyluban.variants`：没有声明时 `variant_` 只是普通文件夹。报错列出每一处的 sheet 和文件 |
| `存在多个无 variant 的 fallback 定义`<br>`has multiple fallback definitions without variant` | `error.def.table.variant_fallback_duplicate` | 同一张表定义了两次，一份在 B1，另一份在 XML 或 `__tables__.xlsx`（两份都在 B1 时报上面那一条）。常见于表改成 B1 写法之后，忘了从 `__tables__.xlsx` 删掉 |
| `B1 不写 variant`<br>`B1 does not take variant` | `esyluban.b1.variant_key` | B1 里写了 `variant` 或 `variants`。一张表的变体放进 `variant_<名字>` 文件夹，B1 照抄默认版 |
| `表 x 在默认版和 variant_<名字> 里的 y 写得不一样`<br>`Table x: y differs between the default version and variant_<name>` | `esyluban.b1.variant_mismatch` | 两份的 `output`、`mode`、`index` 要写成一样，没写也算一种写法（报错里写作 `''`）。报错列出两份的值 |
| `variant_<名字> 里的表 x 在默认版里找不到`<br>`Table x in variant_<name> has no default version` | `esyluban.variant.no_default` | 只有这个变体才有的表，要在默认版里建一张只有表头的空表。表名写错了也报这一条 |
| `文件夹 variant_<名字> 没有在 luban.conf 的 esyluban.variants 里声明`<br>`Folder variant_<name> is not declared in esyluban.variants` | `esyluban.variant.undeclared` | 文件夹名写错了，或者还没请程序员加进 `esyluban.variants`。名字要与声明的完全一样，区分大小写 |
| `x 在两层 variant_ 文件夹里`<br>`x is inside two variant_ folders` | `esyluban.variant.nested` | 一个 `variant_` 文件夹放进了另一个里面。每个变体的文件夹都与默认版放在同一层 |
| `被 patch 多次覆盖`<br>`is overridden by patch multiple times` | `error.data.patch_override_multiple` | 同一个变体的 `variant_` 里，同一个主键写了两次。报错里的 patch 指的就是 `variant_` 里的差异 |
| `bean:'x' 缺失列:'y'`<br>`bean:'x' missing column:'y'` | `error.excel.missing_column` | 表头里少了 `y` 这一列：字段名写错了或者漏了。用了变体的项目里，最常见的原因是默认版加了列，`variant_` 里的同名表没有跟着加。`__beans__`、`__enums__` sheet 少了列时也报这一条。报错上面几行写着是哪个文件、哪张 sheet |
| `esyluban.variants 里 x 写了两次`<br>`esyluban.variants lists x twice` | `esyluban.variant.duplicate` | `luban.conf` 的 `esyluban.variants` 里有重复的名字 |
| `-o x 里的变体 y 没有在 luban.conf 的 esyluban.variants 里声明`<br>`-o x: variant y is not declared in esyluban.variants` | `esyluban.output.undeclared_variant` | 命令行 `-o 表名@变体` 的变体不在 `esyluban.variants` 里 |
| `variantKey:'x' 已存在，但 variantName 'y' 不在`<br>`variantKey:'x' exists, but variantName 'y' is not in` | `error.def.field.variant_not_in_list` | 字段变体（数据表里 `name@en` 这样的列）里没有 `--variant` 选中的名字，也没有默认值可用。字段变体是上游 Luban 的功能，EsyLuban 不推荐使用，同一份数据的几个版本放进 `variant_<名字>` 文件夹，见[安排表格](organizing-tables.md#同一张表要有几个版本) |
| `导入表失败`<br>`Failed to import tables` | `esyluban.import.failed` | 有一个 Excel 文件读不出来。报错下面的 `file:` 是哪个文件，再下一条是原因，常见的是文件损坏、设了打开密码，或者不是 Excel 文件、只是扩展名为 `.xlsx` |
| `tableImporter.scanPath 指向的路径不存在`<br>`tableImporter.scanPath points to a path that does not exist` | `esyluban.import.scan_path_not_found` | `-x tableImporter.scanPath=` 给的路径不对。相对路径按运行 Luban 时的当前文件夹计算 |
| 读 json 时报 `requires an element of type 'Object', but the target element has type 'Array'` | 无 | `input` 漏写了开头的 `*`，整个数组被当成一条记录。数组里每个元素是一条记录时，写成 `input="*@文件"` 或 `input="*字段@文件"`，见[常见配置](recipes.md#工具生成的数据) |

## 没有报错，但结果不对

这一类最费时间：导出显示成功，退出码是 0，问题要到程序或游戏里才暴露。

### 窗口显示 `Done.`，日志里有 `ERROR`

`ref` 找不到、`path` 文件不存在、`regex` 不匹配这类检查不通过，属于校验失败：日志里有 `ERROR`，数据照常导出，右键导出窗口里日志的最后一行仍是 `Done.`，退出码仍是 0。

```
gen.bat -t client -d json             exit=0   日志里有 ERROR
gen.bat -t client -d json --strict    exit=1
```

- 手动导出后，看日志里有没有 `|ERROR|`，不要只看最后一行。
- 日志里的校验失败可能来自别的表。导出时检查所有表，`ERROR` 行里的记录名写着是哪张表，比如 `shop.TbGoods[2]`。
- 提交检查和 CI 里用 `check.bat` 或加 `--strict`，否则校验失败拦不住，见[常见配置](recipes.md#把校验接进提交流程)。

### 数字列里空着的单元格变成了 0

数字类型的单元格空着时读成 `0`，开关读成 `false`，不报错。要求必填时在字段名前加 `!`（`!count`），要区分没填和 `0` 时把类型写成可为空（`int?`），见[填写数据](filling-data.md#数字文字开关和时间)。

### 某个字段在产物里不见了

字段的分组名写错时不报错，退出码 0，日志里没有任何提示，这个字段从每个 target 里消失。表、结构和枚举上的分组名写错时导出中止，报 `error.def.type.group_not_found`。

最常见的写法错误是给类型单元格里的 `&group=` 加了引号：`int&group="c"` 得到的分组名是带引号的 `"c"`，对不上任何 target。这里的规矩与 B1 相反，见[表格式参考](table-format.md#类型行)。

排查办法：把同一张表分别用 `-t client` 和 `-t all` 导出，比较两份产物的字段。`-t all` 里也没有的字段，就是分组名写错了。

### 一个结构多填的值不见了

分隔符写法里，一个结构多填了值时不报错，多出的值被丢弃。中间空一位（`1,,3`）时，空位被跳过，后面的值依次前移。见[填写数据](filling-data.md#填错时的表现)。

### 生成的代码里类型不是映射的那个

`<mapper>` 的 `target` 与 `codeTarget` 两个条件要同时满足，有一个对不上就当作没写，不报错，生成的代码用回 Luban 自己生成的类型。检查这次导出的 `-t` 和 `-c` 是否都在 mapper 的属性里，见[常见配置](recipes.md#让配置里的类型直接用引擎已有的类)。

### `-x` 设的参数没有生效

`-x` 的前缀只认 dataTarget 和 codeTarget 的名字，不认 `-t` 的 target。`-x client.outputDataDir=...` 不会生效。

日志里搜 `[dead xargs]`，EsyLuban 会为这种写法给出告警。正确的写法见[导出格式与输出目录](targets-and-output.md#xargs-的前缀只认-datatarget-和-codetarget)。

## 右键菜单

| 现象 | 原因与处理 |
|---|---|
| 右键菜单里没有这两项 | 安装没有完成。以管理员身份运行安装脚本，窗口里显示 `Context menus installed` 即装好。Windows 11 上还要先点「显示更多选项」，或者[换回完整的右键菜单](context-menu.md#在-windows-11-上换回完整的右键菜单) |
| `Luban runtime not found` | `runtime` 文件夹没有和 `luban.conf` 放在一起。发布包解压后，两者都在 `Tools/Luban/` 下 |
| `Tools\Luban\luban.conf not found within 5 levels above` | 右键的位置与 `Tools/Luban/` 之间隔了超过 5 层文件夹，或者项目没有按推荐的布局摆放 |
| `Export script not found` | `Tools\Luban\contextmenu\` 被删了。注册表指向的只是转发脚本，导出由这个文件夹里的实现脚本完成，这个文件夹不能删 |
| 某个 target 报「ref 引用的表没有导出」 | `contextMenu.data.targets` 里列了一个分组不含所选表的 target。只列真正含有这些表的 target，只给测试用的 target 不要放进右键菜单 |
| `Cannot parse:` | `luban.conf` 里写了 JSON 注释或者末尾多余的逗号。Luban 能读，右键菜单用 Windows PowerShell 5.1 读这个文件，两样都不接受 |
| 装了两套项目工具，右键菜单互相覆盖 | 安装时给一个套件名区分：`install_luban_context_menu.bat <套件名>`，见[右键菜单](context-menu.md#一台电脑装几套) |

## 输出文件夹

| 现象 | 原因与处理 |
|---|---|
| 导出后输出文件夹里别的文件不见了 | `outputDataDir` 指向了一个混放其他资源的文件夹。Luban 在写入前清理输出文件夹。把 `outputDataDir` 改成一个只放产物的文件夹 |
| 日志里有 `[skip cleanup]` | EsyLuban 拦下了一次可疑的清理。按日志给的理由查：这次一个文件都没有产出（通常是分组把表全部过滤掉了），或者要删的比要写的还多（通常是几个 target 共用了同一个文件夹） |
| 几个 target 的产物互相覆盖 | 这几个 target 共用了同一个 `outputDataDir`。`xargs` 里写 `client.outputDataDir=` 不会生效，要按 target 分文件夹，每次调用时传 `-x outputDataDir=`，见[导出格式与输出目录](targets-and-output.md#按-target-分开输出文件夹) |

## 环境

| 现象 | 原因与处理 |
|---|---|
| 提示缺少 .NET，或者无法启动 | 用的是小包，电脑上没有 .NET 10。安装运行时，或者换 standalone 包（解压即用） |
| 从源码构建后不能运行 | 先运行 `esyluban\scripts\build.bat` |
| `The current directory is invalid` | 路径太深。Windows 大多数路径的上限是 260 个字符，项目放得深一点就会超出，而这句报错完全不指向真正的原因。把项目移到浅一点的位置。`gen.bat` 在路径超过 200 个字符时提前告警 |
| 报错全是英文 | 报错的语言随 Windows 的界面语言。要看中文时加 `--locale zh`，比如 `gen.bat -t client -d json --locale zh`。右键菜单在 `luban.conf` 的 `contextMenu` 里把 `extraArgs` 设成 `["--locale", "zh"]`。本文的表里中英文原文都有，不改也能查 |

## 还是没有解决

日志写出了具体是哪张表、哪个单元格。导出中止时，`错误位置` 一行指出 sheet、字段和单元格：

```
ERROR|文件:        Sheet1@D:\MyGame\Tools\Luban\../../DataTables\skills.xlsx
ERROR|错误位置:    Sheet:Sheet1 字段:max_level 位置:[E5] abc
ERROR|错误:        abc 不是 int 类型值
```

校验失败时，一行 `ERROR` 写出记录、字段、值和来源：

```
ERROR|记录 shop.TbGoods[2].item_id = 9999 (来自文件:Sheet1@...\DataTables\goods.xlsx) 在引用表:demo.TbItem 中不存在
           表名    主键 字段名  填的值          哪个文件的哪张 sheet
```

方括号里是记录的主键，不是行号。按这两种信息就能找到 Excel 里具体的单元格。

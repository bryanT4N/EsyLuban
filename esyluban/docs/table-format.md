# 表格式参考

本文按 sheet 从上到下的顺序，列出表的每个部分的写法和规则：A1、B1、表头行、字段名行、类型行、数据行，最后是表内定义结构和枚举的 sheet。用这些写法完成具体的事，见[填写数据](filling-data.md)和[安排表格](organizing-tables.md)。

## A1 单元格

| A1 的内容 | 结果 |
|---|---|
| `##export` 或 `##export=true` | 这张 sheet 是一张表，导出。不分大小写 |
| `##export=false` | 不导出 |
| 以 `#` 开头、含有 `export` 的其他写法，比如 `## export`、`#export`、`##exportt`、`##export=1` | 不导出，日志里有一条 `[bad A1]` 告警 |
| 看上去是 `##export` 或 `##export=true`，但带有看不见的字符，比如零宽空格 | 导出中止，报 `error.schema.identifier_format_character` |
| 其他内容，或者空着 | 不是表，不导出，也不告警 |

## B1 单元格

B1 写表的定义，格式是 `键="值"`，几项之间用 `&` 连接：

```
full_name="item.TbItem" & mode="list" & comment="道具表"
```

- 值用英文双引号括起来。
- A1 是 `##export`、B1 空着时，这张 sheet 不导出，日志里有一条 `[empty B1]` 告警。
- 写错格式时导出中止，报错码以 `esyluban.b1.` 开头，见[报错速查](troubleshooting.md#报了具体的错)。
- 键和值里有看不见的字符（比如零宽空格）时导出中止，报 `error.schema.identifier_format_character`。`comment`、`tags`、`input` 的值不检查。

| 键 | 缺省 | 含义 |
|---|---|---|
| `full_name` | 必填 | 表的名字，写成 `模块.表名`。决定输出文件名和生成代码里的名字。表名在整个项目里不能重复，模块不同也不行。只有 `variant_<名字>` 文件夹里同一张表的变体与默认版同名 |
| `value_type` | 由表名推导：`TbItem` 推导出 `Item` | 记录的结构名。表名不以 `Tb` 开头时要写。`read_schema_from_file="true"` 且没写模块时，模块与表相同 |
| `read_schema_from_file` | `false` | `true` 表示字段定义写在本表的 `##var`、`##type` 两行里。`false` 表示结构由别处定义，`##type` 行不读。只接受 `true`、`false`、`1`、`0` |
| `mode` | `map` | `map`：按主键查找。`one`：只有一条记录。`list`：按顺序排列，可以没有主键。写别的值报 `esyluban.b1.bad_mode` |
| `index` | 第一个字段 | 主键字段，见下面[index 的含义随 mode 变化](#index-的含义随-mode-变化) |
| `input` | 本 sheet | 数据从哪里读，见下面[input](#input) |
| `output` | 由 `full_name` 推导：`.` 换成 `_`，全部转为小写，比如 `item_tbitem` | 输出文件名，见下面[output](#output) |
| `group` | 空 | 这张表属于哪些分组，以 `,` 或 `;` 分隔。空着时属于所有缺省分组。分组由程序员在 `luban.conf` 里声明，见[常见配置](recipes.md#客户端和服务端要不同的字段) |
| `comment` | 空 | 表的说明，写进生成的代码。`read_schema_from_file="true"` 时也是记录结构的说明 |
| `tags` | 空 | 自定义的键值对，以 `#` 分隔，比如 `tags="priority=high#category=core"` |

B1 里不能写 `variant` 或 `variants`，写了报 `esyluban.b1.variant_key`。一张表的变体由 `variant_<名字>` 文件夹决定，变体那一份的 B1 照抄默认版。两份的 `output`、`mode`、`index` 写得不一样时报 `esyluban.b1.variant_mismatch`，没写也算一种写法。

### index 的含义随 mode 变化

| mode | `index` 的含义 |
|---|---|
| `map` | 只能是一个字段名。空着时取第一个字段。写 `a+b` 报 `error.def.table.index_not_exist` |
| `list` | `a,b,c` 表示三个各自独立的索引，`a+b+c` 表示一个由三个字段组成的联合索引。可以空着 |
| `one` | 不读 `index` |

主键字段的类型不能可为空（报 `index:'x' 不能为 nullable类型`），也不能是 `datetime`、结构或容器（报 `的类型:'X' 不能作为index`）。

### input

`input` 的路径从数据文件夹（`DataTables`）算起。

| 写法 | 读什么 |
|---|---|
| 不写 | 本 sheet |
| `input="props"` | `props` 文件夹里所有层级的文件，合成一张表 |
| `input="item/gear.xlsx"` | 这个文件的所有 sheet，合成一张表 |
| `input="武器@item/gear.xlsx"` | 这个文件里名为 `武器` 的 sheet |
| `input="item/weapons.xlsx,item/armors.xlsx"` | 逗号分隔的几处，合成一张表 |

`@` 左边是 sheet 名，右边是文件。不写 B1 的 sheet 以 `##var`、`##type` 两行开头，A1 不以 `##` 开头的 sheet 被跳过。写法与例子见[安排表格](organizing-tables.md#一张表拆成几个文件)。json 这类工具生成的数据文件见[常见配置](recipes.md#工具生成的数据)。

### output

`output` 的值当作路径使用，可以带文件夹，层级不限，大小写原样保留：

```
full_name="matrix.TbMatrixList" & output="matrix/nested/TbMatrixList"
```

产物写到输出文件夹下的 `matrix/nested/TbMatrixList.json`。生成的代码随之改为读这个路径。完整的规则见[导出格式与输出目录](targets-and-output.md#输出文件名)。

## 表头行

A 列以 `##` 开头的行是表头行。第一个不以 `##` 开头的行起是数据行。

| 行标签 | 作用 |
|---|---|
| `##var` | 字段名行。可以出现多次，第二次起写下一层的字段名 |
| `##+` | 下一层的字段名行，作用与再写一行 `##var` 相同 |
| `##type` | 类型行。只在 B1 写了 `read_schema_from_file="true"` 时读取 |
| `##group` | 字段的分组 |
| `##desc`、`##comment` | 字段的说明 |
| `##column`、`##vertical` | 这张表是纵表，见下面[纵表](#纵表) |
| `##` | 没有标签的行，用作注释行 |

- **标签用 `#` 叠加。** `##var#column` 与 `##column#var` 相同。用 `&` 连接时报 `error.excel.ampersand_separator`。
- **A1 下面的第一行只接受 `var`、`+`、`type`、`comment`、`column`、`vertical` 这几个标签**，写其他标签报 `error.excel.invalid_meta`。`##group`、`##desc` 放在后面的行。
- **字段名行是第一个含 `var` 或 `+` 的行。** A1 下面的第一行写 `##` 或只写 `##column` 时，这一行也被当成字段名行。
- **标签拼错时日志里有一条 `warn.excel.unknown_row_tag`**，指出拼错的标签。拼错的是 `##var` 时还报 `error.excel.no_title_row`。
- **字段说明按顺序取：** `##desc` 行，没有时取 `##comment` 行，再没有时取 `##type` 行之后的第一个 `##` 行。字段说明写进生成的代码。

## 字段名行

`##var` 行的单元格写字段名，字段名后可以加选项，格式是 `字段名#选项=值#选项=值`。

| 选项 | 作用 | 写法 |
|---|---|---|
| `sep` | 把一个单元格按分隔符分成几个值 | `nums#sep=,` |
| `multi_rows` | 这个字段的值跨几行填写 | `drops#multi_rows=1`，简写 `*drops` |
| `non_empty` | 单元格不能空着 | `name#non_empty=1`，简写 `!name` |
| `default` | 单元格空着时用的值 | `level#default=1` |
| `format` | 单元格的写法：`stream`、`lite`、`lua`、`json` | `drops#format=lite` |

- `##var` 行只接受这五个选项。其他选项要写在 `##type` 行，写在 `##var` 行报 `excel标题列:'X' 不支持tag:'Y',请移到##type行`。
- `format` 只有四个取值，写别的报 `Unsupported data parser type`。`stream` 是缺省的分隔符写法。四种写法的样子见[填写数据](filling-data.md#四种写法)。
- `sep` 写在字段名上与写在类型里不同：写在字段名上时整个单元格一次分开，写在类型里时逐层分开。推荐写在类型里，规则见[填写数据](filling-data.md#分隔符写法)。
- 字段名以 `#` 开头的列不导出，用来停用一列。字段名空着的列也不导出。
- 字段名里有看不见的字符（比如零宽空格）时导出中止，报 `error.schema.identifier_format_character`，并指出是哪个单元格。
- 第一个字段自动不能空着。

## 类型行

`##type` 行的单元格先按 `&` 分成两段。`&` 之前是类型，类型属性和检查项都写在这里。`&` 之后是字段属性，只接受 `group=`、`comment=`、`tags=` 三个。

把 `index`、`ref`、`path`、`range`、`sep`、`regex` 写到 `&` 之后时报 `error.schema.title_type_attr`，报错里给出正确的写法。

**`&` 之后的值不加引号**，这一点与 B1 相反：

| 写法 | 结果 |
|---|---|
| `int&group=c` | 字段属于分组 `c` |
| `int&group="c"` | 分组名是带引号的 `"c"`，三个字符 |

字段的分组名写错时不报错：导出成功，日志里没有任何提示，这个字段从每个导出目标里消失。表、结构和枚举上的分组名写错时导出中止，报 `error.def.type.group_not_found`。同一字段既有 `##group` 行又有 `&group=` 时，以 `##group` 行为准。

### 基础类型

| 写法 | 别名 | 说明 |
|---|---|---|
| `bool` | | `true`、`false`、`1`、`0`、`yes`、`no`、`y`、`n`，不分大小写。空着读成 `false` |
| `byte` | `uint8` | |
| `short` | `int16` | |
| `int` | `int32` | |
| `long` | `int64` | 绝对值不能超过 9007199254740991，即 2 的 53 次方减 1。超出时导出中止，报 `error.data.long_out_of_range`。超出这个范围的整数，在按 double 读数字的环境（比如 JavaScript）里会失去精度 |
| `float` | `float32` | |
| `double` | `float64` | |
| `string` | | 空着读成空文字 |
| `text` | | 等同于 `string#text=1`，属于上游 Luban 的本地化。EsyLuban 推荐文字字段写成 `string#ref=text.TbText`，见[填写数据](filling-data.md#玩家看得到的文字) |
| `datetime` | `time` | `yyyy-M-d HH:mm:ss`、`yyyy-M-d HH:mm`、`yyyy-M-d HH`、`yyyy-M-d` |

数字类型空着读成 `0`。`vec2`、`vec3`、`vec4` 不是内置类型，用之前要先定义。

### `?` 与 `!`

写在类型名的末尾，可以同时写（`int?!`）：

- `int?`、`Reward?`：可以为空，空单元格读成空值。容器的元素不能可为空，写了报 `container element type can't be nullable`。
- `int!`：值不能是缺省值（数字不能是 `0`，文字不能是空文字），即 `not-default` 检查。

结构可以为空时，按多列填写的结构由 `$type` 列表示是否为空：写 `null` 表示空，写 `{}` 或结构自己的名字表示不为空。写别的报 `可空标识:'X' 不合法`。

### 容器

| 写法 | 说明 |
|---|---|
| `array,<T>` | 数组 |
| `list,<T>` | 列表 |
| `set,<T>` | 集合。元素不能是容器，否则报 `set的元素不支持容器类型` |
| `map,<K>,<V>` | 字典。键不能是容器 |

一对键值没有单独的类型，用一个有两个字段的结构表示。填在一个单元格里时，容器没有默认的分隔符，见[填写数据](filling-data.md#分隔符写法)。

### 枚举与 flags

枚举字段接受枚举项的名字、别名和数值。名字区分大小写，写错报 `error.def.enum.invalid_name`。`flags` 枚举可以写几项的组合，组合的分隔符缺省是 `|`（`READ|WRITE`），可以用 `#sep=` 改。

### 结构与多态

字段类型写结构的全名（`mail.Reward`）或同一模块里的短名（`Reward`）。多态结构的值要写明子结构的名字：填在一个单元格里时写在值的开头（`Circle=100`），按多列填写时写在 `$type` 列。见[填写数据](filling-data.md#几种情况各要不同的参数)。

### 属性写在容器上还是元素上

类型在第一个顶层逗号处分开，逗号左边的属性属于容器，右边的属于元素。括号里的逗号、分号、`#` 都不算顶层。所以要把属性写在容器上，就把容器名和容器的属性一起用括号括起来：

```
(list#sep=;#(size=[2,3])),int
 └──────── 容器 ────────┘ └元素┘
```

这一串的容器是 `list`，带 `sep=;` 和 `size=[2,3]`。元素是 `int`，没有属性。`size` 在 `list` 上，检查的是列表的长度。

| 写法 | 属性在哪里 |
|---|---|
| `(list#sep=;#(size=[2,3])),int` | `size` 在 `list` 上 |
| `list,int#(range=[1,10])` | `range` 在元素 `int` 上，逐个元素检查 |
| `(list#sep=\|),(int#ref=test.TbTestBeRef)` | `sep` 在 `list` 上，`ref` 在元素上 |

- 漏掉外层括号时导出中止：`list#sep=;#(size=[2,3]),int` 在顶层的 `;` 处被分开，最后报 `invalid type. module:'x' type:''`。
- 只能写在容器上的检查写到元素上时，读定义时就报错：`(list),(int#size=2)` 报 `type:int field:X not support size validator`。
- `map` 用第一个顶层的 `,` 或 `;` 分开键和值。键或值的属性里有逗号时，必须加括号：`(map#sep=,),int#ref=A,int#ref=B`。
- `group` 和 `seq` 不能写在类型里，写了分别报 `error.schema.group_reserved` 和 `error.schema.seq_typo`。

### 校验器

检查项写在类型里，格式是 `#名字=值`，写在要检查的那一层类型上。值里有 `,`、`;`、`#` 时，用括号把整项括起来：`string#(set=AA,BB)`。

| 校验器 | 写法 | 适用的类型 | 不通过时 |
|---|---|---|---|
| `not-default` | `int!` 或 `#not-default` | 任意类型 | `error.validator.not_default` |
| `range` | `int#(range=[1,100])`、`int#(range=(1, 10])`、`float#(range=[1.1, 2.2])` | 数字类型 | `error.validator.range.out_of_range` |
| `size` | `(array#size=2),int`、`(list#(size=[1, 3])),int`、`(set#(size=[1,])),int` | `array`、`list`、`set`、`map` | `error.validator.size.mismatch` |
| `set` | `string#(set=AA,BB)`、`list,int#(set=1,2,3)` | 整数、枚举、文字 | `error.validator.set.not_in_set` |
| `regex` | `string#(regex=^[A-Z]{3}$)` | 文字 | `error.validator.regex.mismatch` |
| `path` | `string#(path=unity)` | 文字 | `error.validator.path.not_found` |
| `ref` | `int#ref=item.TbItem` | 与被引用表的主键类型相同 | `error.validator.ref.not_found` |
| `index` | `(list#index=id),Foo` | 元素是结构的 `array`、`list`、`set` | `error.validator.index.duplicate` |
| `text` | 类型写 `text` | 文字 | `error.validator.text.invalid_key` |

校验器写在不适用的类型上时，读定义时就报错，不用等到有数据。

不通过的检查属于校验失败：日志里有 `ERROR`，数据照常导出。程序员的提交检查用 `--strict` 运行，有校验失败就不通过，见[常见配置](recipes.md#把校验接进提交流程)。

**`range` 与 `size` 用同一种区间写法。** 只写一个整数表示恰好等于（`size=4`）。区间的首字符是 `[` 或 `(`，末字符是 `]` 或 `)`，两端可以混用（`[1, 10)`）。一端留空表示这一端不限（`[1,]`、`(,100)`）。写法不对时报 `range定义不合法`。`range` 的小数区间把非整数的端点各放宽 `1e-6`，吸收浮点误差。

**`set` 只用逗号分隔。** `int#(set=1;2;3)` 会报错。文字的集合不去掉空格，`set=ab, cd` 的第二项是 `" cd"`，带一个前导空格。

**`regex` 的模式原样使用。** `\` 在读类型时就被当成转义符去掉，正则里的反斜杠要写两个。

**`path` 的写法是 `path=<模式>[?][;<模板>]`：**

| 值 | 含义 |
|---|---|
| `path=unity` | 相对资源根目录查找文件 |
| `path=ue` | `/Game/...` 形式，查找对应的 `.uasset` 或 `.umap` |
| `path=godot` | `res://` 开头，去掉前缀后查找文件 |
| `path=normal;<前缀>*<后缀>` | 自定义的替换模板，第二段必须含 `*` |

模式名后加 `?` 表示可以空着（`path=unity?`）。程序员没有配置资源根目录（`pathValidator.rootDir`）时，`path` 检查全部跳过，日志里有一条告警「path 校验已禁用」。

**`ref` 的写法是 `ref=[<索引字段>@]<表名或引用组>[?]`**，几项用逗号并列：

| 引用的目标 | 写法 |
|---|---|
| `mode="map"` 的表 | `int#ref=item.TbItem`，不能再指定字段 |
| `mode="list"` 的表 | `int#ref=id1@test.TbMultiIndexList`，必须指定索引字段 |
| 引用组 | `int#ref=test_ref_group`，不能指定索引字段 |
| 缺省值不检查 | 末尾加 `?`：`int#ref=item.TbItem?`，`0` 和空文字不检查 |
| 容器的元素 | `(list#sep=\|),(int#ref=test.TbTestBeRef)` |

单例表（`mode="one"`）不能被引用。被引用的表必须在同一次导出里，否则报 `error.validator.ref.not_exported`。类型写成可为空（`int?#ref=item.TbItem`）时，空单元格读成空值，也不检查。

**`index` 只对 `array` 和 `list` 生成按字段查找的代码。** 写在 `set` 上能通过检查，不生成代码。

**`text` 和 `path` 依赖程序员的配置。** `text` 属于上游 Luban 的本地化，配置了 `l10n.*` 才检查，没有配置时不检查也不提示。EsyLuban 推荐的文字字段用 `ref` 检查 key。

## 一个字段占多列

### 多层字段名

上层字段名写在一行 `##var`，下层字段名写在后面的 `##var` 或 `##+` 行：

```
##var   id    rewards
##type  int   Reward
##+           item_id    count
```

下层字段名从上层字段所在的列开始逐列排开。`##type` 只写上层字段所在的那一格，放在两个字段名行之间或之后都可以。

### 列的范围：合并单元格或方括号

上层字段占几列，有两种标法。

**合并上层字段名的单元格**，覆盖全部下层字段所在的列。例子见[填写数据](filling-data.md#一个结构占几列)。

**或者用 `[字段名` 和 `字段名]` 一对方括号标出范围**，不合并单元格：

|  | A | B | C | D | E | F |
|---|---|---|---|---|---|---|
| **2** | `##` | `id` | `[b` | | | `b]` |
| **3** | `##+` | | `y1` | `y2` | `y3` | |
| **4** | | 1 | 21 | 221 | 23 | |

结束的方括号自己占一列（上例的 F 列），下层字段从开始的方括号那一列排起。结束方括号里的名字必须与开始的完全相同，否则报 `error.excel.group_end_mismatch`。

**没有标出范围时只算一列。** 忘了合并时报 `error.excel.missing_column`，说某个下层字段缺列：上层字段只占一列，后面的下层字段没有位置。同一个字段名出现两次又不构成范围时，报 `error.excel.duplicate_column`。

### 一条记录跨几行

字段名前加 `*`，`##type` 写 `list,<结构>`，下一个字段名行写结构的字段，并标出列的范围（合并单元格或 `[*drops` 与 `*drops]`）。上层字段只在每条记录的第一行填写主键，元素每行一个。例子见[填写数据](filling-data.md#一个元素占一行)。

| 规则 | 说明 |
|---|---|
| 字段名前加 `*` | `*drops` 与 `drops#multi_rows=1` 相同 |
| `##type` 写 `list,<结构>` | 写在上层字段那一列 |
| 下一个字段名行写结构的字段 | 从上层字段那一列开始逐列排开 |
| 标出列的范围 | 合并单元格，或用方括号 |

元素的结构要先定义好。一行字段名表达不了嵌套的结构，`read_schema_from_file="true"` 只能从表头推导出记录本身的结构。在同一个文件的 `__beans__` sheet 里定义元素的结构，见下面[表内的 `__beans__` 和 `__enums__` sheet](#表内的-__beans__-和-__enums__-sheet)。

### `$key`、`$value` 和 `$type`

按多列展开时，用这几个特殊的列名占位：

| 列名 | 用在 |
|---|---|
| `$key` | 字典的键所在的列。字典的值要是结构，后面几列写值的字段 |
| `$value` | 多态结构的值所在的列 |
| `$type` | 多态结构的子结构名所在的列。也可以写成 `__type__` |

## 纵表

第一个字段名行带 `column` 或 `vertical`（`##column`、`##var#column`、`##column#var` 都可以）时，表转 90 度：字段名在 A 列从上往下排，每一列是一条记录。

|  | A | B | C | D |
|---|---|---|---|---|
| **1** | `##export` | `full_name="common.TbConst" & mode="one" & read_schema_from_file="true"` | | |
| **2** | `##var#column` | `##type` | `##` | |
| **3** | `x1` | `int` | 常量1 | 1101 |
| **4** | `x2` | `string` | 常量2 | abc |

A 列是字段名，B 列是类型，C 列是说明，D 列起每一列是一条记录。上例是单例表，只有 D 一列。D2 是记录标签的位置，空着。

纵表也可以一条记录跨几行，合并的方向变成纵向：字段名所在的单元格纵向合并几行。

## 数据行

- **A 列是记录标签，不是行号。** 多个标签用逗号分隔，一律转为小写。
- **数据中间的空行被跳过**，不会截断表。连续空行达到 300 行时，日志里有一条告警 `warn.excel.too_many_empty_rows`。
- **第一个字段不能空着。** 第一个字段默认是主键，自动不能为空，空单元格不会被读成 `0`。

| 记录标签 | 效果 |
|---|---|
| `##` | 这条记录不导出 |
| `unchecked` | 这条记录跳过所有检查 |
| 其他名字 | 由程序员在导出时按标签筛选，见[常见配置](recipes.md#不让测试数据进正式包) |

## 表内的 `__beans__` 和 `__enums__` sheet

数据表的文件里，名为 `__beans__` 或 `__enums__` 的 sheet 定义只在这个文件里使用的结构和枚举。同一个文件里的几张表可以共用，别的文件用不到。几个文件共用的结构和枚举由程序员统一定义，格式与这里相同，见[常见配置](recipes.md#多张表共用的结构与枚举)。

两种 sheet 的 A1 都写 `##export`，B1 空着。第 2 行是主列，第 3 行是子列，第 4 行起是数据。主列和子列都要齐全，值可以空着。少一列时导出中止，报 `error.excel.missing_column`，指出缺的列。

结构、字段、枚举、枚举项的名字和 `parent` 里有看不见的字符（比如零宽空格）时导出中止，报 `error.schema.identifier_format_character`。

`__enums__` 先于 `__beans__` 读取，所以结构的字段可以用同一个文件里的枚举。

### `__beans__`

| 主列 | 含义 |
|---|---|
| `full_name` | 结构的全名 |
| `parent` | 父结构的全名，用于多态 |
| `valueType` | 是否值类型 |
| `alias` | 别名 |
| `sep` | 这个结构填在一个单元格里时的分隔符 |
| `comment` | 说明 |
| `tags` | 自定义的键值对，以 `#` 分隔 |
| `group` | 分组 |
| `*fields` | 字段，一个字段一行。在第 2 行合并覆盖下面的子列 |

`*fields` 的子列：`name`、`alias`、`type`、`group`、`comment`、`tags`、`variants`。`variants` 供上游 Luban 的字段变体使用，EsyLuban 不推荐使用这个功能，这一列空着即可，见[迁移与升级](migration-and-upgrade.md#上游的字段变体)。

### `__enums__`

| 主列 | 含义 |
|---|---|
| `full_name` | 枚举的全名 |
| `flags` | 是否位标记枚举，是时可以写几项的组合 |
| `unique` | 枚举项的值是否不能重复 |
| `group` | 分组 |
| `comment` | 说明 |
| `tags` | 自定义的键值对 |
| `*items` | 枚举项，一项一行。在第 2 行合并覆盖下面的子列 |

`*items` 的子列：`name`、`alias`、`value`、`comment`、`tags`。`flags` 枚举的 `value` 可以写成组合：`WRITE|READ`。

---

报错的原因和处理办法见[报错速查](troubleshooting.md)。

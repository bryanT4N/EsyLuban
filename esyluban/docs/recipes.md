# 常见配置

本文每一节解决一个常见的需求：改哪个文件，加哪几行，导出的命令，产物在哪里。`luban.conf` 每一项的完整说明见[配置参考](configuration.md)。

## 客户端和服务端要不同的字段

同一张道具表，客户端要图标路径，服务端要掉落权重，两边都不要对方的字段。

### 1. 声明分组

在 `luban.conf` 里：

```json
"groups": [
  {"names":["c"], "default":true},
  {"names":["s"], "default":true}
]
```

`default:true` 表示没标分组的字段属于这个分组。按上面的配置，没标分组的字段客户端和服务端都有。多数字段不用标分组。

### 2. 只给要区分的字段标分组

在表里加一行 `##group`，只填要区分的列：

|  | A | B | C | D |
|---|---|---|---|---|
| **2** | `##var` | `id` | `icon` | `drop_weight` |
| **3** | `##type` | `int` | `string` | `int` |
| **4** | `##group` | | `c` | `s` |
| **5** | | 1001 | `Icons/1001.png` | 50 |

`id` 没标，两边都有。`icon` 只给客户端，`drop_weight` 只给服务端。

一个字段属于几个分组时写 `c,s`。整张表只给一边时，在 B1 写 `group`：`full_name="item.TbDropRule" & group="s"`。

### 3. 建两个 target

```json
"targets": [
  {"name":"client", "manager":"Tables", "groups":["c"], "topModule":"cfg"},
  {"name":"server", "manager":"Tables", "groups":["s"], "topModule":"cfg"}
]
```

### 4. 分别导出

```bat
gen.bat -t client -d json -c cs-simple-json ^
  -x outputDataDir=..\..\Client\Assets\GameConf ^
  -x outputCodeDir=..\..\Client\Assets\Scripts\Config

gen.bat -t server -d json -c cs-dotnet-json ^
  -x outputDataDir=..\..\Server\GameConf ^
  -x outputCodeDir=..\..\Server\Config
```

右键菜单的配置见[右键菜单](context-menu.md#按-target-分开输出文件夹)。

### 分组对代码的影响

分组也作用于生成的代码：客户端的 `Item` 类里没有 `DropWeight` 成员，只给服务端的表在客户端不生成类。用错时编译不过，不会在运行时拿到空值。结构里的字段同样按分组筛选。

某个 target 导出时报 `error.validator.ref.not_exported`（被引用的表没有导出），通常是分组漏配：A 表引用 B 表，B 表的分组不在这个 target 里。给 B 表加上这个分组，或者给这条引用的字段标上同样的分组。

## 按模块把产物分到不同文件夹

数据的产物缺省都在 `outputDataDir` 的同一层（`item_tbitem.json`、`skill_tbskill.json`）。表多了要按模块分开时，在每张表的 B1 写 `output`，值当作路径使用：

```
full_name="item.TbItem" & output="item/TbItem"
```

产物写到 `outputDataDir/item/TbItem.json`，生成的代码随之改变。

- 文件夹由每张表自己决定，加一张表不用改 `luban.conf`。
- `-x client.outputDataDir=...` 不会生效，`-x` 的前缀只认 dataTarget 和 codeTarget 的名字。按 target 分文件夹见[导出格式与输出目录](targets-and-output.md#按-target-分开输出文件夹)。
- 输出文件夹在导出前被清理，不要指向放着手写代码的文件夹，比如 `Assets/Scripts`。

## 不让测试数据进正式包

策划把测试道具和正式道具填在同一张表里，正式包里不要测试道具。

在测试数据那一行的 A 列填一个标签，A 列是记录标签：

|  | A | B | C |
|---|---|---|---|
| **4** | | 1001 | 铁剑 |
| **5** | `test` | 9999 | 测试用的剑 |

正式导出时排除这个标签：

```bat
gen.bat -t client -d json -e test
```

| 参数 | 作用 |
|---|---|
| `-e`、`--excludeTag` | 导出所有不带这个标签的记录 |
| `-i`、`--includeTag` | 只导出带这个标签的记录 |

两个参数不能同时用。另有两个特殊的标签：`##` 表示这条记录不导出，`unchecked` 表示这条记录跳过所有检查，用于引用还没填好的批量数据。

## 把校验接进提交流程

`ref` 找不到、`path` 文件不存在、`regex` 不匹配这类校验失败时，Luban 记 `ERROR` 日志，退出码仍是 0，导出照常完成。要让校验失败拦住提交，运行 `check.bat`：

```bat
Tools\Luban\check.bat -t client
```

`check.bat` 读取并检查所有数据，不生成任何文件，带着 `--strict` 运行：有校验失败或导出中止的错误时，打印 `[FAIL] validation failed`，以退出码 1 结束。不带参数时检查 `client`。

在 CI 或提交钩子里用 `gen.bat` 时，要自己加 `-f` 和 `--strict`：

```bat
gen.bat -t all -f --strict
```

`-f`（`--forceLoadTableDatas`）在不导出数据时也读取并检查所有数据。不加 `--strict` 时，校验失败的退出码是 0，CI 拦不住。

用了变体的项目里，`check.bat` 检查默认版和每个变体，有一个不通过就算不通过。

## 让配置里的类型直接用引擎已有的类

配置里定义了一个 `vector3` 结构，生成的代码里就有一个 `vector3` 类。项目里已经有 `UnityEngine.Vector3`，用的时候不想每次转换。

在结构的定义上加一个 `<mapper>`：

```xml
<bean name="vector3" valueType="1" sep=",">
	<var name="x" type="float" />
	<var name="y" type="float" />
	<var name="z" type="float" />
	<mapper target="client" codeTarget="cs-bin,cs-simple-json">
		<option name="type" value="UnityEngine.Vector3" />
		<option name="constructor" value="ExternalTypeUtil.NewVector3" />
	</mapper>
</bean>
```

生成的代码里，这个字段的类型直接是 `UnityEngine.Vector3`。策划的填法不变。

| option | 写法 |
|---|---|
| `type` | 必填。目标类型的全名 |
| `constructor` | 结构要写，枚举不用写。枚举能直接转换，结构要一个转换函数 |

`target` 和 `codeTarget` 两个条件同时满足时映射才生效，有一个对不上就当作没写，不报错。示例语料里 `AudioType` 的映射：

```
-t all    -c cs-simple-json  →  (AudioType)                  没有映射
-t client -c cs-simple-json  →  (UnityEngine.AudioType)      映射生效
-t server -c cs-simple-json  →  (AudioType)                  没有映射
```

`server` 的那条 mapper 写的是 `codeTarget="cs-bin,cs-dotnet-json"`，与命令行的 `cs-simple-json` 对不上。映射没生效时不报错，生成的代码用回自己的类型，编译时才发现类型不对。一个类型要在几个 target 或 codeTarget 下映射时，写几条 `<mapper>`，或者在一条里用逗号列全。

只有 C# 支持类型映射。

## 工具生成的数据

关卡编辑器导出的关卡、AI 行为树、从后台取得的数值，这类数据由工具直接写成 json 文件更方便。EsyLuban 只从 Excel 文件里找表，所以用一个 xlsx 声明这张表，数据指向 json 文件。

### 声明表

建一个 xlsx，A1 写 `##export`，B1 写表名和 `input`，记录的结构定义在同一个文件的 `__beans__` sheet 里，或者由共用的结构定义提供（见下一节）：

```
full_name="level.TbLevel" & input="*levels@level/stages.json"
```

B1 不写 `read_schema_from_file`。`input` 的路径从数据文件夹算起。

### json 的几种形状

**一个数组，每个元素是一条记录：**

```json
[ {"id":1, "name":"火球术"},
  {"id":2, "name":"冰箭"} ]
```

```
full_name="skill.TbSkill" & input="*@skill/skills.json"
```

**一个对象，整个文件是一条记录**，用于 `mode="one"` 的表：

```json
{ "max_level": 60, "gold_cap": 999999 }
```

```
full_name="common.TbGlobalConfig" & mode="one" & input="common/global.json"
```

**数据在某个字段下面**，用 `@` 指到那一段：

```json
{ "version": 3, "levels": [ ... ] }
```

```
input="*levels@level/stages.json"
```

几层时用 `.` 逐层写：`*data.levels@level/stages.json`。

开头的 `*` 表示这里是一个数组，每个元素是一条记录。JSON 没有表的概念，从文件里看不出一个数组是一条记录还是几条记录，所以要用 `*` 写明。漏写 `*` 时，整个数组被当成一条记录，导出中止，报 `The requested operation requires an element of type 'Object', but the target element has type 'Array'.`。

### 多态

同一个数组里有不同的子结构时，用 `__type__` 写明子结构的名字：

```json
[ {"__type__":"Circle", "radius":100},
  {"__type__":"Rectangle", "width":10, "height":20} ]
```

每种格式另有自己的键（json 是 `$type`，lua 是 `_type_`），`__type__` 所有格式都认。统一写 `__type__`，以后换数据格式不用改数据。

### 其他格式

数据文件也可以是 yaml、lua、xml、csv，按扩展名识别，写法与 json 相同。

字段里常有逗号、分号时，可以用 tsv（以 tab 分列）。tsv 与 Excel 一样有 `##var`、`##type` 这些行，字段里的逗号、分号不会被分开。表仍然在一个 xlsx 的 B1 里声明，这个 xlsx 只需要 A1、B1 两个单元格：

```
full_name="item.TbItem" & read_schema_from_file="true" & input="item/items.tsv"
```

tsv 文件本身不写 `##export` 和 B1。

## 多张表共用的结构与枚举

只在一个文件里用的结构和枚举，写在这个文件的 `__beans__`、`__enums__` sheet 里，见[填写数据](filling-data.md#在表里定义结构和枚举)。几个文件共用的，放在单独的定义文件里，由程序员维护。

### 定义文件

有两种写法，可以同时用：

- **`__beans__.xlsx`、`__enums__.xlsx`**：格式与表内的 `__beans__`、`__enums__` sheet 相同，见[表格式参考](table-format.md#表内的-__beans__-和-__enums__-sheet)。
- **XML**：

```xml
<module name="item">
	<enum name="EQuality">
		<var name="WHITE" alias="白" value="1" />
		<var name="GREEN" alias="绿" value="2" />
	</enum>
	<bean name="Reward" sep=",">
		<var name="item_id" type="int" />
		<var name="count" type="int" />
	</bean>
</module>
```

`<module>` 可以嵌套，形成 `test.login` 这样的模块名。`<bean>` 放在另一个 `<bean>` 里表示继承，也可以用 `parent="其他模块.某结构"` 跨模块继承。XML 的顶层元素有 `<module>`、`<enum>`、`<bean>`、`<table>`、`<refgroup>`、`<constalias>`，`<bean>` 里是 `<var>` 与 `<mapper>`。

### 在 luban.conf 里登记

定义文件写进 `schemaFiles`。路径以 `luban.conf` 所在的文件夹为起点：

```json
"schemaFiles": [
  {"fileName":"../../DataTables/Defines",        "type":""},
  {"fileName":"../../DataTables/__beans__.xlsx", "type":"bean"},
  {"fileName":"../../DataTables/__enums__.xlsx", "type":"enum"}
]
```

- 写文件夹时，读文件夹里的所有文件。
- `type` 空着时，按文件的内容判断。xlsx 定义文件要写 `bean` 或 `enum`。
- 列出的路径不存在时导出中止。
- 不要把数据文件夹写进 `schemaFiles`。表由 `dataDir` 下的 A1、B1 声明，`schemaFiles` 只读列出的定义文件。

名为 `__beans__`、`__enums__`、`__tables__` 的文件不会被当成数据表。`Defines` 文件夹不在跳过之列，在里面放一个 A1 是 `##export` 的 xlsx，这个文件会被当成数据表导出。

## 多语言

文本表怎样组织、文字字段怎样写和检查、游戏怎样按语言取文字、配音这类数据怎样按语言分开，见[多语言](localization.md)。

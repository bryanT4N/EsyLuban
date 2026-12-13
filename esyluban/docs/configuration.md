# 配置参考

本文列出 `luban.conf` 的每个字段、`xargs` 的每个键和每个命令行参数。标着「EsyLuban 加的」的键和参数是这个 fork 自己的，在上游 Luban 的文档里查不到，其余的都是上游的。选数据格式、代码语言和输出目录，见[导出格式与输出目录](targets-and-output.md)。

## luban.conf

Luban 读五个字段：`groups`、`schemaFiles`、`dataDir`、`targets`、`xargs`。其他字段 Luban 不读，`contextMenu` 由右键菜单读取。

- 所有相对路径以 `luban.conf` 所在的文件夹（`Tools/Luban/`）为起点。
- 文件按 UTF-8 读取。
- 不要写 JSON 注释和末尾多余的逗号。Luban 能读，右键菜单用 Windows PowerShell 5.1 读这个文件，两样都不接受。

最小的配置：

```json
{
  "groups":      [ {"names":["c"], "default":true} ],
  "schemaFiles": [ ],
  "dataDir": "../../DataTables",
  "targets":     [ {"name":"client", "manager":"Tables", "groups":["c"], "topModule":"cfg"} ],
  "xargs": [
    "outputDataDir=../../Generated/Data",
    "outputCodeDir=../../Generated/Code"
  ]
}
```

发布包里的 `luban.conf` 是这份配置加上 `contextMenu` 一节，以及示例表的英文版要用的 `esyluban.variants=en`。

### groups

声明有哪些分组，哪些是缺省分组：

```json
[ {"names":["c"], "default":true},
  {"names":["s"], "default":true},
  {"names":["t"], "default":false} ]
```

没标分组的表和字段属于所有缺省分组。`default:false` 的分组只在 target 明确绑定时导出，所以一个只绑定 `t` 的 target 遇到没标分组的表时，一张表都不导出。这时 EsyLuban 拒绝清理输出文件夹，见[导出格式与输出目录](targets-and-output.md#清理的安全检查)。

### schemaFiles

几个文件共用的结构、枚举和表的定义文件：

```json
[ {"fileName":"../../DataTables/Defines",        "type":""},
  {"fileName":"../../DataTables/__beans__.xlsx", "type":"bean"},
  {"fileName":"../../DataTables/__enums__.xlsx", "type":"enum"} ]
```

- `type` 空着时按文件的内容判断，`bean`、`enum` 明确指定。
- 写文件夹时，读文件夹里的所有文件。
- 列出的路径不存在时报错，导出中止。
- 定义都写在表里时，这里写空数组。发布包里的配置就是空数组。
- 不要把数据文件夹写进来。表由 `dataDir` 下各个 sheet 的 A1、B1 声明，`schemaFiles` 只读列出的文件。

定义文件的写法见[常见配置](recipes.md#多张表共用的结构与枚举)。

### dataDir

数据文件夹，导出时从这里逐层查找表。

### targets

表 target 的定义，`-t` 的取值来自这里。

| 字段 | 作用 |
|---|---|
| `name` | `-t` 用的名字，自己起 |
| `manager` | 生成的入口类的名字，通常是 `Tables` |
| `groups` | 绑定的分组，决定这个 target 导出哪些表和字段 |
| `topModule` | 生成代码的顶层命名空间 |

常见的分工：

| target | groups | 导出 |
|---|---|---|
| `client` | `c` | 客户端要的表 |
| `server` | `s` | 服务端要的表 |
| `test` | `t` | 只用于测试的数据。`t` 通常设为 `default:false`，没标分组的表不会进来 |
| `all` | `c` `s` `e` | 全部 |

`groups` 决定导出哪些表和字段，`topModule` 决定生成的代码叫什么，两者互不相关。同一张表在 `client` 和 `server` 下可以有不同的列，结构里的字段也按分组筛选。

#### 同一份数据换一个命名空间

仓库的示例工程里有一个 `editor` target，绑定的分组与 `client` 完全相同：

```json
{"name":"client", "groups":["c"], "topModule":"cfg"},
{"name":"editor", "groups":["c"], "topModule":"editor.cfg"}
```

两者导出的数据完全相同，只有生成代码的顶层命名空间不同。这不是笔误：Unity 的编辑器程序集与运行时程序集各要一套配置类，否则同名的类型冲突。同一份数据生成两份代码，放进两个命名空间。

所以 `editor` 绑定的是编辑器需要的数据（与客户端相同），不是专给编辑器的数据。确实有一批只给编辑器用的表时，给这些表标 `group="e"`，让 `editor` 绑定 `e`。

### xargs

运行参数，字符串数组，每一项是 `key=value`，见下一节。

### contextMenu

右键菜单读取，Luban 不读，不影响命令行导出。写法见[右键菜单](context-menu.md#配置菜单)。

## xargs 的键

每一项是 `key=value`。键可以带前缀：`namespace.key=value`。查找时先找完整的键，找不到时去掉前缀的最后一段再找，直到不带前缀的键。

前缀只认 dataTarget 和 codeTarget 的名字，不认 `targets` 里的表 target。写 `client.outputDataDir=` 不报错也不生效，EsyLuban 为这类键打一条 `[dead xargs]` 告警，见[导出格式与输出目录](targets-and-output.md#xargs-的前缀只认-datatarget-和-codetarget)。

### 输出

| 键 | 作用 |
|---|---|
| `outputDataDir` | 数据的输出文件夹 |
| `outputCodeDir` | 代码的输出文件夹 |
| `{dataTarget}.outputDataDir` | 某种数据格式的输出文件夹，比如 `json.outputDataDir` |
| `{codeTarget}.outputCodeDir` | 某种代码语言的输出文件夹，比如 `cs-simple-json.outputCodeDir` |
| `{dataTarget}.fileExt` | 数据文件的扩展名 |
| `outputCodeExtension` | 代码文件的扩展名 |

查找顺序见[导出格式与输出目录](targets-and-output.md#查找规则)。

### 清理

| 键 | 作用 |
|---|---|
| `cleanUpOutputDir` | 导出前删掉输出文件夹里不属于这次产物的文件。缺省开启 |
| `outputSaver.{dataTarget}.cleanUpOutputDir` | 同上，只对一种数据格式 |
| `forceCleanUpOutputDir` | EsyLuban 加的。跳过清理的安全检查，强制清理 |

带前缀的键优先于命令行的不带前缀的键。命令行的 `-x` 只覆盖 `luban.conf` 里完全同名的键，而查找时先找带前缀的。所以 `luban.conf` 里写了 `outputSaver.json.cleanUpOutputDir=1` 时，命令行的 `-x cleanUpOutputDir=0` 不起作用，右键导出几张表时会删掉其他表的产物。右键菜单为此两种键都传。不写这两个键时缺省就是开启，所以不必写。

清理的规则和安全检查见[导出格式与输出目录](targets-and-output.md#输出文件夹会被清理)。

### 校验、变体与多语言

| 键 | 作用 |
|---|---|
| `pathValidator.rootDir` | `path` 检查的路径起点。指向工程的根目录，不是 `Assets` 文件夹。没有这个键时 `path` 检查全部跳过 |
| `esyluban.variants` | EsyLuban 加的。声明有哪些变体，比如 `esyluban.variants=en`，几个变体以 `,` 分隔。默认版之外，每个变体导出完整的一份，放在输出文件夹下以变体命名的子文件夹里。没写这个键时，`variant_` 文件夹只是普通的文件夹 |
| `l10n.*` | 上游 Luban 的本地化：导出时把 key 换成文字，每种语言一套数据。EsyLuban 推荐的多语言做法不用这组键，见[多语言](localization.md) |

### 代码风格

| 键 | 作用 | 例子 |
|---|---|---|
| `codeStyle` | 一套命名风格 | `csharp-default`、`java-default` |
| `namingConvention.{codeTarget}.{位置}` | 单独改某一处的命名 | `namingConvention.cs-bin.field=pascal` |
| `code.lineEnding`、`data.lineEnding` | 换行符 | |
| `{codeTarget}.fileEncoding`、`{dataTarget}.fileEncoding` | 文件编码 | |

### 数据格式

| 键 | 作用 |
|---|---|
| `json.compact` | `1` 表示不缩进、不换行。产物更小，但难以比较差异 |

### 查找范围

| 键 | 作用 |
|---|---|
| `tableImporter.scanPath` | EsyLuban 加的。只导出这个文件或文件夹里的表 |

这个键用于命令行临时传入。写进 `luban.conf` 的 `xargs` 时，全量导出也只导出这个范围里的表。

### 扩展点

`outputSaver`、`dataExporter`、`codePostprocess`、`dataPostprocess`、`schemaCollector`、`tableImporter`、类型映射（`{类型}.type`、`{类型}.constructor`）用缺省值，更换这些实现属于二次开发。

EsyLuban 自己通过扩展点实现：`outputSaver`、`tableImporter`、`schemaCollector` 被更高的 `Priority` 替换，见[工作原理](how-it-works.md#esyluban-的介入点)。换掉这三个扩展点的实现，会同时失去清理的安全检查、A1 和 B1 的写法以及变体。

## 表的查找规则

导出时从 `dataDir` 逐层查找 Excel 文件，跳过：

- 名为 `__tables__`、`__beans__`、`__enums__` 的文件。
- 路径中任意一段以 `.`、`_` 或 `~` 开头的文件和文件夹。

`Defines` 文件夹不在跳过之列。在 `Defines` 里放一个 A1 是 `##export` 的 xlsx，这个文件会被当成数据表导出。

右键菜单不用 `tableImporter.scanPath`。右键菜单先用 `--listTables <所选路径>` 取得范围里的表名，再用 `-o` 逐个指定要导出的表，结构仍然全部读取，表之间的引用照常能找到。

## 命令行参数

右键菜单和 `gen.bat` 最终都运行这些参数。

| 参数 | 长名 | 作用 |
|---|---|---|
| | `--conf` | 配置文件的路径。必填，`gen.bat`、`check.bat` 自动传入 |
| `-t` | `--target` | 表 target，取自 `targets`。必填 |
| `-d` | `--dataTarget` | 数据格式 |
| `-c` | `--codeTarget` | 代码语言 |
| `-o` | `--outputTable` | 只导出指定的表，可以写几次。用了变体的项目里写 `表名@变体` 只导出这个变体，这种写法是 EsyLuban 加的 |
| `-x` | `--xargs` | 运行参数，`-x key=val`，可以写几次 |
| `-f` | `--forceLoadTableDatas` | 没有 `-d` 时也读取并检查所有数据，用于只检查不导出 |
| `-i`、`-e` | `--includeTag`、`--excludeTag` | 只导出带这个记录标签的记录，或者导出所有不带这个标签的记录。两个参数不能同时用 |
| | `--variant` | 上游的字段变体和表变体，比如 `--variant Item.name=en`。不推荐使用，与 `esyluban.variants` 无关，见[迁移与升级](migration-and-upgrade.md#上游的字段变体) |
| | `--timeZone` | `datetime` 的时区 |
| | `--strict` | 有校验失败时以退出码 1 结束 |
| | `--locale` | 报错和告警的语言，`zh` 或 `en`。不写时随 Windows 的界面语言 |
| | `--errorFormat` | 报错的格式，`text`（缺省）或 `json`。`json` 输出错误码，供 CI 或工具读取 |
| | `--customTemplateDir` | 自定义代码模板的文件夹 |
| `-w` | `--watchDir` | 监视一个文件夹，文件变化时重新导出 |
| | `--listTables` | EsyLuban 加的。列出指定路径里的表名后退出，不检查也不生成 |
| `-s` | `--schemaCollector` | 结构收集器的名字 |
| `-p` | `--pipeline` | 流水线的名字 |
| `-l` | `--logConfig` | NLog 配置文件，缺省为 `nlog.xml` |
| `-v` | `--verbose` | 输出详细日志 |

`--listTables` 把表名写到标准输出，一行一个，日志写到标准错误，调用方可以逐行读取。

### 命令行与 luban.conf 的覆盖关系

`luban.conf` 的 `xargs` 与命令行的 `-x` 合成一张表，同名的键以命令行为准。同名指字面相同：`-x cleanUpOutputDir=0` 不覆盖 `luban.conf` 里的 `outputSaver.json.cleanUpOutputDir=1`，两者是不同的键，查找时先找到带前缀的那个。

## 退出码

| 情况 | 例子 | 退出码 | 产物 |
|---|---|---|---|
| 导出中止 | 主键重复、值转换不了类型、找不到结构 | 1 | 不生成 |
| 校验失败，不带 `--strict` | `ref` 指向不存在的记录、`path` 找不到文件、`regex` 不匹配 | 0 | 照常生成 |
| 校验失败，带 `--strict` | 同上 | 1 | 照常生成 |

日志写出具体是哪张表、哪条记录、哪个字段、来自哪个文件。报错的原因和处理办法见[报错速查](troubleshooting.md)。

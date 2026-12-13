# 导出格式与输出目录

本文说明怎样选代码语言和数据格式，产物写到哪个文件夹，输出文件夹的清理规则，以及输出文件的名字。`luban.conf` 每一项的完整说明见[配置参考](configuration.md)。

## 三种 target

Luban 里有三样东西都叫 target，名字相近，管的事不同：

| | 名称 | 命令行 | 取值举例 | 决定什么 | 取值从哪里来 |
|---|---|---|---|---|---|
| ① | **表 target** | `-t` | `client`、`server`、`all` | 导出哪些表和字段（按分组筛选），生成代码的命名空间和入口类名 | `luban.conf` 的 `targets` 里自己起的名字 |
| ② | **dataTarget** | `-d` | `json`、`bin`、`lua` | 数据导出成什么格式 | Luban 内置的 16 种，名字固定 |
| ③ | **codeTarget** | `-c` | `cs-simple-json`、`cpp-rawptr-bin` | 代码生成成什么语言 | Luban 内置的 30 种，名字固定 |

一条完整的命令同时写三种：

```
gen.bat -t client -d json -c cs-simple-json
```

`-t` 的取值是项目自己起的名字，`-d` 和 `-c` 的取值是 Luban 固定的名字。

三种 target 在 `luban.conf` 里分别写在这些地方：

| 位置 | 写的是 |
|---|---|
| `targets[].name` | 表 target |
| `xargs` 里 `json.outputDataDir=` 这类键的前缀 | dataTarget |
| `xargs` 里 `cs-simple-json.outputCodeDir=` 这类键的前缀 | codeTarget |
| `contextMenu.data.targets`、`contextMenu.code.targets` | 表 target |
| `contextMenu.data.dataTarget` | dataTarget，一种 |
| `contextMenu.code.codeTargets` | codeTarget，可以有几种 |

不带 `data` 或 `code` 前缀的 `targets` 都指表 target。

## 代码语言与数据格式要配套

生成的代码按固定的格式读数据。两者不配套时导出不报错，游戏运行时才出错，所以先确认要用的语言有配套的数据格式。

| 语言 | codeTarget | 配套的 dataTarget |
|---|---|---|
| C# | `cs-bin` | `bin` |
| | `cs-simple-json`、`cs-dotnet-json`、`cs-newtonsoft-json`、`cs-editor-json` | `json` |
| | `cs-protobuf2`、`cs-protobuf3` | `protobuf2-bin` 或 `protobuf2-json`，`protobuf3-bin` 或 `protobuf3-json` |
| C++ | `cpp-rawptr-bin`、`cpp-sharedptr-bin` | 只有 `bin` |
| Java | `java-bin`、`java-json` | `bin`、`json` |
| Go | `go-bin`、`go-json` | `bin`、`json` |
| Rust | `rust-bin`、`rust-json` | `bin`、`json` |
| TypeScript | `typescript-bin`、`typescript-json` | `bin`、`json` |
| | `typescript-protobuf` | `protobuf2-bin` 或 `protobuf3-bin` |
| JavaScript | `javascript-bin`、`javascript-json` | `bin`、`json` |
| Lua | `lua-bin`、`lua-lua` | `bin`、`lua` |
| Python | `python-json` | 只有 `json` |
| Dart | `dart-json` | 只有 `json` |
| PHP | `php-json` | 只有 `json` |
| GDScript | `gdscript-json` | 只有 `json` |
| 跨语言的定义 | `flatbuffers`、`protobuf2`、`protobuf3` | 只生成 `.fbs` 或 `.proto` 定义，不生成读表的代码 |
| 项目结构描述 | `schema-json` | 不配 dataTarget。生成一份 JSON，列出所有表、结构和枚举，以及每一项定义在哪个文件的哪张 sheet，供 AI 工具或自己的工具读取 |

codeTarget 名字的后缀就是这个 codeTarget 要求的 dataTarget。其余的 dataTarget（`bin-offset`、`bson`、`msgpack`、`yaml`、`xml`、`json2`、`json-convert`、`text-list`、`flatbuffers-json`、`protobuf2-json`、`protobuf3-json`）中，除了 protobuf 的两种 json，都没有配套的生成代码，供自己写的读取代码使用。

**C++ 的生成代码只读 `bin`。** 用 C++ 的生成代码，就同时用上 Luban 的 C++ 容器（`::luban::HashMap`、`Vector`、`ByteBuf`）、Luban 的内存模型（裸指针加 `LUBAN_FREE`，或 `shared_ptr`），以及一个不在产物里的 C++ 运行时（生成的 `schema.h` 包含 `CfgBean.h`）。表少、字段简单时，可以改用 `json2` 加自己写的读取代码。

## json 与 json2

两种 JSON 数据格式形状不同：

| | `json` | `json2` |
|---|---|---|
| 字典字段 | `[[1,"apple"],[2,"banana"]]` | `{"1":"apple","2":"banana"}` |
| `mode="map"` 的表 | `[{...},{...}]` | `{"cr_badge":{...}}`，以主键为键 |
| `mode="one"` 的表 | `[{...}]`，要先取第一个元素 | `{...}` |
| `mode="list"` 的表 | `[{...}]` | 相同 |

- **`json2` 不能导出所有合法的表。** JSON 对象的键只能是文字，`json2` 要把字典的键转成文字。键的类型是 `bool`、`float`、`double`、`datetime` 或结构时，`json2` 导出失败（`Specified method is not supported.`），`json` 能导出。
- **没有任何 codeTarget 读 `json2`。** 所有以 `-json` 结尾的生成代码都按 `[[键,值]]` 读字典。没有字典字段的表，生成代码碰巧也能读 `json2` 的产物，表里加了第一个字典字段后才抛 `SerializationException`。
- **`json2` 供自己写的读取代码使用。** `mode="map"` 的表直接是主键到记录的对象，`mode="one"` 的表不用先去掉外层数组。

选择：

- 用 Luban 生成的代码时，用 `json` 或 `bin`，不用 `json2`。
- 自己写读取代码、字典的键都是整数、文字或枚举时，可以用 `json2`。
- 自己写读取代码、字典的键有 `datetime`、结构或小数时，只能用 `json`。
- 看重加载速度和包体大小时，用 `bin`。仓库的测试语料导出的 `bin` 约为 `json` 的八分之一。

### JSON 产物的结构

`json` 的产物顶层是数组，没有外层包装：

```json
[
  {"id":1001,"name":"Sword","price":200},
  {"id":1002,"name":"Shield","price":150}
]
```

单例表的产物也是数组，只有一个元素。

## 输出目录

### 查找规则

代码和数据各查两层：

| 查找 | 先查 | 没有时用 |
|---|---|---|
| 数据输出目录 | `{dataTarget}.outputDataDir` | `outputDataDir` |
| 代码输出目录 | `{codeTarget}.outputCodeDir` | `outputCodeDir` |

几种数据格式或几种代码语言一起导出时，每种给一个文件夹：

```
-x cs-bin.outputCodeDir=Gen/Cs
-x java-bin.outputCodeDir=Gen/Java
-x json.outputDataDir=Gen/Data/Json
-x bin.outputDataDir=Gen/Data/Bin
```

几种格式共用一个文件夹时，每种格式清理文件夹时都会删掉其他格式的产物。

### xargs 的前缀只认 dataTarget 和 codeTarget

```
json.outputDataDir=...               生效，json 是 dataTarget
cs-simple-json.outputCodeDir=...     生效，cs-simple-json 是 codeTarget
outputSaver.json.cleanUpOutputDir=0  生效，json 是 dataTarget
client.outputDataDir=...             不生效，client 是表 target
```

`client.outputDataDir=` 不报错也不生效，`client` 和 `server` 实际写进同一个 `outputDataDir`。全量导出前要清理文件夹，先导出的 target 的产物被后导出的那次删掉，最后只剩一个 target 的数据。

EsyLuban 为这种写法告警。`xargs` 的键以 `targets` 里某个名字为前缀、而这个名字不是 dataTarget 或 codeTarget 时，日志里有：

```
[dead xargs] client.outputDataDir 不会生效：client 是 conf 里 targets 的名字（-t 的那个 target），
而 xargs 的命名空间只认 dataTarget（json、bin…）与 codeTarget（cs-simple-json…）。
要按 target 分目录，请在每次调用时用 -x outputDataDir=... 传入。
```

日志里出现 `输出目标 'json'` 时，这里的「输出目标」指 dataTarget，`targets` 里没有 `json`。

### 按 target 分开输出文件夹

每个 target 单独运行一次，传不带前缀的 `-x outputDataDir=`：

```
gen.bat -t client -d json -x outputDataDir=../../Run/Data/client
gen.bat -t server -d json -x outputDataDir=../../Run/Data/server
```

右键菜单用 `contextMenu.data.outputDataDir` 配置每个 target 的文件夹，见[右键菜单](context-menu.md#按-target-分开输出文件夹)。

### 用了变体时

`luban.conf` 声明了 `esyluban.variants` 时，上面查到的数据目录放默认版，每个变体在下面多一层以变体命名的子文件夹：

```
Generated/Data/        默认版
Generated/Data/en/     en 这个变体，完整的一份
```

每个 target、每种数据格式的数据目录下都这样分。代码只生成一份。清理也各管各的：默认版那一次不动变体的子文件夹，每个变体的子文件夹由这个变体的那一次清理。游戏怎样读变体的数据，见[在游戏里读取](loading-in-game.md#读变体的数据)。

## 输出文件夹会被清理

导出前，Luban 删掉输出文件夹里不属于这次产物的所有文件（`cleanUpOutputDir`，缺省开启），不判断文件是不是 Luban 生成的。

| 导出方式 | 清理的结果 |
|---|---|
| 全量导出（`gen.bat`） | 删掉已删除的表留下的旧产物，游戏不会读到不存在的表 |
| 只导出几张表（右键菜单，或 `-o` 指定的表） | 其他表的产物都不属于这次产物，会被全部删掉 |

所以右键菜单固定传 `-x cleanUpOutputDir=0`，`gen.bat` 的全量导出保留清理。用 `-o` 手动导出几张表时，也要关掉清理：

```
gen.bat -t client -d json -o item.TbItem -x cleanUpOutputDir=0
```

**`outputDataDir` 要指向只放产物的文件夹。** 指向放着美术资源或手写配置的文件夹时，全量导出会一并删掉那些文件。用 `Run/Data/Generated` 这种一看就是生成物的路径。

### 清理的安全检查

EsyLuban 比较这次的产物数与要删的文件数，下面两种情况拒绝清理并告警：

- 这次一个文件都没有产出，却要删除已有的文件。
- 要删的文件比这次产出的还多。

```
[skip cleanup] 输出目标 'json' 将删除 53 个文件，多于本次产出的 3 个，已跳过清理。
```

这两种情况通常意味着：分组把表全部过滤掉了，几个 target 共用一个文件夹，只导出几张表时没关清理，或者输出文件夹里放着别的东西。正常的全量导出要删的只是已删除的表留下的产物，数量远少于产物，不受影响。`.meta` 和 `.uid` 文件不参与清理。确实要强制清理时传 `-x forceCleanUpOutputDir=1`。

## 输出文件名

缺省的文件名由 `full_name` 推导：`.` 换成 `_`，全部转为小写。

```
item.TbItem   →   item_tbitem.json
```

B1 的 `output` 改文件名，`{dataTarget}.fileExt` 改扩展名。

### output 可以带文件夹

代码的产物本来按模块分文件夹（`Generated/Code/demo/Item.cs`），数据的产物都在同一层。`output` 的值当作路径使用，写上分隔符就能分文件夹，层级不限：

```
full_name="matrix.TbMatrixList" & output="matrix/nested/TbMatrixList"
   →  <outputDataDir>/matrix/nested/TbMatrixList.json
```

- **生成的代码随之改变**，读取代码不用改：

  ```csharp
  TbMatrixList = new matrix.TbMatrixList(loader("matrix/nested/TbMatrixList"));
  ```

  loader 拿到的是相对 `outputDataDir` 的路径，加上扩展名即可。

- **清理会进入子文件夹。** 把 `output` 改到别处后再导出，旧文件被删除，空的文件夹也一并删除。
- **大小写照写的来。** `output` 原样使用，不像缺省的推导那样转为小写。部署到区分大小写的平台（比如 Linux）时，保持与读取代码里一致。

没有让整个项目按模块分文件夹的开关，缺省的推导规则不能配置。要按模块分文件夹，就给每张表写 `output`，见[常见配置](recipes.md#按模块把产物分到不同文件夹)。

`full_name` 和 `output` 都决定游戏读取的路径，上线后修改这两项等于修改读取路径。

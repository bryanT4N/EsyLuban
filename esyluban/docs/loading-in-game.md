# 在游戏里读取

本文说明游戏代码怎样读取导出的数据。以 Unity 加 json（`cs-simple-json` 与 `json`）为例，其他 C# 写法和其他语言列在后面。

## 生成的代码

导出代码后，代码输出文件夹里有这几种文件：

- `Tables.cs`：所有表的入口类。类名取自 `luban.conf` 里 target 的 `manager`，命名空间取自 `topModule`，示例工程是 `cfg.Tables`。
- 每张表一个类，比如 `demo/TbItem.cs`。
- 每个记录结构一个类，比如 `demo/Item.cs`。

`Tables` 的构造函数接收一个读取函数，下文称 loader。loader 的参数是表的输出文件名，不带扩展名，比如 `demo_tbitem`。loader 返回这个文件解析后的内容，`Tables` 用这些内容创建所有的表。

## Unity 加 json

### 1. 安装 Luban 的 Unity 包

生成的代码用到 `Luban.SimpleJSON` 和 `Luban.BeanBase`，由 Luban 的 Unity 包提供。在 Unity 的 Package Manager 里选 **Add package from git URL**，填：

```
https://github.com/focus-creative-games/luban_unity.git
```

### 2. 创建 Tables

```csharp
using System.IO;
using UnityEngine;
using Luban.SimpleJSON;

public class Config : MonoBehaviour
{
	public static cfg.Tables Tables { get; private set; }

	void Awake()
	{
		string dir = Path.Combine(Application.dataPath, "GenData");
		Tables = new cfg.Tables(file =>
			JSON.Parse(File.ReadAllText(Path.Combine(dir, file + ".json"), System.Text.Encoding.UTF8)));
	}
}
```

- `dir` 换成 `outputDataDir` 在游戏里对应的位置。
- 示例用 `File.ReadAllText` 读文件。在 Android 这类不能直接读安装包内文件的平台上，改用项目自己的资源加载方式，loader 的参数和返回值不变。
- `Tables` 创建时读完所有的表，并连好表之间的引用。

### 3. 读表

字段名转成 C# 的写法，`max_level` 是 `MaxLevel`。读法随表的 `mode` 不同：

| mode | 写法 |
|---|---|
| `map` | `Tables.TbItem.Get(1001)` 或 `Tables.TbItem[1001]`，主键不存在时抛异常。`Tables.TbItem.GetOrDefault(1001)`，主键不存在时返回 `null`。`DataList`、`DataMap` 是所有的记录 |
| `one` | `Tables.TbGlobal.Data` 是唯一的记录。也可以直接写字段：`Tables.TbGlobal.OpenLevel` |
| `list` | `DataList` 是按填写顺序排列的所有记录。B1 写了 `index="a,b"` 时，有 `GetByA(...)`、`GetByB(...)`。写了 `index="a+b"` 时，有 `Get(a, b)` |

```csharp
var item = Config.Tables.TbItem.GetOrDefault(1001);
if (item != null)
{
	Debug.Log($"{item.Id} {item.Price}");
}
```

## 读变体的数据

每个变体的数据在 `outputDataDir` 下以变体命名的子文件夹里，文件名与默认版相同。代码只有一份，默认版和每个变体共用。

读英文版时，loader 改从 `en` 子文件夹读，再创建一次 `Tables`：

```csharp
string dir = Path.Combine(Application.dataPath, "GenData", "en");
```

## 读文字

文字字段里存的是 key，游戏按当前语言到文本表里查文字，写法见[多语言](localization.md#游戏里按语言取文字)。

## 其他 C# 写法

| codeTarget | loader 的类型 | 解析文件内容的写法 |
|---|---|---|
| `cs-simple-json` | `Func<string, JSONNode>` | `JSON.Parse(文件内容)` |
| `cs-dotnet-json` | `Func<string, JsonElement>` | `JsonDocument.Parse(文件内容).RootElement` |
| `cs-newtonsoft-json` | `Func<string, JArray>` | `JArray.Parse(文件内容)` |
| `cs-bin` | `Func<string, ByteBuf>` | 用文件的字节创建 `ByteBuf` |

`ByteBuf`、`SimpleJSON` 和 `BeanBase` 是 Luban 的运行时代码。Unity 项目由上面的 Unity 包提供，其他 C# 项目按上游文档取得这部分代码。

## 其他语言

EsyLuban 生成的代码与上游 Luban 相同。各语言的读法见上游的文档：

- [在运行时加载](https://www.datable.cn/docs/guide/load-runtime)
- [运行时加载与最佳实践](https://www.datable.cn/docs/runtime/loading)

## 表结构变了之后

代码和数据要一起更新。

- `json`：代码按字段名读数据。数据里少了代码要读的字段（删列、改字段名）时，创建 `Tables` 时抛 `SerializationException`。数据里多出的字段（加列）不影响读取，代码更新之后才能用上。
- `bin`：代码按位置读数据，加列、删列都会让旧代码读错，代码和数据必须同时更新。

策划改了表结构后会通知你导出代码，见[写第一张表](writing-tables.md#9-表结构变了通知程序员)。

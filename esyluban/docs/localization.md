# 多语言

本文说明怎样让游戏支持几种语言，并让玩家在游戏里随时切换：文本表怎样组织，文字字段的类型怎么写，游戏怎样按语言取文字，以及配音这类要按语言分开的数据怎样配置。策划怎样填文字，见[填写数据](filling-data.md#玩家看得到的文字)。

## 推荐的做法

- 数据表里的文字字段只填 key，类型写成 `string#ref=text.TbText`。导出时检查每个 key 都在文本表里。
- 文字写在文本表里。文本表是一张普通的表，原样导出给游戏，游戏显示文字时按当前语言取。
- 文本表有两种组织方式：一张表每种语言一列，或者每种语言一张表。按团队的翻译方式选，见下一节。
- 配音、带文字的图片这类要按语言分开的数据，放进 `variant_<语言>` 文件夹，导出时每种语言多一份产物。每种语言一张的文本表也这样放。

国服、海外服这类不同分支的版本不在本文的范围里：各分支分别导出，主干的改动由版本控制合并过去，导出工具不参与。

## 文本表的两种组织方式

### 一张表，每种语言一列

|  | A | B | C | D |
|---|---|---|---|---|
| **1** | `##export` | `full_name="text.TbText" & read_schema_from_file="true"` | | |
| **2** | `##var` | `key` | `zh` | `en` |
| **3** | `##type` | `string` | `string` | `string` |
| **4** | | `/item_1001_name` | 木剑 | Wooden Sword |
| **5** | | `/item_1001_desc` | 新手用的练习剑 | A practice sword for beginners |

- 所有语言在同一个文件里。key 只维护一处，翻译的人在同一行看得到原文，漏翻的是空单元格。
- 加一种语言要加一列，生成的代码多一个字段。
- 游戏拿到的 `text_tbtext.json` 里有所有语言，按当前语言取那一列。切换语言时不用重新读取数据。

### 每种语言一张表

```
text/
  texts.xlsx          TbText，默认语言的整张表：key | value
  variant_en/
    texts.xlsx        TbText，英文的整张表：key | value
```

- 每种语言一个文件。翻译按语言分给不同的团队时，各改各的文件。
- 加一种语言是加一个文件夹，生成的代码不变。
- 加一条文字要在每种语言的表里各加一行。某种语言漏了的 key 沿用默认语言的文字，导出时不报错。
- 这种方式要声明变体，见下面[个别数据要按语言分开](#个别数据要按语言分开)。导出后，`Generated/Data/text_tbtext.json` 是默认语言，`Generated/Data/en/text_tbtext.json` 是英文。切换语言时读对应文件夹里的文本表。
- 文字列不要命名为 `text`。表 `text.TbText` 的记录结构是 `Text`，字段 `text` 在 C# 里也是 `Text`，导出时报 `error.def.field.csharp_name_conflict`。示例用的是 `value`。

两种方式里，模块名、表名、列名都按项目的习惯起，引用文本表的字段跟着写。文字多了要拆成几个文件时，见[安排表格](organizing-tables.md#一张表拆成几个文件)。

## 文字字段的类型

```
string#ref=text.TbText     必填的文字
string?#ref=text.TbText    可以不填的文字
```

key 写错、文本表里没有这个 key、必填的文字没填，都报 `error.validator.ref.not_found`，属于校验失败。`check.bat` 和带 `--strict` 的导出以退出码 1 结束。

产物里的文字字段是 key：

```json
{ "id": 1001, "name": "/item_1001_name", "price": 50, "desc": "/item_1001_desc" }
```

## 游戏里按语言取文字

游戏拿 key 到文本表里找到那一行，取当前语言的文字。一张表每种语言一列时：

```csharp
public static string Text(string key, string language)
{
	var row = Config.Tables.TbText.GetOrDefault(key);
	if (row == null)
	{
		return key;
	}
	return language == "en" ? row.En : row.Zh;
}
```

玩家切换语言后，用新的语言刷新界面上的文字即可。每种语言一张表时，记录只有 `Key` 和 `Value`，切换语言时改从这种语言的文件夹读取文本表，见[在游戏里读取](loading-in-game.md#读变体的数据)。

## 个别数据要按语言分开

对话配音、带文字的图片这类数据，每种语言用不同的文件。策划把这类数据放进 `variant_<语言>` 文件夹，放法见[安排表格](organizing-tables.md#同一张表要有几个版本)。程序员做两件事。

**在 `luban.conf` 的 `xargs` 里声明变体：**

```
esyluban.variants=en
```

有几个变体写几个，以 `,` 分隔。`esyluban.variants` 是 EsyLuban 加的键，上游 Luban 没有。没写这个键的项目里，`variant_` 文件夹只是普通的文件夹。

**让游戏读对应的那一份。** 每个变体导出完整的一份数据：

```
Generated/Data/       默认版
Generated/Data/en/    默认版加上 variant_en 里的差异
```

一次导出生成所有变体，代码只生成一份。`check.bat` 检查每一个变体，任何一个不通过都算不通过。玩家切换到英文时，游戏读 `en` 文件夹里的表。

哪些数据放进变体、切换语言时重新读取哪些表，由项目决定。变体也不限于语言，同一份数据要有几个版本时都可以这样用。

## 不用 Luban 自带的本地化

Luban 自带的本地化（`l10n.*` 配置和 `text` 类型）在导出时把 key 换成文字，每种语言导出一套数据。游戏切换语言时，要换一整套数据重新读取。本文推荐的做法不用 Luban 自带的本地化，`luban.conf` 里也不需要写 `l10n.*`。

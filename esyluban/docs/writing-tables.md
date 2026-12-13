# 写第一张表

本文从一个空的 Excel 文件开始，做出一张技能表并导出这张表的数据。最后故意填错一格，看导出出错时窗口里显示什么。

## 开始之前

- **项目已经接入 EsyLuban。** 项目根目录下有 `DataTables` 和 `Tools\Luban` 两个文件夹。还没有接入时，下载[发布包](https://github.com/bryanT4N/EsyLuban/releases)并解压。解压出来的文件夹是一个示例工程，布局与接入后的项目相同，可以在里面练习。
- **电脑上装好了右键菜单。** 在任意文件上右键，菜单里有 **Luban Export (Data)** 即为装好。Windows 11 要先点「显示更多选项」才能看到这一项，也可以[换回完整的右键菜单](context-menu.md#在-windows-11-上换回完整的右键菜单)。没有这一项时，请程序员按[右键菜单](context-menu.md)安装。

## 1. 新建文件

在 `DataTables` 文件夹里新建一个 Excel 文件，命名为 `skills.xlsx`。

## 2. 在 A1 和 B1 写上表的声明

打开 `skills.xlsx`，在第一张 sheet 里填两个单元格：

| 单元格 | 填写 |
|---|---|
| A1 | `##export` |
| B1 | `full_name="skill.TbSkill" & read_schema_from_file="true"` |

- `##export` 表示这张 sheet 是一张要导出的表。
- `full_name` 是表的名字，写成 `模块.表名`。模块按业务划分，比如 `skill`、`item`、`mail`。表名以 `Tb` 开头，在整个项目里不能与别的表重名，模块不同也不行：有了 `skill.TbSkill`，就不能再建 `pet.TbSkill`。
- `read_schema_from_file="true"` 表示这张表的字段定义写在表里，也就是下一步的两行。
- B1 里的引号用英文双引号 `"`。中文输入法打出的 `“”` 会让导出报错。

## 3. 写字段名和类型

第 2 行写字段名，第 3 行写每个字段的类型。两行的 A 列分别填 `##var` 和 `##type`：

|  | A | B | C | D | E |
|---|---|---|---|---|---|
| **2** | `##var` | `id` | `name` | `cooldown` | `max_level` |
| **3** | `##type` | `int` | `string` | `float` | `int` |

- 字段名用小写字母和下划线，比如 `max_level`。程序员拿到的名字由工具按各语言的习惯转换，在 C# 里是 `MaxLevel`。
- 第一个字段是主键。每条记录的主键不能重复，也不能空着。
- `int` 是整数，`string` 是文字，`float` 是小数。其他类型见[填写数据](filling-data.md)。

## 4. 填数据

从第 4 行起，一行填一条记录。A 列空着，A 列里填的内容另有用途，见[安排表格](organizing-tables.md#停用一行或一列)。

填完后，这张表是这样：

<img src="images/first-table.png" alt="skills.xlsx 的 Sheet1：A1 是 ##export，B1 是表的声明，第 2、3 行是字段名和类型，第 4 至 6 行是三条技能记录" width="560">

## 5. 存盘并导出

1. 存盘。导出读的是磁盘上的文件，没有存盘的改动不会导出。Excel 开着这个文件不影响导出。
2. 在资源管理器里右键 `skills.xlsx`，选 **Luban Export (Data)**。Windows 11 上先点「显示更多选项」。

<img src="images/context-menu.png" alt="右键菜单中的 Luban Export (Data) 与 Luban Export (Code)" width="534">

右键菜单里的 **Luban Export (Code)** 由程序员使用，策划只用 **Luban Export (Data)**。

一个窗口弹出并滚动显示日志。导出成功时，日志里有一行以 `[new]` 开头，窗口的最后一行是 `Done.`：

```
2026/12/13 02:19:32.739|INFO|[new] ../../Generated/Data/skill_tbskill.json
...
Done. Paths above are relative to D:\MyGame\Tools\Luban
```

`[new]` 后面是新生成的文件，路径以 `Tools\Luban` 为起点。示例工程里，这个文件在项目根目录下的 `Generated\Data` 里。你的项目放在哪个文件夹由程序员配置。按任意键关闭窗口。

在示例工程里练习时，日志里还有一行 `[new] ../../Generated/Data/en/skill_tbskill.json`。示例工程配置了英文版，这个文件是这张表的英文版，见[安排表格](organizing-tables.md#同一张表要有几个版本)。

## 6. 查看导出的数据

用文本编辑器打开 `skill_tbskill.json`，内容是三条记录：

```json
[
  {
    "id": 1001,
    "name": "火球术",
    "cooldown": 1.5,
    "max_level": 5
  },
  {
    "id": 1002,
    "name": "冰箭",
    "cooldown": 0.8,
    "max_level": 3
  },
  {
    "id": 1003,
    "name": "雷击",
    "cooldown": 5,
    "max_level": 10
  }
]
```

游戏读的就是这个文件。导出只改动你电脑上的文件，表和导出的文件按项目的规定提交之后，其他人才能拿到改动。

## 7. 改一个值，再导出一次

把冰箭的 `cooldown` 从 `0.8` 改成 `1`，存盘，再右键导出。这次日志里那一行以 `[overwrite]` 开头，表示文件被改写了：

```
2026/12/13 02:19:41.273|INFO|[overwrite] ../../Generated/Data/skill_tbskill.json
```

内容没有变化的表不会重写文件，日志里也就没有这张表的 `[new]` 或 `[overwrite]` 行。

## 8. 看一次导出出错

把冰箭的 `max_level` 改成 `abc`，存盘，再右键导出。窗口里出现几行 `ERROR`，最后一行是 `Done with errors`：

```
2026/12/13 02:19:43.689|ERROR|解析失败!
2026/12/13 02:19:43.689|ERROR|文件:        Sheet1@D:\MyGame\Tools\Luban\../../DataTables\skills.xlsx
2026/12/13 02:19:43.689|ERROR|错误位置:    Sheet:Sheet1 字段:max_level 位置:[E5] abc
2026/12/13 02:19:43.689|ERROR|错误:        abc 不是 int 类型值
2026/12/13 02:19:43.689|ERROR|字段:        {skill.Skill}.max_level
2026/12/13 02:19:43.689|ERROR|运行失败!!!
Export failed for target client
...
Done with errors: 1 target(s) failed. Paths above are relative to D:\MyGame\Tools\Luban
```

- `错误位置` 指出出错的单元格：`skills.xlsx` 的 `Sheet1`，E5 单元格，填的是 `abc`。
- `错误` 说明原因：`abc` 不是整数。
- `字段` 一行的 `skill.Skill` 是记录的结构名，由表名 `TbSkill` 去掉 `Tb` 得到。
- `Export failed for target client` 表示名为 `client` 的一套导出失败了。一个项目可以有几套导出，比如客户端一套、服务端一套，由程序员配置。
- 这种错误叫导出中止。导出中止时，这次导出不生成任何文件，别的表也不导出。

导出时会读入 `DataTables` 里所有的表，任何一张表有这种错误，这次导出都会中止。所以 `文件` 一行写的不一定是你右键的那张表。是别人的表时，请负责那张表的人改。

日志的语言随 Windows 的界面语言，英文系统上是英文。每种报错的原因和处理办法见[报错速查](troubleshooting.md)。

把 E5 改回 `3`，存盘，再导出一次，窗口的最后一行又是 `Done.`。

还有一种错误叫校验失败，比如填的道具编号在道具表里不存在。校验失败时数据照常导出，窗口的最后一行仍是 `Done.`，只在日志里留下 `ERROR` 行。所以导出之后，先看日志里有没有 `ERROR`，再看最后一行。别的表的校验失败也会出现在日志里，`ERROR` 行写着是哪张表的哪条记录。

## 9. 表结构变了，通知程序员

新建了表，或者加列、删列、改字段名、改类型之后，游戏里读表的代码要重新生成，这一步由程序员做。照常导出数据，同时告诉程序员要导出代码。代码更新之前，游戏可能读不了这张表。

`skill.TbSkill` 是新建的表，做完本文的步骤就要通知程序员。

## 接下来

- 列表、结构、引用别的表、玩家看得到的文字怎么填：[填写数据](filling-data.md)
- 注释、停用、单例表、拆文件、变体：[安排表格](organizing-tables.md)
- 每一行、每种写法的完整规则：[表格式参考](table-format.md)
- 报错的原因和处理办法：[报错速查](troubleshooting.md)

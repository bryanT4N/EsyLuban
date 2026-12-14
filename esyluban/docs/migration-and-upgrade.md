# 迁移与升级

本文分两部分：项目原来用上游 Luban、改用 EsyLuban 时要知道的事，以及 EsyLuban 升级到新版本的步骤。

## 从上游 Luban 迁移

### 两种写法可以共存

已有的 `__tables__.xlsx` 和 XML 里定义的表照常有效。新表用 A1、B1 的写法，同一个项目里两种写法可以混用。老表改不改、什么时候改，由项目决定。

EsyLuban 的产物与上游 Luban 逐字节相同，换过来不用改游戏的读取代码，数据也不变。仓库的回归测试检查这一点：`esyluban/tests/baselines/core/` 是上游在改写之前的示例表上导出的产物，每次回归逐个文件比对。

### 与上游不同的地方

| 上游的做法 | 在 EsyLuban 里 |
|---|---|
| 文件名以 `#` 开头的 Excel 自动导出 | 不生效。给这些表写上 A1 和 B1 |
| `tableImporter.name` 选择表的发现方式 | 只有缺省的 `default`（A1、B1 的写法）和 `none`（不发现任何表）有意义，写别的报 `error.behaviour.not_exists` |
| 表变体（XML 里表的几份定义）和字段变体（`name@en` 这样的列） | 照常能用，但不推荐使用。同一份数据的几个版本放进 `variant_<名字>` 文件夹，见[安排表格](organizing-tables.md#同一张表要有几个版本) |
| Luban 自带的本地化（`l10n.*`、`text` 类型） | 照常能用。推荐的多语言做法不用自带的本地化，见[多语言](localization.md) |

### 把老表改成 A1、B1 的写法

1. 在表的 sheet 最上面插入一行。A1 写 `##export`，B1 照 `__tables__.xlsx` 里这张表的那一行写，键名相同，与缺省相同的项可以省略。`input` 指向这张 sheet 自己时也省略。
2. 结构写在表头里时，B1 加 `read_schema_from_file="true"`。结构仍在 XML 或 `__beans__.xlsx` 里时不加。
3. 从 `__tables__.xlsx` 删掉这张表。两处都有时导出中止，报 `error.def.table.variant_fallback_duplicate`。
4. 导出一次，与改写前的产物比较。

B1 每一项的缺省值见[表格式参考](table-format.md#b1-单元格)。暂时没有自动改写的工具。

### 上游版本的变化

从较老的 Luban 版本迁过来时，还要注意这几处上游的变化：

- Luban 5 把 `--validationFailAsError` 改名为 `--strict`。旧的名字是未知参数，整次运行失败。
- Luban 5.2.0 删除了 `bigint` 类型，写了 `bigint` 的地方报 `invalid type`，改写成 `long`。`long` 的绝对值不能超过 9007199254740991。
- 报错的文字随 Windows 的界面语言显示中文或英文，查报错时用错误码，见[报错速查](troubleshooting.md)。

### 上游的字段变体

不推荐使用。下面的写法只为看懂已经在用字段变体的表。

字段变体让一个字段有几个取值，每次导出只取其中一个，要几个版本就要导出几次。与 `variant_` 文件夹一起用时，`--variant` 在默认版和每个变体里选的都是同一个值，一个单元格最后导出什么，要同时看两处才知道。

- **定义。** 在 `__beans__` 的 `variants` 列或 XML 的 `variants` 属性里列出可选的名字：`<var name="name" type="string" variants="zh,en" />`。
- **填写。** 数据表里除了 `name` 列，再加 `name@zh`、`name@en` 列。`name` 列要排在前面，否则报 `error.schema.variant_field_not_found`。json、yaml、lua 用 `"name@en"` 作键名，xml 写成属性：`<name variant="zh">zh</name>`。
- **选择。** 导出时用命令行参数选择，键是结构的全名加字段名：`--variant test.TestFieldVariant.name=en`。`--variant default=en` 是没有单独指定的字段的缺省选择。一个字段既没有单独指定、也没有 `default` 时，日志里有一条告警，字段取 `name` 列的值。指定了不在 `variants` 里的名字时导出中止。

## 升级 EsyLuban

1. 读新版本发布包里的 `CHANGELOG.md`，先看这个版本的「升级须知」，要你动手的改动写在那里。
2. 用新包里的 `Tools/Luban/` 更新项目里的 `Tools/Luban/`：替换 `runtime/`、`contextmenu/`、`gen.bat`、`check.bat`，保留项目自己的 `luban.conf`。整个文件夹覆盖时，先备份 `luban.conf`，覆盖后放回。
3. 运行 `Tools\Luban\check.bat`，确认现有的表都能通过检查。
4. 右键菜单不用重新安装，行为随 `Tools/Luban/contextmenu/` 一起更新。只有升级须知写明要重新安装时，才以管理员身份重新运行安装脚本。

新包里的 `DataTables` 是示例表，不要拷进项目。

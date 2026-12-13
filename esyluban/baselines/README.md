# EsyLuban 回归基线

`scripts/test/run_full_tests_example.bat` 把导出的产物与这里的基线逐个文件比较 SHA256。每套基线回答一个不同的问题：

| 目录 | 内容 | 证明什么 |
|---|---|---|
| `core/` | 上游语料的 json 产物 | 数据没有被改坏。来自上游 `luban_examples` 改写之前的版本，证明改用 A1、B1 的写法之后，产物与上游逐字节相同。不能重新生成 |
| `coverage/` | `examples/dev` 全量导出的 json | 产物没有意外的变化。由当前的产物刷新而来，任何非预期的改动都会被发现 |
| `xml/` | 同上，xml 格式 | 换一种数据格式，同一份数据仍然稳定 |
| `code_cs/` | 同上，`cs-simple-json` 生成的代码 | 代码模板的改动会改变每个接入项目的代码，所以生成的代码也比对 |
| `json_l10n/` | 同上，开启 l10n | 文本 key 换成文字的过程 |

每套基线的文件数由回归在比对时报出（比如 `core baseline : 53 files match`），本文不写，以免与实际不符。

## 两类基线的处理方式

**`core/` 不能重新生成。** 这是上游在改写之前的语料上导出的产物，覆盖之后无法恢复，所以没有刷新脚本。

`core/` 的缺失项固定含 3 个 `tbautoimport*.json`。那是上游 `__tables__.xlsx` 自动导入的产物，EsyLuban 用 A1、B1 的写法取代了这种导入，属于预期的缺口。比对 `core/` 时允许多出文件（EsyLuban 的表比上游多），缺失和不同仍然算失败。

**其余四套是当前产物的快照，可以刷新：**

```
esyluban\scripts\test\refresh_baselines.bat [coverage | xml | code | l10n | all]
```

不带参数等同于 `all`。刷新之前先运行一次回归，产物才齐全。刷新以 `examples/dev/TestOutputs/` 下对应的产物为源，用 `robocopy /MIR` 镜像同步（会删除源里已经没有的文件），并在 `baseline_log.md` 里追加一行记录。

刷新脚本有两道保护：

- **拒绝刷新 `core/`。** 传 `core` 时明确拒绝并说明理由，不会悄悄跳过。
- **拒绝用空的文件夹覆盖。** 源为空时，`robocopy /MIR` 会清空目标并返回成功。一次导出失败而脚本继续运行，就足以毁掉整套基线，所以刷新之前先数文件。

只在确认产物的变化符合预期时才刷新。基线刷错了，之后的回归就失去了参照。刷新之后看一眼 `git diff --stat esyluban/baselines` 再提交。

## 基线不做换行规范化

`esyluban/.gitattributes` 把 `baselines/**` 标为 `-text`，关闭 git 的换行规范化。

Luban 在 Windows 上生成 CRLF。如果基线做换行规范化，入库存 LF，检出时按本机的 `core.autocrlf` 给 LF 或 CRLF，基线能否通过就取决于克隆者的 git 配置：`autocrlf=false` 时所有的基线文件同时报错，失败信息只有文件名，看不出原因。SHA256 基线是字节资产，必须逐字节可复现。

## 回退

基线在版本控制里，用 `git checkout -- esyluban/baselines` 回退。

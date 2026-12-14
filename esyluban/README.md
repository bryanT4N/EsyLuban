# esyluban

EsyLuban 自己的文件都在这个文件夹里。仓库根目录下的 `src/`、`tests/` 和 `LICENSE` 来自上游 [Luban](https://github.com/focus-creative-games/luban)，EsyLuban 对上游文件的修改登记在 `esyluban/upstream_boundary.txt` 里。

使用 EsyLuban 不需要克隆这个仓库：在 [Releases](https://github.com/bryanT4N/EsyLuban/releases/latest) 下载发布包，按[接入项目](docs/setup.md)操作。所有文档见[文档索引](docs/README.md)。

## 目录

```
esyluban/
├─ docs/                  文档，整个文件夹随发布包发布
├─ package/               发布包里的文件，按包里的位置排
│  ├─ DataTables/           示例表
│  ├─ Tools/Luban/          luban.conf、gen.bat、check.bat，右键菜单的脚本在 contextmenu/
│  ├─ RELEASE_README.md     打包时改名为 README.md
│  └─ THIRD-PARTY-NOTICES.txt
├─ unity-example/         接入 Unity 工程的示例
├─ tests/                 回归测试、单元测试与刷新基线的入口脚本，以及守卫脚本
│  ├─ projects/             测试用的工程，表多数来自上游的 luban_examples
│  │  ├─ main/                回归的主工程，含覆盖各种写法的表和负例
│  │  ├─ negatives_hard/      必须让导出中止的负例
│  │  ├─ listing_scope/       右键菜单列出所选表的范围
│  │  └─ variants/            变体
│  ├─ baselines/            回归测试的 SHA256 基线
│  └─ generators/           生成测试表的脚本，以及改写上游表的迁移工具
├─ scripts/               构建与打包的脚本，生成示例表与文档截图的脚本
├─ upstream_boundary.txt  对上游文件的全部修改，回归测试逐条比对
├─ VERSION                EsyLuban 的版本号
├─ runtime/               构建产物，不进版本控制
├─ runtime-standalone/    standalone 包用的构建产物，不进版本控制
└─ dist/                  发布包，不进版本控制
```

- 测试工程与 Unity 示例的数据出处与许可：`esyluban/tests/projects/README.md`。
- 每套基线证明什么：`esyluban/tests/baselines/README.md`。
- 构建、测试、打包与发版：[参与开发](docs/contributing.md)。
- 为什么要修改那几个上游文件：[工作原理](docs/how-it-works.md#必须修改的上游文件)。

## 发布包的内容

`esyluban/scripts/make_release.bat` 按 `package/` 的布局组装发布包，再补上下面几样：

| 包里的位置 | 来自 |
|---|---|
| `README.md` | `esyluban/package/RELEASE_README.md` |
| `THIRD-PARTY-NOTICES.txt` | `esyluban/package/THIRD-PARTY-NOTICES.txt`。standalone 包在后面接上 .NET 运行时的许可与第三方声明，取自构建用的运行时包 |
| `Tools/Luban/runtime/` | `runtime/` 或 `runtime-standalone/` |
| `docs/` | `docs/` |
| `CHANGELOG.md`、`LICENSE` | 仓库根目录 |

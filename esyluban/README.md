# esyluban

EsyLuban 自己的文件都在这个文件夹里。仓库根目录下的 `src/`、`docs/`、`scripts/` 和 `LICENSE` 来自上游 [Luban](https://github.com/focus-creative-games/luban)，EsyLuban 对上游文件的修改登记在 `esyluban/upstream_boundary.txt` 里。

使用 EsyLuban 不需要克隆这个仓库：在 [Releases](https://github.com/bryanT4N/EsyLuban/releases/latest) 下载发布包，按[接入项目](docs/setup.md)操作。所有文档见[文档索引](docs/README.md)。

## 目录

```
esyluban/
├─ docs/                  文档，整个文件夹随发布包发布
├─ examples/              回归测试与示例用的工程，数据多数来自上游的 luban_examples
│  ├─ dev/                  回归测试的主工程，含覆盖各种写法的表和负例
│  ├─ release/              接入 Unity 工程的示例
│  ├─ negatives_hard/       必须让导出中止的负例
│  ├─ listing_scope/        右键菜单列出所选表的范围
│  └─ variants/             变体
├─ baselines/             回归测试的 SHA256 基线
├─ scripts/
│  ├─ build.bat             从 ../src 构建运行时
│  ├─ test/                 回归测试、守卫、刷新基线
│  ├─ release/              打包脚本，发布包里的 README 与第三方许可声明
│  ├─ contextmenu/          右键菜单的安装、卸载、转发与实现脚本
│  └─ authoring/            生成测试表、示例表与文档截图的脚本
├─ templates/             发布包里的 luban.conf、gen.bat、check.bat 与示例表
├─ upstream_boundary.txt  对上游文件的全部修改，回归测试逐条比对
├─ VERSION                EsyLuban 的版本号
├─ runtime/               构建产物，不进版本控制
└─ dist/                  发布包，不进版本控制
```

- 示例数据的出处与许可：`esyluban/examples/README.md`。
- 每套基线证明什么：`esyluban/baselines/README.md`。
- 构建、测试、打包与发版：[参与开发](docs/contributing.md)。
- 为什么要修改那几个上游文件：[工作原理](docs/how-it-works.md#必须修改的上游文件)。

## 发布包的内容

`esyluban/scripts/release/make_release.bat` 把这些内容打进发布包：

| 包里的位置 | 来自 |
|---|---|
| `README.md` | `esyluban/scripts/release/RELEASE_README.md` |
| `CHANGELOG.md` | 仓库根目录的 `CHANGELOG.md` |
| `LICENSE` | 仓库根目录的 `LICENSE` |
| `THIRD-PARTY-NOTICES.txt` | `esyluban/scripts/release/THIRD-PARTY-NOTICES.txt`。standalone 包在后面接上 .NET 运行时的许可与第三方声明，取自构建用的运行时包 |
| `docs/` | `docs/` |
| `Tools/Luban/runtime/` | `runtime/` 或 `runtime-sc/` |
| `Tools/Luban/contextmenu/` | `scripts/contextmenu/` |
| `Tools/Luban/` 里的 `luban.conf`、`gen.bat`、`check.bat` | `templates/` |
| `DataTables/` | `templates/DataTables/` |

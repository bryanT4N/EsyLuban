# 右键菜单

本文说明右键菜单的安装、配置、在一台电脑上装几套，以及升级。装好之后，策划在资源管理器里右键一张表或一个文件夹，选 **Luban Export (Data)** 即可导出数据，步骤见[写第一张表](writing-tables.md)。

<img src="images/context-menu.png" alt="右键菜单中的 Luban Export (Data) 与 Luban Export (Code)" width="534">

## 安装

以管理员身份运行一次：

```
Tools\Luban\contextmenu\install_luban_context_menu.bat
```

窗口里显示 `Context menus installed` 即装好。没有以管理员身份运行时，安装脚本报错退出，不做任何改动。

右键菜单里出现两项：

- **Luban Export (Data)**：导出所选范围里的表的数据。
- **Luban Export (Code)**：为 `code.targets` 里每个 target 的所有表生成代码。右键哪张表、哪个文件夹，结果都一样，`Tables.cs` 总是列出所有的表。内容没有变化的文件不重写。

在 Windows 11 上，这两项在「显示更多选项」里。建议换回完整的右键菜单，见下面[在 Windows 11 上换回完整的右键菜单](#在-windows-11-上换回完整的右键菜单)。

安装写入的是 HKLM，一台电脑装一次，这台电脑上的所有项目共用这两项菜单。右键时，菜单从右键的位置向上最多 5 层查找 `Tools\Luban\luban.conf`，用找到的那个项目的配置和工具。所以几个项目可以共用一套菜单，各用各的配置。

安装脚本做两件事：

1. 把两个转发脚本复制到 `%ProgramData%\EsyLuban\`：`menu_entry_data.bat` 和 `menu_entry_code.bat`。
2. 在注册表里为每项菜单注册三个位置：

| 注册表位置 | 右键的对象 |
|---|---|
| `HKLM\Software\Classes\Directory\shell\<菜单名>` | 文件夹 |
| `HKLM\Software\Classes\Directory\Background\shell\<菜单名>` | 文件夹里的空白处 |
| `HKLM\Software\Classes\*\shell\<菜单名>` | 单个文件，比如一个 xlsx |

### 在 Windows 11 上换回完整的右键菜单

Windows 11 的右键菜单不显示通过注册表添加的菜单项，**Luban Export (Data)** 和 **Luban Export (Code)** 要先点「显示更多选项」才能看到。换回 Windows 10 样式的完整右键菜单后，这两项直接出现在右键菜单里。

在命令行里运行：

```
reg add "HKCU\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32" /f /ve
```

然后注销再登录，或者在任务管理器里重新启动「Windows 资源管理器」。这项设置只影响当前用户，不需要管理员权限，每个要用右键菜单的人在自己的电脑上运行一次。

改回 Windows 11 的右键菜单：

```
reg delete "HKCU\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}" /f
```

## 卸载

以管理员身份运行 `Tools\Luban\contextmenu\uninstall_luban_context_menu.bat`。

## 配置菜单

右键菜单读 `luban.conf` 里的 `contextMenu` 一节。Luban 本身不读这一节，这一节只影响右键菜单：

```json
"contextMenu":
{
  "data":
  {
    "targets": ["client", "server"],
    "dataTarget": "json",
    "outputDataDir":
    {
      "client": "../../Source/MyGame/Assets/GenData/client",
      "server": "../../Source/MyGameServer/GenData"
    },
    "extraArgs": []
  },
  "code":
  {
    "targets": ["client"],
    "codeTargets": ["cs-simple-json"],
    "extraArgs": []
  }
}
```

| 键 | 作用 | 缺省 |
|---|---|---|
| `data.targets` | 数据菜单要导出的 target，每个 target 各运行一次 Luban | `client server editor` |
| `data.dataTarget` | 数据格式，即 `-d` | `json` |
| `data.outputDataDir` | 每个 target 的数据输出文件夹，见下面[按 target 分开输出文件夹](#按-target-分开输出文件夹) | 全部写到 `xargs` 里的 `outputDataDir` |
| `code.targets` | 代码菜单要导出的 target | `client` |
| `code.codeTargets` | 代码语言，即 `-c`。与 `targets` 两两组合，各导出一次 | `cs-simple-json` |
| `extraArgs` | 追加到命令行的参数，比如 `["--locale", "zh"]`、`["-x", "key=val"]`。列出所选的表和导出两步都带上 | 空 |

- 相对路径以 `Tools/Luban/` 为起点。
- `targets` 里只列真正含有这些表的 target。列出的每个 target 都导出一次。某个 target 的分组把所选的表过滤掉时，导出不会跳过，而是报「ref 引用的表没有导出」后失败。只给测试用的 target 由 `gen.bat -t <名字>` 手动导出，不要放进右键菜单。
- `luban.conf` 里不能有 JSON 注释和末尾多余的逗号。右键菜单用 Windows PowerShell 5.1 读这个文件，两样都不接受，读不了时报 `Cannot parse` 并停止。

### 按 target 分开输出文件夹

右键菜单为每个 target 各运行一次 Luban。没有 `data.outputDataDir` 时，每一次都写进同一个 `outputDataDir`，后一个 target 的产物覆盖前一个的。

这件事在 `xargs` 里写不出来：`xargs` 的前缀只认 dataTarget 和 codeTarget 的名字（`json`、`cs-simple-json`），不认 `targets` 里的 target，`client.outputDataDir=` 不会生效，日志里有一条 `[dead xargs]` 告警。右键菜单把 `data.outputDataDir` 里的每一项翻译成那个 target 的 `-x outputDataDir=`。

没有列在 `data.outputDataDir` 里的 target 写到 `xargs` 里的 `outputDataDir`。用命令行全量导出时怎样分文件夹，见[导出格式与输出目录](targets-and-output.md#按-target-分开输出文件夹)。

## 一台电脑装几套

几个项目要用不同版本的菜单实现同时在线时，安装时给一个套件名：

```
install_luban_context_menu.bat MyGame
uninstall_luban_context_menu.bat MyGame
```

菜单变成 **Luban Export (Data) - MyGame**，与不带套件名的那一套并存。套件名同时加在注册表的键名、菜单的名字和 `%ProgramData%\EsyLuban\<套件名>\` 文件夹上，几套互不覆盖。卸载时要给相同的套件名。

只是有几个项目时不需要套件名：一套菜单本来就服务于所有项目，每次右键都向上找各自的 `luban.conf`。

## 升级

用新的发布包更新项目里的 `Tools\Luban\` 即完成升级，右键菜单的行为随之更新，不需要管理员权限，也不用重新安装菜单。升级的步骤见[迁移与升级](migration-and-upgrade.md#升级-esyluban)。

注册表指向的是 `%ProgramData%` 里的转发脚本。转发脚本只负责找到项目，导出由项目里 `Tools\Luban\contextmenu\` 的实现脚本完成。只有在版本说明写明转发脚本变了时，才要以管理员身份重新运行安装脚本。

**`Tools\Luban\contextmenu\` 不能删。** 每次右键导出都要用到这个文件夹，删掉后右键报 `Export script not found`。手动拷贝 `Tools\Luban\` 时不要漏掉这个文件夹。

菜单被点击后经过的每一步，见[工作原理](how-it-works.md#右键导出比全量导出多做了什么)。

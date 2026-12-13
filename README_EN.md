<div align="center">

# EsyLuban

[简体中文](README.md) ｜ English

[![release](https://img.shields.io/github/v/release/bryanT4N/EsyLuban?style=flat-square)](https://github.com/bryanT4N/EsyLuban/releases/latest)
[![platform](https://img.shields.io/badge/platform-Windows-lightgrey?style=flat-square)](#quick-start)
[![license](https://img.shields.io/github/license/bryanT4N/EsyLuban?style=flat-square)](LICENSE)

</div>

EsyLuban is a designer-friendly exporter for game config Excel tables, built on [Luban](https://github.com/focus-creative-games/luban). Designers select tables in Windows File Explorer and export them with a right-click. EsyLuban changes how Luban registers tables. Instead of a central list, each Excel table declares itself in its own cells A1 and B1.

**[Download](https://github.com/bryanT4N/EsyLuban/releases/latest)**

<p align="center"><img src="esyluban/docs/images/context-menu-rounded.png" alt="Several .xlsx files selected in File Explorer, with Luban Export (Code) and Luban Export (Data) in the right-click menu" width="534"></p>

## Usage

A programmer first adds EsyLuban to the game project and sets the output folders for exported files. This happens once per project, and [Quick start](#quick-start) lists the steps. After that, designers and programmers split the work like this:

1. Designers write Excel tables in the project's `DataTables` folder. [Writing a table](#writing-a-table) shows the format.
2. When a designer finishes editing a table, they right-click it and choose **Luban Export (Data)**. The table's data goes to the folder that the programmer set in the game project.
3. When a table's structure changes, such as a new table, a new column, or a new type, the designer tells a programmer. The programmer right-clicks the table and chooses **Luban Export (Code)** to regenerate the loading code for all tables.
4. The game loads the exported data with the generated code. [Loading in the game](esyluban/docs/loading-in-game.md) shows the C# code.

EsyLuban exports the same data formats and code languages as upstream Luban, for example json and binary data, and C#, C++, Lua, TypeScript, and GDScript code. The default configuration exports json data and C# code that reads it, which suits Unity projects. [Targets and output](esyluban/docs/targets-and-output.md) covers the other combinations.

## Quick start

EsyLuban runs on Windows only. The [releases page](https://github.com/bryanT4N/EsyLuban/releases/latest) has two packages with the same features. The package with `standalone` in its file name includes the .NET runtime and runs as soon as you unzip it. The smaller package needs the [.NET 10 runtime](https://dotnet.microsoft.com/download/dotnet/10.0) on the machine.

1. Download a package and unzip it to any folder.
2. Run `Tools\Luban\contextmenu\install_luban_context_menu.bat` from the unzipped folder as administrator. It installs the right-click menu once for the machine, and every project on the machine shares it. The menu lives in the registry. To remove it, run `uninstall_luban_context_menu.bat` from the same folder as administrator.
3. Right-click `DataTables\items.xlsx` in the unzipped folder and choose **Luban Export (Data)**. On Windows 11, click **Show more options** first, or [switch back to the full menu](esyluban/docs/context-menu.md#在-windows-11-上换回完整的右键菜单). In the window that opens, the last line of the log is `Done.`, and `Generated\Data\` now holds the table's data, `demo_tbitem.json`.
4. Follow [Set up your project](esyluban/docs/setup.md) to copy `Tools` and `DataTables` into your game project and set the data and code output folders in `luban.conf`.
5. Point designers to [Writing your first table](esyluban/docs/writing-tables.md).

## Writing a table

|  | A | B | C | D |
|---|---|---|---|---|
| **1** | `##export` | `full_name="skill.TbSkill" & read_schema_from_file="true"` | | |
| **2** | `##var` | `id` | `name` | `cooldown` |
| **3** | `##type` | `int` | `string` | `float` |
| **4** | | 1001 | Fireball | 1.5 |

- `##export` in A1 marks the sheet for export.
- B1 holds the table's settings, joined by ` & `. `full_name` is the table's full name, in the form `module.TableName`, and it is required. `read_schema_from_file="true"` means that the fields are defined in this sheet. Every other setting has a default, which the [table format reference](esyluban/docs/table-format.md#b1-单元格) lists.
- Row 2, `##var`, holds the field names. Row 3, `##type`, holds the field types. Each row from row 4 down is one record.
- [Filling in data](esyluban/docs/filling-data.md) covers lists, structs, and references to other tables.

The table exports to `skill_tbskill.json`:

```json
[
  {
    "id": 1001,
    "name": "Fireball",
    "cooldown": 1.5
  }
]
```

## Differences from Luban

| | Luban | EsyLuban |
|---|---|---|
| Table registration | In `__tables__.xlsx` or XML, or by a file name that starts with `#` | Each table declares itself in its own A1 and B1 |
| Struct and enum definitions | XML, or separate `__beans__.xlsx` and `__enums__.xlsx` files | Also in `__beans__` and `__enums__` sheets inside the table's own file |
| How designers export data | Command line | Right-click tables or folders. Only the selected tables export |
| Several versions of one table, such as one per language | Table variants and field variants. Each export picks one version | `variant_<name>` folders hold only the differences. One export produces every version |

Both kinds of definition can coexist in one project, and existing `__tables__.xlsx` files and XML keep working. Luban's convention of treating a file whose name starts with `#` as a table does not apply in EsyLuban, so add A1 and B1 to those tables.

After you move the same tables to A1 and B1, the exported data is byte-identical to Luban's output, so the game's loading code needs no change. [Migration and upgrade](esyluban/docs/migration-and-upgrade.md) lists the steps. In a version number, the part after `+luban` is the upstream Luban version that the release is based on.

## Documentation

The documentation is in Chinese. Error messages follow the Windows display language, so they are in English on an English system.

- For designers: [Writing your first table](esyluban/docs/writing-tables.md), [Filling in data](esyluban/docs/filling-data.md), [Organizing tables](esyluban/docs/organizing-tables.md)
- For programmers: [Set up your project](esyluban/docs/setup.md), [Context menu](esyluban/docs/context-menu.md), [Loading in the game](esyluban/docs/loading-in-game.md), [Migration and upgrade](esyluban/docs/migration-and-upgrade.md)
- Causes and fixes for errors: [Troubleshooting](esyluban/docs/troubleshooting.md)
- Changes in each release: [Changelog](CHANGELOG.md)
- Bug reports and suggestions: [Issues](https://github.com/bryanT4N/EsyLuban/issues)

The [documentation index](esyluban/docs/README.md) lists the rest.

## Contributing

[Contributing](esyluban/docs/contributing.md) covers building from source and running the tests. [`upstream_boundary.txt`](esyluban/upstream_boundary.txt) lists which upstream Luban files EsyLuban changes, and why.

## License

[MIT](LICENSE). Upstream Luban is copyright Code Philosophy Technology Ltd. EsyLuban's changes are copyright bryanT4N. The release packages also contain third-party components under their own licenses, listed in [THIRD-PARTY-NOTICES.txt](esyluban/scripts/release/THIRD-PARTY-NOTICES.txt).

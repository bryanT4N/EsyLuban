<div align="center">

# EsyLuban

[简体中文](README.md) ｜ English

[![release](https://img.shields.io/github/v/release/bryanT4N/EsyLuban?style=flat-square)](https://github.com/bryanT4N/EsyLuban/releases/latest)
[![platform](https://img.shields.io/badge/platform-Windows-lightgrey?style=flat-square)](#quick-start)
[![license](https://img.shields.io/github/license/bryanT4N/EsyLuban?style=flat-square)](LICENSE)

</div>

EsyLuban is a game config table exporter built for game designers. It exports Excel tables to the data and code that a game loads, and it is built on [Luban](https://github.com/focus-creative-games/luban), an open-source config table tool. Each table declares itself in its own cells A1 and B1, so there is no central table list to maintain. A designer who changes a table right-clicks it in File Explorer to export it, with no command line.

**[Download](https://github.com/bryanT4N/EsyLuban/releases/latest)**

<p align="center"><img src="esyluban/docs/images/context-menu-rounded.png" alt="Several .xlsx files selected in File Explorer, with Luban Export (Code) and Luban Export (Data) in the right-click menu" width="534"></p>

## Writing a table

|  | A | B | C | D |
|---|---|---|---|---|
| **1** | `##export` | `full_name="item.TbItem" & read_schema_from_file="true"` | | |
| **2** | `##var` | `id` | `name` | `price` |
| **3** | `##type` | `int` | `string` | `int` |
| **4** | | 1001 | Sword | 200 |

- `##export` in A1 marks the sheet for export.
- `full_name` in B1 is the table's full name, in the form `module.TableName`. It is required.
- When the `##var` and `##type` rows of this sheet hold the field names and types, B1 also needs `read_schema_from_file="true"`.
- Every other B1 key has a default. The Chinese [table format reference](esyluban/docs/table-format.md#b1-单元格) lists them.

## Quick start

EsyLuban runs on Windows only. A programmer sets it up in the game project once. After that, designers only right-click to export.

The [releases page](https://github.com/bryanT4N/EsyLuban/releases/latest) has two packages with the same features. The package with `standalone` in its file name runs as soon as you unzip it. The smaller package needs the [.NET 10 runtime](https://dotnet.microsoft.com/download/dotnet/10.0) on the machine.

1. Download a package and unzip it.
2. Open a command prompt in the unzipped folder and run the command below. It exports the sample tables in the package to json. If json files appear under `Generated\Data\`, the package works on your machine.

   ```bat
   Tools\Luban\gen.bat -t client -d json
   ```

3. Follow [Set up your project](esyluban/docs/setup.md) to add EsyLuban to your game project. The main change is the data and code output folders in `luban.conf`.
4. On each machine where designers export by right-click, run `Tools\Luban\contextmenu\install_luban_context_menu.bat` once as administrator. The menu then shows **Luban Export (Data)** and **Luban Export (Code)** when you right-click an .xlsx file or a folder. See [Context menu](esyluban/docs/context-menu.md).

## Differences from Luban

| | Luban | EsyLuban |
|---|---|---|
| Table registration | In `__tables__.xlsx` or XML, or by a file name that starts with `#` | Each table declares itself in its own A1 and B1 |
| Struct and enum definitions | XML, or separate `__beans__.xlsx` and `__enums__.xlsx` files | Also in `__beans__` and `__enums__` sheets inside the table's own file |
| How designers export | Command line | Right-click tables or folders. Only the selected tables export |
| Several versions of one table, such as one per language | Table variants and field variants. Each export picks one version | `variant_<name>` folders hold only the differences. One export produces every version |

Both kinds of definition can coexist in one project, and existing `__tables__.xlsx` files and XML keep working. Luban's convention of auto-importing a file whose name starts with `#` does not apply in EsyLuban, so add A1 and B1 to those tables.

After you move the same tables to A1 and B1, the exported data is byte-identical to Luban's output, so the game's loading code needs no change.

## Documentation

The documentation is in Chinese. Error messages follow the Windows display language, so they are in English on an English system.

- Filling in tables, for designers: [Writing your first table](esyluban/docs/writing-tables.md)
- Setting up a project, for programmers: [Set up your project](esyluban/docs/setup.md)
- Causes and fixes for errors: [Troubleshooting](esyluban/docs/troubleshooting.md)
- Changes in each release: [Changelog](CHANGELOG.md)

The [documentation index](esyluban/docs/README.md) sorts every document by reader.

## Contributing

[Contributing](esyluban/docs/contributing.md) covers building from source and running the tests. [`upstream_boundary.txt`](esyluban/upstream_boundary.txt) lists which upstream Luban files EsyLuban changes, and why.

## License

[MIT](LICENSE). Upstream Luban is copyright Code Philosophy Technology Ltd.

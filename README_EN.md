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

## Quick start

1. Download and unzip a package from the [releases page](https://github.com/bryanT4N/EsyLuban/releases/latest). The `standalone` package includes the .NET runtime.
2. Run `Tools\Luban\contextmenu\install_luban_context_menu.bat` from the unzipped folder as administrator to register the right-click menu.
3. Game programmers: [Set up your project](esyluban/docs/setup.md), [Context menu](esyluban/docs/context-menu.md), [Loading in the game](esyluban/docs/loading-in-game.md)
4. Game designers: [Writing your first table](esyluban/docs/writing-tables.md), [Filling in data](esyluban/docs/filling-data.md), [Organizing tables](esyluban/docs/organizing-tables.md)
5. For other questions, see the [documentation index](esyluban/docs/README.md).

The documentation is in Chinese.

## Differences from Luban

| | Luban | EsyLuban |
|---|---|---|
| Table registration | In `__tables__.xlsx` or XML, or by a file name that starts with `#` | Each table declares itself in its own A1 and B1 |
| Struct and enum definitions | XML, or separate `__beans__.xlsx` and `__enums__.xlsx` files | Also in `__beans__` and `__enums__` sheets inside the table's own file |
| How designers export data | Command line | Right-click tables or folders. Only the selected tables export |
| Several versions of one table, such as one per language | Table variants and field variants. Each export picks one version | `variant_<name>` folders hold only the differences. One export produces every version |

Both kinds of definition can coexist in one project, and existing `__tables__.xlsx` files and XML keep working. Luban's convention of treating a file whose name starts with `#` as a table does not apply in EsyLuban, so add A1 and B1 to those tables. The exported data is byte-identical to Luban's.

To move a project from Luban to EsyLuban, read [Migration and upgrade](esyluban/docs/migration-and-upgrade.md).

## License

[MIT](LICENSE)

Luban is copyright Code Philosophy Technology Ltd.

For the licenses of the third-party components in the release packages, see [THIRD-PARTY-NOTICES.txt](esyluban/scripts/release/THIRD-PARTY-NOTICES.txt).

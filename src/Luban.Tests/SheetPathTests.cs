// Copyright 2026 EsyLuban
// Licensed under MIT License

using Luban.Tests.Helpers;
using Luban.Utils;
using Xunit;

namespace Luban.Tests;

/// <summary>
/// 写了 sheet 名的路径（sheet名@文件）拼上目录之后，仍要指向那张 sheet。上游 5.2.0 起
/// SplitFileAndSheetName 不再拆「目录/sheet@文件」，先拼目录再拆的地方会找不到文件。
/// 数据表读结构那一处由全回归覆盖（B1 缺省的 input 就是这种写法），这里守 schemaFiles。
/// </summary>
public class SheetPathTests
{
    [Fact]
    public void SchemaFileWithSheetKeepsSheetAfterJoiningConfDir()
    {
        using var ws = new TempWorkspace("esyluban-test");
        string conf = Path.Combine(ws.Root, "luban.conf");
        File.WriteAllText(conf, """
            {
              "groups": [{"names": ["c"], "default": true}],
              "schemaFiles": [{"fileName": "tables@Defines/__tables__.xlsx", "type": "table"}],
              "dataDir": "Datas",
              "targets": [{"name": "client", "manager": "Tables", "groups": ["c"], "topModule": "cfg"}]
            }
            """);

        var import = Assert.Single(new GlobalConfigLoader().Load(conf).Imports);
        var (file, sheet) = FileUtil.SplitFileAndSheetName(FileUtil.Standardize(import.FileName));

        Assert.Equal("tables", sheet);
        Assert.Equal(FileUtil.Standardize(Path.Combine(ws.Root, "Defines", "__tables__.xlsx")), FileUtil.Standardize(file));
    }
}

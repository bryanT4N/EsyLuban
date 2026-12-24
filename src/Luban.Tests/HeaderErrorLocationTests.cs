// Copyright 2026 EsyLuban
// Licensed under MIT License

using Luban.Tests.Helpers;
using Xunit;

namespace Luban.Tests;

/// <summary>
/// A1 的 ##export 占去一行，表头的报错仍要指向 Excel 里的实际单元格。
/// </summary>
[Collection("LubanPipeline")]
public class HeaderErrorLocationTests
{
    [Fact]
    public void CountsTheExportRow()
    {
        using var ws = new TempWorkspace("esyluban-test");
        string conf = Path.Combine(ws.Root, "luban.conf");
        File.WriteAllText(conf, """
            {
              "groups": [{"names": ["c"], "default": true}],
              "schemaFiles": [{"fileName": "schema.xml", "type": ""}],
              "dataDir": ".",
              "targets": [{"name": "client", "manager": "Tables", "groups": ["c"], "topModule": "cfg"}]
            }
            """);
        File.WriteAllText(Path.Combine(ws.Root, "schema.xml"), """
            <module name=""><table name="TbRow" value="Row" input="rows.csv" readSchemaFromFile="1"/></module>
            """);
        File.WriteAllText(Path.Combine(ws.Root, "rows.csv"), "##export\n##var,id,na\u200Bme\n##type,int,string\n,1,blue\n");

        var result = LubanRunner.Run(conf, target: "client", dataTargets: new[] { "json" }, outputDataDir: ws.DataDir, throwOnError: false);

        Assert.NotNull(result.Exception);
        Assert.Contains("R2C3", result.Exception.ToString());
    }
}

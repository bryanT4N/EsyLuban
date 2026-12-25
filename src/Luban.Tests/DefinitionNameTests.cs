// Copyright 2026 EsyLuban
// Licensed under MIT License

using Luban.Tests.Helpers;
using Xunit;

namespace Luban.Tests;

/// <summary>
/// Excel 定义表里的名字带着看不见的字符时，导出中止，并指出是哪个文件的哪个名字。
/// </summary>
[Collection("LubanPipeline")]
public class DefinitionNameTests
{
    private const string EnumHeader = "##var,full_name,flags,unique,group,comment,tags,[*items,,,,*items]\n##var,,,,,,,name,alias,value,comment,tags\n";
    private const string BeanHeader = "##var,full_name,parent,valueType,alias,sep,comment,tags,group,[*fields,,,,,,*fields]\n##var,,,,,,,,,name,alias,type,group,comment,tags,variants\n";
    private const string TableHeader = "##var,full_name,value_type,read_schema_from_file,input,index,mode,group,comment,tags,output\n";

    [Theory]
    [InlineData("enum", EnumHeader + ",demo.EK\u200Bind,,,,,,A,,1,,", "demo.EK\u200Bind")]
    [InlineData("enum", EnumHeader + ",demo.EKind,,,,,,A\u200B,,1,,", "demo.EKind.A\u200B")]
    [InlineData("bean", BeanHeader + ",de\u200Bmo.Pos,,,,,,,,x,,int,,,,", "de\u200Bmo.Pos")]
    [InlineData("bean", BeanHeader + ",demo.Pos,Ba\u200Bse,,,,,,,x,,int,,,,", "Ba\u200Bse")]
    [InlineData("bean", BeanHeader + ",demo.Pos,,,,,,,,x\u200B,,int,,,,", "demo.Pos.x\u200B")]
    [InlineData("table", TableHeader + ",demo.Tb\u200BRow,demo.Row,,rows.csv,,,,,,", "demo.Tb\u200BRow")]
    [InlineData("table", TableHeader + ",demo.TbRow,demo.Ro\u200Bw,,rows.csv,,,,,,", "demo.Ro\u200Bw")]
    [InlineData("table", TableHeader + ",demo.TbRow,demo.Row,,rows.csv,i\u200Bd,,,,,", "i\u200Bd")]
    [InlineData("table", TableHeader + ",demo.TbRow,demo.Row,,rows.csv,,,,,,ro\u200Bws", "ro\u200Bws")]
    public void FormatCharacterStopsTheExport(string type, string csv, string name)
    {
        var exception = Export(type, csv);

        Assert.NotNull(exception);
        Assert.Contains($"definitions.csv {name}", exception.ToString(), StringComparison.Ordinal);
        Assert.Contains("U+200B", exception.ToString());
    }

    [Theory]
    [InlineData("enum", EnumHeader + ",demo.EKind,,,,一家人👨\u200D👩\u200D👧,,A,别\u200B名,1,,")]
    [InlineData("bean", BeanHeader + ",demo.Pos,,,,,一家人👨\u200D👩\u200D👧,,,x,,int,,,,")]
    public void FreeTextMayContainFormatCharacters(string type, string csv) => Assert.Null(Export(type, csv));

    private static Exception Export(string type, string csv)
    {
        using var ws = new TempWorkspace("esyluban-test");
        string conf = Path.Combine(ws.Root, "luban.conf");
        File.WriteAllText(conf, $$"""
            {
              "groups": [{"names": ["c"], "default": true}],
              "schemaFiles": [{"fileName": "definitions.csv", "type": "{{type}}"}],
              "dataDir": ".",
              "targets": [{"name": "client", "manager": "Tables", "groups": ["c"], "topModule": "cfg"}]
            }
            """);
        File.WriteAllText(Path.Combine(ws.Root, "definitions.csv"), csv);
        return LubanRunner.Run(conf, target: "client", codeTargets: new[] { "cs-simple-json" }, outputCodeDir: ws.CodeDir, throwOnError: false).Exception;
    }
}

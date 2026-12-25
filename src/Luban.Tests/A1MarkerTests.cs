// Copyright 2026 EsyLuban
// Licensed under MIT License

using Luban.Diagnostics;
using Luban.Schema;
using Xunit;
using static Luban.Schema.Builtin.SelfContainedTableImporter;

namespace Luban.Tests;

/// <summary>
/// A1 的写法：哪些导出，哪些不吭声地跳过，哪些算写错、要告警，哪些报错中止。
/// </summary>
public class A1MarkerTests
{
    [Theory]
    [InlineData("##export")]
    [InlineData("##Export")]
    [InlineData("##EXPORT")]
    [InlineData("  ##export  ")]
    [InlineData("##export=true")]
    [InlineData("##Export=TRUE")]
    public void Exports(string a1) => Assert.Equal(A1Marker.Export, Classify(a1));

    [Theory]
    [InlineData("##export=false")]
    [InlineData("##Export=FALSE")]
    [InlineData("\u200B##export=false")]
    [InlineData("##var")]
    [InlineData("##")]
    [InlineData("")]
    [InlineData("export")]
    [InlineData("道具表")]
    public void SkipsQuietly(string a1) => Assert.Equal(A1Marker.Skip, Classify(a1));

    // 写的人想导出，却写错了。以前只认 ## 开头的，少一个 # 的 #export 会悄悄跳过
    [Theory]
    [InlineData("#export")]
    [InlineData("#Export")]
    [InlineData("# export")]
    [InlineData("##exportt")]
    [InlineData("## export")]
    [InlineData("##export=1")]
    [InlineData("##export=yes")]
    [InlineData("###export")]
    [InlineData("\u200B##exportt")]
    public void WarnsOnTypos(string a1) => Assert.Equal(A1Marker.Bad, Classify(a1));

    // 屏幕上和 ##export 一样，写的人看不出错，要报错并指出是哪个单元格
    [Theory]
    [InlineData("\u200B##export")]
    [InlineData("##ex\u200Dport")]
    [InlineData("##export\uFEFF")]
    [InlineData("\u200B ##export=true")]
    public void StopsOnInvisibleCharacter(string a1)
    {
        var exception = Assert.Throws<LubanException>(() => Classify(a1));
        Assert.Equal("error.schema.identifier_format_character", exception.MessageKey);
        Assert.Equal("Sheet1@item.xlsx A1", exception.Args[0]);
    }

    private static A1Marker Classify(string a1) => ClassifyA1(a1, SchemaSource.Create("item.xlsx", "Sheet1"));
}

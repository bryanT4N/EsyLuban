<#
Regenerates the screenshots in esyluban/docs/images that come from Excel and
from the export window. context-menu.png is taken by hand and is not touched.

    powershell -NoProfile -ExecutionPolicy Bypass -File make_doc_images.ps1 -Package <unzipped release package> [-Project D:\MyGame] [-OutDir <folder>]

Needs Excel for the table images, and Python with openpyxl, pymupdf and Pillow.
The images go to esyluban/docs/images unless -OutDir names another folder.

The export window prints the project path, so the shots are taken in a
project built at -Project, which is the example path the docs use. The folder
must not exist yet; it is deleted at the end. The project drops the package's
English variant, so the window shows one export, as in a project without
variants.
#>
param(
    [Parameter(Mandatory)] [string] $Package,
    [string] $Project = 'D:\MyGame',
    [string] $OutDir = (Join-Path $PSScriptRoot '..\..\..\docs\images')
)
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
$images = (Resolve-Path $OutDir).Path
$work = Join-Path ([IO.Path]::GetTempPath()) "esyluban_doc_images_$PID"

if (-not (Test-Path (Join-Path $Package 'Tools\Luban\luban.conf'))) { throw "not a release package: $Package" }
if (Test-Path $Project) { throw "$Project already exists; pick another -Project or remove it first" }

function Invoke-Checked([string] $exe, [string[]] $arguments) {
    & $exe @arguments
    if ($LASTEXITCODE -ne 0) { throw "$exe $($arguments -join ' ') exited with $LASTEXITCODE" }
}

# One Excel session renders every range: print it to PDF with gridlines and
# row/column headings, then turn the PDF into a trimmed PNG.
function Export-Ranges($specs) {
    $xl = New-Object -ComObject Excel.Application
    try {
        $xl.Visible = $false
        $xl.DisplayAlerts = $false
        foreach ($s in $specs) {
            $wb = $xl.Workbooks.Open((Join-Path $Project "DataTables\$($s.File)"), 0, $true)
            try {
                $wb.Styles.Item('Normal').Font.Name = 'Microsoft YaHei UI'
                $wb.Styles.Item('Normal').Font.Size = 10
                $ws = $wb.Worksheets.Item($s.Sheet)
                $rng = $ws.Range($s.Range)
                $rng.Font.Name = 'Microsoft YaHei UI'
                $rng.Font.Size = 10
                $lastRow = $rng.Row + $rng.Rows.Count - 1
                $lastCol = $rng.Column + $rng.Columns.Count - 1
                # Column A fits A1 (##export). The other columns fit rows 2..N, so the
                # long B1 declaration overflows into the empty cells to its right, as
                # it does on screen.
                $ws.Range($ws.Cells(1, 1), $ws.Cells($lastRow, 1)).Columns.AutoFit() | Out-Null
                if ($lastCol -gt 1) {
                    $ws.Range($ws.Cells(2, 2), $ws.Cells($lastRow, $lastCol)).Columns.AutoFit() | Out-Null
                }
                for ($c = 1; $c -le $lastCol; $c++) {
                    $col = $ws.Columns.Item($c)
                    if ($col.ColumnWidth -lt 7) { $col.ColumnWidth = 7 }
                    $col.ColumnWidth = $col.ColumnWidth + 1
                }
                # Widen the last column until all of B1 is visible. Measure B1 by
                # autofitting a scratch column far to the right.
                $b1 = [string]$ws.Cells(1, 2).Text
                if ($b1 -and $lastCol -gt 2) {
                    $probe = $ws.Cells(1, 200)
                    $probe.Value2 = $b1
                    $probe.Font.Name = 'Microsoft YaHei UI'
                    $probe.Font.Size = 10
                    $ws.Columns.Item(200).AutoFit() | Out-Null
                    $need = $ws.Columns.Item(200).ColumnWidth
                    $probe.Value2 = $null
                    $have = 0
                    for ($c = 2; $c -le $lastCol; $c++) { $have += $ws.Columns.Item($c).ColumnWidth }
                    if ($have -lt $need + 1) {
                        $last = $ws.Columns.Item($lastCol)
                        $last.ColumnWidth = $last.ColumnWidth + ($need + 1 - $have)
                    }
                }
                foreach ($cell in $rng.Cells) {
                    if ($cell.MergeCells -and $cell.Address() -eq $cell.MergeArea.Cells.Item(1, 1).Address()) {
                        $cell.MergeArea.HorizontalAlignment = -4108
                    }
                }
                $ps = $ws.PageSetup
                $ps.PrintArea = $s.Range
                $ps.PrintGridlines = $true
                $ps.PrintHeadings = $true
                $ps.Orientation = 2
                $ps.Zoom = $false
                $ps.FitToPagesWide = 1
                $ps.FitToPagesTall = 1
                $ps.LeftMargin = 0; $ps.RightMargin = 0; $ps.TopMargin = 0; $ps.BottomMargin = 0
                $ps.HeaderMargin = 0; $ps.FooterMargin = 0
                $ps.CenterHeader = ''; $ps.CenterFooter = ''
                $pdf = Join-Path $work "$($s.Image).pdf"
                $ws.ExportAsFixedFormat(0, $pdf, 0, $false, $false)
            } finally {
                $wb.Close($false)
            }
            Invoke-Checked python @((Join-Path $here 'pdf_to_png.py'), $pdf, (Join-Path $images "$($s.Image).png"))
        }
    } finally {
        $xl.Quit()
        [void][System.Runtime.InteropServices.Marshal]::ReleaseComObject($xl)
        [GC]::Collect()
        [GC]::WaitForPendingFinalizers()
    }
}

# The window is sized so that no log line wraps and the tail of the log, from
# loading the data down to Done., fits on screen.
function Save-ExportWindow([string] $image) {
    $wrapper = Join-Path $Project '_shot.bat'
    $marker = Join-Path $Project '_shot.done'
    $lines = @(
        '@echo off',
        'mode con: cols=125 lines=22',
        'set LUBAN_NO_PAUSE=1',
        "call `"$Project\Tools\Luban\contextmenu\menu_entry_data.bat`" `"$Project\DataTables\skills.xlsx`"",
        "type nul > `"$marker`"",
        'pause'
    )
    [IO.File]::WriteAllLines($wrapper, $lines, [Text.Encoding]::ASCII)
    try {
        & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $here 'capture_console.ps1') `
            -Wrapper $wrapper -Marker $marker -OutPng (Join-Path $images "$image.png")
        if ($LASTEXITCODE -ne 0) { throw "capturing $image failed" }
    } finally {
        Remove-Item $wrapper, $marker -Force -ErrorAction SilentlyContinue
    }
}

New-Item -ItemType Directory -Path $work -Force | Out-Null
New-Item -ItemType Directory -Path $Project | Out-Null
try {
    Copy-Item -Recurse (Join-Path $Package 'Tools') (Join-Path $Project 'Tools')
    Copy-Item -Recurse (Join-Path $Package 'DataTables') (Join-Path $Project 'DataTables')
    Remove-Item -Recurse -Force (Join-Path $Project 'DataTables\variant_en')
    $conf = Join-Path $Project 'Tools\Luban\luban.conf'
    $text = [IO.File]::ReadAllText($conf)
    $text = $text -replace ',\s*"esyluban\.variants=en"', ''
    [IO.File]::WriteAllText($conf, $text, (New-Object Text.UTF8Encoding $false))

    Invoke-Checked python @((Join-Path $here 'doc_tables.py'), $Project)

    # Every table in a screenshot has to export.
    $env:LUBAN_NO_PAUSE = '1'
    Invoke-Checked (Join-Path $Project 'Tools\Luban\gen.bat') @('-t', 'client', '-d', 'json')
    Remove-Item Env:\LUBAN_NO_PAUSE

    Export-Ranges @(
        @{ File = 'skills.xlsx'; Sheet = 'Sheet1';    Range = 'A1:F6'; Image = 'first-table' },
        @{ File = 'mail.xlsx';   Sheet = '__beans__'; Range = 'A1:P7'; Image = 'beans-sheet' },
        @{ File = 'mail.xlsx';   Sheet = 'Spawn';     Range = 'A1:E6'; Image = 'multi-column' },
        @{ File = 'mail.xlsx';   Sheet = 'Drop';      Range = 'A1:E7'; Image = 'multi-row' },
        @{ File = 'goods.xlsx';  Sheet = 'Sheet1';    Range = 'A1:F7'; Image = 'comments-and-disabled' }
    )

    # The tutorial's project is the sample plus skills.xlsx. mail.xlsx and
    # goods.xlsx are only in the images above, and the log line for the
    # __beans__ sheet in mail.xlsx would wrap.
    Remove-Item (Join-Path $Project 'DataTables\mail.xlsx'), (Join-Path $Project 'DataTables\goods.xlsx')

    # writing-tables.md step 5: a first export, so the log shows [new].
    Remove-Item -Recurse -Force (Join-Path $Project 'Generated')
    Save-ExportWindow 'export-done'

    # writing-tables.md step 8: abc where max_level wants an int.
    Invoke-Checked python @((Join-Path $here 'doc_tables.py'), $Project, '--bad-int')
    Save-ExportWindow 'export-error'
} finally {
    Remove-Item -Recurse -Force $Project -ErrorAction SilentlyContinue
    Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
}

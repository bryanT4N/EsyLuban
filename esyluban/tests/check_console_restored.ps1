# Asserts that Luban leaves the console window the way it found it.
#
# NOTE: ASCII-only, same reason as the other .ps1 here (Windows PowerShell 5.1
# decodes .ps1 with the ANSI code page unless the file has a UTF-8 BOM).
#
# The output code page and the input mode belong to the console window, not to
# the process. Luban switches the first to UTF-8 and turns quick edit off. When
# it does not switch them back, everything that runs in the same window later
# prints through the UTF-8 code page, which shows as garbage on a Chinese
# Windows, and the mouse can no longer select text.
#
# The state only exists on a real console, so the test opens a hidden window of
# its own and runs Luban there twice: once to a normal end, once into an error,
# because Environment.Exit does not come back through Main.
#
# The exit code is the conclusion: 0 = restored both times, 1 = not restored.

param([string] $Report)

$ErrorActionPreference = 'Stop'
$esy = Split-Path -Parent $PSScriptRoot

if (-not $Report) {
    $result = [System.IO.Path]::GetTempFileName()
    try {
        # Start-Process without -NoNewWindow gives the child its own console.
        $child = Start-Process powershell -WindowStyle Hidden -Wait -PassThru -ArgumentList @(
            '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"", '-Report', "`"$result`"")
        $lines = @(Get-Content $result)
        $bad = @($lines | Where-Object { $_ -notlike 'OK *' })
        if ($child.ExitCode -ne 0 -or $lines.Count -ne 2 -or $bad.Count -gt 0) {
            Write-Host '[FAIL] Luban changed the console window and did not change it back'
            $lines | ForEach-Object { Write-Host "       $_" }
            exit 1
        }
        Write-Host '[OK]   the console window is back to its own code page and input mode after an export'
        exit 0
    } finally { Remove-Item $result -ErrorAction SilentlyContinue }
}

Add-Type -Namespace Esy -Name Native -MemberDefinition @'
[DllImport("kernel32.dll")] public static extern uint GetConsoleOutputCP();
[DllImport("kernel32.dll")] public static extern bool SetConsoleOutputCP(uint page);
[DllImport("kernel32.dll")] public static extern IntPtr GetStdHandle(int which);
[DllImport("kernel32.dll")] public static extern bool GetConsoleMode(IntPtr handle, out uint mode);
[DllImport("kernel32.dll")] public static extern bool SetConsoleMode(IntPtr handle, uint mode);
'@

$stdin = [Esy.Native]::GetStdHandle(-10)
$luban = Join-Path $esy 'runtime\Luban.exe'
$conf  = Join-Path $esy 'tests\projects\listing_scope\Tools\Luban\luban.conf'
$runs  = [ordered] @{
    'normal end' = @('--conf', $conf, '-t', 'all', '--listTables', (Join-Path $esy 'tests\projects\listing_scope\DataTables'))
    'error exit' = @('--conf', "$conf.missing", '-t', 'all')
}
foreach ($name in $runs.Keys) {
    # 437 exists on every Windows and is never what Luban sets. 0x40 is quick edit,
    # which only takes effect together with 0x80.
    [void] [Esy.Native]::SetConsoleOutputCP(437)
    $mode = [uint32] 0
    [void] [Esy.Native]::GetConsoleMode($stdin, [ref] $mode)
    [void] [Esy.Native]::SetConsoleMode($stdin, $mode -bor 0xC0)
    [void] [Esy.Native]::GetConsoleMode($stdin, [ref] $mode)

    $process = Start-Process $luban -NoNewWindow -Wait -PassThru -ArgumentList ($runs[$name] | ForEach-Object { "`"$_`"" })
    $failed = $process.ExitCode -ne 0

    $after = [uint32] 0
    [void] [Esy.Native]::GetConsoleMode($stdin, [ref] $after)
    $page = [Esy.Native]::GetConsoleOutputCP()
    $ended = $failed -eq ($name -eq 'error exit')
    $verdict = if ($page -eq 437 -and $after -eq $mode -and $ended) { 'OK' } else { 'BAD' }
    Add-Content $Report ('{0} {1}: exit code {2}, code page 437 -> {3}, input mode 0x{4:X} -> 0x{5:X}' -f $verdict, $name, $process.ExitCode, $page, $mode, $after)
}

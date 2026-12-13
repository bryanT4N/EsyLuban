param(
    [Parameter(Mandatory)] [string] $Wrapper,
    [Parameter(Mandatory)] [string] $Marker,
    [Parameter(Mandatory)] [string] $OutPng
)
# Runs a batch file in a classic console window (conhost), waits until it
# creates the marker file, saves the window's client area as PNG and closes
# the window. The window belongs to the cmd.exe child, not to conhost itself.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class Win {
    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
    [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr hwnd, IntPtr hdc, uint flags);
    [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr hwnd, out RECT rect);
    [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
}
"@
[Win]::SetProcessDPIAware() | Out-Null

function Find-ConsoleWindow([int] $hostPid) {
    $child = Get-CimInstance Win32_Process -Filter "ParentProcessId=$hostPid AND Name='cmd.exe'" | Select-Object -First 1
    if (-not $child) { return [IntPtr]::Zero }
    $p = Get-Process -Id $child.ProcessId -ErrorAction SilentlyContinue
    if (-not $p) { return [IntPtr]::Zero }
    return $p.MainWindowHandle
}

if (Test-Path $Marker) { Remove-Item $Marker -Force }
$proc = Start-Process conhost.exe -ArgumentList "cmd.exe /c `"$Wrapper`"" -PassThru
try {
    $hwnd = [IntPtr]::Zero
    for ($i = 0; $i -lt 100 -and $hwnd -eq [IntPtr]::Zero; $i++) {
        Start-Sleep -Milliseconds 100
        $hwnd = Find-ConsoleWindow $proc.Id
    }
    if ($hwnd -eq [IntPtr]::Zero) { throw "console window did not appear" }
    for ($i = 0; $i -lt 600 -and -not (Test-Path $Marker); $i++) { Start-Sleep -Milliseconds 100 }
    if (-not (Test-Path $Marker)) { throw "the batch file never finished" }
    Start-Sleep -Milliseconds 700

    $rect = New-Object Win+RECT
    [Win]::GetClientRect($hwnd, [ref]$rect) | Out-Null
    $w = $rect.Right - $rect.Left
    $h = $rect.Bottom - $rect.Top
    $bmp = New-Object System.Drawing.Bitmap $w, $h
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $hdc = $g.GetHdc()
    # 1 = PW_CLIENTONLY, 2 = PW_RENDERFULLCONTENT
    [Win]::PrintWindow($hwnd, $hdc, 3) | Out-Null
    $g.ReleaseHdc($hdc)
    $g.Dispose()
    $bmp.Save($OutPng, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    "saved $OutPng ($w x $h)"
} finally {
    Get-CimInstance Win32_Process -Filter "ParentProcessId=$($proc.Id)" |
        ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
    Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
}

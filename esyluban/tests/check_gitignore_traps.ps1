<#
.SYNOPSIS
  Fail if any file under esyluban/ is silently gitignored.

.DESCRIPTION
  The upstream .gitignore is the stock Visual Studio one. Its rules match at
  any depth, and core.ignorecase=true on Windows widens them further. Two of
  them have swallowed our files without a word:
    [Rr]elease/     examples/release/ and scripts/release/
    **/packages/*   the Unity example's Packages/manifest.json, which declares
                    the Luban Unity package that the generated code needs
  git never reports what it ignored, so the loss stays invisible until someone
  clones and finds the files gone.

  Approach: walk every file under esyluban/, minus build output and caches,
  then subtract everything git can see (`git ls-files --cached --others
  --exclude-standard`). Whatever remains is being ignored.

  The walk covers the whole subtree. An earlier version scanned a hand-written
  list of directories; the Unity project was not on it, and its manifest went
  missing unnoticed.

  Two rejected alternatives, both tried and discarded:
    - `git ls-files --ignored` walks every ignored file in the repo; with
      runtime/ and dist/ present that is tens of thousands of entries and
      times out.
    - `git check-ignore --stdin` silently returns nothing when fed from a
      PowerShell pipeline, so the check passed while the trap was armed.
      A guard that cannot fail is worse than no guard.

  Exit 0 = clean, 1 = something is being ignored.
#>
[CmdletBinding()]
param([string] $EsyRoot = (Join-Path $PSScriptRoot '..'))

$ErrorActionPreference = 'Stop'

$esy = [System.IO.Path]::GetFullPath($EsyRoot).TrimEnd('\')
$repo = [System.IO.Path]::GetFullPath((Join-Path $esy '..')).TrimEnd('\')

# Build output and caches are SUPPOSED to be ignored. Flagging them would train
# people to dismiss this check, which is exactly how the trap survived.
#
# docs\internal is a deliberate exclusion, not a trap. Those are development
# notes kept in the working tree and out of the repository -- a public project
# should not carry a directory called "internal": if it is worth publishing it
# should not be named that, and if it is not, it should not be committed.
$skipUnderEsy = @('runtime', 'runtime-standalone', 'dist', 'docs\internal')
# Skipped at any depth. Library, Temp, Logs, UserSettings and obj appear once
# the Unity example has been opened in the editor.
$skipAnyDepth = @('TestOutputs', '__pycache__', 'bin', 'obj',
                  'Library', 'Temp', 'Logs', 'UserSettings', '.vs')

$candidates = New-Object System.Collections.Generic.List[string]
$pending = New-Object System.Collections.Generic.Stack[string]
$pending.Push($esy)
while ($pending.Count -gt 0) {
    foreach ($item in Get-ChildItem -LiteralPath $pending.Pop() -Force) {
        if ($item.PSIsContainer) {
            $rel = $item.FullName.Substring($esy.Length + 1)
            if ($skipUnderEsy -contains $rel -or $skipAnyDepth -contains $item.Name) { continue }
            $pending.Push($item.FullName)
        } elseif (-not $item.Name.StartsWith('~$')) {
            # ~$ files are Excel's lock files for an open workbook.
            $candidates.Add($item.FullName.Substring($repo.Length + 1))
        }
    }
}

if ($candidates.Count -eq 0) {
    Write-Host '[FAIL] no candidate files found - is EsyRoot wrong?'
    exit 1
}

Push-Location $repo
$prevEncoding = [Console]::OutputEncoding
try {
    # Two encoding traps here, both of which made this check report 19 false
    # positives -- every table whose filename contains Chinese characters:
    #   core.quotepath=false  stops git from octal-escaping non-ASCII paths
    #   OutputEncoding=UTF8   stops PowerShell from decoding them as ANSI
    # Without both, the set difference never matches and the guard cries wolf.
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8

    # Everything git can see: tracked, plus untracked-but-not-ignored.
    $visible = [System.Collections.Generic.HashSet[string]]::new(
        [System.StringComparer]::OrdinalIgnoreCase)
    foreach ($p in (& git -c core.quotepath=false ls-files --cached --others --exclude-standard -- esyluban)) {
        if ($p) { [void]$visible.Add($p.Replace('\', '/')) }
    }
} finally {
    [Console]::OutputEncoding = $prevEncoding
    Pop-Location
}

if ($visible.Count -eq 0) {
    Write-Host '[FAIL] git listed no files at all - not a repository?'
    exit 1
}

$ignored = @($candidates | Where-Object { -not $visible.Contains($_.Replace('\', '/')) })

if ($ignored.Count -eq 0) {
    Write-Host "[OK] $($candidates.Count) files under esyluban checked, none gitignored."
    exit 0
}

Write-Host "[FAIL] $($ignored.Count) file(s) under esyluban silently gitignored:"
foreach ($f in ($ignored | Select-Object -First 20)) { Write-Host "         $f" }
Write-Host ''
Write-Host '       Add a negation rule in esyluban\.gitignore, then re-run.'
Write-Host '       Diagnose one with:  git check-ignore -v <path>'
exit 1

@echo off
setlocal EnableExtensions EnableDelayedExpansion

rem ---------------------------------------------------------------
rem Assemble a distributable EsyLuban package.
rem
rem Usage: make_release.bat [version] [--self-contained]
rem        version defaults to the <Version> in src/Luban/Luban.csproj
rem
rem   (default)         packages esyluban/runtime             -> ~2 MB zip, needs .NET 10
rem   --self-contained  packages esyluban/runtime-standalone  -> ~37 MB zip, no install
rem
rem Build the matching runtime first:
rem   scripts\build.bat                    (framework-dependent)
rem   scripts\build.bat --self-contained   (bundled runtime)
rem
rem The staged folder is laid out exactly like the recommended project
rem structure, so a user can copy Tools\ and DataTables\ straight into
rem their game project. It also runs as-is: unzip, double-click gen.bat,
rem and outputs appear under Generated\ -- proof the toolchain works
rem before any path is edited.
rem
rem NOTE: keep this file ASCII-only. cmd parses .bat using the system
rem ANSI code page, so UTF-8 non-ASCII comments break execution.
rem ---------------------------------------------------------------

set SCRIPT_DIR=%~dp0
set ESY_ROOT=%SCRIPT_DIR%..
set REPO_ROOT=%ESY_ROOT%\..
set DIST_ROOT=%ESY_ROOT%\dist

set RUNTIME_DIR=%ESY_ROOT%\runtime
set PKG_SUFFIX=
set BUILD_HINT=scripts\build.bat
if /i "%~1"=="--self-contained" goto :SC
if /i "%~2"=="--self-contained" goto :SC
goto :NOSC
:SC
set RUNTIME_DIR=%ESY_ROOT%\runtime-standalone
set PKG_SUFFIX=-standalone
set BUILD_HINT=scripts\build.bat --self-contained
:NOSC

rem EsyLuban carries its own version, separate from the upstream baseline it was
rem built on. Package names look like:
rem
rem   EsyLuban-0.1.0+luban4.10.2-win-x64.zip
rem            ^^^^^ ^^^^^^^^^^^
rem            ours  upstream code this was built from
rem
rem Taking the version straight from Luban.csproj is what it used to do, and that
rem produced "EsyLuban 4.10.2" -- a different artifact wearing the same number as
rem upstream Luban 4.10.2, with no way to tell two EsyLuban builds apart when the
rem upstream baseline had not moved.
set VERSION=%~1
if /i "%VERSION%"=="--self-contained" set VERSION=
if "%VERSION%"=="" (
  set /p VERSION=<"%ESY_ROOT%\VERSION"
)
if "%VERSION%"=="" (
  echo [ERROR] Could not read esyluban\VERSION. Pass a version explicitly:
  echo         make_release.bat 0.1.0
  exit /b 1
)

rem Select-Object -First 1, not [0]: a single matching PropertyGroup makes
rem .Version a bare string, and [0] would index into it and yield one char.
for /f "usebackq delims=" %%A in (`powershell -NoProfile -Command ^
  "$p=[xml](Get-Content '!REPO_ROOT!\src\Luban\Luban.csproj');" ^
  "$p.Project.PropertyGroup.Version | Where-Object { $_ } | Select-Object -First 1"`) do set UPSTREAM_VERSION=%%A
set PKG_NAME=EsyLuban-%VERSION%+luban%UPSTREAM_VERSION%-win-x64%PKG_SUFFIX%
set STAGE=%DIST_ROOT%\%PKG_NAME%

if not exist "%RUNTIME_DIR%\Luban.exe" (
  echo [ERROR] Runtime not built: !RUNTIME_DIR!\Luban.exe
  echo         Run: !BUILD_HINT!
  exit /b 1
)

echo [PACK] %PKG_NAME%

if exist "%STAGE%" rmdir /s /q "%STAGE%"
mkdir "%STAGE%\Tools\Luban\runtime" 2>nul
mkdir "%STAGE%\Tools\Luban\contextmenu" 2>nul
mkdir "%STAGE%\DataTables" 2>nul
mkdir "%STAGE%\docs" 2>nul

rem Runtime, minus debug symbols -- they are not useful to consumers
rem and account for roughly half a megabyte.
xcopy "%RUNTIME_DIR%\*" "%STAGE%\Tools\Luban\runtime\" /e /i /q /y /exclude:%SCRIPT_DIR%pack_exclude.txt >nul
if errorlevel 1 goto :FAIL

copy /y "%ESY_ROOT%\package\Tools\Luban\luban.conf" "%STAGE%\Tools\Luban\" >nul || goto :FAIL
copy /y "%ESY_ROOT%\package\Tools\Luban\gen.bat"    "%STAGE%\Tools\Luban\" >nul || goto :FAIL
copy /y "%ESY_ROOT%\package\Tools\Luban\check.bat"  "%STAGE%\Tools\Luban\" >nul || goto :FAIL

copy /y "%ESY_ROOT%\package\Tools\Luban\contextmenu\*.bat" "%STAGE%\Tools\Luban\contextmenu\" >nul || goto :FAIL
rem Whole tree: the samples keep their text table in text\ and the English
rem version in variant_en\. A flat *.xlsx copy would drop both without a word.
xcopy /e /i /y /q "%ESY_ROOT%\package\DataTables" "%STAGE%\DataTables" >nul || goto :FAIL

rem Ship the whole docs directory, not a hand-picked file.
rem
rem The package used to carry only the old single-file manual, so the release and
rem the repository documented the same tool differently -- and RELEASE_README.md
rem had already drifted from the manual on several points (whether column A of a
rem data row is filled in, for one). Copying the directory means there is exactly
rem one set of documents and no second place to forget.
xcopy /e /i /y /q "%ESY_ROOT%\docs" "%STAGE%\docs" >nul || goto :FAIL
rem docs\internal is development notes: untracked, and it must not ship either.
rem xcopy has no exclude-by-name, so remove it after the copy.
if exist "%STAGE%\docs\internal" rmdir /s /q "%STAGE%\docs\internal"
copy /y "%ESY_ROOT%\package\RELEASE_README.md" "%STAGE%\README.md" >nul || goto :FAIL
rem The README sends upgraders to the CHANGELOG for the changes that need
rem their hands, so it has to be in the package they unzipped.
copy /y "%REPO_ROOT%\CHANGELOG.md" "%STAGE%\CHANGELOG.md" >nul || goto :FAIL
rem The runtime is Luban, and its MIT license asks for the license text in
rem every copy.
copy /y "%REPO_ROOT%\LICENSE" "%STAGE%\LICENSE" >nul || goto :FAIL

rem The runtime also carries third-party libraries, and their licenses ask the
rem same. THIRD-PARTY-NOTICES.txt has one entry per NuGet package, headed by
rem the package name and version that Luban.deps.json lists. Check that the two
rem agree in both directions: a dependency that upstream adds, bumps or drops
rem stops the package here until its entry and license text are updated.
powershell -NoProfile -Command ^
  "$deps = Get-Content -Raw '%RUNTIME_DIR%\Luban.deps.json' | ConvertFrom-Json;" ^
  "$shipped = @($deps.libraries.PSObject.Properties | Where-Object { $_.Value.type -eq 'package' } | ForEach-Object { $_.Name.Replace('/', ' ') });" ^
  "$notices = [IO.File]::ReadAllText('%ESY_ROOT%\package\THIRD-PARTY-NOTICES.txt');" ^
  "$listed = @([regex]::Matches($notices, '(?m)^={80}\r?\n(\S+ \S+)\r?\n') | ForEach-Object { $_.Groups[1].Value });" ^
  "$missing = @($shipped | Where-Object { $listed -notcontains $_ });" ^
  "$extra = @($listed | Where-Object { $shipped -notcontains $_ });" ^
  "if ($missing) { Write-Host ('[FAIL] shipped but not in THIRD-PARTY-NOTICES.txt: ' + ($missing -join ', ')) }" ^
  "if ($extra) { Write-Host ('[FAIL] in THIRD-PARTY-NOTICES.txt but not shipped: ' + ($extra -join ', ')) }" ^
  "if ($missing -or $extra) { exit 1 }"
if errorlevel 1 goto :FAIL
copy /y "%ESY_ROOT%\package\THIRD-PARTY-NOTICES.txt" "%STAGE%\THIRD-PARTY-NOTICES.txt" >nul || goto :FAIL

rem The standalone package carries the .NET runtime as well. Its license and
rem third-party notices come with the runtime pack the build used, so take them
rem from there and append them to the package's copy of the notices.
if /i not "%PKG_SUFFIX%"=="-standalone" goto :NOTICES_DONE
powershell -NoProfile -Command ^
  "$rc = Get-Content -Raw '%RUNTIME_DIR%\Luban.runtimeconfig.json' | ConvertFrom-Json;" ^
  "$fw = @($rc.runtimeOptions.includedFrameworks | Where-Object { $_.name -eq 'Microsoft.NETCore.App' })[0];" ^
  "$cache = if ($env:NUGET_PACKAGES) { $env:NUGET_PACKAGES } else { Join-Path $env:USERPROFILE '.nuget\packages' };" ^
  "$pack = Join-Path $cache ('microsoft.netcore.app.runtime.win-x64\' + $fw.version);" ^
  "$license = Join-Path $pack 'LICENSE.TXT'; $third = Join-Path $pack 'THIRD-PARTY-NOTICES.TXT';" ^
  "if (-not $fw -or -not (Test-Path $license) -or -not (Test-Path $third)) { Write-Host ('[FAIL] .NET runtime notices not found in ' + $pack); exit 1 }" ^
  "$nl = [Environment]::NewLine; $rule = '=' * 80;" ^
  "$text = $nl + $rule + $nl + '.NET runtime (Microsoft.NETCore.App ' + $fw.version + ')' + $nl + 'https://github.com/dotnet/dotnet' + $nl + $rule + $nl + $nl;" ^
  "$text += [IO.File]::ReadAllText($license).TrimEnd() + $nl + $nl + [IO.File]::ReadAllText($third).TrimEnd() + $nl;" ^
  "[IO.File]::AppendAllText('%STAGE%\THIRD-PARTY-NOTICES.txt', $text, (New-Object Text.UTF8Encoding $false))"
if errorlevel 1 goto :FAIL
:NOTICES_DONE

rem Assert what the package contains before zipping it.
rem
rem The docs directory is copied wholesale, which is what keeps the release and
rem the repository from documenting the same tool differently -- but a wholesale
rem copy also picks up whatever else happens to be in there. docs\internal is
rem development notes: already out of version control, and it must not ship.
if exist "%STAGE%\docs\internal" (
  echo [FAIL] docs\internal made it into the package
  goto :FAIL
)
if not exist "%STAGE%\docs\README.md" (
  echo [FAIL] docs\README.md missing from the package -- readers land nowhere
  goto :FAIL
)
if not exist "%STAGE%\docs\troubleshooting.md" (
  echo [FAIL] docs\troubleshooting.md missing -- the README links to it
  goto :FAIL
)

rem Smoke test: the package must work before it is zipped.
rem
rem Invoke gen.bat, NOT dotnet directly. gen.bat is what the README tells
rem users to run, so it is the only thing worth verifying -- calling the dll
rem behind it would skip the runtime lookup and argument handling that are
rem exactly where a packaging mistake shows up.
echo [TEST] exporting bundled samples via gen.bat
set LUBAN_NO_PAUSE=1
call "%STAGE%\Tools\Luban\gen.bat" -t client -d json
set GEN_ERR=%errorlevel%
set LUBAN_NO_PAUSE=
if not "%GEN_ERR%"=="0" (
  echo [ERROR] Smoke test failed: the package cannot export its own samples.
  exit /b 1
)
if not exist "%STAGE%\Generated\Data\demo_tbitem.json" (
  echo [ERROR] Smoke test produced no output. Expected Generated\Data\demo_tbitem.json
  exit /b 1
)
if not exist "%STAGE%\Generated\Data\en\demo_tbnpc.json" (
  echo [ERROR] Smoke test produced no data for the en variant. Expected Generated\Data\en\demo_tbnpc.json
  exit /b 1
)

rem Discard the smoke-test output. Shipping it would rob the user of the
rem one check that proves their own setup works: README step 1 tells them
rem to run gen.bat and look for these files appearing.
rmdir /s /q "%STAGE%\Generated"

set ZIP_PATH=%DIST_ROOT%\%PKG_NAME%.zip
if exist "%ZIP_PATH%" del /q "%ZIP_PATH%"
powershell -NoProfile -Command ^
  "Compress-Archive -Path '%STAGE%' -DestinationPath '%ZIP_PATH%' -CompressionLevel Optimal" || goto :FAIL

echo.
echo [OK] %ZIP_PATH%
for %%F in ("%ZIP_PATH%") do echo      %%~zF bytes
echo      staged at: %STAGE%
endlocal
exit /b 0

:FAIL
echo [ERROR] Packaging failed.
exit /b 1

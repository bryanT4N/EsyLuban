@echo off
setlocal EnableExtensions EnableDelayedExpansion

rem Usage: uninstall_luban_context_menu.bat [suite]
rem
rem   Pass the same suite name that was used to install, so the matching
rem   entries are removed. Omit it to remove the default install.

rem Removing the menu needs administrator rights, like installing it. fltmc
rem succeeds only with them.
fltmc >nul 2>&1
if errorlevel 1 (
  echo [ERROR] Administrator rights required. Right-click this file and choose
  echo         "Run as administrator".
  pause
  exit /b 1
)

set SUITE=%~1

set MENU_NAME_DATA=LubanExportData
set MENU_NAME_CODE=LubanExportCode
set GLOBAL_DIR=%ProgramData%\EsyLuban

if not "%SUITE%"=="" (
  set MENU_NAME_DATA=LubanExportData_!SUITE!
  set MENU_NAME_CODE=LubanExportCode_!SUITE!
  set GLOBAL_DIR=!ProgramData!\EsyLuban\!SUITE!
)
rem Current installs place the forwarders here. The run_* names are what older
rem versions installed (full export scripts); remove those too.
set SCRIPT_DATA=%GLOBAL_DIR%\menu_entry_data.bat
set SCRIPT_CODE=%GLOBAL_DIR%\menu_entry_code.bat
set SCRIPT_LEGACY_DATA=%GLOBAL_DIR%\run_luban_context_menu_data.bat
set SCRIPT_LEGACY_CODE=%GLOBAL_DIR%\run_luban_context_menu_code.bat
set SCRIPT_OLD=%GLOBAL_DIR%\run_luban_context_menu.bat

set REMOVE_FAILED=
call :RemoveKey "HKLM\Software\Classes\Directory\shell\%MENU_NAME_DATA%"
call :RemoveKey "HKLM\Software\Classes\*\shell\%MENU_NAME_DATA%"
call :RemoveKey "HKLM\Software\Classes\Directory\Background\shell\%MENU_NAME_DATA%"
call :RemoveKey "HKLM\Software\Classes\Directory\shell\%MENU_NAME_CODE%"
call :RemoveKey "HKLM\Software\Classes\*\shell\%MENU_NAME_CODE%"
call :RemoveKey "HKLM\Software\Classes\Directory\Background\shell\%MENU_NAME_CODE%"
rem Legacy single-menu key from early versions. Only the default (suite-less)
rem uninstall should clear it -- a suite uninstall must not touch other installs.
if "%SUITE%"=="" (
  call :RemoveKey "HKLM\Software\Classes\Directory\shell\LubanExport"
  call :RemoveKey "HKLM\Software\Classes\*\shell\LubanExport"
)

if exist "%SCRIPT_DATA%" del /f /q "%SCRIPT_DATA%" >nul 2>nul
if exist "%SCRIPT_CODE%" del /f /q "%SCRIPT_CODE%" >nul 2>nul
if exist "%SCRIPT_LEGACY_DATA%" del /f /q "%SCRIPT_LEGACY_DATA%" >nul 2>nul
if exist "%SCRIPT_LEGACY_CODE%" del /f /q "%SCRIPT_LEGACY_CODE%" >nul 2>nul
if exist "%SCRIPT_OLD%" del /f /q "%SCRIPT_OLD%" >nul 2>nul
if exist "%GLOBAL_DIR%" rmdir "%GLOBAL_DIR%" >nul 2>nul

if defined REMOVE_FAILED (
  echo.
  echo [ERROR] Some menu entries could not be removed from the registry. The
  echo         reason is printed above.
  pause
  exit /b 1
)
echo Context menus removed.
pause
exit /b 0

:RemoveKey
rem A key that is not there needs no removing. Only a key that is there and
rem cannot be deleted is a failure; reg prints why.
reg query %1 >nul 2>&1 || exit /b 0
reg delete %1 /f >nul || set REMOVE_FAILED=1
exit /b 0

@echo off
setlocal EnableExtensions EnableDelayedExpansion

title Icarus Verilog 1-Click Installer ^& Setup

echo ============================================================
echo   Icarus Verilog + GTKWave - 1-Click Windows Installer
echo ============================================================
echo.

set "SCRIPT_DIR=%~dp0"
set "INSTALL_DIR=%LOCALAPPDATA%\Programs\iverilog"
set "INSTALLER_URL=https://bleyer.org/icarus/iverilog-v12-20220611-x64_setup.exe"
set "INSTALLER_EXE=%TEMP%\iverilog-v12-20220611-x64_setup.exe"

:: 1. Check if iverilog is already installed
call :FindIverilog
if defined FOUND_IVERILOG (
    echo [OK] Icarus Verilog is already installed:
    echo      !FOUND_IVERILOG!
    goto :VerifyAndRun
)

echo [1/3] Icarus Verilog not found. Starting automatic installation...
echo.

:: 2. Download official Icarus Verilog + GTKWave installer
echo [2/3] Downloading official Icarus Verilog installer...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri '%INSTALLER_URL%' -OutFile '%INSTALLER_EXE%' -UseBasicParsing"
if errorlevel 1 (
    echo [ERROR] Failed to download installer from %INSTALLER_URL%
    echo         Please check your internet connection and try again.
    goto :Fail
)

:: 3. Install (silent to user folder if supported, fallback to interactive wizard)
echo [3/3] Installing Icarus Verilog + GTKWave to "%INSTALL_DIR%"...
"%INSTALLER_EXE%" /VERYSILENT /NORESTART /CURRENTUSER /DIR="%INSTALL_DIR%" /MERGETASKS="addtopath"
if exist "%INSTALL_DIR%\bin\iverilog.exe" goto :UpdatePath

:: Fallback: try Inno Setup without /CURRENTUSER (in case UAC is needed)
echo [INFO] Silent per-user install did not complete; launching installer wizard...
echo        Please click Next -^> Install (keep "Add executable folder(s) to the user PATH" checked).
start /wait "" "%INSTALLER_EXE%" /DIR="%INSTALL_DIR%" /MERGETASKS="addtopath"

:UpdatePath
call :FindIverilog
if not defined FOUND_IVERILOG (
    echo [ERROR] iverilog.exe was not found after installation.
    goto :Fail
)

:: Ensure User PATH contains iverilog\bin (ahead of gtkwave\bin to avoid DLL conflicts)
echo [INFO] Updating User PATH...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$iverilogBin = Split-Path -Parent '%FOUND_IVERILOG%';" ^
    "$rootDir = Split-Path -Parent $iverilogBin;" ^
    "$gtkwaveBin = Join-Path $rootDir 'gtkwave\bin';" ^
    "$userPath = [Environment]::GetEnvironmentVariable('Path', 'User');" ^
    "if (-not $userPath) { $userPath = '' };" ^
    "$parts = $userPath -split ';' | Where-Object { $_ -and $_.Trim() -ne '' };" ^
    "if ($parts -notcontains $iverilogBin) { $parts = @($iverilogBin) + $parts };" ^
    "if ((Test-Path $gtkwaveBin) -and ($parts -notcontains $gtkwaveBin)) { $parts = $parts + @($gtkwaveBin) };" ^
    "[Environment]::SetEnvironmentVariable('Path', ($parts -join ';'), 'User');"

:VerifyAndRun
for %%I in ("%FOUND_IVERILOG%") do set "IVERILOG_BIN=%%~dpI"
set "PATH=%IVERILOG_BIN%;%PATH%"

echo.
echo [VERIFY] Checking Icarus Verilog version:
"%FOUND_IVERILOG%" -V | findstr /B /C:"Icarus Verilog"
echo.

if exist "%SCRIPT_DIR%run.ps1" (
    echo [TEST] Running workspace simulations ^(hello, counter, alu^)...
    powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT_DIR%run.ps1" all
    if errorlevel 1 (
        echo [WARN] Workspace simulation test returned an error.
        goto :Fail
    )
)

echo.
echo ============================================================
echo   DONE! Icarus Verilog is ready to use.
echo   - Open a NEW terminal to use `iverilog`, `vvp`, `gtkwave`
echo   - Or run: .\run.ps1 counter -Wave
echo ============================================================
echo.
if /I not "%~1"=="--no-pause" pause
exit /b 0

:FindIverilog
set "FOUND_IVERILOG="
for /f "delims=" %%P in ('where iverilog 2^>nul') do (
    if not defined FOUND_IVERILOG set "FOUND_IVERILOG=%%P"
)
if not defined FOUND_IVERILOG if exist "%LOCALAPPDATA%\Programs\iverilog\bin\iverilog.exe" (
    set "FOUND_IVERILOG=%LOCALAPPDATA%\Programs\iverilog\bin\iverilog.exe"
)
if not defined FOUND_IVERILOG if exist "C:\iverilog\bin\iverilog.exe" (
    set "FOUND_IVERILOG=C:\iverilog\bin\iverilog.exe"
)
exit /b 0

:Fail
echo.
echo Installation or verification failed.
if /I not "%~1"=="--no-pause" pause
exit /b 1
